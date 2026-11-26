import Toybox.Activity;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.UserProfile;
import Toybox.WatchUi;

class ZoneAuraZView extends WatchUi.DataField {

    hidden var currentZone as Lang.Number;
    hidden var zoneBitmaps as Lang.Array<Graphics.BitmapReference>;
    hidden var hasLoggedUpdate as Lang.Boolean;
    hidden var hasLoggedThresholds as Lang.Boolean;

    function initialize() {
        System.println("[ZoneAuraZ] DataField.initialize");
        DataField.initialize();
        currentZone = 0;
        zoneBitmaps = [
            Application.loadResource(Rez.Drawables.Zone1) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone2) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone3) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone4) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone5) as Graphics.BitmapReference
        ];
        hasLoggedUpdate = false;
        hasLoggedThresholds = false;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        System.println("[ZoneAuraZ] DataField.onLayout");
    }

    function onShow() as Void {
        System.println("[ZoneAuraZ] DataField.onShow");
    }

    function compute(info as Activity.Info) as Void {
        System.println("[ZoneAuraZ] DataField.compute");
        var heartRate = info.currentHeartRate;
        if (heartRate == null) {
            System.println("[ZoneAuraZ] No current heart rate");
            currentZone = 0;
            return;
        }

        var sportInfo = UserProfile.getCurrentSport2();
        var zoneThresholds = UserProfile.getHeartRateZones2(sportInfo[0] as Activity.Sport);
        if (zoneThresholds == null || zoneThresholds.size() < 6) {
            System.println("[ZoneAuraZ] Heart-rate zone thresholds unavailable");
            currentZone = 0;
            return;
        }

        if (!hasLoggedThresholds) {
            System.println(
                "[ZoneAuraZ] Sport=" + sportInfo[0].toString() +
                "; HR thresholds=" + zoneThresholds[0].toString() + "," +
                zoneThresholds[1].toString() + "," + zoneThresholds[2].toString() + "," +
                zoneThresholds[3].toString() + "," + zoneThresholds[4].toString() + "," +
                zoneThresholds[5].toString()
            );
            hasLoggedThresholds = true;
        }

        if (heartRate <= zoneThresholds[1]) {
            currentZone = 1;
        } else if (heartRate <= zoneThresholds[2]) {
            currentZone = 2;
        } else if (heartRate <= zoneThresholds[3]) {
            currentZone = 3;
        } else if (heartRate <= zoneThresholds[4]) {
            currentZone = 4;
        } else {
            currentZone = 5;
        }

        System.println("[ZoneAuraZ] Heart rate=" + heartRate.toString() + " bpm; zone=" + currentZone.toString());
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        if (!hasLoggedUpdate) {
            System.println("[ZoneAuraZ] DataField.onUpdate; zone=" + currentZone.toString());
            hasLoggedUpdate = true;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        if (currentZone < 1 || currentZone > 5) {
            return;
        }

        var bitmap = zoneBitmaps[currentZone - 1];
        var width = dc.getWidth();
        var height = dc.getHeight();
        var size = width;
        if (height < size) {
            size = height;
        }

        var x = (width - size) / 2;
        var y = (height - size) / 2;
        dc.drawScaledBitmap(x, y, size, size, bitmap);
    }
}
