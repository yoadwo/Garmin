import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;



class BatteryArc extends WatchUi.Drawable {

    // Uses the display's vertical midpoint as the battery arc's reference center.
    private const CENTER_Y_PERCENT = 50;
    /*
     * Garmin’s `drawArc` uses a different angle convention: 
     * 0° is at 3 o’clock, 90° at 12, 180° at 9, and 270° at 6
     */
    // Places the start between the 20 and 25 min markers of a dial.
    private const ARC_START_DEGREES = 310;
    // Places the end between the 35 and 40 min markers of a dial.
    private const ARC_END_DEGREES = 230;
    // On a practical 1–8 px watch-face stroke scale, 4 px is relatively fine.
    private const PEN_WIDTH = 4;
    // Clamps battery readings to the supported percentage range.
    private const MIN_BATTERY_PERCENT = 0;
    // Defines full charge and the scale used to map charge onto the arc.
    private const MAX_BATTERY_PERCENT = 100;

    private const ARCH_RADIUS_PERCENT = 45;

    function initialize() {
        Drawable.initialize({
            :identifier => "BatteryArc"
        });
    }

    function draw(dc as Dc) as Void {

        var width = dc.getWidth();
        var height = dc.getHeight();
        // Use the shorter screen dimension so the circular arc fits on any display shape.
        var size = width < height ? width : height;
        var centerX = width / 2;
        var centerY = (height * CENTER_Y_PERCENT) / MAX_BATTERY_PERCENT;
        var radius = (size * ARCH_RADIUS_PERCENT) / MAX_BATTERY_PERCENT;
        var battery = System.getSystemStats().battery;
        // Clamp charge to 0–100 so the fill stays within the arc endpoints.
        var percent = battery < MIN_BATTERY_PERCENT
            ? MIN_BATTERY_PERCENT
            : (battery > MAX_BATTERY_PERCENT ? MAX_BATTERY_PERCENT : battery);
        // Map charge proportionally from the arc's start angle to its end angle.
        var fillEnd = ARC_START_DEGREES.toFloat() - (
            ((ARC_START_DEGREES - ARC_END_DEGREES) * percent) / MAX_BATTERY_PERCENT.toFloat()
        );

        dc.setAntiAlias(true);
        dc.setPenWidth(PEN_WIDTH);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(
            centerX,
            centerY,
            radius,
            Graphics.ARC_CLOCKWISE,
            ARC_START_DEGREES,
            ARC_END_DEGREES
        );

        if (percent > MIN_BATTERY_PERCENT) {
            var fillColor = Application.Properties.getValue("ForegroundColor") as Lang.Number;
            dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(
                centerX,
                centerY,
                radius,
                Graphics.ARC_CLOCKWISE,
                ARC_START_DEGREES,
                fillEnd
            );
        }

        // enabled only while drawing this arc, then turned off.
        dc.setAntiAlias(false);
    }
}
