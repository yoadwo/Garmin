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
    hidden var scaledAuraBitmap as Graphics.BufferedBitmap or Null;
    hidden var scaledAuraZone as Lang.Number;
    hidden var scaledAuraSize as Lang.Number;
    hidden var hasLoggedUpdate as Lang.Boolean;
    hidden var hasLoggedThresholds as Lang.Boolean;

    function initialize() {
        DataField.initialize();
        currentZone = 0;
        zoneBitmaps = [
            Application.loadResource(Rez.Drawables.Zone1) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone2) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone3) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone4) as Graphics.BitmapReference,
            Application.loadResource(Rez.Drawables.Zone5) as Graphics.BitmapReference
        ];
        scaledAuraBitmap = null;
        scaledAuraZone = 0;
        scaledAuraSize = 0;
        hasLoggedUpdate = false;
        hasLoggedThresholds = false;
    }

    function onLayout(dc as Graphics.Dc) as Void {
    }

    function onShow() as Void {
    }

    function compute(info as Activity.Info) as Void {
        var heartRate = info.currentHeartRate;
        if (heartRate == null) {
            currentZone = 0;
            return;
        }

        var zoneThresholds = getHeartRateZoneThresholds();
        if (zoneThresholds == null || zoneThresholds.size() < 6) {
            currentZone = 0;
            return;
        }

        currentZone = Utils.setCurrentZone(heartRate, zoneThresholds);
    }

    // retrieves current sport's heartrate zone thresholds
    // using the new API if available, otherwise falling back to the legacy API
    private function getHeartRateZoneThresholds() as Lang.Array<Lang.Number> or Null {
        if (UserProfile has :getCurrentSport2 and UserProfile has :getHeartRateZones2) {
            var sportInfo = UserProfile.getCurrentSport2();
            var sport = sportInfo[0] as Activity.Sport;
            var zoneThresholds = UserProfile.getHeartRateZones2(sport);
            if (zoneThresholds != null) {
                logActivityDetails(sport.toString(), zoneThresholds);
            }
            return zoneThresholds;
        }

        var legacySport = UserProfile.getCurrentSport();
        var legacyThresholds = UserProfile.getHeartRateZones(legacySport);
        logActivityDetails(legacySport.toString(), legacyThresholds);
        return legacyThresholds;
    }

    private function logActivityDetails(
        sport as Lang.String,
        zoneThresholds as Lang.Array<Lang.Number>
    ) as Void {
        if (!hasLoggedThresholds) {
            System.println(
                "[ZoneAuraZ] Sport=" + sport.toString() +
                "; HR thresholds=" + zoneThresholds[0].toString() + "," +
                zoneThresholds[1].toString() + "," + zoneThresholds[2].toString() + "," +
                zoneThresholds[3].toString() + "," + zoneThresholds[4].toString() + "," +
                zoneThresholds[5].toString()
            );
            hasLoggedThresholds = true;
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        if (!hasLoggedUpdate) {
            System.println("[ZoneAuraZ] DataField.onUpdate; zone=" + currentZone.toString());
            hasLoggedUpdate = true;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        drawAura(dc);
    }

    private function drawAura(dc as Graphics.Dc) as Void {
        if (currentZone < 1 || currentZone > 5) {
            return;
        }

        var width = dc.getWidth();
        var height = dc.getHeight();
        var label = "Z" + currentZone.toString();
        var labelHeight = dc.getFontHeight(Graphics.FONT_SMALL);
        var labelGap = 4;
        var availableHeight = height - labelHeight - labelGap;
        var size = width;
        if (availableHeight < size) {
            size = availableHeight;
        }

        // Center the image and label together in the available field area.
        var x = (width - size) / 2;
        var y = (height - size - labelHeight - labelGap) / 2;
        // Draw the cached, already-scaled image, then its zone label.
        dc.drawBitmap(x, y, getScaledAuraBitmap(size));
        dc.drawText(
            width / 2,
            y + size + labelGap,
            Graphics.FONT_SMALL,
            label,
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }

    // Reuse the prepared image while its zone and size are unchanged.
    // Otherwise, prepare a fresh copy sized for this field and zone.
    private function getScaledAuraBitmap(size as Lang.Number) as Graphics.BufferedBitmap {
        if (
            scaledAuraBitmap != null &&
            scaledAuraZone == currentZone &&
            scaledAuraSize == size
        ) {
            return scaledAuraBitmap;
        }

        scaledAuraBitmap = null;
        var bitmapReference = Graphics.createBufferedBitmap({
            :width => size,
            :height => size
        }) as Graphics.BufferedBitmapReference;
        var bitmap = bitmapReference.get() as Graphics.BufferedBitmap;
        bitmap.getDc().drawScaledBitmap(
            0,
            0,
            size,
            size,
            zoneBitmaps[currentZone - 1]
        );

        scaledAuraBitmap = bitmap;
        scaledAuraZone = currentZone;
        scaledAuraSize = size;
        return bitmap;
    }
}
