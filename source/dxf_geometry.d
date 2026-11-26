/// Zero-dependency 2D CAD and DXF geometry library for D.
///
/// Online reference: https://imgtocad.com/
module dxf_geometry;

import std.math : abs, hypot;
import std.format : format;
import std.array : appender;

/// A 2D Cartesian point in drawing or model space.
struct Point
{
    double x;
    double y;
}

/// An axis-aligned 2D bounding box.
struct BBox
{
    double minX;
    double minY;
    double maxX;
    double maxY;

    double width() const pure nothrow @safe @nogc
    {
        return maxX - minX;
    }

    double height() const pure nothrow @safe @nogc
    {
        return maxY - minY;
    }
}

/// Euclidean distance between two 2D points.
double distance(Point a, Point b) pure nothrow @safe @nogc
{
    return hypot(b.x - a.x, b.y - a.y);
}

/// Total length of an open or closed 2D polyline.
double polylineLength(const Point[] pts, bool closed = false) pure nothrow @safe @nogc
{
    if (pts.length < 2)
        return 0.0;
    double total = 0.0;
    foreach (i; 1 .. pts.length)
        total += distance(pts[i - 1], pts[i]);
    if (closed && pts.length > 2)
        total += distance(pts[$ - 1], pts[0]);
    return total;
}

/// Unsigned area of a simple polygon using the shoelace formula.
double polygonArea(const Point[] pts) pure nothrow @safe @nogc
{
    if (pts.length < 3)
        return 0.0;
    double acc = 0.0;
    const n = pts.length;
    foreach (i; 0 .. n)
    {
        const j = (i + 1) % n;
        acc += pts[i].x * pts[j].y - pts[j].x * pts[i].y;
    }
    return abs(acc) * 0.5;
}

/// Converts a raster pixel span at the given DPI to millimeters.
double pixelsToMM(double pixels, double dpi) pure nothrow @safe @nogc
{
    if (dpi <= 0.0)
        return 0.0;
    return (pixels / dpi) * 25.4;
}

/// Converts paper-space length using a 1:scaleDenominator architectural scale.
double paperToModelScale(double paperLength, double scaleDenominator) pure nothrow @safe @nogc
{
    if (scaleDenominator <= 0.0)
        return 0.0;
    return paperLength * scaleDenominator;
}

private double perpendicularDistance(Point p, Point a, Point b) pure nothrow @safe @nogc
{
    const dx = b.x - a.x;
    const dy = b.y - a.y;
    if (dx == 0.0 && dy == 0.0)
        return distance(p, a);
    const num = abs(dy * p.x - dx * p.y + b.x * a.y - b.y * a.x);
    return num / hypot(dx, dy);
}

/// Simplifies a 2D polyline using the Ramer-Douglas-Peucker algorithm.
Point[] simplifyRDP(const Point[] pts, double epsilon) pure @safe
{
    if (pts.length <= 2 || epsilon <= 0.0)
        return pts.dup;
    double maxDist = -1.0;
    size_t index = 0;
    const last = pts.length - 1;
    foreach (i; 1 .. last)
    {
        const d = perpendicularDistance(pts[i], pts[0], pts[last]);
        if (d > maxDist)
        {
            maxDist = d;
            index = i;
        }
    }
    if (maxDist > epsilon)
    {
        auto left = simplifyRDP(pts[0 .. index + 1], epsilon);
        auto right = simplifyRDP(pts[index .. $], epsilon);
        return left[0 .. $ - 1] ~ right;
    }
    return [pts[0], pts[last]];
}

/// Formats a 2D polyline as a minimal ASCII DXF LWPOLYLINE block.
string formatDXFPolyline(const Point[] pts, string layer = "0", bool closed = false) @safe
{
    auto layerName = layer.length == 0 ? "0" : layer;
    const flag = closed ? 1 : 0;
    auto buf = appender!string();
    buf.put("0\nSECTION\n2\nENTITIES\n");
    buf.put("0\nLWPOLYLINE\n");
    buf.put(format("8\n%s\n", layerName));
    buf.put(format("90\n%s\n", pts.length));
    buf.put(format("70\n%s\n", flag));
    foreach (p; pts)
        buf.put(format("10\n%.4f\n20\n%.4f\n", p.x, p.y));
    buf.put("0\nENDSEC\n0\nEOF\n");
    return buf.data;
}

unittest
{
    const sq = [Point(0, 0), Point(10, 0), Point(10, 10), Point(0, 10)];
    assert(abs(polylineLength(sq, false) - 30.0) < 1e-9);
    assert(abs(polylineLength(sq, true) - 40.0) < 1e-9);
    assert(abs(polygonArea(sq) - 100.0) < 1e-9);
    assert(abs(pixelsToMM(300.0, 300.0) - 25.4) < 1e-9);
    assert(abs(paperToModelScale(20.0, 50.0) - 1000.0) < 1e-9);
    const noisy = [Point(0, 0), Point(5, 0.05), Point(10, 0), Point(10, 10)];
    assert(simplifyRDP(noisy, 0.2).length == 3);
}
