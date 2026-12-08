#include "sensor_data.h"

#include <zephyr/app_version.h>
#include <zephyr/device.h>
#include <zephyr/drivers/sensor.h>
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

int main(void) {
  printk("smart-ci v%s booting\n", APP_VERSION_STRING);

  // Get device DT_GET resolves at build time; init can still fail at boot
  const struct device *temp_dev = DEVICE_DT_GET(DT_NODELABEL(coretemp));
  if (!device_is_ready(temp_dev)) {
    printk("temperature sensor not ready\n");
    return 0;
  }

  struct sensor_value val;

  for (;;) {
    // fetch + read die temp; || skips get on fetch fail
    if (sensor_sample_fetch(temp_dev) < 0 ||
        sensor_channel_get(temp_dev, SENSOR_CHAN_DIE_TEMP, &val) < 0) {
      printk("sensor read failed\n");
      k_sleep(K_SECONDS(2));
      continue;
    }

    // val1 = whole °C, val2 = millionths of a degree
    int32_t temp_mc = sensor_data_to_milli(val.val1, val.val2);
    printk("temp: %d.%03d C\n", temp_mc / 1000, temp_mc % 1000);
    if (sensor_data_is_over_threshold(temp_mc, 50000)) {
      printk("WARNING: over threshold\n");
    }

    k_sleep(K_SECONDS(2));
  }
  return 0;
}
