# Render one frame of a scene

`scene_frame()` renders the frame shown at time `t` (in seconds) of a
scene, without writing a video: plays that end before `t` step through
their frames without drawing them (so updaters reach the state a render
gives), and the play running at `t` is drawn at its last frame at or
before `t`, the frame a video shows then. It is a quick way to look at
any point of a scene while writing it;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) shows the
frame. `t = Inf` gives the last frame. The frame at time `t` is frame
`floor(t * frame_rate)` of the movie, as in the timeline of
[`render_report()`](https://adamrsophie.github.io/manimR/reference/render_report.md).

## Usage

``` r
scene_frame(scene, t = Inf, quality = "l", ..., file = NULL)

scene_frames(scene, t, quality = "l", ..., files = NULL)

storyboard(
  scene,
  t,
  file,
  ncol = min(length(t), 3),
  labels = names(t),
  quality = "l",
  ...
)

expect_snapshot_frame(scene, t = Inf, name = "frame", quality = "l", ...)
```

## Arguments

- scene:

  A [Scene](https://adamrsophie.github.io/manimR/reference/Scene.md)
  class, a construct function or a scene object, as
  [`render()`](https://adamrsophie.github.io/manimR/reference/render.md)
  takes.

- t:

  Time in seconds; for `scene_frames()` and `storyboard()`, one or more
  times, which may be named.

- quality:

  Quality flag or preset name.

- ...:

  Further
  [`manim_config()`](https://adamrsophie.github.io/manimR/reference/manim_config.md)
  settings.

- file, files:

  File (one per time for `files`) to write the frame to, ending in
  `.png`, `.pdf` or `.svg`.

- ncol:

  Number of columns of the storyboard.

- labels:

  Labels under the frames of the storyboard; by default the names of
  `t`, or the times.

- name:

  Snapshot name for `expect_snapshot_frame()`.

## Value

`scene_frame()` returns a `manim_frame_image`, a native raster;
`scene_frames()` a list of them, named as `t`; `storyboard()` `file`,
invisibly.

## Details

`scene_frames()` returns the frames at several times from one run of the
scene, so a scene with random parts shows one consistent run.

With `file` (`files` for `scene_frames()`), the frame is also written to
a file: a PNG of the frame, or a PDF or SVG in which the 2D camera draws
the scene again as vectors, for figures that scale. `storyboard()` draws
the frames at several times side by side, each with a label, into one
PDF, SVG or PNG file, again from one run. Vector output and storyboards
need the Cairo renderer; image mobjects stay images in them.

`expect_snapshot_frame()` is a testthat expectation for packages that
make scenes: it saves the frame as a PNG snapshot (see
[`testthat::expect_snapshot_file()`](https://testthat.r-lib.org/reference/expect_snapshot_file.html))
and fails when it changes.

## Examples

``` r
f <- scene_frame(function(self) self$play(Create(Circle()), run_time = 2), t = 1)
plot(f)

fs <- scene_frames(function(self) self$play(Create(Circle()), run_time = 2),
                   t = c(start = 0.5, end = 2))
pdf_file <- tempfile(fileext = ".pdf")
storyboard(function(self) self$play(Create(Circle()), run_time = 2), t = c(0.5, 1, 2), pdf_file)
```
