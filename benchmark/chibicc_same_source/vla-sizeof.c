#include <stdio.h>

static void check(int n) {
  int variable[2][n];
  int (*p)[n] = variable;
  int (*start)[n] = p;
  unsigned long vla_bytes = sizeof *p++;
  printf("vla_bytes=%lu moved=%d\n", vla_bytes, p != start);

  int fixed[2][3];
  int (*q)[3] = fixed;
  int (*first)[3] = q;
  unsigned long fixed_bytes = sizeof *q++;
  printf("fixed_bytes=%lu moved=%d\n", fixed_bytes, q != first);
}

int main(void) {
  check(3);
  return 0;
}