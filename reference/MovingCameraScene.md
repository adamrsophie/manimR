# MovingCameraScene

A [Scene](https://adamrsophie.github.io/manimR/reference/Scene.md) whose
camera is a
[MovingCameraClass](https://adamrsophie.github.io/manimR/reference/MovingCameraClass.md).
Animate `self$camera$frame` to pan and zoom.

## Value

An R6 class generator. A scene class inherits from it, and `$new()`
creates a scene.

## Examples

``` r
Zoom <- R6::R6Class("Zoom", inherit = MovingCameraScene, public = list(
  construct = function() {
    dot <- Dot(2 * RIGHT)
    self$add(Square(), dot)
    self$camera$frame$save_state()
    self$play(self$camera$frame$animate$scale(0.5)$move_to(dot))
    self$play(Restore(self$camera$frame))
  }))
# The last frame as a PNG file in the session's temporary directory.
render(Zoom, quality = "l", format = "png", media_dir = tempdir())
#> INFO File ready at '/tmp/RtmpkCRVDy/images/manimR/Zoom_manimR_v0.1.0.png'
#> INFO Rendered Zoom
#> Played 2 animations
# \donttest{
if (nzchar(Sys.which("ffmpeg"))) {
  # A video in the media folder (by default in the session's temporary
  # directory); this needs ffmpeg.
  render(Zoom, quality = "l")
}
#> INFO Combining to Movie file.
#> INFO File ready at '/tmp/RtmpkCRVDy/media/videos/manimR/480p15/Zoom.mp4'
#> INFO Rendered Zoom
#> Played 2 animations
# }
```
