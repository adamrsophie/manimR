# Whether LaTeX equations can be typeset

`latex_available()` is `TRUE` when `latex` and `dvisvgm` are installed
and compile the default template
([`tex_to_svg_file()`](https://adamrsophie.github.io/manimR/reference/tex_to_svg_file.md)).
[`MathTex()`](https://adamrsophie.github.io/manimR/reference/tex.md),
[`Tex()`](https://adamrsophie.github.io/manimR/reference/tex.md) and the
mobjects that use them, such as numbers with
[`DecimalNumber()`](https://adamrsophie.github.io/manimR/reference/DecimalNumberClass.md),
need it. The answer is kept for the session.

## Usage

``` r
latex_available()
```

## Value

`TRUE` or `FALSE`.

## Examples

``` r
# \donttest{
latex_available()
#> [1] TRUE
# }
```
