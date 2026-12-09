#include "sensor_data.h"

#include "temp_source.h"
#include <zephyr/app_version.h>
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

#define SLEEP_TIME 1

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
      k_sleep(K_SECONDS(SLEEP_TIME));
      continue;
    }

    printk("temp: %d C\n", sensor_data_to_whole(temp_mc));
    if (sensor_data_is_over_threshold(temp_mc, 50000)) {
      printk("WARNING: over threshold\n");
    }

    k_sleep(K_SECONDS(SLEEP_TIME));
  }
  return 0;
}
