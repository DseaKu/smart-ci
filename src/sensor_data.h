#ifndef SENSOR_DATA_H
#define SENSOR_DATA_H

#include <stdbool.h>
#include <stdint.h>

/* Return true if the temperature is above the threshold.
 * Both values are in milli-degrees Celsius. */
bool sensor_data_is_over_threshold(int32_t temp_mc, int32_t threshold_mc);

/* Convert a sensor value (integer part + millionths) to
milli-units. */
int32_t sensor_data_to_milli(int32_t val1, int32_t val2);

/* Round milli-degrees to whole degrees, half away from zero
 * (the sensor resolution is about 1 degree). */
int32_t sensor_data_to_whole(int32_t temp_mc);

#endif // !SENSOR_DATA_H
