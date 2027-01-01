#define _POSIX_C_SOURCE 200809L
#include "hrfile_android.h"
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>
#include <errno.h>
#include <stdlib.h>
#define CHECK(x) do { if (!(x)) { fprintf(stderr,"FAIL line %d: %s errno=%d\n",__LINE__,#x,hrfa_error()); return 1; } } while(0)
int main(void) {
 char path[]="hrfa-XXXXXX", b[8]={0}; int tmp=mkstemp(path); CHECK(tmp>=0); close(tmp);
 int fd=hrfa_create(path); CHECK(fd>=0); CHECK(hrfa_write(fd,"Harbour",7)==7); CHECK(hrfa_commit(fd));
 CHECK(hrfa_seek(fd,0,0)==0); CHECK(hrfa_read(fd,b,7)==7 && !memcmp(b,"Harbour",7)); CHECK(hrfa_read(fd,b,1)==0 && hrfa_error()==0);
 CHECK(hrfa_seek(fd,4294967296LL,0)==4294967296LL); CHECK(hrfa_write(fd,"X",1)==1); CHECK(hrfa_seek(fd,0,2)==4294967297LL);
 CHECK(hrfa_seek(fd,7,0)==7); CHECK(hrfa_write(fd,NULL,0)==0); CHECK(hrfa_seek(fd,0,2)==7);
 CHECK(hrfa_lock(fd,0,1)); int other=hrfa_open(path,66); CHECK(other>=0); CHECK(!hrfa_lock(other,0,1)); CHECK(hrfa_error()==EAGAIN || hrfa_error()==EACCES); CHECK(hrfa_close(other));
 pid_t child=fork(); CHECK(child>=0); if(!child){ int c=hrfa_open(path,2); int ok=c>=0 && !hrfa_lock(c,0,1) && (hrfa_error()==EAGAIN || hrfa_error()==EACCES); if(c>=0)hrfa_close(c); _exit(ok?0:1); }
 int status; CHECK(waitpid(child,&status,0)==child && WIFEXITED(status) && WEXITSTATUS(status)==0);
 CHECK(hrfa_unlock(fd,0,1)); other=hrfa_open(path,2); CHECK(other>=0 && hrfa_lock(other,0,1)); CHECK(hrfa_unlock(other,0,1)); CHECK(hrfa_close(other)); CHECK(hrfa_close(fd));
 CHECK(hrfa_open(path,99)==-1 && hrfa_error()==EINVAL); CHECK(hrfa_read(-1,b,1)==-1 && hrfa_error()==EBADF); CHECK(unlink(path)==0);
 puts("B08B1: PASS - native file I/O, sparse 4GiB, truncate, OFD locks, errors"); return 0;
}
