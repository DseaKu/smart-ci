#ifndef SENSOR_DATA_H
#define SENSOR_DATA_H

#include <stdbool.h>
#include <stdint.h>

/* Return true if the temperature is above the threshold.
 * Both values are in milli-degrees Celsius. */
bool sensor_data_is_over_threshold(int32_t temp_mc, int32_t threshold_mc);

#endif // !SENSOR_DATA_H
