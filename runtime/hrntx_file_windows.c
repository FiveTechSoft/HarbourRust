/* Own MIT Windows snapshot ownership; index borrows DBF until index close. */
#include "hrntx.h"
typedef struct{hrntx_index index;unsigned char*bytes,*work;size_t size,work_size;void*handle;int dirty,cdx;}hrntx_file;
static hrdbf_error hrntx_file_close(hrntx_file*f){
 hrdbf_error e=HRDBF_OK;hrntx_close(&f->index);
 if(f->handle){HANDLE h=f->handle;f->handle=0;if(!CloseHandle(h))e=HRDBF_IO;}
 if(f->bytes){if(!hrdbfw_release(f->bytes))e=HRDBF_IO;else{f->bytes=0;f->size=0;}}
 if(f->work){if(!hrdbfw_release(f->work))e=HRDBF_IO;else{f->work=0;f->work_size=0;}}
 return e;
}
static hrdbf_error hrntx_file_open(hrntx_file*f,const char*path,const hrdbf_area*d,unsigned cdx){
 size_t cap,np,nr;hrdbf_error e=hrntx_file_close(f);if(e)return e;
 f->cdx=(int)cdx;e=hrdbfw_snapshot(path,&f->bytes,&f->size,&f->handle,2048,cdx?512:1024,0);if(e)goto done;
 cap=(size_t)d->count*sizeof(hrntx_entry);np=(f->size/(cdx?512:1024)+7)/8;nr=((size_t)d->count+7)/8;
 if(cap>HRNTX_MAX_BYTES){e=HRDBF_LIMIT;goto done;}
 f->work_size=cap+np+nr;f->work=allocate(f->work_size);if(!f->work){e=HRDBF_MEMORY;goto done;}
 {hrntx_error x=(cdx?hrcdx_open:hrntx_open)(&f->index,f->bytes,f->size,d,(hrntx_entry*)f->work,d->count,f->work+cap,np+nr);if(x)e=x==HRNTX_KEYWIDTH?HRDBF_TYPE:HRDBF_FORMAT;}
done:if(e){hrdbf_error c=hrntx_file_close(f);if(c)return c;}return e;
}
/* Structural CDX autoopen probe: 1 only when the OS reports the file (or
 * its directory) missing; any other outcome means "present", so the open
 * that follows reports its own failure. */
static int hrntx_file_missing(const char*path){
 WCHAR wide[260];HANDLE h;DWORD e;
 if(!hrdbfw_path(path,wide))return 0;
 h=CreateFileW(wide,GENERIC_READ,FILE_SHARE_READ,0,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0);
 if(h==INVALID_HANDLE_VALUE){e=GetLastError();return e==2||e==3;}
 CloseHandle(h);return 0;
}
/* D7: emit a fresh image from the current table snapshot, validate it with
 * the same reader that opens the file, then adopt it as the live index.
 * The on-disk file is untouched until the close-time flush. */
static hrdbf_error hrntx_file_rebuild(hrntx_file*f,const hrdbf_area*d){
 unsigned char*img,*work2;hrntx_index fresh;size_t imgcap,entrycap,sortbytes,np,nr,got,m,head;
 uint16_t max;hrntx_error e;
 if(!f->index.bytes)return HRDBF_CLOSED;
 sortbytes=16*(size_t)d->count;entrycap=(size_t)d->count*sizeof(hrntx_entry);
 if(f->cdx){
  /* D7b: same rebuild contract over the CDX codec. The header/dir/expression
   * pages are copied by hrcdx_build; the fresh tree pages follow them. The
   * CDX index struct aliases the TABLE (hrcdx_open sets index.bytes=d->bytes),
   * so the image source is f->bytes, not index.bytes. */
  head=1536; /* recomputed below from the directory chain */
  {const unsigned char*in=(const unsigned char*)f->bytes;uint32_t dirp;
   unsigned char key[255];size_t end=512;uint32_t rec;cxleaf l;hrntx_error ce;
   if(f->size<2048||f->size%512)return HRDBF_FORMAT;
   dirp=(uint32_t)in[0]|((uint32_t)in[1]<<8)|((uint32_t)in[2]<<16)|((uint32_t)in[3]<<24);
   if(dirp<1024||dirp%512||dirp>f->size-512)return HRDBF_FORMAT;
   ce=cxleaf_header(in+dirp,10,&l);if(ce)return HRDBF_FORMAT;
   ce=cxkey(in+dirp,&l,0,10,key,&end,&rec);if(ce)return HRDBF_FORMAT;
   head=rec;
   if(head<1024||head%512||head>f->size-1024)return HRDBF_FORMAT;
  }
  imgcap=head+1024+512*(1+(size_t)(512-12)/((size_t)f->index.width+8)+1);
  np=(imgcap/512+7)/8;nr=((size_t)d->count+7)/8;
  img=allocate(imgcap);if(!img)return HRDBF_MEMORY;
  work2=allocate(sortbytes+np+nr);
  if(!work2){hrdbfw_release(img);return HRDBF_MEMORY;}
  got=hrcdx_build(img,(const unsigned char*)f->bytes,f->size,&f->index,d,work2,sortbytes);
  if(!got){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_FORMAT;}
  fresh=(hrntx_index){0};
  e=hrcdx_open(&fresh,img,got,d,(hrntx_entry*)work2,d->count,work2+entrycap,np+nr);
  if(e){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_FORMAT;}
  if(f->handle){HANDLE h=f->handle;f->handle=0;CloseHandle(h);}
  if(f->bytes)hrdbfw_release(f->bytes);
  if(f->work)hrdbfw_release(f->work);
  f->bytes=img;f->size=got;f->work=work2;f->work_size=sortbytes+np+nr;hrntx_index_move(&f->index,&fresh);f->dirty=1;
  return HRDBF_OK;
 }
 max=(uint16_t)(((const unsigned char*)f->index.bytes)[18]|(((const unsigned char*)f->index.bytes)[19]<<8));
 m=d->count?(size_t)(d->count+max-1)/max:1;
 if(m>max)return HRDBF_LIMIT; /* bounded two-level subset */
 imgcap=1024*(size_t)(m+(m>1?2:1));
 np=(imgcap/1024+7)/8;nr=((size_t)d->count+7)/8;
 /* TYPES-8/9: timestamp key fields need 17 encode-scratch bytes per
  * record, mirroring the Linux port (the frozen Windows blob predates
  * this; regenerate with mingw before it takes effect). */
 {size_t tsbytes=(d->fields[f->index.field].type=='@'||d->fields[f->index.field].type=='T')?17*(size_t)d->count:0;
 img=allocate(imgcap);if(!img)return HRDBF_MEMORY;
 work2=allocate(sortbytes+np+nr+tsbytes);
 if(!work2){hrdbfw_release(img);return HRDBF_MEMORY;}
 got=hrntx_build(img,(const unsigned char*)f->index.bytes,&f->index,d,work2,sortbytes,tsbytes?work2+sortbytes+np+nr:0);
 if(!got){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_FORMAT;}
 fresh=(hrntx_index){0};
 e=hrntx_open(&fresh,img,got,d,(hrntx_entry*)work2,d->count,work2+entrycap,np+nr);
 if(e){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_FORMAT;}
 if(f->handle){HANDLE h=f->handle;f->handle=0;CloseHandle(h);}
 if(f->bytes)hrdbfw_release(f->bytes);
 if(f->work)hrdbfw_release(f->work);
 f->bytes=img;f->size=got;f->work=work2;f->work_size=sortbytes+np+nr+tsbytes;hrntx_index_move(&f->index,&fresh);f->dirty=1;
 return HRDBF_OK;}
}

/* TYPES-10: INDEX ON native creation; mirrors the Linux twin line for line
 * so the next blob regeneration keeps compiling. The embedded Windows blob
 * stays frozen until then, so this path is unmeasured on Windows (no wine
 * here). */
static hrdbf_error hrntx_file_create(hrntx_file*f,const char*path,const hrdbf_area*d,unsigned field,const unsigned char*expr,size_t exprlen,int desc){
 size_t sortbytes,imgcap,np,nr,tsbytes,got,i,cap,pos=0;unsigned char*img,*work2;hrntx_index fresh;
 uint16_t width,item,max;unsigned ty;WCHAR wide[260];HANDLE h;DWORD done;
 if(!d->open||field>=d->nfields||!exprlen||exprlen>255)return HRDBF_FORMAT;
 ty=d->fields[field].type;
 if(ty!='C'&&ty!='D'&&ty!='@'&&ty!='T')return HRDBF_TYPE;
 width=(ty=='@'||ty=='T')?17:d->fields[field].width;
 item=(uint16_t)(width+8);
 max=(uint16_t)(1022u/((unsigned)item+2u)-1u);max=(uint16_t)(max&~1u);
 if(!max||(size_t)d->count>max)return HRDBF_LIMIT;
 sortbytes=16*(size_t)d->count+16;
 imgcap=2048;cap=(size_t)d->count*sizeof(hrntx_entry);np=(imgcap/1024+7)/8;nr=((size_t)d->count+7)/8;
 tsbytes=(ty=='@'||ty=='T')?17*(size_t)d->count:0;
 img=allocate(imgcap);if(!img)return HRDBF_MEMORY;
 work2=allocate(sortbytes+np+nr+tsbytes);
 if(!work2){hrdbfw_release(img);return HRDBF_MEMORY;}
 for(i=0;i<imgcap;i++)img[i]=0;
 img[0]=6;img[2]=1;
 img[12]=(unsigned char)item;img[13]=(unsigned char)(item>>8);
 img[14]=(unsigned char)width;
 img[16]=d->fields[field].decimals;
 img[18]=(unsigned char)max;img[19]=(unsigned char)(max>>8);
 img[20]=(unsigned char)(max>>1);img[21]=(unsigned char)((max>>1)>>8);
 for(i=0;i<exprlen;i++)img[22+i]=expr[i];
 if(desc)img[280]=1;
 for(i=0;i<=max;i++){size_t o=2+2*(size_t)(max+1)+(size_t)i*item;img[1024+2+2*i]=(unsigned char)o;img[1024+2+2*i+1]=(unsigned char)(o>>8);}
 {hrntx_index shape=(hrntx_index){0};shape.width=width;shape.field=(uint16_t)field;shape.desc=desc?1:0;
  got=hrntx_build(img,img,&shape,d,work2,sortbytes,tsbytes?work2+sortbytes+np+nr:0);}
 if(!got){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_FORMAT;}
 fresh=(hrntx_index){0};
 {hrntx_error xe=hrntx_open(&fresh,img,got,d,(hrntx_entry*)work2,d->count,work2+cap,np+nr);
  if(xe){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_FORMAT;}}
 if(!hrdbfw_path(path,wide)){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_IO;}
 h=CreateFileW(wide,GENERIC_WRITE,0,0,CREATE_ALWAYS,FILE_ATTRIBUTE_NORMAL,0);
 if(h==INVALID_HANDLE_VALUE){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_IO;}
 while(pos<got){done=0;
  if(!WriteFile(h,img+pos,(DWORD)(got-pos),&done,0)||!done){CloseHandle(h);hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_IO;}
  pos+=done;}
 if(!CloseHandle(h)){hrdbfw_release(img);hrdbfw_release(work2);return HRDBF_IO;}
 if(f->handle){HANDLE r=f->handle;f->handle=0;CloseHandle(r);}
 if(f->bytes)hrdbfw_release(f->bytes);
 if(f->work)hrdbfw_release(f->work);
 f->bytes=img;f->size=got;f->work=work2;f->work_size=sortbytes+np+nr+tsbytes;f->dirty=0;f->cdx=0;
 hrntx_index_move(&f->index,&fresh);
 return HRDBF_OK;
}

/* D7: write the live image back to the index file. The snapshot's read
 * handle (share mode 0) is closed first so the exclusive write handle can
 * open; the caller flushes at dbCloseArea, then closes. */
static hrdbf_error hrntx_file_flush(hrntx_file*f,const char*path){
 WCHAR wide[260];HANDLE h;LARGE_INTEGER at;DWORD done;size_t pos=0;
 if(!f->dirty||!f->bytes||!f->size)return HRDBF_OK;
 if(!hrdbfw_path(path,wide))return HRDBF_IO;
 if(f->handle){HANDLE r=f->handle;f->handle=0;CloseHandle(r);}
 h=CreateFileW(wide,GENERIC_WRITE,0,0,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0);
 if(h==INVALID_HANDLE_VALUE)return HRDBF_IO;
 at.QuadPart=0;
 if(!SetFilePointerEx(h,at,0,FILE_BEGIN)||!SetEndOfFile(h)){CloseHandle(h);return HRDBF_IO;}
 while(pos<f->size){done=0;
  if(!WriteFile(h,f->bytes+pos,(DWORD)(f->size-pos),&done,0)||!done){CloseHandle(h);return HRDBF_IO;}
  pos+=done;}
 if(!SetEndOfFile(h)){CloseHandle(h);return HRDBF_IO;}
 if(!CloseHandle(h))return HRDBF_IO;
 f->dirty=0;
 return HRDBF_OK;
}
