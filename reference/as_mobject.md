# Turn R plots into mobjects

`as_mobject()` draws a plot into an SVG file with R's Cairo
[`svg()`](https://rdrr.io/r/grDevices/cairo.html) device and imports it
with
[`SVGMobject()`](https://adamrsophie.github.io/manimR/reference/SVGMobjectClass.md),
so a ggplot2 chart, a grid grob or base graphics can be animated like
any vector mobject: each line, point, rectangle and glyph becomes a
submobject.

## Usage

``` r
as_mobject(
  x,
  width = 7,
  height = 5,
  bg = "transparent",
  height_units = 6,
  raster = FALSE,
  res = 150,
  ...
)
```

## Arguments

- x:

  The plot.

- width, height:

  Size of the drawing in inches.

- bg:

  Background of the drawing; `"transparent"` (the default) leaves only
  the plot's own elements.

- height_units:

  Height of the mobject in scene units, or `NULL` to keep the SVG size.

- raster:

  Draw the plot as one image
  ([`ImageMobject()`](https://adamrsophie.github.io/manimR/reference/image_mobject.md))
  instead of importing its shapes.

- res:

  Resolution of the image in pixels per inch when `raster = TRUE`.

- ...:

  Passed to
  [`SVGMobject()`](https://adamrsophie.github.io/manimR/reference/SVGMobjectClass.md).

## Value

An
[`SVGMobject()`](https://adamrsophie.github.io/manimR/reference/SVGMobjectClass.md);
a
[`Group()`](https://adamrsophie.github.io/manimR/reference/GroupClass.md)
when the plot has raster images; an
[`ImageMobject()`](https://adamrsophie.github.io/manimR/reference/image_mobject.md)
when `raster = TRUE`.

## Details

- a `ggplot` object (ggplot2), a `grob` or `gTable`, or a recorded plot
  is drawn as it is;

- a function is called to draw base graphics, for example
  `as_mobject(function() hist(rnorm(100)))`.

The plot is drawn on a white or transparent background (`bg`), at
`width` x `height` inches; the mobject is then scaled to `height_units`
scene units.

Clipping is kept: shapes outside a clipped viewport (a ggplot panel,
say) are dropped and shapes that cross it are cut. Raster images, such
as a `rasterGrob()` or `geom_raster()`, become
[`ImageMobject()`](https://adamrsophie.github.io/manimR/reference/image_mobject.md)s;
the result is then a
[`Group()`](https://adamrsophie.github.io/manimR/reference/GroupClass.md)
of the vector parts and the images in drawing order. SVG features the
import cannot reproduce (masks, other filters) are named in a warning;
`raster = TRUE` then gives a faithful picture of the plot as a single
image.

## Examples

``` r
# R's svg() device needs the Cairo library (on macOS, XQuartz).
# \donttest{
p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
chart <- as_mobject(p)
# }
# \donttest{
if (nzchar(Sys.which("ffmpeg"))) {
  # A video in the media folder (by default in the session's temporary
  # directory); this needs ffmpeg.
  render(function(self) self$play(Create(chart)), quality = "l")
}
#> INFO Combining to Movie file.
#> INFO File ready at '/tmp/RtmpkCRVDy/media/videos/manimR/480p15/Scene.mp4'
#> INFO Rendered Scene
#> Played 1 animations
# }
```
