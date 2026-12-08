#ifndef TEMP_SOURCE_H
#define TEMP_SOURCE_H

#include <stdint.h>

/* Prepare the temperature source. Return 0 on success, negative on
error. */
int temp_source_init(void);

/* Read one temperature value in milli-degrees Celsius.
 * Return 0 on success, negative on error. */
int temp_source_read(int32_t *temp_mc);

#endif /* TEMP_SOURCE_H */
