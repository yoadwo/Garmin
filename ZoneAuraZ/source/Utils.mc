import Toybox.Lang;

class Utils {

static function setCurrentZone(
        heartRate as Lang.Number,
        zoneThresholds as Lang.Array<Lang.Number>
    ) as Lang.Number {
        if (zoneThresholds.size() < 6) {
            return 0;
        }

        if (heartRate <= zoneThresholds[1]) {
            return 1;
        } else if (heartRate <= zoneThresholds[2]) {
            return 2;
        } else if (heartRate <= zoneThresholds[3]) {
            return 3;
        } else if (heartRate <= zoneThresholds[4]) {
            return 4;
        }

        return 5;
    }
}
