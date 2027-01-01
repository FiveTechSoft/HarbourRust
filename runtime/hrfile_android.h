#ifndef HRFILE_ANDROID_H
#define HRFILE_ANDROID_H
#include <stdint.h>
#include <stddef.h>
/* Native buffer ABI, not the compiler's tagged-value ABI. */
int hrfa_error(void);
int hrfa_create(const char *path);
int hrfa_open(const char *path, int mode);
int64_t hrfa_read(int fd, void *buf, size_t count);
int64_t hrfa_write(int fd, const void *buf, size_t count);
int64_t hrfa_seek(int fd, int64_t offset, int origin);
int hrfa_close(int fd);
int hrfa_commit(int fd);
int hrfa_lock(int fd, int64_t start, int64_t length);
int hrfa_unlock(int fd, int64_t start, int64_t length);
#endif
