# Write a lesson page for a rendered movie

`write_lesson()` writes a folder with the movie, its captions as WebVTT,
its sections as WebVTT chapters, and an `index.html` page that plays the
movie. The page has a button for each chapter, captions, a transcript
whose lines jump to their time, and an option to pause at the end of
each chapter. It needs no R, no network and no JavaScript library, so
the folder can be copied to any computer and opened in a browser. The
movie starts paused. Keys: `n` and `p` go to the next and previous
chapter; the movie's own controls handle the rest.

## Usage

``` r
write_lesson(x, dir, title = NULL, transcript = NULL)
```

## Arguments

- x:

  The value of
  [`render()`](https://adamrsophie.github.io/manimR/reference/render.md)
  for a movie (mp4, webm or mov).

- dir:

  Folder to write; it is created if needed.

- title:

  Title of the page; by default the movie's file name.

- transcript:

  Optional transcript, a character vector of paragraphs, shown instead
  of the captions.

## Value

`dir`, invisibly.

## Details

Chapters are the sections of the scene (see `next_section()`), placed at
their first frame from the timeline of
[`render_report()`](https://adamrsophie.github.io/manimR/reference/render_report.md).
Captions are the scene's subcaptions (see `add_subcaption()`).

## Examples

``` r
# \donttest{
if (nzchar(Sys.which("ffmpeg"))) {
  out <- render(function(self) {
    self$add_subcaption("A square", duration = 1)
    self$play(Create(Square()))
    self$next_section("Circle")
    self$add_subcaption("Now a circle", duration = 1)
    self$play(Create(Circle()))
  }, quality = "l", media_dir = tempfile())
  write_lesson(out, file.path(tempdir(), "lesson"))
}
#> INFO Combining to Movie file.
#> INFO File ready at '/tmp/RtmpkCRVDy/file27698733cfd/videos/manimR/480p15/Scene.mp4'
#> INFO Rendered Scene
#> Played 2 animations
# }
```
