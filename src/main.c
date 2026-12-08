#include <zephyr/app_version.h>
#include <zephyr/device.h>
#include <zephyr/drivers/sensor.h>
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

int main(void) {
  printk("smart-ci v%s booting\n", APP_VERSION_STRING);

  // Get device: DT_GET resolves at build time; init can still fail at boot
  const struct device *temp_dev = DEVICE_DT_GET(DT_NODELABEL(coretemp));
  if (!device_is_ready(temp_dev)) {
    printk("temperature sensor not ready\n");
    return 0;
  }

  struct sensor_value val;

  // fetch + read die temp; || skips get on fetch fail
  if (sensor_sample_fetch(temp_dev) < 0 ||
      sensor_channel_get(temp_dev, SENSOR_CHAN_DIE_TEMP, &val) < 0) {
    printk("sensor read failed\n");
    return 0;
  }

  // val1 = whole °C, val2 = millionths of a degree
  printk("raw: val1=%d val2=%d\n", val.val1, val.val2);
  return 0;
}
