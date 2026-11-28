import Toybox.Lang;
import Toybox.Test;

class UtilsTest {

    (:test)
    static function testZoneThresholdBoundaries(logger as Test.Logger) as Lang.Boolean {
        var thresholds = [50, 100, 120, 140, 160, 180];

        // Test the boundaries of each zone
        var passed =
            // test that 49 is in zone 1
            Utils.setCurrentZone(49, thresholds) == 1 &&
            // test that 100 is also in zone 1
            Utils.setCurrentZone(100, thresholds) == 1 &&
            // test that 101 is in zone 2, and so on
            Utils.setCurrentZone(101, thresholds) == 2 &&
            Utils.setCurrentZone(120, thresholds) == 2 &&
            Utils.setCurrentZone(121, thresholds) == 3 &&
            Utils.setCurrentZone(140, thresholds) == 3 &&
            Utils.setCurrentZone(141, thresholds) == 4 &&
            Utils.setCurrentZone(160, thresholds) == 4 &&
            Utils.setCurrentZone(161, thresholds) == 5 &&
            Utils.setCurrentZone(180, thresholds) == 5;
        if (!passed) {
            logger.error("A heart-rate zone boundary returned the wrong zone");
        }
        return passed;
    }

    (:test)
    static function testInvalidThresholdArrayReturnsNoZone(
        logger as Test.Logger
    ) as Lang.Boolean {
        var thresholds = [50, 100, 120, 140, 160];
        var passed = Utils.setCurrentZone(90, thresholds) == 0;
        if (!passed) {
            logger.error("An incomplete threshold array should return zone zero");
        }
        return passed;
    }
}
