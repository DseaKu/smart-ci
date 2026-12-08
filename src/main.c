#include "sensor_data.h"

#include "temp_source.h"
#include <zephyr/app_version.h>
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

int main(void) {
  printk("smart-ci v%s booting\n", APP_VERSION_STRING);

  if (temp_source_init() < 0) {
    printk("temperature source not ready\n");
    return 0;
  }

  for (;;) {
    int32_t temp_mc;

    if (temp_source_read(&temp_mc) < 0) {
      printk("sensor read failed\n");
      k_sleep(K_SECONDS(2));
      continue;
    }

    printk("temp: %d.%03d C\n", temp_mc / 1000, temp_mc % 1000);
    if (sensor_data_is_over_threshold(temp_mc, 50000)) {
      printk("WARNING: over threshold\n");
    }

    k_sleep(K_SECONDS(2));
  }
  return 0;
}
