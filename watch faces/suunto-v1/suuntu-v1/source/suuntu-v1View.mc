import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class suuntu_v1View extends WatchUi.WatchFace {

    private var _minuteFont as WatchUi.FontResource?;

    function initialize() {
        WatchFace.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));

        _minuteFont = WatchUi.loadResource(Rez.Fonts.SuuntoDigitsLarge) as WatchUi.FontResource;
        var minuteLabel = View.findDrawableById("MinuteLabel") as Text;
        var textHeight = dc.getFontHeight(_minuteFont as WatchUi.FontResource);
        // The watch-face view owns the layout labels, so it provides the cached stripe bounds once after layout.
        var redStripes = View.findDrawableById("RedStripes") as RedStripes;
        redStripes.setMinuteBounds(
            minuteLabel.locY - (textHeight / 2),
            minuteLabel.locY + (textHeight / 2)
        );
        redStripes.buildPanel(dc);
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;

        if (!System.getDeviceSettings().is24Hour) {
            if (hours > 12) {
                hours = hours - 12;
            } else if (hours == 0) {
                hours = 12;
            }
        }

        var dateInfo = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var dateLabel = View.findDrawableById("DateLabel") as Text;
        var hourLabel = View.findDrawableById("HourLabel") as Text;
        var minuteLabel = View.findDrawableById("MinuteLabel") as Text;
        var batteryLabel = View.findDrawableById("BatteryLabel") as Text;
        dateLabel.setText(Lang.format("$1$ $2$ $3$", [
            dateInfo.day_of_week,
            dateInfo.month,
            dateInfo.day
        ]).toUpper());
        hourLabel.setText(hours.format("%02d"));
        hourLabel.setColor(0xFF3E2B);
        minuteLabel.setText(clockTime.min.format("%02d"));
        minuteLabel.setColor(Graphics.COLOR_WHITE);

        batteryLabel.setText(Lang.format("$1$%", [
            System.getSystemStats().battery.format("%.0f")
        ]));

        View.onUpdate(dc);
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

}
