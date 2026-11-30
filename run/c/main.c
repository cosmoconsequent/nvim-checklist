// Debug fixture: launch, args, ASan stop, attach, coredump.
//   ./build.sh                     -> build/app-asan, build/app
//   build/app-asan "a b" c         launch (args): argv[1] keeps its space
//   build/app-asan --oob           ASan heap-buffer-overflow, stops at the read
//   build/app --segv               NULL write -> coredump (non-ASan build)
//   build/app --forever            loops; attach to it by pid
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int sum(const int *values, size_t n) {
  int total = 0;
  for (size_t i = 0; i < n; i++) {
    total += values[i];
  }
  return total;
}

int main(int argc, char **argv) {
  for (int i = 1; i < argc; i++) {
    printf("argv[%d] = \"%s\"\n", i, argv[i]);
  }

  size_t n = 4;
  int *values = malloc(n * sizeof *values);
  if (!values) {
    return 1;
  }
  for (size_t i = 0; i < n; i++) {
    values[i] = (int)(i + 1);
  }
  printf("sum = %d\n", sum(values, n));

  for (int i = 1; i < argc; i++) {
    if (strcmp(argv[i], "--oob") == 0) {
      printf("values[n] = %d\n", values[n]); // one past the end
    } else if (strcmp(argv[i], "--segv") == 0) {
      int *volatile p = NULL;
      *p = 1;
    } else if (strcmp(argv[i], "--forever") == 0) {
      printf("pid %d, looping\n", getpid());
      for (unsigned tick = 0;; tick++) {
        printf("tick %u, sum %d\n", tick, sum(values, n));
        sleep(1);
      }
    }
  }

  free(values);
  return 0;
}
