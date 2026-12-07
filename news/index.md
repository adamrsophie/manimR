# Changelog

## manimR 0.1.0

- First release: a native R port of Manim Community 0.22 (the Cairo
  style renderer), covering every public name and class method of
  `from manim import *` (checked by
  `tests/testthat/test-api-coverage.R`). Every upstream class has an R6
  generator `FooClass`, including the ones upstream defines only to
  preset arguments.
- Output follows Manim 0.22’s render sessions: `format` is `"auto"`,
  `"mp4"`, `"mov"`, `"webm"`, `"gif"`, `"png"` (last frame),
  `"png-sequence"` or `"none"`, with `dry_run`, directory templates
  ([`get_dir()`](https://adamrsophie.github.io/manimR/reference/get_dir.md)),
  `manim.cfg` files
  ([`digest_config_file()`](https://adamrsophie.github.io/manimR/reference/digest_config_file.md)),
  encoder settings and per scene log files. Partial movie files are
  cached by a hash of each play, and sections, sound and subtitles are
  written as upstream.
- [`Tex()`](https://adamrsophie.github.io/manimR/reference/tex.md) and
  [`MathTex()`](https://adamrsophie.github.io/manimR/reference/tex.md)
  through LaTeX and dvisvgm,
  [`Typst()`](https://adamrsophie.github.io/manimR/reference/typst.md)
  and
  [`MathTypst()`](https://adamrsophie.github.io/manimR/reference/typst.md)
  through the typst compiler,
  [`Text()`](https://adamrsophie.github.io/manimR/reference/TextClass.md)
  and
  [`MarkupText()`](https://adamrsophie.github.io/manimR/reference/MarkupText.md)
  through system fonts, and
  [`Code()`](https://adamrsophie.github.io/manimR/reference/CodeClass.md)
  highlighted with Pygments when Python has it.
- The command line
  ([`manim_cli()`](https://adamrsophie.github.io/manimR/reference/manim_cli.md))
  takes `manim render`’s options and the `checkhealth`, `cfg`, `init`,
  `plugins` and `cache clear` subcommands.
- RStudio addins (including rendering as a background job), a `manim`
  knitr engine for R Markdown and Quarto, printing of
  [`render()`](https://adamrsophie.github.io/manimR/reference/render.md)
  results in documents, Shiny output functions
  ([`manimOutput()`](https://adamrsophie.github.io/manimR/reference/manimOutput.md),
  [`renderManim()`](https://adamrsophie.github.io/manimR/reference/manimOutput.md))
  and an interactive Shiny window for scenes.
- [`as_mobject()`](https://adamrsophie.github.io/manimR/reference/as_mobject.md)
  turns ggplot2, grid and base graphics into mobjects,
  [`scene_frame()`](https://adamrsophie.github.io/manimR/reference/scene_frame.md)
  renders one frame of a scene,
  [`expect_snapshot_frame()`](https://adamrsophie.github.io/manimR/reference/scene_frame.md)
  tests frames with testthat, and `GraphClass$from_igraph()` imports
  igraph graphs.
- The mobject classes of upstream’s OpenGL renderer
  ([`OpenGLCircle()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md),
  [`OpenGLVGroup()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md),
  [`OpenGLSurface()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  and the rest) build on their Cairo counterparts, so code written for
  that renderer runs unchanged;
  [`OpenGLSurfaceMesh()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  and
  [`OpenGLTexturedSurface()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  are ported to grid. They also have the methods and argument names of
  upstream’s OpenGL classes, including the CPU side of its GPU pipeline:
  shader data, triangulation, uniforms and
  [`ShaderWrapper()`](https://adamrsophie.github.io/manimR/reference/ShaderWrapper.md),
  with upstream’s GLSL files. The CPU side of upstream’s OpenGL renderer
  is ported too: the camera
  ([`OpenGLCamera()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md)),
  trees of 3D objects and meshes
  ([`Object3D()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md),
  [`Mesh()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md)),
  [`Shader()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md),
  [`triangulate_mobject()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md)
  and
  [`build_matrix_lists()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md).
  A scene draws meshes whose shader is one of upstream’s default,
  manim_coords, vertex_colors or test folders in software, and runs the
  vertex and fragment shaders of other meshes (and
  [`FullScreenQuad()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md))
  in a GLSL interpreter, structs, geometry shaders and `sampler2D`
  textures of the software context included (`texture()`,
  `textureLod()`, `texelFetch()`, `textureSize()`); other sampler types
  and units with no texture read (0, 0, 0, 1), as a GPU’s default
  texture, since upstream binds only 2D textures. Textures that the
  renderer makes from images are clamped and sampled at the nearest
  texel, as upstream’s.
  [`OpenGLRenderer()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md)
  renders scenes (also with `manim_config(renderer = "opengl")`) through
  a software context
  ([`OpenGLSoftwareContext()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md))
  whose framebuffers are ragg devices, the
  [`render_opengl_vectorized_mobject_fill()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md)
  and `_stroke()` functions draw upstream’s projection shaders by their
  GLSL rules, and
  [`Window()`](https://adamrsophie.github.io/manimR/reference/opengl_renderer.md)
  shows a live preview in an R graphics device. Where the device reports
  no mouse or key events (as on macOS), the window opens in the browser
  through httpuv and reports pyglet’s events, wheel and key releases
  included. Surface normals are computed in single precision as on the
  GPU, so a sphere’s pole takes the shader’s fallback normal where
  upstream’s does. Stroke points pass through single precision as they
  do on the GPU, so points a rounding error apart (at a sphere’s pole)
  join as on the GPU, and each fragment blends into the 8 bit
  framebuffer in turn, rounded as a GPU rounds. Frames match the GPU’s
  within 1 of 255 for most of the test scenes. Where an OpenGL class
  differs from its Cairo counterpart, it follows upstream’s OpenGL
  class:
  [`OpenGLArrow()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  is a filled shape,
  [`OpenGLLine()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  applies `buff` twice, arcs are made of quadratic pieces, `add_tip()`
  adds an
  [`OpenGLArrowTip()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md),
  [`OpenGLSurface()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  counts `resolution` in grid points, and
  [`OpenGLArc()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md),
  [`OpenGLCircle()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md),
  [`OpenGLRectangle()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md),
  [`OpenGLImageMobject()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  and others take upstream’s arguments in upstream’s order, and
  [`OpenGLImageMobject()`](https://adamrsophie.github.io/manimR/reference/opengl_mobjects.md)
  upscales an image array with Pillow’s resampling filters as upstream
  does. Shapes built under `manim_config(renderer = "opengl")` follow
  upstream’s OpenGL constructions: a line is one straight quadratic, a
  cubic (from an SVG path, `add_cubic_bezier_curve_to()` or
  `make_smooth()`) is two quadratics,
  [`MathTex()`](https://adamrsophie.github.io/manimR/reference/tex.md)
  and
  [`Typst()`](https://adamrsophie.github.io/manimR/reference/typst.md)
  split sharp curves and drop null ones,
  [`ThreeDAxes()`](https://adamrsophie.github.io/manimR/reference/coordinate_systems.md)
  adds no shaded pieces, group bounds use the quadratic curves, and an
  empty group keeps track of its shifts. Under that renderer a partial
  curve keeps its number of curves, and copies added to align groups in
  a transform stay visible when opaque, as in upstream’s OpenGL
  mobjects. Mobjects of the classes upstream converts to OpenGL classes
  under that renderer (all but a bare
  [`VMobject()`](https://adamrsophie.github.io/manimR/reference/VMobjectClass.md)
  or
  [`Mobject()`](https://adamrsophie.github.io/manimR/reference/MobjectClass.md),
  `StreamLine`, images and user classes made directly on `VMobjectClass`
  or `MobjectClass`) also get the methods of upstream’s OpenGL classes.
  Their quadratic curves are stored raised to cubics, so `$points` and
  the point getters give 4 points per curve where upstream gives 3.
- Helpers of `manim.utils` outside `from manim import *` are exported
  too: the matrices of `manim.utils.opengl`
  ([`orthographic_projection_matrix()`](https://adamrsophie.github.io/manimR/reference/opengl_matrices.md),
  [`view_matrix()`](https://adamrsophie.github.io/manimR/reference/opengl_matrices.md)
  and the rest),
  [`rotation_matrix_transpose()`](https://adamrsophie.github.io/manimR/reference/space_ops.md),
  [`rotation_matrix_from_quaternion()`](https://adamrsophie.github.io/manimR/reference/space_ops.md),
  [`normalize_along_axis()`](https://adamrsophie.github.io/manimR/reference/space_ops.md),
  [`resize_array()`](https://adamrsophie.github.io/manimR/reference/list_helpers.md),
  [`resize_preserving_order()`](https://adamrsophie.github.io/manimR/reference/list_helpers.md),
  [`resize_with_interpolation()`](https://adamrsophie.github.io/manimR/reference/list_helpers.md),
  [`batch_by_property()`](https://adamrsophie.github.io/manimR/reference/list_helpers.md),
  [`uniq_chain()`](https://adamrsophie.github.io/manimR/reference/list_helpers.md),
  [`get_smooth_closed_cubic_bezier_handle_points()`](https://adamrsophie.github.io/manimR/reference/get_smooth_cubic_bezier_handle_points.md),
  [`get_smooth_open_cubic_bezier_handle_points()`](https://adamrsophie.github.io/manimR/reference/get_smooth_cubic_bezier_handle_points.md),
  [`get_quadratic_approximation_of_cubic()`](https://adamrsophie.github.io/manimR/reference/get_quadratic_approximation_of_cubic.md),
  [`remove_invisible_chars()`](https://adamrsophie.github.io/manimR/reference/remove_invisible_chars.md)
  and
  [`convert_audio()`](https://adamrsophie.github.io/manimR/reference/path_helpers.md).
- [`ImplicitFunction()`](https://adamrsophie.github.io/manimR/reference/function_graphs.md)
  traces its curve with a port of the adaptive quadtree of the
  isosurfaces package, and
  [`ConvexHull()`](https://adamrsophie.github.io/manimR/reference/geometry.md)
  and
  [`ConvexHull3D()`](https://adamrsophie.github.io/manimR/reference/polyhedra.md)
  use a port of upstream’s QuickHull, so both give upstream’s curve
  points and hull faces.
- Each render keeps a report,
  [`render_report()`](https://adamrsophie.github.io/manimR/reference/render_report.md):
  the renderer, the output format and size, the time and cache decision
  of each play, the movie’s timeline (the first frame, frame count,
  start and end of each play and section), the mobjects in the last
  frame and the encoder used.
  [`write_render_report()`](https://adamrsophie.github.io/manimR/reference/render_report.md)
  writes it as JSON with digests of the output and of named inputs, and
  `render(progress = )` calls a function after each play.
- `render(workers = n)` draws the plays of a video in `n` forked
  processes on Linux and macOS, and `max_inflight_encoders` keeps
  several video segments encoding in the background while the next play
  renders.
- [`write_lesson()`](https://adamrsophie.github.io/manimR/reference/write_lesson.md)
  writes a folder that plays a rendered movie in any browser without R
  or a network, with its sections as chapters, its subcaptions as
  captions and a transcript whose lines jump to their time.
- [`scene_frames()`](https://adamrsophie.github.io/manimR/reference/scene_frame.md)
  captures frames at several times from one run of a scene,
  [`storyboard()`](https://adamrsophie.github.io/manimR/reference/scene_frame.md)
  draws them side by side into one PDF, SVG or PNG file, and
  `scene_frame(file = )` writes a frame as PNG or as vector PDF or SVG.
- [`keyed_mobjects()`](https://adamrsophie.github.io/manimR/reference/keyed_mobjects.md)
  makes one mobject per row of a data frame, keyed by a column, and
  [`update_keyed()`](https://adamrsophie.github.io/manimR/reference/keyed_mobjects.md)
  animates it to new data: kept keys keep their objects, new keys fade
  in and departing keys fade out.
  [`keyed_points()`](https://adamrsophie.github.io/manimR/reference/keyed_mobjects.md)
  does the same for a point cloud.
- `Axes` has `plot_step()` for step functions such as an empirical
  distribution or a survival curve, `plot_band()` for the region between
  two curves, such as a confidence band, and `plot_intervals()` for
  intervals with caps and estimates, as in a forest plot.
- [`as_mobject()`](https://adamrsophie.github.io/manimR/reference/as_mobject.md)
  keeps clipping and raster images of a plot, or draws the whole plot as
  one image with `raster = TRUE`;
  [`SVGMobject()`](https://adamrsophie.github.io/manimR/reference/SVGMobjectClass.md)
  can keep clip paths and images (`clip_paths`, `keep_images`) and lists
  what it could not draw in `$unsupported`.
- Shiny’s
  [`renderManim()`](https://adamrsophie.github.io/manimR/reference/manimOutput.md)
  can render in a background R process (`async = TRUE`), show a progress
  bar (`progress = TRUE`), and gives each session its own media
  directory.
- [`latex_available()`](https://adamrsophie.github.io/manimR/reference/latex_available.md)
  tells whether LaTeX equations can be typeset.
- The website has articles on mobjects, animations, updaters, text and
  math, graphing, colors and images, cameras and 3D, rendering, RStudio,
  knitr and Shiny, utilities, and coming from Python’s manim, and a
  Kaplan-Meier walkthrough built from a
  [`survival::survfit()`](https://rdrr.io/pkg/survival/man/survfit.html)
  result.
