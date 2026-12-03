int snippet(void) {
  int n = 3;
  int variable[2][n];
  int (*p)[n] = variable;
  int (*start)[n] = p;
  unsigned long vla_bytes = sizeof *p++;
  int moved = p != start;
  return (vla_bytes == 12) ? moved : -1;
}