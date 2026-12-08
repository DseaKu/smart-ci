#include "sensor_data.h"
#include "temp_source.h"

#include <errno.h>
#include <zephyr/device.h>
#include <zephyr/drivers/sensor.h>

static const struct device *temp_dev = DEVICE_DT_GET(DT_NODELABEL(coretemp));

int temp_source_init(void) {
  if (!device_is_ready(temp_dev)) {
    return -ENODEV;
  }
  return 0;
}

int temp_source_read(int32_t *temp_mc) {
  struct sensor_value val;

  if (sensor_sample_fetch(temp_dev) < 0 ||
      sensor_channel_get(temp_dev, SENSOR_CHAN_DIE_TEMP, &val) < 0) {
    return -EIO;
  }

  *temp_mc = sensor_data_to_milli(val.val1, val.val2);
  return 0;
}
