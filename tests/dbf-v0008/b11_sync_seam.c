/* Linux test hook for the existing HRDBF_TEST_SEAMS. All calls still go to
 * the OS, except the explicitly injected fsync failure. Never linked in hbc. */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <errno.h>
#include <fcntl.h>
#include <sys/mman.h>
static long result(long r){return r==-1?-errno:r;}
long hrdbf_test_syscall3(long nr,long a,long b,long c){
 if(nr==74){
  char link[64],path[4096];
  int log;
  ssize_t n;
  snprintf(link,sizeof link,"/proc/self/fd/%ld",a);
  n=readlink(link,path,sizeof path-1);
  if(n<0)return -errno;
  path[n]=0;
  log=open("sync-seam.log",O_WRONLY|O_CREAT|O_APPEND,0600);
  if(log<0)return -errno;
  if(dprintf(log,"%s\n",path)<0){close(log);return -EIO;}
  close(log);
  if(getenv("HR_B11_INJECT_EIO"))return -EIO;
 }
 return result(syscall(nr,a,b,c));
}
long hrdbf_test_syscall4(long nr,long a,long b,long c,long d){
 return result(syscall(nr,a,b,c,d));
}
long hrdbf_test_open_dbf(const char *p,int writable){
 return result(open(p,(writable?O_RDWR:O_RDONLY)|O_CLOEXEC));
}
void *hrdbf_test_allocate(size_t n){
 void *p=mmap(0,n,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);
 return p==MAP_FAILED?0:p;
}
long hrdbf_test_open_create(const char *p){
 return result(open(p,O_WRONLY|O_CREAT|O_TRUNC|O_CLOEXEC,0666));
}
