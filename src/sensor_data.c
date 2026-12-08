#include "sensor_data.h"

bool sensor_data_is_over_threshold(int32_t temp_mc, int32_t threshold_mc) {
  return temp_mc > threshold_mc;
}
