
#include "temp_source.h"

int temp_source_init(void) { return 0; }

int temp_source_read(int32_t *temp_mc) {
  static int32_t step;

  /* 25.0 °C, rising by 0.5 °C per read, back to 25.0 after
60 reads */
  *temp_mc = 25000 + (step % 60) * 500;
  step++;
  return 0;
}
