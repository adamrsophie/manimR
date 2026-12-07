## Resubmission

This is a resubmission. In this version I have, following the review:

* Added references for the methods to the Description: the 'Manim' library
  that manimR ports, and the papers behind its graph layouts and convex
  hulls, with DOIs where they exist.
* Replaced every `\dontrun{}` with `\donttest{}`. Examples that need
  'ffmpeg', LaTeX with 'dvisvgm', or the 'typst' compiler run only when
  that program is found (a new exported function, `latex_available()`,
  checks for a working LaTeX); the font example uses a font found on the
  system.
* Replaced `cat()` with `message()` in every function that is not a print
  method: the command line helpers (`manim_cli()` and the `cfg` and `init`
  subcommands), `console$print()`, `error_console$print()` and
  `print_family()`.
* Removed default paths from the functions that write files: `cfg write`
  of `manim_cli()` writes only where the user says (`-l user`, `-l cwd`, or
  an explicit answer), `cfg export` and `init scene` need the folder or
  file to be given, and the user wide configuration file is
  `tools::R_user_dir("manimR", "config")/manim.cfg` instead of a file in
  the home directory.
* Stopped changing `.Random.seed` in the global environment. Seeded random
  colors (`RandomColorGenerator()`), seeded graph layouts and the start
  points of `StreamLines()` now draw from a generator of their own, so R's
  random stream is left untouched. The remaining uses of `globalenv()`
  only read it (as the parent of a new environment, or to stop a search),
  and `set.seed()` runs only when the user gives a `random_seed` to a
  scene.

Since the previous submission, this version also includes the new
features, bug fixes and speedups listed in NEWS.md (among them render
reports and timelines, offline lesson pages, storyboards, keyed objects
and step functions on axes). The new code follows the same rules: no
default output paths, messages instead of console output, and examples
that write only below `tempdir()`.

## Test environments

* local: macOS 27.2 (aarch64), R 4.6.0, `R CMD check --as-cran`
* GitHub Actions: ubuntu-latest (R devel, release and oldrel-1),
  windows-latest (R release) and macos-15-intel (R release)

## R CMD check results

Local `--as-cran` check: 0 errors | 0 warnings | 1 note

* This is a new submission.
* Possibly misspelled words in DESCRIPTION: Manim, Fruchterman, Reingold,
  Kamada, Kawai, Dobkin, Huhdanpaa and Quickhull. These are the name of
  the ported library, the surnames of the cited authors and the name of
  their algorithm, all spelled correctly.
* Installed size (INFO): 9.3 Mb, most of it the `R` directory. The package
  is pure R code ported from a large library; it has no compiled code and
  no data files.

## Notes for the reviewers

* manimR is a port to R of the Python library 'Manim Community' (MIT
  license), with smaller parts ported from 'NetworkX', 'earcut.hpp' and
  'isosurfaces'. The `Copyright` field points to `inst/COPYRIGHTS`, which
  names the copyright holders of the ported code and reproduces their
  license notices.
* Examples inside `\donttest{}` that need LaTeX with 'dvisvgm', the
  'typst' compiler or 'ffmpeg' first check that the program is available.
  Examples that open a window or a 'shiny' application run in interactive
  sessions only.
* No function writes to the working directory or the home filespace by
  default. The media folder, which holds rendered videos, images and the
  LaTeX cache of `MathTex()`, is a folder below `tempdir()` unless the user
  sets `media_dir` (for example `manim_config(media_dir = "media")`).
  `manim_cli()`, the command line front end that a user runs on a script
  from a shell (`Rscript -e "manimR::manim_cli()" render file.R`), renders
  into `tools::R_user_dir("manimR", "cache")` instead, because the temporary
  directory of that process is deleted when it ends. The tests that call it
  set the media folder or `R_USER_CACHE_DIR` to a directory below
  `tempdir()`.
* Tests that call external programs (LaTeX, 'dvisvgm', 'ffmpeg', 'typst') and
  the ten slowest tests are skipped on CRAN. The vignette chunks that call
  LaTeX or 'ffmpeg' are not evaluated on CRAN. `Code()` highlights with
  Python's 'Pygments' when Python with that module is found and with a
  built in highlighter otherwise; its tests pass both ways.
* Only the introduction is shipped as a vignette. The eleven longer articles
  render many scenes and are published on the package website, to keep the
  check time and the size of the package small.
