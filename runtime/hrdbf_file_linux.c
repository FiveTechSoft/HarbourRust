/* Own MIT implementation. Linux x86-64 only, no libc, no Harbour RTL.
 * A private anonymous owned byte buffer prevents later truncation SIGBUS.
 * Native OFD ranges guard cooperative snapshots and writes, not external RDDs.
 * Add HRDBF_IO and HRDBF_MEMORY error values to distinguish OS failures.
 * D2: writable opens retain the O_RDWR descriptor and write record commits
 * back immediately with pwrite64 (no fsync, Harbour DBFCDX durability). */
#include "hrdbf_file.h"
#if !defined(__linux__) || !defined(__x86_64__)
#error Linux x86-64 adapter only
#endif
#ifndef HRDBF_TEST_SEAMS
static long syscall3(long n,long a,long b,long c){long r;__asm__ volatile("syscall":"=a"(r):"0"(n),"D"(a),"S"(b),"d"(c):"rcx","r11","memory");return r;}
static long syscall4(long n,long a,long b,long c,long d){long r;register long r10 __asm__("r10")=d;__asm__ volatile("syscall":"=a"(r):"0"(n),"D"(a),"S"(b),"d"(c),"r"(r10):"rcx","r11","memory");return r;}
static long open_dbf(const char *p,int writable){long r;register long r10 __asm__("r10")=0;do{__asm__ volatile("syscall":"=a"(r):"0"(257L),"D"(-100L),"S"(p),"d"(0x80000L|(writable?2L:0L)),"r"(r10):"rcx","r11","memory");}while(r==-4);return r;}
static void *allocate(size_t n){long r;register long r10 __asm__("r10")=0x22;register long r8 __asm__("r8")=-1;register long r9 __asm__("r9")=0;__asm__ volatile("syscall":"=a"(r):"0"(9L),"D"(0L),"S"(n),"d"(3L),"r"(r10),"r"(r8),"r"(r9):"rcx","r11","memory");return r<0&&r>=-4095?0:(void*)r;}
#else
extern long hrdbf_test_syscall3(long,long,long,long);
extern long hrdbf_test_syscall4(long,long,long,long,long);
extern long hrdbf_test_open_dbf(const char *,int);
extern void *hrdbf_test_allocate(size_t);
#define syscall3 hrdbf_test_syscall3
#define syscall4 hrdbf_test_syscall4
#define open_dbf hrdbf_test_open_dbf
#define allocate hrdbf_test_allocate
#endif
/* Linux x86-64 struct flock for F_OFD_SETLK (37).
 * flock protects lifetime open modes; OFD range locks independently
 * serialize snapshots and writes on each open file description. */
static long hrdbf_native_lock_range(long fd,short type,uint64_t start,uint64_t len,int wait){
 struct {short type,whence;int pad;int64_t start,len;int pid,pad2;} lock={0};
 long r;lock.type=type;lock.start=(int64_t)start;lock.len=(int64_t)len;
 do{r=syscall3(72,fd,wait?38:37,(long)&lock);}while(r==-4);
 return r;
}
static long hrdbf_native_range(long fd,short type){
 return hrdbf_native_lock_range(fd,type,UINT64_C(0x7ffffffffffffff0),1,0);
}
static int hrdbf_record_range(hrdbf_file*f,uint32_t rec,int unlock){
 return hrdbf_native_lock_range(f->fd,unlock?2:1,HRDBF_RECORD_LOCK_BASE+rec,rec?1:HRDBF_RECORD_LOCK_LEN,0)>=0;
}
static int hrdbf_guard_take(hrdbf_file*f,int exclusive,int wait){
 return hrdbf_native_lock_range(f->fd,exclusive?1:0,UINT64_C(0x7ffffffffffffff0),1,wait)>=0;
}
static int hrdbf_guard_drop(hrdbf_file*f){return hrdbf_native_range(f->fd,2)>=0;}
hrdbf_error hrdbf_file_close(hrdbf_file *f){
 hrdbf_error e=HRDBF_OK;
 hrdbf_close(&f->area);f->writable=f->mode=f->locked=0;f->locked_count=0;
 if(f->fd_open){long r=syscall3(3,f->fd,0,0);f->fd_open=0;f->fd=0;if(r<0)e=HRDBF_IO;}
 if(f->memo_fd_open){long r=syscall3(3,f->memo_fd,0,0);f->memo_fd_open=0;f->memo_fd=0;if(r<0)e=HRDBF_IO;}
 if(f->memo_owned){long r=syscall3(11,(long)f->memo_owned,f->memo_size,0);if(r<0)return HRDBF_IO;f->memo_owned=0;f->memo_size=0;}
 if(f->owned){long r=syscall3(11,(long)f->owned,f->size,0);
 /* Do not silently abandon ownership when munmap fails; caller can retry. */
 if(r<0)return HRDBF_IO;f->owned=0;f->size=0;}
 return e;
}
/* D1.1 diagnostics: OS-layer rejection reasons with the raw errno.
 * Pointer-walking loops with ivopts disabled: gcc -O2 otherwise emits
 * negated-symbol base addressing the internal assembler cannot read. */
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void fset(hrdbf_file *f,const char *s){char *d=f->diag;while(d<f->diag+159&&*s){*d=*s;d++;s++;}*d=0;}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void fcat(hrdbf_file *f,const char *s){char *d=f->diag;while(d<f->diag+159&&*d)d++;while(d<f->diag+159&&*s){*d=*s;d++;s++;}*d=0;}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void fdec(hrdbf_file *f,uint64_t v){char t[20];unsigned n=0;do{t[n]=(char)('0'+v%10);n++;v/=10;}while(v&&n<20);while(n){n--;{char c[2]={t[n],0};fcat(f,c);}}}
static __attribute__((optimize("no-tree-loop-ivcanon,no-ivopts"))) void ferr(hrdbf_file *f,const char *what,long code){
 fset(f,what);fcat(f," (errno ");
 if(code<0)code=-code;fdec(f,(uint64_t)code);fcat(f,")");
}
/* MEMO-1: snapshot of the sibling .dbt (the table path with its extension replaced by .dbt, as the oracle
 * resolves it). Linux only; a version 0x83 table without a readable .dbt is rejected with the reason.
 * MEMO-2: writable opens retain an O_RDWR descriptor on the .dbt for memo appends. */
static hrdbf_error load_memo(hrdbf_file *f,const char *path,int writable){
 char mp[4096];size_t n=0,dot=(size_t)-1,i;long fd,sz,r;size_t pos=0;
 while(path[n]){if(n+5>=sizeof mp){fset(f,"memo file path too long");return HRDBF_LIMIT;}mp[n]=path[n];if(path[n]=='.')dot=n;if(path[n]=='/')dot=(size_t)-1;n++;}
 i=dot==(size_t)-1?n:dot;mp[i]='.';mp[i+1]='d';mp[i+2]=HRDBF_FPT(f->owned[0])?'p':'b';mp[i+1]=HRDBF_FPT(f->owned[0])?'f':'d';mp[i+3]='t';mp[i+4]=0;
 fd=open_dbf(mp,writable);if(fd<0){ferr(f,"memo table: the auxiliary file next to the table cannot be opened",fd);return HRDBF_IO;}
 sz=syscall3(8,fd,0,2);
 if(sz<0||syscall3(8,fd,0,0)<0){ferr(f,"OS seek failed on the .dbt",sz);syscall3(3,fd,0,0);return HRDBF_IO;}
 if(sz==0){syscall3(3,fd,0,0);return HRDBF_OK;}
 if(sz>(long)HRDBF_MAX_BYTES){syscall3(3,fd,0,0);fset(f,"the .dbt exceeds the 1 GiB limit");return HRDBF_LIMIT;}
 f->memo_size=(size_t)sz;f->memo_owned=allocate(f->memo_size);
 if(!f->memo_owned){f->memo_size=0;syscall3(3,fd,0,0);fset(f,"out of memory snapshotting the .dbt");return HRDBF_MEMORY;}
 while(pos<f->memo_size){r=syscall3(0,fd,(long)(f->memo_owned+pos),f->memo_size-pos);if(r==-4)continue;if(r<=0){ferr(f,"OS read failed on the .dbt",r);syscall3(3,fd,0,0);return HRDBF_IO;}pos+=(size_t)r;}
 if(writable||f->mode==2){f->memo_fd=fd;f->memo_fd_open=1;return HRDBF_OK;}
 syscall3(3,fd,0,0);return HRDBF_OK;
}
static unsigned hrdbf_open_conflict;
hrdbf_error hrdbf_file_open(hrdbf_file *f,const char *path,int writable){
 long fd,n,r;size_t pos=0;unsigned char extra;hrdbf_error err=HRDBF_OK;unsigned conflict=0;
 hrdbf_open_conflict=0;
 /* Caller zero-initializes the file. Reopen closes its previous owned buffer. */
 f->diag[0]=0;
 err=hrdbf_file_close(f);if(err)return err;
 f->diag[0]=0;
 /* writable: 0 readonly, 1 read-write, 2 readonly shared (Linux has no
  * share modes: the same O_RDONLY snapshot). */
 const int edit=writable==HRDBF_VFP_EDIT;
 if(edit)writable=1;
 f->mode=writable;f->writable=writable==1||writable==3;
 fd=open_dbf(path,f->writable);if(fd<0){ferr(f,"OS open failed (missing file, permission or sharing conflict)",fd);return HRDBF_IO;}
 /* flock is tied to this open file description, including across
  * independently opened workareas. Nonblocking conflict is not a retry loop. */
 r=syscall3(73,fd,(writable<2?2:1)|4,0);
 if(r<0){ferr(f,"DBF sharing/lock conflict",r);conflict=(r==-11||r==-13);err=HRDBF_IO;goto closefd;}
 if(writable>=2&&(r=hrdbf_native_range(fd,0))<0){ferr(f,"DBF snapshot lock conflict",r);conflict=(r==-11||r==-13);err=HRDBF_IO;goto closefd;}
 n=syscall3(8,fd,0,2);if(n<0){ferr(f,"OS seek failed",n);err=HRDBF_IO;goto closefd;}
 if(n<33){fset(f,"file has fewer than the 33 header bytes");err=HRDBF_FORMAT;goto closefd;}
 if(n>HRDBF_MAX_BYTES){fset(f,"file size ");fdec(f,(uint64_t)n);fcat(f," exceeds the 1 GiB limit");err=HRDBF_LIMIT;goto closefd;}
 if(syscall3(8,fd,0,0)<0){fset(f,"OS seek failed");err=HRDBF_IO;goto closefd;}
 f->size=(size_t)n;f->owned=allocate(f->size);if(!f->owned){f->size=0;fset(f,"out of memory snapshotting the file");err=HRDBF_MEMORY;goto closefd;}
 while(pos<f->size){r=syscall3(0,fd,(long)(f->owned+pos),f->size-pos);if(r==-4)continue;if(r<=0){ferr(f,"OS read failed",r);err=HRDBF_IO;goto closefd;}pos+=(size_t)r;}
 do{r=syscall3(0,fd,(long)&extra,1);}while(r==-4);
 if(r!=0){fset(f,"file changed size while being read");err=HRDBF_IO;goto closefd;}
 if(edit&&(f->owned[0]!=0x30||f->owned[28]!=0)){fset(f,"HRVFP requires a free 0x30 table without indexes or memos");err=HRDBF_TYPE;goto closefd;}
 if(!edit&&f->writable&&HRDBF_VFP(f->owned[0])){fset(f,"Visual FoxPro is read-only in V0061B");err=HRDBF_TYPE;goto closefd;}
 if(writable==3&&(f->owned[28]&~1u)){
  fset(f,"shared write rejects unsupported DBF header flags");err=HRDBF_TYPE;goto closefd;}
 if(HRDBF_HAS_MEMO(f->owned)){err=load_memo(f,path,f->writable);if(err)goto closefd;}
 err=hrdbf_open_memo(&f->area,f->owned,f->size,f->memo_owned,f->memo_size);
closefd:
 /* Writable opens retain the descriptor for immediate write-back (D2). */
 if(!err){
  if(writable>=2&&hrdbf_native_range(fd,2)<0){err=HRDBF_IO;}
  else {if(edit){f->mode=HRDBF_VFP_EDIT;f->writable=0;}f->fd=fd;f->fd_open=1;return HRDBF_OK;}
 }
 /* Linux close(EINTR) is not retried: the fd may already be released. */
 if(syscall3(3,fd,0,0)<0){err=HRDBF_IO;conflict=0;}
 if(err){hrdbf_error cleanup=hrdbf_file_close(f);if(cleanup)return cleanup;}
 hrdbf_open_conflict=conflict;
 return err;
}
/* Both DBF and memo snapshots are read with the DBF guard held.
 * No mapping is published until the complete pair validates. */
static unsigned char*hrdbf_refresh_bytes(long fd,size_t min,size_t*out){
 long n,r;size_t pos=0;unsigned char*buf;
 n=syscall3(8,fd,0,2);if(n<(long)min||n>HRDBF_MAX_BYTES||syscall3(8,fd,0,0)<0)return 0;
 buf=allocate((size_t)n);if(!buf)return 0;
 while(pos<(size_t)n){r=syscall3(0,fd,(long)(buf+pos),(size_t)n-pos);if(r==-4)continue;if(r<=0){syscall3(11,(long)buf,n,0);return 0;}pos+=(size_t)r;}
 *out=(size_t)n;return buf;
}
static hrdbf_error hrdbf_file_refresh_locked(hrdbf_file*f){
 size_t n=0,m=0;unsigned char*buf,*memo=0;uint64_t rec=f->area.recno;unsigned old_eof=f->area.eof,old_bof=f->area.bof;
 buf=hrdbf_refresh_bytes(f->fd,33,&n);if(!buf)return HRDBF_IO;
 /* A cooperative refresh never accepts a replacement schema, flag or
  * a truncated table. The index owner checks the matching bag separately. */
 if(buf[0]!=f->owned[0]||buf[28]!=f->owned[28]||(buf[28]&~(HRDBF_VFP(buf[0])?3u:1u))||n<f->area.header)goto fail;
 {size_t i;for(i=8;i<12;i++)if(buf[i]!=f->owned[i])goto fail;
  for(i=32;i<f->area.header;i++)if(buf[i]!=f->owned[i])goto fail;
  if(((uint32_t)buf[4]|((uint32_t)buf[5]<<8)|((uint32_t)buf[6]<<16)|((uint32_t)buf[7]<<24))<f->area.count)goto fail;}

 if(HRDBF_HAS_MEMO(buf)){
  if(!f->memo_fd_open)goto fail;
  memo=hrdbf_refresh_bytes(f->memo_fd,512,&m);if(!memo)goto fail;
 }
 if(hrdbf_open_memo(&f->area,buf,n,memo,m)){
  hrdbf_open_memo(&f->area,f->owned,f->size,f->memo_owned,f->memo_size);
  f->area.recno=rec;f->area.eof=old_eof;f->area.bof=old_bof;goto fail;
 }
 syscall3(11,(long)f->owned,f->size,0);f->owned=buf;f->size=n;
 if(f->memo_owned)syscall3(11,(long)f->memo_owned,f->memo_size,0);
 f->memo_owned=memo;f->memo_size=m;
 f->area.recno=old_eof||rec>f->area.count?(uint64_t)f->area.count+1:rec;
 f->area.eof=f->area.recno>f->area.count;f->area.bof=old_bof||!f->area.count;return HRDBF_OK;
fail:syscall3(11,(long)buf,n,0);if(memo)syscall3(11,(long)memo,m,0);return HRDBF_IO;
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
/* D2: exact-length write-back of one record (OpenADS write_record_raw port,
 * MIT: offset = header + (recno-1)*record, short write is an error). */
hrdbf_error hrdbf_file_write_record(hrdbf_file *f,uint64_t recno){
 uint64_t off;size_t left,record;unsigned char *p;
 if((!f->writable&&f->mode!=HRDBF_VFP_EDIT)||!f->fd_open||!f->area.open||(f->mode==3&&!f->locked&&!hrdbf_file_has_record_lock(f,recno)))return HRDBF_CLOSED;
 if(!recno||recno>f->area.count)return HRDBF_FORMAT;
 if(f->mode==3&&!f->locked&&!hrdbf_guard_take(f,1,1))return HRDBF_IO;
 record=f->area.record;off=(uint64_t)f->area.header+(recno-1)*record;
 p=f->owned+off;left=record;
 while(left){
  long w=syscall4(18,f->fd,(long)p,left,(long)off);
  if(w==-4)continue;
  if(w<=0||(size_t)w>left){if(f->mode==3&&!f->locked)hrdbf_guard_drop(f);return HRDBF_IO;}
  p+=w;off+=w;left-=(size_t)w;
 }
 if(f->mode==3&&!f->locked&&!hrdbf_guard_drop(f))return HRDBF_IO;
 return HRDBF_OK;
}
/* Shared UTC header stamp for append and maintenance. */
static hrdbf_error hrdbf_file_stamp(unsigned char *h,uint32_t count){
 uint64_t days,z,era,doe,yoe,y,doy,mp,m,d;long ts[2];
 if(syscall3(228,0,(long)ts,0)<0)return HRDBF_IO;
 days=(uint64_t)(ts[0]/86400);
 z=days+719468;era=z/146097;doe=z-era*146097;
 yoe=(doe-doe/1460+doe/36524-doe/146096)/365;
 y=yoe+era*400;doy=doe-(365*yoe+yoe/4-yoe/100);
 mp=(5*doy+2)/153;d=doy-(153*mp+2)/5+1;m=mp<10?mp+3:mp-9;if(m<=2)y++;
 h[1]=(unsigned char)(y-1900);h[2]=(unsigned char)m;h[3]=(unsigned char)d;
 h[4]=(unsigned char)count;h[5]=(unsigned char)(count>>8);
 h[6]=(unsigned char)(count>>16);h[7]=(unsigned char)(count>>24);
 return HRDBF_OK;
}
/* Exclusive handle retained throughout; caller validated prospective image.
 * Body first, header second, exact truncation last. Not a journal. */
static hrdbf_error hrdbf_file_replace_image(hrdbf_file*f,const unsigned char*image,size_t size){
 size_t pos=f->area.header,end=size;unsigned pass;long r;
 if(!f->area.open||!f->writable||f->mode!=1||!f->fd_open)return HRDBF_CLOSED;
 if(size<=f->area.header)return HRDBF_FORMAT;
 for(pass=0;pass<2;pass++){
  while(pos<end){r=syscall4(18,f->fd,(long)(image+pos),end-pos,(long)pos);
   if(r==-4)continue;if(r<=0||(size_t)r>end-pos)return HRDBF_IO;pos+=(size_t)r;}
  pos=0;end=f->area.header;
 }
 do r=syscall3(77,f->fd,(long)size,0);while(r==-4);
 return r<0?HRDBF_IO:HRDBF_OK;
}
/* D2: blank-record append (OpenADS append_record_raw port, MIT): record
 * bytes, 0x1A EOF marker, header record count and UTC header date
 * (year-1900, month, day at bytes 1-3). */
hrdbf_error hrdbf_file_append_ex(hrdbf_file *f,uint32_t *recno,int preserve_structural){
 uint64_t off,newsize;unsigned i;
 unsigned char *grown,*p;hrdbf_error e;
 if(!f->writable||!f->fd_open||!f->area.open||(f->mode==3&&!f->locked))return HRDBF_CLOSED;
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
 /* write-back: header bytes 1..7, then record + EOF marker */
 {
  size_t left;long w;uint64_t at;
  p=grown+1;left=7;at=1;
  while(left){w=syscall4(18,f->fd,(long)p,left,(long)at);if(w==-4)continue;if(w<=0||(size_t)w>left){e=HRDBF_IO;goto fail;}p+=w;at+=w;left-=(size_t)w;}
  p=grown+28;left=1;at=28;
  while(left){w=syscall4(18,f->fd,(long)p,left,(long)at);if(w==-4)continue;if(w<=0||(size_t)w>left){e=HRDBF_IO;goto fail;}p+=w;at+=w;left-=(size_t)w;}
  p=grown+off;left=(size_t)(newsize-off);at=off;
  while(left){w=syscall4(18,f->fd,(long)p,left,(long)at);if(w==-4)continue;if(w<=0||(size_t)w>left){e=HRDBF_IO;goto fail;}p+=w;at+=w;left-=(size_t)w;}
 }
 if(syscall3(11,(long)f->owned,f->size,0)<0){e=HRDBF_IO;goto fail;}
 f->owned=grown;f->size=(size_t)newsize;
 f->area.bytes=f->owned;f->area.size=f->size;
 f->area.count++;f->area.recno=f->area.count;f->area.bof=f->area.eof=0;
 *recno=f->area.count;
 return HRDBF_OK;
fail:
 {long r=syscall3(11,(long)grown,newsize,0);(void)r;}
 return e;
}
/* MEMO-2: memo append (oracle-measured write semantics, own code): the value
 * plus 0x1A 0x1A goes at the header next-block offset, the file is truncated
 * right after the last terminator, and the next pointer advances by the
 * blocks used. Data first, header pointer second, truncate last, so a peer
 * reading between writes sees either the old or the new consistent state. */
hrdbf_error hrdbf_file_append(hrdbf_file *f,uint32_t *recno){return hrdbf_file_append_ex(f,recno,0);}
#include "hrdbf_fpt_append.h"
static hrdbf_error hrdbf_file_write_memo_locked(hrdbf_file *f,const unsigned char *val,size_t len,uint32_t *block){
 uint32_t next,nn;size_t off,end,blocks,i,left;unsigned char *grown;const unsigned char *p;long w;uint64_t at;
 if(!f->writable||!f->memo_fd_open||!f->area.open)return HRDBF_CLOSED;
 if(!f->memo_owned||f->memo_size<8)return HRDBF_FORMAT;
 if(f->area.bytes[0]==0xf5){
  hrdbf_error e=fpt_plan(f->memo_owned,f->memo_size,len,&next,&nn,&off,&end);if(e)return e;
  grown=allocate(end);if(!grown)return HRDBF_MEMORY;
  for(i=0;i<f->memo_size;i++)grown[i]=f->memo_owned[i];
  fpt_fill(grown,off,len,val,nn);
  p=grown+off;left=end-off;at=off;
  while(left){w=syscall4(18,f->memo_fd,(long)p,left,(long)at);if(w==-4)continue;if(w<=0||(size_t)w>left)goto fpt_fail;p+=w;at+=w;left-=(size_t)w;}
  p=grown;left=4;at=0;
  while(left){w=syscall4(18,f->memo_fd,(long)p,left,(long)at);if(w==-4)continue;if(w<=0||(size_t)w>left)goto fpt_fail;p+=w;at+=w;left-=(size_t)w;}
  if(syscall3(11,(long)f->memo_owned,f->memo_size,0)<0)goto fpt_fail;
  f->memo_owned=grown;f->memo_size=end;f->area.memo=grown;f->area.msize=end;*block=next;return HRDBF_OK;
 fpt_fail: syscall3(11,(long)grown,end,0);return HRDBF_IO;
 }
 next=(uint32_t)f->memo_owned[0]|((uint32_t)f->memo_owned[1]<<8)|((uint32_t)f->memo_owned[2]<<16)|((uint32_t)f->memo_owned[3]<<24);
 if(!next||next>HRDBF_MAX_BYTES/512)return HRDBF_FORMAT;
 off=(size_t)next*512;
 if(off<f->memo_size)return HRDBF_FORMAT;
 if(off>HRDBF_MAX_BYTES-2||len>HRDBF_MAX_BYTES-off-2)return HRDBF_LIMIT;
 end=off+len+2;
 grown=allocate(end);if(!grown)return HRDBF_MEMORY;
 for(i=0;i<f->memo_size;i++)grown[i]=f->memo_owned[i];
 for(i=f->memo_size;i<off;i++)grown[i]=0;
 for(i=0;i<len;i++)grown[off+i]=val[i];
 grown[end-2]=26;grown[end-1]=26;
 blocks=(len+2+511)/512;nn=next+(uint32_t)blocks;
 grown[0]=(unsigned char)nn;grown[1]=(unsigned char)(nn>>8);
 grown[2]=(unsigned char)(nn>>16);grown[3]=(unsigned char)(nn>>24);
 p=grown+off;left=len+2;at=off;
 while(left){w=syscall4(18,f->memo_fd,(long)p,left,(long)at);if(w==-4)continue;if(w<=0||(size_t)w>left){syscall3(11,(long)grown,end,0);return HRDBF_IO;}p+=w;at+=w;left-=(size_t)w;}
 p=grown;left=4;at=0;
 while(left){w=syscall4(18,f->memo_fd,(long)p,left,(long)at);if(w==-4)continue;if(w<=0||(size_t)w>left){syscall3(11,(long)grown,end,0);return HRDBF_IO;}p+=w;at+=w;left-=(size_t)w;}
 if(syscall3(77,f->memo_fd,(long)end,0)<0){syscall3(11,(long)grown,end,0);return HRDBF_IO;}
 if(syscall3(11,(long)f->memo_owned,f->memo_size,0)<0){syscall3(11,(long)grown,end,0);return HRDBF_IO;}
 f->memo_owned=grown;f->memo_size=end;
 f->area.memo=f->memo_owned;f->area.msize=f->memo_size;
 *block=next;return HRDBF_OK;
}

/* Reserve a new memo block under the independent DBF snapshot guard.
 * The record lock remains held across block allocation and DBF pointer
 * publication. Append-only blocks are never reused; another record can
 * safely allocate between those two operations. Keep the old memo buffer
 * alive until the writer returns (the input value may refer into it).
 * Never reload the DBF snapshot here: the caller holds its record pointer. */
hrdbf_error hrdbf_file_write_memo(hrdbf_file*f,const unsigned char*val,size_t len,uint32_t*block){
 if(!f->writable||!f->memo_fd_open||!f->area.open)return HRDBF_CLOSED;
 if(f->mode!=3||f->locked)return hrdbf_file_write_memo_locked(f,val,len,block);
 if(!hrdbf_file_has_record_lock(f,f->area.recno))return HRDBF_CLOSED;
 if(!hrdbf_guard_take(f,1,1))return HRDBF_IO;
 {
  size_t n=0;
  unsigned char*old=f->memo_owned;size_t oldsize=f->memo_size;
  unsigned char*fresh=hrdbf_refresh_bytes(f->memo_fd,512,&n);
  hrdbf_error e=HRDBF_IO;
  /* A cooperating append-only peer never truncates memo storage. */
  if(fresh&&n<f->memo_size){syscall3(11,(long)fresh,n,0);fresh=0;}
  if(fresh){
   f->memo_owned=fresh;f->memo_size=n;f->area.memo=fresh;f->area.msize=n;
   e=hrdbf_file_write_memo_locked(f,val,len,block);
   if(old&&!(syscall3(11,(long)old,oldsize,0)>=0))e=HRDBF_IO;
  }
  if(!hrdbf_guard_drop(f))e=HRDBF_IO;
  return e;
 }
}
