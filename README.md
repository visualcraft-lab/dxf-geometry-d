# dxf-geometry (D / DUB)

Zero-dependency D library for 2D CAD and DXF geometry calculations: polyline perimeter, shoelace polygon area, raster DPI-to-millimeter calibration, 1:N architectural drawing scale conversion, Ramer-Douglas-Peucker simplification, and ASCII DXF `LWPOLYLINE` export.

## Usage

Add `dxf-geometry` to your `dub.json`:

```json
{
  "dependencies": {
    "dxf-geometry": "~>0.1.0"
  }
}
```

```d
import dxf_geometry;

auto wall = [Point(0, 0), Point(5000, 0), Point(5000, 4000), Point(0, 4000)];
auto perimeter = polylineLength(wall, true); // 18000.0
auto area = polygonArea(wall);               // 20000000.0
auto mm = pixelsToMM(300.0, 300.0);          // 25.4
```

## Online Reference

- Interactive image-to-CAD converter: [ImgToCAD](https://imgtocad.com/)
- Sketch vectorization reference: [Sketch to CAD](https://imgtocad.com/sketch-to-cad)

## License

MIT License — see [LICENSE](LICENSE).
