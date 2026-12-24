#include "moonbit.h"
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>

static moonbit_bytes_t copy_bytes(const char *s, size_t n) {
  moonbit_bytes_t out = moonbit_make_bytes((int)n, 0);
  if (n) memcpy(out, s, n);
  return out;
}

#if defined(__linux__)
#include <unistd.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <dlfcn.h>

static int proc_file(int dir, const char *name, char *out, size_t cap) {
  int fd = openat(dir, name, O_RDONLY|O_CLOEXEC|O_NOFOLLOW);
  if (fd == -1) return -1;
  ssize_t len = read(fd, out, cap - 1);
  close(fd);
  if (len <= 0 || len == (ssize_t)cap - 1) return -1;
  if (out[len - 1] == '\n') --len;
  out[len] = '\0';
  return 0;
}

// The callers compare both observations around hashing an executable. No
// cmdline, environment, process memory or user input is ever read.
static int identity(int pid, char *out, size_t cap) {
  char path[40], statbuf[4096], cg[2048], exe[1024], comm[80];
  snprintf(path, sizeof(path), "/proc/%d", pid);
  int dir = open(path, O_DIRECTORY|O_CLOEXEC|O_RDONLY);
  if (dir < 0) return 0;
  struct stat owner, image;
  int result = 0;
  ssize_t len = readlinkat(dir, "exe", exe, sizeof(exe)-1);
  if (len <= 0 || len >= (ssize_t)sizeof(exe)-1 || fstat(dir, &owner) ||
      fstatat(dir, "exe", &image, 0) ||
      proc_file(dir, "stat", statbuf, sizeof(statbuf)) ||
      proc_file(dir, "comm", comm, sizeof(comm)) ||
      proc_file(dir, "cgroup", cg, sizeof(cg))) goto done;
  exe[len] = 0;
  if (strpbrk(comm, "\t\r\n") || strpbrk(cg, "\t\r\n") || strpbrk(exe, "\t\r\n")) goto done;
  char *end = strrchr(statbuf, ')');
  if (!end) goto done;
  char *save = NULL, *start = strtok_r(end+1, " ", &save);
  for (int field = 3; field < 22 && start; ++field) start = strtok_r(NULL, " ", &save);
  if (!start || strspn(start,"0123456789") != strlen(start)) goto done;
  result = snprintf(out, cap, "%s\t%u\t%s\t%s\t%s\t%llu:%llu:%lld:%ld:%lld",
    start, (unsigned)owner.st_uid, comm, exe, cg,
    (unsigned long long)image.st_dev, (unsigned long long)image.st_ino,
    (long long)image.st_ctim.tv_sec, image.st_ctim.tv_nsec, (long long)image.st_size);
done:
  close(dir);
  return result > 0 && (size_t)result < cap ? result : 0;
}
#endif

MOONBIT_FFI_EXPORT moonbit_bytes_t ln_gpu_identity(int32_t pid) {
#if defined(__linux__)
  char buf[4096];
  int n = identity(pid, buf, sizeof(buf));
  return copy_bytes(buf, n);
#else
  return copy_bytes(NULL, 0);
#endif
}

// The management relay and non-GPU test builds have no NVIDIA dependency.
#if defined(__linux__) && __has_include("/usr/local/cuda/include/nvml.h")
#include "/usr/local/cuda/include/nvml.h"
#define LOAD(name) __typeof__(&name) fn_##name = dlsym(lib, #name); if (!fn_##name) return -1
static int gpu_sample(char *dst, size_t cap) {
  static void *lib;
  static int initialized;
  if (!lib) lib = dlopen("libnvidia-ml.so.1", RTLD_NOW|RTLD_LOCAL);
  if (!lib) return -1;
  LOAD(nvmlInit_v2);
  LOAD(nvmlDeviceGetCount_v2);
  LOAD(nvmlDeviceGetHandleByIndex_v2);
  LOAD(nvmlDeviceGetComputeRunningProcesses_v3);
  LOAD(nvmlDeviceGetGraphicsRunningProcesses_v3);
  if (!initialized && fn_nvmlInit_v2() != NVML_SUCCESS) return -1;
  initialized = 1;
  unsigned count = 0;
  if (fn_nvmlDeviceGetCount_v2(&count) != NVML_SUCCESS || !count || count > 32) return -1;
  int used = 0;
  for (unsigned i = 0; i < count; ++i) {
    nvmlDevice_t dev;
    if (fn_nvmlDeviceGetHandleByIndex_v2(i, &dev) != NVML_SUCCESS) return -1;
    for (int kind=0; kind<2; ++kind) {
      nvmlProcessInfo_t list[512];
      unsigned n = 512;
      nvmlReturn_t status = kind ?
        fn_nvmlDeviceGetGraphicsRunningProcesses_v3(dev, &n, list) :
        fn_nvmlDeviceGetComputeRunningProcesses_v3(dev, &n, list);
      if (status != NVML_SUCCESS || n > 512) return -1;
      for (unsigned j=0;j<n;++j) {
        long long mib = list[j].usedGpuMemory == (unsigned long long)NVML_VALUE_NOT_AVAILABLE ?
          -1 : (long long)(list[j].usedGpuMemory / 1048576);
        int len = snprintf(dst+used, cap-used, "%u %u %lld %c\n", i, list[j].pid, mib, kind?'G':'C');
        if (len < 0 || (size_t)len >= cap-used) return -1;
        used += len;
      }
    }
  }
  return used;
}
#endif

MOONBIT_FFI_EXPORT moonbit_bytes_t ln_gpu_sample(void) {
#if defined(__linux__) && __has_include("/usr/local/cuda/include/nvml.h")
  char buf[32768];
  int n = gpu_sample(buf, sizeof(buf));
  if (n >= 0) return copy_bytes(buf, n);
#endif
  return copy_bytes("error", 5);
}
