import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

class RedStripes extends WatchUi.Drawable {

    // Places the end of the rectangular gradient beside the first curved sample.
    private const GRADIENT_END_PERCENT = 82;
    // Provides enough samples to preserve the curved right edge.
    private const CURVE_SAMPLE_COUNT = 16;
    // Uses multiple rectangles only across the flat gradient section.
    private const GRADIENT_STRIP_COUNT = 48;
    // Sets the gradient's dark edge next to the minute digits.
    private const LEFT_GRADIENT_COLOR = 0x1A110D;
    // Sets the gradient's lighter edge at the curved right side.
    private const RIGHT_GRADIENT_COLOR = 0x621D19;
    // Defines the percentage scale used to convert layout constants into pixels.
    private const PERCENT_SCALE = 100;
    // Places the straight left edge beside the two right-side metric columns.
    private const LEFT_EDGE_PERCENT = 52;
    // Defines the watch-face circle center used to curve the right edge.
    private const CIRCLE_CENTER_PERCENT = 50;
    // Sets the right edge to the watch-face circle's edge.
    private const CIRCLE_RADIUS_PERCENT = 50;
    // Keeps the separator only a few pixels thick.
    private const SEPARATOR_THICKNESS_PIXELS = 3;

    private var _minuteTop = 0;
    private var _minuteBottom = 0;

    function initialize() {
        Drawable.initialize({
            :identifier => "RedStripes"
        });
    }

    function setMinuteBounds(top as Number, bottom as Number) as Void {
        _minuteTop = top;
        _minuteBottom = bottom;
    }

    function draw(dc as Dc) as Void {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var leftX = (width * LEFT_EDGE_PERCENT) / PERCENT_SCALE;
        var topY = _minuteTop;
        var bottomY = _minuteBottom;
        var separatorY = (topY + bottomY) / 2;
        var centerX = (width * CIRCLE_CENTER_PERCENT) / PERCENT_SCALE;
        var centerY = (height * CIRCLE_CENTER_PERCENT) / PERCENT_SCALE;
        var radius = ((width < height ? width : height) * CIRCLE_RADIUS_PERCENT) / PERCENT_SCALE;
        var thickness = SEPARATOR_THICKNESS_PIXELS;

        drawGradientBand(
            dc,
            leftX,
            topY,
            separatorY,
            width
        );
        drawGradientBand(
            dc,
            leftX,
            separatorY,
            bottomY,
            width
        );

        var gradientEndX = (width * GRADIENT_END_PERCENT) / PERCENT_SCALE;
        drawCurvedBand(
            dc,
            gradientEndX,
            topY,
            separatorY,
            centerX,
            centerY,
            radius
        );
        drawCurvedBand(
            dc,
            gradientEndX,
            separatorY,
            bottomY,
            centerX,
            centerY,
            radius
        );

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(thickness);
        dc.drawLine(leftX, separatorY, width - 1, separatorY);
    }

    private function drawGradientBand(
        dc as Dc,
        leftX as Number,
        topY as Number,
        bottomY as Number,
        width as Number
    ) as Void {
        var gradientEndX = (width * GRADIENT_END_PERCENT) / PERCENT_SCALE;
        var bandWidth = gradientEndX - leftX;
        var leftRed = (LEFT_GRADIENT_COLOR >> 16) & 0xFF;
        var leftGreen = (LEFT_GRADIENT_COLOR >> 8) & 0xFF;
        var leftBlue = LEFT_GRADIENT_COLOR & 0xFF;
        var rightRed = (RIGHT_GRADIENT_COLOR >> 16) & 0xFF;
        var rightGreen = (RIGHT_GRADIENT_COLOR >> 8) & 0xFF;
        var rightBlue = RIGHT_GRADIENT_COLOR & 0xFF;

        // Draw narrow rectangles with interpolated colors to approximate the horizontal gradient.
        for (var i = 0; i < GRADIENT_STRIP_COUNT; i++) {
            var progress = i.toFloat() / (GRADIENT_STRIP_COUNT - 1).toFloat();
            var stripLeft = (leftX + (bandWidth * i) / GRADIENT_STRIP_COUNT).toNumber();
            var stripRight = (leftX + (bandWidth * (i + 1)) / GRADIENT_STRIP_COUNT).toNumber();
            var red = leftRed + ((rightRed - leftRed).toFloat() * progress).toNumber();
            var green = leftGreen + ((rightGreen - leftGreen).toFloat() * progress).toNumber();
            var blue = leftBlue + ((rightBlue - leftBlue).toFloat() * progress).toNumber();
            var color = (red << 16) | (green << 8) | blue;
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(stripLeft, topY, stripRight - stripLeft + 1, bottomY - topY);
        }
    }

    private function drawCurvedBand(
        dc as Dc,
        startX as Number,
        topY as Number,
        bottomY as Number,
        centerX as Number,
        centerY as Number,
        radius as Number
    ) as Void {
        var points = new Array<[Numeric, Numeric]>[CURVE_SAMPLE_COUNT + 2];
        points[0] = [startX, topY];

        for (var i = 0; i < CURVE_SAMPLE_COUNT; i++) {
            var progress = i.toFloat() / (CURVE_SAMPLE_COUNT - 1).toFloat();
            var y = topY + ((bottomY - topY) * progress);
            points[i + 1] = [getCurveX(centerX, centerY, radius, y), y];
        }

        points[CURVE_SAMPLE_COUNT + 1] = [startX, bottomY];
        dc.setColor(RIGHT_GRADIENT_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(points);
    }

    private function getCurveX(
        centerX as Number,
        centerY as Number,
        radius as Number,
        y as Numeric
    ) as Float {
        var dy = y - centerY;
        var radicand = radius * radius - dy * dy;
        var dx = radicand < 0 ? 0.0 : Math.sqrt(radicand).toFloat();
        return centerX.toFloat() + dx;
    }
}
