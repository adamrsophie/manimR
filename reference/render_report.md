# Report on a render

Every
[`render()`](https://adamrsophie.github.io/manimR/reference/render.md)
keeps a report of what ran: the renderer and where it runs, the output
format and size, the time each play took and whether it came from the
cache and why, the mobjects and points in the last frame, the ffmpeg and
encoder used for video, and the settings that had no effect.

## Usage

``` r
render_report(x)

write_render_report(x = render_report(), file, inputs = NULL)
```

## Arguments

- x:

  The value of
  [`render()`](https://adamrsophie.github.io/manimR/reference/render.md);
  leave it out for the latest render.

- file:

  Path of the JSON file to write.

- inputs:

  Optional named list of the inputs of the scene (data frames,
  parameters, file paths); each is recorded as a SHA-256 digest, not as
  data.

## Value

A `manim_render_report` list, printed as a summary, or `NULL` when there
is no report.

## Details

The report is also the movie's timeline. Each row of `plays` gives the
play's section, its first frame (`start_frame`, counting from 0), its
number of `frames`, and its `start` and `end` in seconds of the movie;
`sections` sums them by section. Plays that were skipped add no frames.
[`scene_frame()`](https://adamrsophie.github.io/manimR/reference/scene_frame.md)
at a time `t` shows frame `floor(t * frame_rate)` of the movie, which is
the frame a player shows at that time.

The report of the latest render is also kept for the session, and
`render_report()` with no argument returns it. That covers renders that
return nothing (`dry_run`, `format = "none"`) and renders that failed,
whose report has `status = "failed"` and the error message.

`write_render_report()` writes a report as JSON (this needs the jsonlite
package) together with the R and manimR versions, the platform, a
SHA-256 digest of the output file and digests of the given `inputs`, so
a render can be compared with a later one. It writes the report of a
failed render as well.

## Examples

``` r
# \donttest{
if (nzchar(Sys.which("ffmpeg"))) {
  out <- render(function(self) self$play(Create(Square())), quality = "l", media_dir = tempfile())
  render_report(out)
}
#> INFO Combining to Movie file.
#> INFO File ready at '/tmp/RtmpkCRVDy/file2769623ec02a/videos/manimR/480p15/Scene.mp4'
#> INFO Rendered Scene
#> Played 1 animations
#> <manimR render report>
#> Renderer: cairo (Cairo-style drawing through R graphics on the CPU)
#> Output:   mp4, 854x480 at 15 fps
#> Time:     0.25 s; 1 plays took 0.19 s
#> Plays:    1 new hash, rendered
#> Scene:    1 mobjects, 16 points in the last frame
#> Encoder:  libx264 (yuv420p) in mp4, ffmpeg version 8.0.1-3ubuntu2
# }
```
