/* Unit tests for the hardware-independent data module. */
#include "sensor_data.h"

#include <zephyr/ztest.h>

ZTEST_SUITE(sensor_data, NULL, NULL, NULL, NULL, NULL);

/* Boundary test: the limit itself is not "over" */
ZTEST(sensor_data, test_threshold_boundary)
{
	zassert_false(sensor_data_is_over_threshold(49999, 50000));
	zassert_false(sensor_data_is_over_threshold(50000, 50000));
	zassert_true(sensor_data_is_over_threshold(50001, 50000));
}

ZTEST(sensor_data, test_threshold_negative)
{
	zassert_true(sensor_data_is_over_threshold(-1000, -2000));
	zassert_false(sensor_data_is_over_threshold(-3000, -2000));
}

/* val1 = whole degrees, val2 = millionths; same sign for negative values */
ZTEST(sensor_data, test_to_milli)
{
	zassert_equal(sensor_data_to_milli(28, 799000), 28799);
	zassert_equal(sensor_data_to_milli(0, 0), 0);
	zassert_equal(sensor_data_to_milli(-1, -500000), -1500);
	/* Sub-milli part is truncated, not rounded */
	zassert_equal(sensor_data_to_milli(0, 999999), 999);
}

/* Round half away from zero */
ZTEST(sensor_data, test_to_whole)
{
	zassert_equal(sensor_data_to_whole(28667), 29);
	zassert_equal(sensor_data_to_whole(29499), 29);
	zassert_equal(sensor_data_to_whole(29500), 30);
	zassert_equal(sensor_data_to_whole(0), 0);
	zassert_equal(sensor_data_to_whole(499), 0);
	zassert_equal(sensor_data_to_whole(-499), 0);
	zassert_equal(sensor_data_to_whole(-500), -1);
	zassert_equal(sensor_data_to_whole(-1499), -1);
	zassert_equal(sensor_data_to_whole(-1500), -2);
}
