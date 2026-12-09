#include "sensor_data.h"

bool sensor_data_is_over_threshold(int32_t temp_mc, int32_t threshold_mc) {
  return temp_mc > threshold_mc;
}

int32_t sensor_data_to_milli(int32_t val1, int32_t val2) {
  return val1 * 1000 + val2 / 1000;
}

int32_t sensor_data_to_whole(int32_t temp_mc) {
  /* Integer division truncates toward zero, so round each sign separately */
  return temp_mc >= 0 ? (temp_mc + 500) / 1000 : (temp_mc - 500) / 1000;
}
