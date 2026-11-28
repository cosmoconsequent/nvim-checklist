#include <stdio.h>
int   helper(int a){return a*2;}
int main(void) {
    int unused;
  char *s = 42;
  printf("%d\n", helper(1));
  return 0;
}
