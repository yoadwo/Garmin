import Toybox.Activity;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.UserProfile;
import Toybox.WatchUi;

class ZoneAuraZView extends WatchUi.DataField {

    const ZONE_LABEL_TO_HEART_RATE_GAP = 2;
    const IMAGE_TO_TEXT_GAP = 4;
    const CURRENT_TO_ADJACENT_HR_GAP = 8;

    hidden var currentZone as Lang.Number;
    hidden var currentHeartRate as Lang.Number or Null;
    hidden var zoneThresholds as Lang.Array<Lang.Number> or Null;
    hidden var zoneBitmaps as Lang.Array<Graphics.BitmapReference>;
    hidden var scaledAuraBitmap as Graphics.BufferedBitmap or Null;
    hidden var scaledAuraZone as Lang.Number;
    hidden var scaledAuraSize as Lang.Number;
    hidden var hasLoggedUpdate as Lang.Boolean;
    hidden var hasLoggedThresholds as Lang.Boolean;

    function initialize() {
        DataField.initialize();
        currentZone = 0;
        currentHeartRate = null;
        zoneThresholds = null;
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

    // called asynchronously when the activity data changes,
    // calculates the current zone based on the current heart rate and the sport's zone thresholds
    function compute(info as Activity.Info) as Void {
        currentHeartRate = info.currentHeartRate;
        if (currentHeartRate == null) {
            currentZone = 0;
            return;
        }

        zoneThresholds = getHeartRateZoneThresholds();
        if (zoneThresholds == null || zoneThresholds.size() < 6) {
            currentZone = 0;
            return;
        }

        currentZone = Utils.setCurrentZone(currentHeartRate, zoneThresholds);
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

        var previousHeartRate = getPreviousHeartRate(currentZone, zoneThresholds);
        var nextHeartRate = getNextHeartRate(currentZone, zoneThresholds);
        drawAura(dc, currentZone);
        drawCenterBlock(dc, currentZone, currentHeartRate);
        drawPrevBlock(dc, currentZone, currentHeartRate, previousHeartRate);
        drawNextBlock(dc, currentZone, currentHeartRate, nextHeartRate);
    }

    private function getPreviousHeartRate(
        zone as Lang.Number,
        zoneThresholds as Lang.Array<Lang.Number> or Null
    ) as Lang.String or Null {
        if (
            zone < 2 ||
            zone > 5 ||
            zoneThresholds == null ||
            zoneThresholds.size() < 6
        ) {
            return null;
        }

        return zoneThresholds[zone - 1].toString();
    }

    private function getNextHeartRate(
        zone as Lang.Number,
        zoneThresholds as Lang.Array<Lang.Number> or Null
    ) as Lang.String or Null {
        if (
            zone < 1 ||
            zone > 4 ||
            zoneThresholds == null ||
            zoneThresholds.size() < 6
        ) {
            return null;
        }

        return (zoneThresholds[zone] + 1).toString();
    }

    private function drawAura(dc as Graphics.Dc, zone as Lang.Number) as Void {
        if (zone < 1 || zone > 5) {
            return;
        }

        var size = getAuraSize(dc);
        var x = (dc.getWidth() - size) / 2; // Find center.
        var y = (dc.getHeight() - size - getTextBlockHeight(dc) - IMAGE_TO_TEXT_GAP) / 2; // Find center.
        dc.drawBitmap(x, y, getScaledAuraBitmap(zone, size));
    }

    private function drawCenterBlock(
        dc as Graphics.Dc,
        zone as Lang.Number,
        heartRate as Lang.Number or Null
    ) as Void {
        if (zone < 1 || zone > 5 || heartRate == null) {
            return;
        }

        var zoneFont = Graphics.FONT_XTINY;
        var heartRateFont = Graphics.FONT_LARGE;
        var zoneFontHeight = dc.getFontHeight(zoneFont);
        var textTop = getTextTop(dc);
        var centerX = dc.getWidth() / 2; // Find center.
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(
            centerX,
            textTop,
            zoneFont,
            "Z" + zone.toString(),
            Graphics.TEXT_JUSTIFY_CENTER
        );
        dc.setColor(getZoneColor(zone), Graphics.COLOR_BLACK);
        dc.drawText(
            centerX,
            textTop + zoneFontHeight + ZONE_LABEL_TO_HEART_RATE_GAP,
            heartRateFont,
            heartRate.toString(),
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }

    private function drawPrevBlock(
        dc as Graphics.Dc,
        zone as Lang.Number,
        heartRate as Lang.Number or Null,
        previousHeartRate as Lang.String or Null
    ) as Void {
        if (zone < 2 || zone > 5 || heartRate == null || previousHeartRate == null) {
            return;
        }

        var zoneFont = Graphics.FONT_XTINY;
        var heartRateFont = Graphics.FONT_MEDIUM;
        var centerX = dc.getWidth() / 2; // Find center.
        var heartRateWidth = dc.getTextWidthInPixels(heartRate.toString(), heartRateFont);
        var previousWidth = dc.getTextWidthInPixels(previousHeartRate, zoneFont);
        var previousCenterX =
            centerX - heartRateWidth / 2 - CURRENT_TO_ADJACENT_HR_GAP -
            previousWidth / 2; // Find center.
        var textCenterY = getTextTop(dc) + getTextBlockHeight(dc) / 2; // Find center.

        dc.setColor(getZoneColor(zone - 1), Graphics.COLOR_BLACK);
        dc.drawText(
            previousCenterX,
            textCenterY - dc.getFontHeight(zoneFont) / 2, // Find center.
            zoneFont,
            previousHeartRate,
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }

    private function drawNextBlock(
        dc as Graphics.Dc,
        zone as Lang.Number,
        heartRate as Lang.Number or Null,
        nextHeartRate as Lang.String or Null
    ) as Void {
        if (zone < 1 || zone > 4 || heartRate == null || nextHeartRate == null) {
            return;
        }

        var zoneFont = Graphics.FONT_XTINY;
        var heartRateFont = Graphics.FONT_MEDIUM;
        var centerX = dc.getWidth() / 2; // Find center.
        var heartRateWidth = dc.getTextWidthInPixels(heartRate.toString(), heartRateFont);
        var nextWidth = dc.getTextWidthInPixels(nextHeartRate, zoneFont);
        var nextCenterX =
            centerX + heartRateWidth / 2 + CURRENT_TO_ADJACENT_HR_GAP +
            nextWidth / 2; // Find center.
        var textCenterY = getTextTop(dc) + getTextBlockHeight(dc) / 2; // Find center.

        dc.setColor(getZoneColor(zone + 1), Graphics.COLOR_BLACK);
        dc.drawText(
            nextCenterX,
            textCenterY - dc.getFontHeight(zoneFont) / 2, // Find center.
            zoneFont,
            nextHeartRate,
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }

    private function getAuraSize(dc as Graphics.Dc) as Lang.Number {
        var availableHeight = dc.getHeight() - getTextBlockHeight(dc) - IMAGE_TO_TEXT_GAP;
        var size = dc.getWidth();
        if (availableHeight < size) {
            size = availableHeight;
        }
        return size;
    }

    private function getTextBlockHeight(dc as Graphics.Dc) as Lang.Number {
        return dc.getFontHeight(Graphics.FONT_TINY) +
            dc.getFontHeight(Graphics.FONT_MEDIUM) + ZONE_LABEL_TO_HEART_RATE_GAP;
    }

    private function getTextTop(dc as Graphics.Dc) as Lang.Number {
        var size = getAuraSize(dc);
        var imageY =
            (dc.getHeight() - size - getTextBlockHeight(dc) - IMAGE_TO_TEXT_GAP) / 2; // Find center.
        return imageY + size + IMAGE_TO_TEXT_GAP;
    }

    private function getZoneColor(zone as Lang.Number) as Lang.Number {
        if (zone == 1) {
            return 0x808080; // Gray for zone 1.
        } else if (zone == 2) {
            return 0x0000FF; // Blue for zone 2.
        } else if (zone == 3) {
            return 0x00FF00; // Green for zone 3.
        } else if (zone == 4) {
            return 0xFFA500; // Orange for zone 4.
        }
        return 0xFF0000; // Red for zone 5.
    }

    // Reuse the prepared image while its zone and size are unchanged.
    // Otherwise, prepare a fresh copy sized for this field and zone.
    private function getScaledAuraBitmap(
        zone as Lang.Number,
        size as Lang.Number
    ) as Graphics.BufferedBitmap {
        if (
            scaledAuraBitmap != null &&
            scaledAuraZone == zone &&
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
            zoneBitmaps[zone - 1]
        );

        scaledAuraBitmap = bitmap;
        scaledAuraZone = zone;
        scaledAuraSize = size;
        return bitmap;
    }
}
