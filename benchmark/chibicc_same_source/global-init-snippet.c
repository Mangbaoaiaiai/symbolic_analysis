struct Record {
  unsigned flag : 3;
  int value;
};

static struct Record omitted = { .value = 7 };
static struct Record specified = { .flag = 0, .value = 7 };

int snippet(void) {
  return omitted.value;
}