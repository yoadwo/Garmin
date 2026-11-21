import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class RedStripes extends WatchUi.Drawable {

    // Sets the gradient's dark edge next to the minute digits.
    private const LEFT_GRADIENT_COLOR = 0x210A08;
    // Sets the gradient's lighter edge at the right edge of the screen.
    private const RIGHT_GRADIENT_COLOR = 0x621D19;
    // Places the left edge one quarter of the right minute digit over the two-digit pair.
    private const LEFT_EDGE_PERCENT = 40;
    // Keeps the separator thin enough to read as a delicate broken line.
    private const SEPARATOR_THICKNESS_PIXELS = 1;
    // Makes the separator visibly dotted instead of a continuous black stripe.
    private const SEPARATOR_DASH_LENGTH = 6;
    // Leaves equal-sized gaps between separator dash marks.
    private const SEPARATOR_GAP_LENGTH = 6;
    // Quantizes red into wider 16-bit-friendly steps; green uses half the step.
    private const STEP_R = 8;
    // Quantizes green into 16-bit-friendly steps.
    private const STEP_G = 4;
    // Quantizes blue into wider 16-bit-friendly steps.
    private const STEP_B = 8;

    // Repeated 4x4 Bayer threshold pattern for a compact dithered strip.
    private const BAYER = [
        0, 8, 2, 10,
        12, 4, 14, 6,
        3, 11, 1, 9,
        15, 7, 13, 5
    ];

    private var _minuteTop = 0;
    private var _minuteBottom = 0;
    private var _panel = null;

    function initialize() {
        Drawable.initialize({
            :identifier => "RedStripes"
        });
    }

    function setMinuteBounds(top as Number, bottom as Number) as Void {
        if (top != _minuteTop || bottom != _minuteBottom) {
            _minuteTop = top;
            _minuteBottom = bottom;
            _panel = null;
        }
    }

    // Builds the cached panel once after layout or after the system reclaims it.
    function buildPanel(dc as Dc) as Void {
        var width = dc.getWidth();
        var leftX = (width * LEFT_EDGE_PERCENT) / 100;
        var panelWidth = width - leftX;
        var panelHeight = _minuteBottom - _minuteTop;

        if (panelWidth <= 1 || panelHeight <= 0) {
            _panel = null;
            return;
        }

        _panel = buildBufferedPanel(panelWidth, panelHeight);
    }

    function draw(dc as Dc) as Void {
        var width = dc.getWidth();
        var leftX = (width * LEFT_EDGE_PERCENT) / 100;
        var panelWidth = width - leftX;
        var panelHeight = _minuteBottom - _minuteTop;

        if (panelWidth <= 1 || panelHeight <= 0) {
            return;
        }

        var panelBitmap = null;
        if (_panel != null) {
            panelBitmap = (_panel as Graphics.BufferedBitmapReference).get();
        }

        // The system can reclaim buffered memory, so rebuild after a reclaim.
        if (panelBitmap == null) {
            buildPanel(dc);
            if (_panel != null) {
                panelBitmap = (_panel as Graphics.BufferedBitmapReference).get();
            }
        }

        if (panelBitmap != null) {
            dc.drawBitmap(leftX, _minuteTop, panelBitmap as Graphics.BufferedBitmap);
        }

        var separatorY = (_minuteTop + _minuteBottom) / 2;
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(SEPARATOR_THICKNESS_PIXELS);
        var segmentStart = leftX;
        while (segmentStart < width) {
            var segmentEnd = segmentStart + SEPARATOR_DASH_LENGTH;
            if (segmentEnd > width) {
                segmentEnd = width - 1;
            }
            dc.drawLine(segmentStart, separatorY, segmentEnd, separatorY);
            segmentStart += SEPARATOR_DASH_LENGTH + SEPARATOR_GAP_LENGTH;
        }
    }

    private function buildBufferedPanel(panelWidth as Number, panelHeight as Number) as Graphics.BufferedBitmapReference {
        var stripReference = Graphics.createBufferedBitmap({
            :width => panelWidth,
            :height => 4
        });
        var strip = stripReference.get() as Graphics.BufferedBitmap;
        var stripDc = strip.getDc();

        var leftRed = (LEFT_GRADIENT_COLOR >> 16) & 0xFF;
        var leftGreen = (LEFT_GRADIENT_COLOR >> 8) & 0xFF;
        var leftBlue = LEFT_GRADIENT_COLOR & 0xFF;
        var rightRed = (RIGHT_GRADIENT_COLOR >> 16) & 0xFF;
        var rightGreen = (RIGHT_GRADIENT_COLOR >> 8) & 0xFF;
        var rightBlue = RIGHT_GRADIENT_COLOR & 0xFF;

        // The 4-pixel-high strip repeats the same Bayer pattern across every 4 rows.
        for (var x = 0; x < panelWidth; x++) {
            var progress = x.toFloat() / (panelWidth - 1).toFloat();
            var red = leftRed + ((rightRed - leftRed).toFloat() * progress);
            var green = leftGreen + ((rightGreen - leftGreen).toFloat() * progress);
            var blue = leftBlue + ((rightBlue - leftBlue).toFloat() * progress);

            for (var y = 0; y < 4; y++) {
                var threshold = (BAYER[y * 4 + (x % 4)].toFloat() + 0.5) / 16.0;
                var color = (dither(red, STEP_R, threshold) << 16)
                    | (dither(green, STEP_G, threshold) << 8)
                    | dither(blue, STEP_B, threshold);
                stripDc.setColor(color, Graphics.COLOR_TRANSPARENT);
                stripDc.drawPoint(x, y);
            }
        }

        var panelReference = Graphics.createBufferedBitmap({
            :width => panelWidth,
            :height => panelHeight
        });
        var panel = panelReference.get() as Graphics.BufferedBitmap;
        var panelDc = panel.getDc();

        for (var panelY = 0; panelY < panelHeight; panelY += 4) {
            panelDc.drawBitmap(0, panelY, strip);
        }

        return panelReference;
    }

    // Rounds a channel toward the next or previous step using its Bayer threshold.
    private function dither(value as Float, step as Number, threshold as Float) as Number {
        var base = (value / step).toNumber() * step;
        var fraction = (value - base) / step;
        var result = fraction > threshold ? base + step : base;
        return result > 255 ? 255 : result;
    }
}
