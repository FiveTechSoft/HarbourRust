/* Android ARM64 / POSIX native file engine. No Harbour dependency. */
#define _GNU_SOURCE
#define _FILE_OFFSET_BITS 64
#include "hrfile_android.h"
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <limits.h>
_Static_assert(sizeof(off_t) == 8, "64-bit offsets required");
static _Thread_local int last_error;
int hrfa_error(void) { return last_error; }
static int64_t result(int64_t r) { last_error = r < 0 ? errno : 0; return r; }
static int invalid(void) { errno = EINVAL; return (int)result(-1); }
static int open_file(const char *p, int flags) {
    int fd;
    if (!p || !*p) return invalid();
    do { fd = open(p, flags | O_CLOEXEC, 0666); } while (fd < 0 && errno == EINTR);
    return (int)result(fd);
}
int hrfa_create(const char *p) { return open_file(p, O_CREAT | O_TRUNC | O_RDWR); }
int hrfa_open(const char *p, int mode) {
    if (mode >= 64 && mode <= 66) mode -= 64;
    if (mode < 0 || mode > 2) return invalid();
    return open_file(p, mode == 0 ? O_RDONLY : mode == 1 ? O_WRONLY : O_RDWR);
}
int64_t hrfa_read(int fd, void *buf, size_t n) {
    ssize_t r;
    if ((!buf && n) || n > SSIZE_MAX) return invalid();
    do { r = read(fd, buf, n); } while (r < 0 && errno == EINTR);
    return result(r);
}
int64_t hrfa_write(int fd, const void *buf, size_t n) {
    ssize_t r;
    if ((!buf && n) || n > SSIZE_MAX) return invalid();
    if (!n) {
        off_t pos = lseek(fd, 0, SEEK_CUR);
        if (pos < 0) return result(-1);
        do { r = ftruncate(fd, pos); } while (r < 0 && errno == EINTR);
    } else { do { r = write(fd, buf, n); } while (r < 0 && errno == EINTR); }
    return result(r);
}
int64_t hrfa_seek(int fd, int64_t off, int origin) {
    if (origin < 0 || origin > 2) return invalid();
    return result(lseek(fd, (off_t)off, origin));
}
int hrfa_close(int fd) { return result(close(fd)) == 0; }
int hrfa_commit(int fd) { int r; do { r = fsync(fd); } while (r < 0 && errno == EINTR); return result(r) == 0; }
static int region(int fd, int64_t start, int64_t len, short type) {
    if (start < 0 || len <= 0 || start > INT64_MAX - len) { invalid(); return 0; }
    struct flock fl = { .l_type = type, .l_whence = SEEK_SET, .l_start = start, .l_len = len };
    /* Linux OFD command 37, also on Android arm64. No unsafe fallback. */
#ifndef F_OFD_SETLK
#define F_OFD_SETLK 37
#endif
    int r; do { r = fcntl(fd, F_OFD_SETLK, &fl); } while (r < 0 && errno == EINTR);
    return result(r) == 0;
}
int hrfa_lock(int fd, int64_t start, int64_t len) { return region(fd,start,len,F_WRLCK); }
int hrfa_unlock(int fd, int64_t start, int64_t len) { return region(fd,start,len,F_UNLCK); }
