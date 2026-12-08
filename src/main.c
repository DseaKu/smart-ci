#include <zephyr/app_version.h>
#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>

int main(void) {

  printk("smart-ci v%s booting\n", APP_VERSION_STRING);
  return 0;
}
