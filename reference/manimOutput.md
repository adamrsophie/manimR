# Show scenes in Shiny apps

`manimOutput()` and `renderManim()` are a Shiny output pair, like
`plotOutput()` and `renderPlot()`: the expression of `renderManim()`
returns a
[Scene](https://adamrsophie.github.io/manimR/reference/Scene.md) class,
a construct function (as
[`render()`](https://adamrsophie.github.io/manimR/reference/render.md)
takes) or the path of a rendered file, and the output shows the video
(or image). The expression is reactive, so a scene built from inputs
renders again when they change. Unless `media_dir` is given, each output
of each session renders into its own temporary media directory, so
concurrent renders of scenes with the same name never write to the same
files; renders of one output reuse its partial movie cache. Each output
of each session is shown its own copy of the file, served from a folder;
both folders are removed when the session ends.

## Usage

``` r
manimOutput(outputId, width = "100%")

renderManim(
  expr,
  env = parent.frame(),
  quoted = FALSE,
  ...,
  async = FALSE,
  progress = FALSE
)
```

## Arguments

- outputId:

  Output name.

- width:

  CSS width of the player.

- expr:

  An expression returning a scene or a file path.

- env, quoted:

  The environment of `expr`, and whether it is quoted.

- ...:

  [`render()`](https://adamrsophie.github.io/manimR/reference/render.md)
  arguments for the scene, such as `quality = "l"` (the default) or
  `format = "gif"`.

- async:

  Whether to render in a background R process, so the app keeps serving
  other sessions meanwhile (the session that asked waits for the result,
  as for any Shiny output). Needs the promises and future packages and a
  parallel future plan, such as `future::plan(future::multisession)`;
  the scene and the objects it refers to are copied to that process.

- progress:

  Whether to show a Shiny progress bar that names each play as it
  finishes (not with `async = TRUE`, whose render runs in another
  process).

## Value

`manimOutput()` returns UI; `renderManim()` a render function.

## Examples

``` r
if (FALSE) { # interactive() && requireNamespace("shiny", quietly = TRUE)
ui <- shiny::fluidPage(
  shiny::sliderInput("n", "Sides", 3, 10, 5),
  manimOutput("scene")
)
server <- function(input, output) {
  output$scene <- renderManim({
    n <- input$n
    function(self) self$play(Create(RegularPolygon(n = n)))
  })
}
shiny::shinyApp(ui, server)
}
```
