# Mobjects keyed by data

`keyed_mobjects()` makes one mobject per row of a data frame and keeps
them in a
[`VDict()`](https://adamrsophie.github.io/manimR/reference/VDictClass.md)
under the values of a key column. `update_keyed()` animates the group to
new data: a key in both tables keeps its object, which transforms into
the mobject made from its new row; a new key fades in and a key that is
gone fades out. After the animation the group holds the keys of the new
data, in its row order, which is also the drawing order.

## Usage

``` r
keyed_mobjects(data, key, make)

update_keyed(group, data, make = NULL, color = NULL, ...)

keyed_points(data, key, x, y, axes = NULL, color = WHITE, size = 8)
```

## Arguments

- data:

  A data frame.

- key:

  Name of the column that identifies each row.

- make:

  A function of one row (a one-row data frame) that returns a VMobject.

- group:

  A group made by `keyed_mobjects()` or `keyed_points()`.

- color:

  Colors of the points, one or one per row. In `update_keyed()`, `NULL`
  keeps the color of each kept point and gives new points the group's
  color.

- ...:

  Arguments passed to the animation, for example `run_time`, `rate_func`
  or `lag_ratio`.

- x, y:

  Names of the columns with the coordinates of the points.

- axes:

  Optional axes (such as
  [`Axes()`](https://adamrsophie.github.io/manimR/reference/coordinate_systems.md))
  whose `c2p()` maps the coordinates to the scene; without it they are
  scene coordinates.

- size:

  Drawn size of each point (the `stroke_width` of a
  [`PMobject()`](https://adamrsophie.github.io/manimR/reference/point_cloud.md)).

## Value

`keyed_mobjects()` returns a
[`VDict()`](https://adamrsophie.github.io/manimR/reference/VDictClass.md),
`keyed_points()` a `KeyedPoints` point cloud, and `update_keyed()` an
animation to pass to a scene's `play()`.

## Details

Objects keep their identity: a reference to a key's mobject taken before
the update still points to the object on screen after it, with its
updaters. Keys may not be missing or repeated; such data is rejected
before anything changes. A data frame with no rows empties the group.

Each row of `keyed_mobjects()` is a mobject of its own, which costs time
to make, copy and draw. For hundreds of rows drawn as points, use
`keyed_points()`: one
[`PMobject()`](https://adamrsophie.github.io/manimR/reference/point_cloud.md)
with a point per row, which `update_keyed()` moves, fades in and fades
out by key in the same way.

## Examples

``` r
ax <- Axes(x_range = c(0, 4), y_range = c(0, 4))
before <- data.frame(id = c("a", "b", "c"), x = 1:3, y = c(1, 3, 2))
after <- data.frame(id = c("c", "a", "d"), x = c(3, 1, 2), y = c(3, 2, 1))
dot <- function(r) Dot(ax$c2p(r$x, r$y))
dots <- keyed_mobjects(before, "id", dot)
a <- dots[["a"]]
anim <- update_keyed(dots, after)
S <- manim_scene(function(self) {
  self$add(ax, dots)
  self$play(anim)
})

cloud <- keyed_points(before, "id", "x", "y", axes = ax, color = BLUE)
anim2 <- update_keyed(cloud, after)
```
