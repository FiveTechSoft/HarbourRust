/* Own MIT Windows x86-64 private snapshots. Handles remain open until
 * close. shared=.F. opens are exclusive (share mode 0), measured against
 * official Harbour PE shared=.F. opens. writable==2 is a shared=.T.
 * readonly=.T. open: GENERIC_READ with FILE_SHARE_READ|FILE_SHARE_WRITE, so
 * it coexists with Harbour shared read-write holders (measured) and is
 * refused by an exclusive holder (win32 error 32).
 * readonly=.F. requests GENERIC_READ|GENERIC_WRITE with share mode 0, the
 * Harbour exclusive read-write contract.
 * D2: writable opens keep the exclusive handle and write record commits
 * back immediately with WriteFile (no FlushFileBuffers per commit, the
 * Harbour DBFCDX default, as OpenADS documents for ADSCDX).
 * Native cooperating locks only, not Harbour RDD locking or crash atomicity. */
#include <windows.h>
#include "hrdbf_file.h"
static int hrdbfw_device_eq(const WCHAR*p,size_t n,const char*name){size_t i;for(i=0;i<n&&name[i];i++){unsigned c=p[i];if(c>='a'&&c<='z')c-=32;if(c!=(unsigned char)name[i])return 0;}return i==n&&!name[i];}
static int hrdbfw_device(const WCHAR*p,size_t n){size_t k=0;while(k<n&&p[k]!='.')k++;while(k&&p[k-1]==' ')k--;
 if(hrdbfw_device_eq(p,k,"CON")||hrdbfw_device_eq(p,k,"PRN")||hrdbfw_device_eq(p,k,"AUX")||hrdbfw_device_eq(p,k,"NUL")||hrdbfw_device_eq(p,k,"CONIN$")||hrdbfw_device_eq(p,k,"CONOUT$")||hrdbfw_device_eq(p,k,"CLOCK$"))return 1;
 return k==4&&p[3]>='0'&&p[3]<='9'&&(hrdbfw_device_eq(p,3,"COM")||hrdbfw_device_eq(p,3,"LPT"));
}
static int hrdbfw_path(const char*p,WCHAR*w){
 size_t i=0,start=0,n,j;unsigned char c;
 if(!p[0]||(p[0]=='\\'&&p[1]=='\\')||(p[0]=='/'&&p[1]=='/'))return 0;
 while((c=(unsigned char)p[i])!=0){if(c>127||i>=259||c<32||c=='*'||c=='?'||c=='"'||c=='<'||c=='>'||c=='|'||(c==':'&&(i!=1||!((p[0]>='A'&&p[0]<='Z')||(p[0]>='a'&&p[0]<='z')))))return 0;w[i]=c=='/'?'\\':c;i++;}w[i]=0;
 if(!i)return 0;
 for(j=0;j<=i;j++)if(j==i||w[j]=='\\'){
  n=j-start;if(n){
   if((w[j-1]==' '||w[j-1]=='.')&&!(n==1&&w[start]=='.')&&!(n==2&&w[start]=='.'&&w[start+1]=='.'))return 0;
   if(hrdbfw_device(w+start,n))return 0;
  }start=j+1;
 }
 /* Reject drive-relative X:foo, rooted-without-drive and namespace paths. */
 if(w[0]=='\\'||(i>1&&w[1]==':'&&(i<3||w[2]!='\\')))return 0;
 return 1;
}
static void* allocate(size_t n){return VirtualAlloc(0,n,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);}
static int hrdbfw_release(void*p){return VirtualFree(p,0,MEM_RELEASE)!=0;}
/* D1.1 diagnostics: OS-layer rejection reasons with the raw Win32 error.
 * TU-static sink: hrdbfw_snapshot is shared with the NTX/CDX layer, which
 * keeps its own error surface; only hrdbf_file_open copies the text out.
 * Pointer-walking loops with ivopts disabled: gcc -O2 otherwise emits
 * negated-symbol base addressing the internal assembler cannot read. */
static char fsink[160];static unsigned fsink_len;
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void fset(const char *s){char *d=fsink;while(d<fsink+159&&*s){*d=*s;d++;s++;}*d=0;fsink_len=(unsigned)(d-fsink);}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void fcat(const char *s){char *d=fsink+fsink_len;while(d<fsink+159&&*s){*d=*s;d++;s++;}*d=0;fsink_len=(unsigned)(d-fsink);}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void fdec(uint64_t v){char t[20];unsigned n=0;do{t[n]=(char)('0'+v%10);n++;v/=10;}while(v&&n<20);while(n){n--;{char c[2]={t[n],0};fcat(c);}}}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void werr(const char *what,DWORD code){
 fset(what);fcat(" (win32 error ");fdec(code);fcat(")");
}
/* Native-only cooperative range deliberately outside the DBF image.
 * This is not Harbour's RDD record lock scheme. */
static int hrdbfw_lock_native(HANDLE h,int exclusive){
 OVERLAPPED ov={0};ov.OffsetHigh=0x7fffffffu;ov.Offset=0xfffffff0u;
 return LockFileEx(h,LOCKFILE_FAIL_IMMEDIATELY|(exclusive?LOCKFILE_EXCLUSIVE_LOCK:0),0,1,0,&ov)!=0;
}
static int hrdbfw_unlock_native(HANDLE h){
 OVERLAPPED ov={0};ov.OffsetHigh=0x7fffffffu;ov.Offset=0xfffffff0u;
 return UnlockFileEx(h,0,1,0,&ov)!=0;
}
static int hrdbf_record_range(hrdbf_file*f,uint32_t rec,int unlock){
 uint64_t at=HRDBF_RECORD_LOCK_BASE+rec,len=rec?1:HRDBF_RECORD_LOCK_LEN;
 OVERLAPPED ov={0};ov.OffsetHigh=(DWORD)(at>>32);ov.Offset=(DWORD)at;
 if(unlock)return UnlockFileEx(f->handle,0,(DWORD)len,(DWORD)(len>>32),&ov)!=0;
 return LockFileEx(f->handle,LOCKFILE_FAIL_IMMEDIATELY|LOCKFILE_EXCLUSIVE_LOCK,0,(DWORD)len,(DWORD)(len>>32),&ov)!=0;
}
static int hrdbf_guard_take(hrdbf_file*f,int exclusive,int wait){
 OVERLAPPED ov={0};ov.OffsetHigh=0x7fffffffu;ov.Offset=0xfffffff0u;
 return LockFileEx(f->handle,(wait?0:LOCKFILE_FAIL_IMMEDIATELY)|(exclusive?LOCKFILE_EXCLUSIVE_LOCK:0),0,1,0,&ov)!=0;
}
static int hrdbf_guard_drop(hrdbf_file*f){return hrdbfw_unlock_native(f->handle);}
static unsigned hrdbfw_snapshot_conflict,hrdbf_open_conflict;
static hrdbf_error hrdbfw_snapshot_ex(const char*path,unsigned char**bytes,size_t*size,void**handle,size_t min,unsigned page,int writable,int hold_guard){
 WCHAR wide[260];HANDLE h;LARGE_INTEGER n,after;DWORD got,e;size_t pos=0;unsigned char extra;
 hrdbfw_snapshot_conflict=0;
 if(!hrdbfw_path(path,wide)){fset("path is not a supported plain file path (reserved device name or characters)");return HRDBF_IO;}
 h=CreateFileW(wide,GENERIC_READ|(writable==1||writable==3?GENERIC_WRITE:0),writable>=2?FILE_SHARE_READ|FILE_SHARE_WRITE:0,0,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0);
 if(h==INVALID_HANDLE_VALUE){werr("OS open failed (2=missing, 5=access denied, 32=another program has it open)",(e=GetLastError()));hrdbfw_snapshot_conflict=(e==ERROR_SHARING_VIOLATION||e==ERROR_LOCK_VIOLATION);return HRDBF_IO;}
 *handle=h;
 if(writable>=2&&!hrdbfw_lock_native(h,0)){e=GetLastError();werr("DBF sharing/lock conflict",e);hrdbfw_snapshot_conflict=(e==ERROR_SHARING_VIOLATION||e==ERROR_LOCK_VIOLATION);return HRDBF_IO;}
 if(!GetFileSizeEx(h,&n)){werr("GetFileSizeEx failed",GetLastError());return HRDBF_IO;}
 if(n.QuadPart<(LONGLONG)min){fset("file has fewer than the 33 header bytes");return HRDBF_FORMAT;}
 if(n.QuadPart>HRDBF_MAX_BYTES){fset("file size ");fdec((uint64_t)n.QuadPart);fcat(" exceeds the 1 GiB limit");return HRDBF_FORMAT;}
 if(page&&n.QuadPart%page){fset("file size is not a whole number of pages");return HRDBF_FORMAT;}
 *size=(size_t)n.QuadPart;*bytes=*size?allocate(*size):0;if(*size&&!*bytes){fset("out of memory snapshotting the file");return HRDBF_MEMORY;}
 while(pos<*size){got=0;e=0;if(!ReadFile(h,*bytes+pos,(DWORD)(*size-pos),&got,0))e=GetLastError();
  if(e||!got||got>*size-pos){werr("OS read failed",e);return HRDBF_IO;}pos+=got;}
 got=0;
 if(!ReadFile(h,&extra,1,&got,0)){werr("OS read failed",GetLastError());return HRDBF_IO;}
 if(got||!GetFileSizeEx(h,&after)||after.QuadPart!=n.QuadPart){fset("file changed size while being read");return HRDBF_IO;}
 if(writable>=2&&!hold_guard&&!hrdbfw_unlock_native(h))return HRDBF_IO;
 return HRDBF_OK;
}
static hrdbf_error hrdbfw_snapshot(const char*path,unsigned char**bytes,size_t*size,void**handle,size_t min,unsigned page,int writable){
 return hrdbfw_snapshot_ex(path,bytes,size,handle,min,page,writable,0);
}
hrdbf_error hrdbf_file_close(hrdbf_file*f){
 hrdbf_error e=HRDBF_OK;hrdbf_close(&f->area);f->writable=f->mode=f->locked=0;f->locked_count=0;
 if(f->memo_handle){HANDLE h=f->memo_handle;f->memo_handle=0;if(!CloseHandle(h))e=HRDBF_IO;}
 if(f->memo_owned){if(!hrdbfw_release(f->memo_owned))e=HRDBF_IO;else{f->memo_owned=0;f->memo_size=0;}}
 if(f->handle){HANDLE h=f->handle;f->handle=0;if(!CloseHandle(h))e=HRDBF_IO;}
 if(f->owned){if(!hrdbfw_release(f->owned))e=HRDBF_IO;else{f->owned=0;f->size=0;}}
 return e;
}
hrdbf_error hrdbf_file_open(hrdbf_file*f,const char*path,int writable){
 hrdbf_error e;unsigned conflict;
 hrdbf_open_conflict=0;
 f->diag[0]=0;fsink[0]=0;
 e=hrdbf_file_close(f);if(e)return e;
 f->diag[0]=0;fsink[0]=0;fsink_len=0;
 const int edit=writable==HRDBF_VFP_EDIT;
 if(edit)writable=1;
 f->mode=writable;f->writable=writable==1||writable==3;
 e=hrdbfw_snapshot_ex(path,&f->owned,&f->size,&f->handle,33,0,writable,1);
 conflict=hrdbfw_snapshot_conflict;
 if(!e&&edit&&(f->owned[0]!=0x30||f->owned[28]!=0)){fset("HRVFP requires a free 0x30 table without indexes or memos");e=HRDBF_TYPE;}
 if(!e&&!edit&&f->writable&&HRDBF_VFP(f->owned[0])){fset("Visual FoxPro is read-only in V0061B");e=HRDBF_TYPE;}
 if(!e&&writable==3&&(f->owned[28]&~1u)){fset("shared write rejects unsupported DBF header flags");e=HRDBF_TYPE;}
 if(!e&&(HRDBF_HAS_MEMO(f->owned))){
  char mp[260];size_t n=0,stem=0;int dot=0;
  while(path[n]){if(path[n]=='/'||path[n]=='\\')dot=0;else if(path[n]=='.'){stem=n;dot=1;}n++;}
  if(!dot)stem=n;
  if(stem+4>=sizeof mp){fset("memo path too long");e=HRDBF_LIMIT;}
  else {size_t i;for(i=0;i<stem;i++)mp[i]=path[i];mp[stem]='.';mp[stem+1]=HRDBF_FPT(f->owned[0])?'f':'d';mp[stem+2]=HRDBF_FPT(f->owned[0])?'p':'b';mp[stem+3]='t';mp[stem+4]=0;
   e=hrdbfw_snapshot(mp,&f->memo_owned,&f->memo_size,&f->memo_handle,512,0,writable);
  }
 }
 if(e){char *d=f->diag;const char *q=fsink;while(d<f->diag+159&&*q){*d=*q;d++;q++;}*d=0;}
 if(!e)e=hrdbf_open_memo(&f->area,f->owned,f->size,f->memo_owned,f->memo_size);
 if(!e&&edit){f->mode=HRDBF_VFP_EDIT;f->writable=0;}
 if(!e&&writable>=2&&!hrdbfw_unlock_native(f->handle))e=HRDBF_IO;
 if(e){hrdbf_error c=hrdbf_file_close(f);if(c)return c;hrdbf_open_conflict=conflict;}return e;
}
static unsigned char*hrdbf_refresh_bytes(HANDLE h,size_t min,size_t*out){
 LARGE_INTEGER n,zero;DWORD got;size_t pos=0;unsigned char*buf;
 zero.QuadPart=0;
 if(!GetFileSizeEx(h,&n)||n.QuadPart<(LONGLONG)min||n.QuadPart>HRDBF_MAX_BYTES||!SetFilePointerEx(h,zero,0,FILE_BEGIN))return 0;
 buf=allocate((size_t)n.QuadPart);if(!buf)return 0;
 while(pos<(size_t)n.QuadPart){got=0;if(!ReadFile(h,buf+pos,(DWORD)((size_t)n.QuadPart-pos),&got,0)||!got){hrdbfw_release(buf);return 0;}pos+=got;}
 *out=(size_t)n.QuadPart;return buf;
}
static hrdbf_error hrdbf_file_refresh_locked(hrdbf_file*f){
 size_t n=0,m=0;unsigned char*buf,*memo=0;uint64_t rec=f->area.recno;unsigned old_eof=f->area.eof,old_bof=f->area.bof;
 buf=hrdbf_refresh_bytes(f->handle,33,&n);if(!buf)return HRDBF_IO;
 /* A cooperative refresh never accepts a replacement schema, flag or
  * a truncated table. The index owner checks the matching bag separately. */
 if(buf[0]!=f->owned[0]||buf[28]!=f->owned[28]||(buf[28]&~(HRDBF_VFP(buf[0])?3u:1u))||n<f->area.header)goto fail;
 {size_t i;for(i=8;i<12;i++)if(buf[i]!=f->owned[i])goto fail;
  for(i=32;i<f->area.header;i++)if(buf[i]!=f->owned[i])goto fail;
  if(((uint32_t)buf[4]|((uint32_t)buf[5]<<8)|((uint32_t)buf[6]<<16)|((uint32_t)buf[7]<<24))<f->area.count)goto fail;}

 if(HRDBF_HAS_MEMO(buf)){
  if(!f->memo_handle)goto fail;
  memo=hrdbf_refresh_bytes(f->memo_handle,512,&m);if(!memo)goto fail;
 }
 if(hrdbf_open_memo(&f->area,buf,n,memo,m)){
  hrdbf_open_memo(&f->area,f->owned,f->size,f->memo_owned,f->memo_size);
  f->area.recno=rec;f->area.eof=old_eof;f->area.bof=old_bof;goto fail;
 }
 hrdbfw_release(f->owned);f->owned=buf;f->size=n;
 if(f->memo_owned)hrdbfw_release(f->memo_owned);
 f->memo_owned=memo;f->memo_size=m;
 f->area.recno=old_eof||rec>f->area.count?(uint64_t)f->area.count+1:rec;
 f->area.eof=f->area.recno>f->area.count;f->area.bof=old_bof||!f->area.count;return HRDBF_OK;
fail:hrdbfw_release(buf);if(memo)hrdbfw_release(memo);return HRDBF_IO;
}
int hrdbf_file_lock(hrdbf_file*f){
 if(!f->area.open||!f->writable)return 0;
 if(f->mode==1||f->locked)return 1;
 if(f->mode!=3||f->locked_count||!hrdbf_record_range(f,0,0))return 0;
 if(!hrdbf_guard_take(f,1,0)){hrdbf_record_range(f,0,1);return 0;}
 if(hrdbf_file_refresh_locked(f)){hrdbf_guard_drop(f);hrdbf_record_range(f,0,1);return 0;}
 f->locked=1;return 1;
}
/* Explicit physical record reservation: no cursor navigation. */
int hrdbf_file_rlock_at(hrdbf_file*f,uint64_t number){
 uint32_t rec;
 if(!f->area.open||!f->writable||!number||number>UINT32_MAX)return 0;
 if(f->mode==1||f->locked)return number<=f->area.count;
 if(f->mode!=3)return 0;
 rec=(uint32_t)number;
 if(hrdbf_file_has_record_lock(f,rec))return 1;
 if(f->locked_count>=HRDBF_MAX_RECORD_LOCKS)return 0;
 if(!hrdbf_record_range(f,rec,0))return 0;
 if(!hrdbf_guard_take(f,0,1)){hrdbf_record_range(f,rec,1);return 0;}
 {hrdbf_error e=hrdbf_file_refresh_locked(f);
  int released=hrdbf_guard_drop(f);
  if(e||!released||rec>f->area.count){hrdbf_record_range(f,rec,1);return 0;}}
 f->locked_records[f->locked_count++]=rec;return 1;
}
int hrdbf_file_rlock(hrdbf_file*f){
 if(f->area.eof||!f->area.recno||f->area.recno>f->area.count)return 0;
 return hrdbf_file_rlock_at(f,f->area.recno);
}
hrdbf_error hrdbf_file_runlock_at(hrdbf_file*f,uint64_t rec){
 unsigned i,j;
 if(f->mode!=3||f->locked||!rec||rec>UINT32_MAX)return HRDBF_OK;
 for(i=0;i<f->locked_count;i++)if(f->locked_records[i]==rec){
  if(!hrdbf_record_range(f,(uint32_t)rec,1))return HRDBF_IO;
  for(j=i+1;j<f->locked_count;j++)f->locked_records[j-1]=f->locked_records[j];
  --f->locked_count;break;
 }
 return HRDBF_OK;
}
hrdbf_error hrdbf_file_unlock(hrdbf_file*f){
 if(f->mode==3&&f->locked){
  if(!hrdbf_guard_drop(f))return HRDBF_IO;
  if(!hrdbf_record_range(f,0,1))return HRDBF_IO;
  f->locked=0;
 }
 while(f->mode==3&&f->locked_count){if(!hrdbf_record_range(f,f->locked_records[f->locked_count-1],1))return HRDBF_IO;f->locked_count--;}
 return HRDBF_OK;
}
/* D2: exact-length write-back of one record through the exclusive handle
 * (OpenADS write_record_raw port, MIT: offset = header + (recno-1)*record,
 * short write is an error). */
static hrdbf_error write_handle(HANDLE h,uint64_t off,const unsigned char*p,size_t n){
 LARGE_INTEGER at;at.QuadPart=(LONGLONG)off;
 if(!SetFilePointerEx(h,at,0,FILE_BEGIN))return HRDBF_IO;
 while(n){DWORD done=0;
  if(!WriteFile(h,p,(DWORD)n,&done,0)||done>n)return HRDBF_IO;
  if(!done)return HRDBF_IO;
  p+=done;n-=done;
 }
 return HRDBF_OK;
}
static hrdbf_error write_at(hrdbf_file*f,uint64_t off,const unsigned char*p,size_t n){return write_handle(f->handle,off,p,n);}
hrdbf_error hrdbf_file_write_record(hrdbf_file*f,uint64_t recno){
 uint64_t off;
 if((!f->writable&&f->mode!=HRDBF_VFP_EDIT)||!f->handle||!f->area.open||(f->mode==3&&!f->locked&&!hrdbf_file_has_record_lock(f,recno)))return HRDBF_CLOSED;
 if(!recno||recno>f->area.count)return HRDBF_FORMAT;
 if(f->mode==3&&!f->locked&&!hrdbf_guard_take(f,1,1))return HRDBF_IO;
 off=(uint64_t)f->area.header+(recno-1)*f->area.record;
 {hrdbf_error e=write_at(f,off,f->owned+off,f->area.record);
 if(f->mode==3&&!f->locked&&!hrdbf_guard_drop(f))return HRDBF_IO;return e;}
}
static hrdbf_error hrdbf_file_stamp(unsigned char*h,uint32_t count){
 SYSTEMTIME st;GetSystemTime(&st);
 h[1]=(unsigned char)(st.wYear-1900);h[2]=(unsigned char)st.wMonth;h[3]=(unsigned char)st.wDay;
 h[4]=(unsigned char)count;h[5]=(unsigned char)(count>>8);
 h[6]=(unsigned char)(count>>16);h[7]=(unsigned char)(count>>24);
 return HRDBF_OK;
}
static hrdbf_error hrdbf_file_replace_image(hrdbf_file*f,const unsigned char*image,size_t size){
 LARGE_INTEGER end;hrdbf_error e;
 if(!f->area.open||!f->writable||f->mode!=1||!f->handle)return HRDBF_CLOSED;
 if(size<=f->area.header)return HRDBF_FORMAT;
 e=write_at(f,f->area.header,image+f->area.header,size-f->area.header);if(e)return e;
 e=write_at(f,0,image,f->area.header);if(e)return e;
 end.QuadPart=(LONGLONG)size;
 return SetFilePointerEx(f->handle,end,0,FILE_BEGIN)&&SetEndOfFile(f->handle)?HRDBF_OK:HRDBF_IO;
}
/* D2: blank-record append (OpenADS append_record_raw + rewrite_header_
 * port, MIT): record bytes, 0x1A EOF marker, header record count and UTC
 * header date (year-1900, month, day at bytes 1-3). */
hrdbf_error hrdbf_file_append_ex(hrdbf_file *f,uint32_t *recno,int preserve_structural){
 uint64_t off,newsize;unsigned i;unsigned char *grown,*p;hrdbf_error e;
 if(!f->writable||!f->handle||!f->area.open||(f->mode==3&&!f->locked))return HRDBF_CLOSED;
 off=(uint64_t)f->area.header+(uint64_t)f->area.record*f->area.count;
 newsize=off+f->area.record+1;
 if(newsize>HRDBF_MAX_BYTES)return HRDBF_LIMIT;
 grown=allocate(newsize);if(!grown)return HRDBF_MEMORY;
 for(i=0;i<f->size;i++)grown[i]=f->owned[i];
 p=grown+off;
 for(i=0;i<f->area.record;i++)p[i]=' ';
 if(f->area.bytes[0]==0xf5){unsigned j,k;for(j=0;j<f->area.nfields;j++)if(f->area.fields[j].type=='M'&&f->area.fields[j].width==4)for(k=0;k<4;k++)p[f->area.fields[j].offset+k]=0;}
 p[f->area.record]=26;
 e=hrdbf_file_stamp(grown,f->area.count+1);if(e)goto fail;
 /* Harbour DBFCDX append flush also clears the production-index flag
  * (byte 28): measured on M_CLIE (flag set, no structural index opened).
  * Record writes never touch the header (measured the same way). */
 if(!preserve_structural)grown[28]=0;
 e=write_at(f,1,grown+1,7);if(e)goto fail;
 e=write_at(f,28,grown+28,1);if(e)goto fail;
 e=write_at(f,off,grown+off,(size_t)(newsize-off));if(e)goto fail;
 if(!hrdbfw_release(f->owned)){e=HRDBF_IO;goto fail;}
 f->owned=grown;f->size=(size_t)newsize;
 f->area.bytes=f->owned;f->area.size=f->size;
 f->area.count++;f->area.recno=f->area.count;f->area.bof=f->area.eof=0;
 *recno=f->area.count;
 return HRDBF_OK;
fail:
 hrdbfw_release(grown);
 return e;
}
/* DBT append: same block and terminator format as Linux. */
hrdbf_error hrdbf_file_append(hrdbf_file *f,uint32_t *recno){return hrdbf_file_append_ex(f,recno,0);}
#include "hrdbf_fpt_append.h"
static hrdbf_error hrdbf_file_write_memo_locked(hrdbf_file*f,const unsigned char*val,size_t len,uint32_t*block){
 uint32_t next,nn;size_t off,end,i;unsigned char *grown;hrdbf_error e;
 if(!f->writable||!f->memo_handle||!f->area.open)return HRDBF_CLOSED;
 if(!f->memo_owned||f->memo_size<512)return HRDBF_FORMAT;
 if(f->area.bytes[0]==0xf5){
  e=fpt_plan(f->memo_owned,f->memo_size,len,&next,&nn,&off,&end);if(e)return e;
  grown=allocate(end);if(!grown)return HRDBF_MEMORY;
  for(i=0;i<f->memo_size;i++)grown[i]=f->memo_owned[i];
  fpt_fill(grown,off,len,val,nn);
  e=write_handle(f->memo_handle,off,grown+off,end-off);if(e)goto fail;
  e=write_handle(f->memo_handle,0,grown,4);if(e)goto fail;
  if(!hrdbfw_release(f->memo_owned)){e=HRDBF_IO;goto fail;}
  f->memo_owned=grown;f->memo_size=end;f->area.memo=grown;f->area.msize=end;*block=next;return HRDBF_OK;
 }
 if(f->area.bytes[0]!=0x83)return HRDBF_FORMAT;
 next=(uint32_t)f->memo_owned[0]|((uint32_t)f->memo_owned[1]<<8)|((uint32_t)f->memo_owned[2]<<16)|((uint32_t)f->memo_owned[3]<<24);
 if(!next||next>HRDBF_MAX_BYTES/512)return HRDBF_FORMAT;
 off=(size_t)next*512;
 if(off<f->memo_size)return HRDBF_FORMAT;
 if(off>HRDBF_MAX_BYTES-2||len>HRDBF_MAX_BYTES-off-2)return HRDBF_LIMIT;
 end=off+len+2;grown=allocate(end);if(!grown)return HRDBF_MEMORY;
 for(i=0;i<f->memo_size;i++)grown[i]=f->memo_owned[i];
 for(i=0;i<len;i++)grown[off+i]=val[i];
 grown[end-2]=26;grown[end-1]=26;
 nn=next+(uint32_t)((len+513)/512);
 grown[0]=(unsigned char)nn;grown[1]=(unsigned char)(nn>>8);grown[2]=(unsigned char)(nn>>16);grown[3]=(unsigned char)(nn>>24);
 e=write_handle(f->memo_handle,off,grown+off,len+2);if(e)goto fail;
 e=write_handle(f->memo_handle,0,grown,4);if(e)goto fail;
 if(!hrdbfw_release(f->memo_owned)){e=HRDBF_IO;goto fail;}
 f->memo_owned=grown;f->memo_size=end;f->area.memo=grown;f->area.msize=end;*block=next;return HRDBF_OK;
fail: hrdbfw_release(grown);return e;
}

/* Reserve a new memo block under the independent DBF snapshot guard.
 * The record lock remains held across block allocation and DBF pointer
 * publication. Append-only blocks are never reused; another record can
 * safely allocate between those two operations. Keep the old memo buffer
 * alive until the writer returns (the input value may refer into it).
 * Never reload the DBF snapshot here: the caller holds its record pointer. */
hrdbf_error hrdbf_file_write_memo(hrdbf_file*f,const unsigned char*val,size_t len,uint32_t*block){
 if(!f->writable||!f->memo_handle||!f->area.open)return HRDBF_CLOSED;
 if(f->mode!=3||f->locked)return hrdbf_file_write_memo_locked(f,val,len,block);
 if(!hrdbf_file_has_record_lock(f,f->area.recno))return HRDBF_CLOSED;
 if(!hrdbf_guard_take(f,1,1))return HRDBF_IO;
 {
  size_t n=0;
  unsigned char*old=f->memo_owned;
  unsigned char*fresh=hrdbf_refresh_bytes(f->memo_handle,512,&n);
  hrdbf_error e=HRDBF_IO;
  /* A cooperating append-only peer never truncates memo storage. */
  if(fresh&&n<f->memo_size){hrdbfw_release(fresh);fresh=0;}
  if(fresh){
   f->memo_owned=fresh;f->memo_size=n;f->area.memo=fresh;f->area.msize=n;
   e=hrdbf_file_write_memo_locked(f,val,len,block);
   if(old&&!(hrdbfw_release(old)))e=HRDBF_IO;
  }
  if(!hrdbf_guard_drop(f))e=HRDBF_IO;
  return e;
 }
}


/* B03B2: exclusive creation, never overwrite either existing file. */
static const unsigned char hrdbfw_empty_dbt[512]={1,0,0,0,0,2,0,0,72,97,114,98,111,117,114};
static const unsigned char hrdbfw_empty_fpt[512]={0,0,0,8,0,0,0,64};
static int hrdbfw_create_new(const WCHAR *path,const unsigned char *data,DWORD size){
 HANDLE h=CreateFileW(path,GENERIC_WRITE,0,0,CREATE_NEW,FILE_ATTRIBUTE_NORMAL,0);
 DWORD done=0;int ok;
 if(h==INVALID_HANDLE_VALUE)return 0;
 ok=WriteFile(h,data,size,&done,0)&&done==size;
 if(!CloseHandle(h))ok=0;
 if(!ok){if(!DeleteFileW(path))return -1;return 0;}
 return 1;
}
int hrdbfw_create_memo_pair(const WCHAR *path,const unsigned char *image,size_t size){
 WCHAR memo[260];size_t n=0,stem=0,i;int dot=0,result;
 int fpt=image[0]==0xf5;
 WCHAR a=fpt?'f':'d',b=fpt?'p':'b';
 while(path[n]){if(n>=259)return 0;if(path[n]=='\\')dot=0;else if(path[n]=='.'){stem=n;dot=1;}n++;}
 if(!dot)stem=n;
 if(stem+4>=260)return 0;
 if(n-stem==4&&(path[stem+1]|32)==a&&(path[stem+2]|32)==b&&(path[stem+3]|32)=='t')return 0;
 for(i=0;i<stem;i++)memo[i]=path[i];
 memo[stem]='.';memo[stem+1]=a;memo[stem+2]=b;memo[stem+3]='t';memo[stem+4]=0;
 result=hrdbfw_create_new(memo,fpt?hrdbfw_empty_fpt:hrdbfw_empty_dbt,512);
 if(result!=1)return 0;
 result=hrdbfw_create_new(path,image,(DWORD)size);
 if(result!=1){if(!DeleteFileW(memo))return 0;return 0;}
 return 1;
}
