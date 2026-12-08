#include <zephyr/app_version.h>
#include <zephyr/device.h>
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

int main(void) {
  printk("smart-ci v%s booting\n", APP_VERSION_STRING);

  // Get device
  const struct device *temp_dev = DEVICE_DT_GET(DT_NODELABEL(coretemp));

  if (!device_is_ready(temp_dev)) {
    printk("temperature sensor not ready\n");
    return 0;
  }
  return 0;
}
