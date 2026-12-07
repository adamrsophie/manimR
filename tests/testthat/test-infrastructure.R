test_that("config, manim_frame and tempconfig mirror upstream", {
  expect_equal(config$frame_height, cfg("frame_height"))
  # Fixed at load time from 1920 x 1080 pixels, as upstream.
  expect_equal(config$frame_width, 8 * 16 / 9)
  expect_equal(config$aspect_ratio, cfg("pixel_width") / cfg("pixel_height"))
  expect_equal(config$top, config$frame_y_radius * UP)
  expect_equal(tempconfig(list(frame_height = 100, not_a_setting = 1), config$frame_height), 100)
  expect_equal(config$frame_height, 8)
  tempconfig(list(), {
    config$frame_width <- 20
    expect_equal(config$frame_width, 20)
    expect_equal(CameraClass$new()$frame_width, 20)
  })
  expect_equal(cfg("frame_width"), 8 * 16 / 9)
  expect_error(config$top <- 1, "derived")
  expect_equal(manim_frame$right_side, config$frame_x_radius * RIGHT)
  expect_equal(manim_frame$UL, UL)
  expect_error(manim_frame$frame_height <- 3, "read only")
  expect_error(manim_frame$nope, "no entry")
  expect_true("frame_height" %in% names(config))
})

test_that("qualities follow upstream presets", {
  expect_equal(names(QUALITIES), c("fourk_quality", "production_quality", "high_quality", "medium_quality",
                                   "low_quality", "example_quality"))
  expect_equal(DEFAULT_QUALITY, "high_quality")
  tempconfig(list(), {
    manim_config(quality = "example_quality")
    expect_equal(c(cfg("pixel_width"), cfg("frame_rate")), c(854, 30))
    manim_config(quality = "m")
    expect_equal(cfg("pixel_height"), 720)
    expect_error(manim_config(quality = "z"), "Unknown quality")
    manim_config(renderer = RendererType$OPENGL)
    devices <- grDevices::dev.list()
    expect_s3_class(Scene$new()$renderer, "OpenGLRenderer")
    expect_identical(grDevices::dev.list(), devices)
    expect_s3_class(ThreeDScene$new()$renderer, "CairoRenderer")
    expect_error(manim_config(renderer = "vulkan"), "Unknown renderer")
  })
})

test_that("logger follows verbosity", {
  tempconfig(list(verbosity = "WARNING"), {
    expect_silent(logger$info("hidden"))
    expect_message(logger$warning("shown %d", 1L), "WARNING shown 1")
  })
  expect_message(logger$info("visible"), "INFO visible")
  expect_message(console$print("hello"), "hello")
  expect_true(cli_ctx_settings$align_sections)
  expect_match(EPILOG, "Manim Community")
  expect_equal(c(SHIFT_VALUE, CTRL_VALUE, START_X, START_Y), c(65505, 65507, 30, 20))
})

test_that("a scene renders through its Manager", {
  sc <- Scene$new(skip_animations = TRUE)
  m <- Manager(sc)
  expect_identical(sc$manager, m)
  expect_identical(sc$get_manager(), m)
  expect_error(Manager(sc), "already attached")
  sc$add(Square())
  sc$play(FadeIn(Circle()), run_time = 0.2, subcaption = "hi", subcaption_offset = 0.1)
  expect_equal(m$num_plays, 1)
  expect_equal(m$time, sc$renderer$time)
  expect_equal(sc$renderer$file_writer$subcaptions[[1]][c("start", "end")], list(start = 0.1, end = 0.3),
               tolerance = 1e-9)
  expect_s3_class(sc$renderer, "CairoRenderer")
  expect_true(inherits(Scene$new()$renderer, "CairoRenderer"))
})

test_that("Section objects follow upstream", {
  s <- Section(DefaultSectionType$NORMAL, NULL, "intro", FALSE)
  expect_true(s$is_empty())
  s$partial_movie_files[1] <- list(NULL)
  expect_false(s$is_empty())
  expect_length(s$get_clean_partial_movie_files(), 0)
  expect_error(s$get_dict("."), "does not have a video")
  expect_output(print(s), "<Section 'intro' stored in 'None'>")
  v <- Section("default.normal", "S_0000_a.mp4", "a", FALSE)
  d <- v$get_dict(".", metadata = list(width = 10L))
  expect_equal(d, list(name = "a", type = "default.normal", video = "S_0000_a.mp4", width = 10L))
})

test_that("OpenGL point clouds match upstream", {
  skip_if_not_installed("jsonlite")
  o <- jsonlite::fromJSON(test_path("fixtures", "opengl_point_cloud_oracle.json"), simplifyVector = TRUE)
  d <- DotCloud()
  expect_equal(nrow(d$points), o$dotcloud_n)
  expect_equal(unname(d$points[1:5, ]), o$dotcloud_first, tolerance = 1e-6)
  expect_equal(unname(d$points[nrow(d$points) - 2:0, ]), o$dotcloud_last, tolerance = 1e-6)
  expect_equal(d$point_radius, o$dotcloud_point_radius)
  expect_equal(d$rgbas, o$dotcloud_rgbas, tolerance = 1e-9)
  d2 <- DotCloud(radius = 0.5, density = 4)
  expect_equal(unname(d2$points), o$dotcloud2, tolerance = 1e-6)
  t <- TrueDot(center = RIGHT)
  expect_equal(unname(t$points), o$truedot_points, tolerance = 1e-6)
  expect_equal(t$radius, o$truedot_radius)
  p <- OpenGLPMPoint(location = UP)
  expect_equal(unname(p$points), o$pmpoint)
  expect_equal(c(p$stroke_width, p$point_radius), c(o$pmpoint_sw, o$pmpoint_pr))
  q <- OpenGLPMobject()
  q$add_points(rbind(c(0, 0, 0), c(1, 1, 0)), color = RED)
  expect_equal(q$points, o$pm_points)
  expect_equal(q$rgbas, o$pm_rgbas, tolerance = 1e-9)
  g <- OpenGLPGroup(OpenGLPMPoint(), OpenGLPMPoint(location = RIGHT))
  expect_length(g$submobjects, o$group_n)
  expect_error(OpenGLPGroup(Square()), "OpenGLPMobject")
  d$make_3d()
  expect_equal(c(d$gloss, d$shadow), c(0.5, 0.2))
  img <- render_mobject_image(OpenGLPMPoint(stroke_width = 40), pixel_width = 80, pixel_height = 45)
  img <- native_raster_to_array(img)
  expect_true(any(img[, , 1] > 200 & img[, , 3] < 50))
})

test_that("background colored displayer multiplies coverage by the image", {
  cam <- CameraClass$new(pixel_width = 32, pixel_height = 18)
  bg <- array(0, c(18, 32, 3))
  bg[, , 1] <- 1
  sq <- Square(side_length = 4)$set_fill(WHITE, 1)
  sq$color_using_background_image(bg)
  disp <- BackgroundColoredVMobjectDisplayer(cam)
  out <- disp$display(sq)
  expect_equal(dim(out), c(18, 32, 4))
  expect_equal(max(out[, , 1]), 255)
  expect_equal(max(out[, , 2]), 0)
  expect_equal(out[1, 1, 1], 0)
  big <- disp$resize_background_array(array(255, c(4, 4, 4)), 8, 6, "RGB")
  expect_equal(dim(big), c(6, 8, 3))
})

test_that("plugins are listed", {
  expect_type(get_plugins(), "list")
  expect_message(list_plugins(), "Plugins:")
})

test_that("gain_to_background lowers earlier sounds", {
  skip_if_not(nzchar(Sys.which("ffmpeg")) && nzchar(Sys.which("ffprobe")))
  skip_on_cran()
  dir <- withr_tempdir()
  make <- function(name, src) {
    f <- file.path(dir, name)
    system2(Sys.which("ffmpeg"), c("-y", "-loglevel", "error", "-f", "lavfi", "-i", shQuote(src), shQuote(f)))
    f
  }
  bed <- make("bed.wav", "sine=frequency=220:duration=1")
  # A silent sound, so only the lowered bed is measured while it plays.
  ping <- make("ping.wav", "anullsrc=r=44100:cl=mono:d=0.3")
  level <- function(gtb) {
    out <- render(function(self) {
      self$add_sound(bed)
      self$add_sound(ping, time_offset = 0.5, gain_to_background = gtb)
      self$wait(1)
    }, quality = "l", media_dir = file.path(dir, as.character(gtb)))
    # Mean volume between 0.55 s and 0.75 s, while the second sound plays.
    rep <- system2(Sys.which("ffmpeg"), c("-hide_banner", "-ss", "0.55", "-t", "0.2", "-i", shQuote(out),
                                          "-af", "volumedetect", "-f", "null", "-"),
                   stdout = TRUE, stderr = TRUE)
    as.numeric(sub(".*mean_volume: ([-0-9.]+) dB.*", "\\1", grep("mean_volume", rep, value = TRUE)))
  }
  expect_equal(level(-20) - level(0), -20, tolerance = 0.1)
})

test_that("a cached play leaves the scene as a fresh render does", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  dir <- withr_tempdir()
  seen <- new.env()
  construct <- function(self) {
    tracker <- ValueTracker(1)
    tracker$add_updater(function(m, dt) m$increment_value(m$get_value() * dt))
    self$add(tracker)
    self$wait(1)
    seen$value <- c(seen$value, tracker$get_value())
    seen$time <- c(seen$time, self$renderer$time)
  }
  tempconfig(list(frame_rate = 10), {
    render(construct, quality = "l", media_dir = dir, scene_name = "Replayed", frame_rate = 10)
    expect_message(render(construct, quality = "l", media_dir = dir, scene_name = "Replayed", frame_rate = 10),
                   "Using cached data")
  })
  expect_length(seen$value, 2)
  expect_equal(seen$value[2], seen$value[1])
  expect_equal(seen$time[2], seen$time[1])
})

test_that("partial movie files are cached by play hash", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  dir <- withr_tempdir()
  make <- function(col) function(self) {
    self$play(Create(Square(color = col)), run_time = 0.2)
    self$wait(0.2)
  }
  out1 <- render(make(BLUE), quality = "l", media_dir = dir, scene_name = "Cached")
  pdir <- file.path(dirname(out1), "partial_movie_files", "Cached")
  first <- list.files(pdir, pattern = "\\.mp4$")
  expect_length(first, 2)
  expect_message(out2 <- render(make(BLUE), quality = "l", media_dir = dir, scene_name = "Cached"),
                 "Using cached data")
  expect_setequal(list.files(pdir, pattern = "\\.mp4$"), first)
  expect_equal(get_video_metadata(out2)$nb_frames, get_video_metadata(out1)$nb_frames)
  render(make(RED), quality = "l", media_dir = dir, scene_name = "Cached")
  expect_length(list.files(pdir, pattern = "\\.mp4$"), 4)
  render(make(RED), quality = "l", media_dir = dir, scene_name = "Cached", disable_caching = TRUE)
  expect_true(all(c("uncached_00000.mp4", "uncached_00001.mp4") %in% list.files(pdir)))
  tempconfig(list(max_files_cached = 2), render(make(GREEN), quality = "l", media_dir = dir, scene_name = "Cached"))
  expect_lte(length(list.files(pdir, pattern = "\\.mp4$")), 2)
  render(make(GREEN), quality = "l", media_dir = dir, scene_name = "Cached", flush_cache = TRUE)
  expect_length(list.files(pdir, pattern = "\\.mp4$"), 2)
  # The cache stays in the media directory when output_file points elsewhere.
  out_dir <- file.path(dir, "elsewhere")
  out3 <- render(make(BLUE), quality = "l", media_dir = dir, scene_name = "Cached",
                 output_file = file.path(out_dir, "movie.mp4"))
  expect_true(file.exists(out3))
  expect_identical(list.files(out_dir), "movie.mp4")
})

test_that("play hashes follow the state that is drawn", {
  sc <- Scene$new(skip_animations = TRUE)
  h <- function(mobs, anims) get_hash_from_play_call(sc, sc$camera, anims, mobs)
  sq <- Square()
  a <- h(list(sq), list(FadeIn(sq)))
  # The same structure (one square, animated and on screen) hashes the same.
  sq2 <- Square()
  expect_identical(a, h(list(sq2), list(FadeIn(sq2))))
  expect_false(identical(a, h(list(Square()$shift(RIGHT)), list(FadeIn(Square())))))
  expect_false(identical(a, h(list(sq), list(FadeIn(sq, run_time = 2)))))
  expect_false(identical(h(list(sq), list(FadeIn(sq, rate_func = squish_rate_func(smooth_rate, 0, 0.5)))),
                         h(list(sq), list(FadeIn(sq, rate_func = squish_rate_func(smooth_rate, 0, 0.6))))))
})

test_that("the camera's pixel array follows upstream", {
  cam <- CameraClass$new(pixel_width = 64, pixel_height = 36)
  cam$capture_mobject(Square(side_length = 4)$set_fill(RED, 1))
  expect_equal(cam$pixel_array[18, 32, ], c(252, 98, 85, 255))
  expect_equal(cam$pixel_array[1, 1, ], c(0, 0, 0, 255))
  expect_equal(cam$points_to_pixel_coords(NULL, rbind(c(0, 0, 0), c(-cam$frame_width / 2, 4, 0))),
               rbind(c(32, 18), c(0, 0)))
  expect_equal(nrow(cam$get_thickening_nudges(4)), 16)
  expect_equal(range(cam$get_thickening_nudges(4)), c(-1, 2))
  expect_s3_class(cam$get_image(), "raster")
  expect_false(cam$is_in_frame(Circle()$shift(RIGHT * 20)))
  expect_true(cam$is_in_frame(Circle()))
  cam$set_background_from_func(function(p) c(1, 0, 0, 1))
  cam$reset()
  expect_equal(cam$pixel_array[5, 5, ], c(255, 0, 0, 255))
  over <- cam$overlay_rgba_array(array(c(0, 0, 0, 255), c(1, 1, 4)), array(c(255, 255, 255, 128), c(1, 1, 4)))
  expect_equal(over[1, 1, ], c(128, 128, 128, 255))
  expect_equal(cam$adjusted_thickness(3), 1 + 2 * (cfg("pixel_height") + cfg("pixel_width")) / 100)
})

test_that("Scene helpers and interaction handlers follow upstream", {
  sc <- ThreeDScene$new(skip_animations = TRUE)
  sc$remember_camera_state()
  th <- sc$camera$get_theta()
  sc$on_mouse_drag(ORIGIN, c(0.1, 0.2, 0), buttons = 1)
  expect_equal(sc$camera$get_theta(), th - 0.1)
  sc$on_mouse_scroll(ORIGIN, c(0, 1, 0))
  expect_false(isTRUE(all.equal(sc$camera$get_zoom(), 1)))
  sc$on_key_press(utf8ToInt("r"))
  expect_equal(sc$camera$get_theta(), th)
  expect_equal(sc$camera$get_zoom(), 1)
  hit <- FALSE
  sc$set_key_function("k", function() hit <<- TRUE)
  sc$on_key_press("k")
  expect_true(hit)
  sc$on_key_press("q")
  expect_true(sc$quit_interaction)
  expect_false(suppressMessages(sc$check_interactive_embed_is_valid()))
  expect_equal(sc$get_attrs("quit_interaction"), list(TRUE))
  sc2 <- Scene$new()
  expect_equal(sc2$get_time_progression(0.2), c(0, 1 / 60, 2 / 60, 3 / 60, 4 / 60, 5 / 60, 6 / 60, 7 / 60, 8 / 60, 9 / 60, 10 / 60, 11 / 60))
  sc2$on_mouse_motion(c(1, 1, 0), c(0.5, 0, 0))
  expect_equal(sc2$mouse_point$get_center(), c(1, 1, 0))
  sc2$pressed_keys <- SHIFT_VALUE
  sc2$on_mouse_motion(c(1, 1, 0), c(0.5, 0, 0))
  expect_equal(sc2$camera$frame_center, c(-0.5, 0, 0))
})

test_that("ported class methods work", {
  c3 <- CircleClass$from_three_points(LEFT, UP, RIGHT)
  expect_equal(c3$radius, 1, tolerance = 1e-9)
  expect_equal(c3$get_center(), ORIGIN, tolerance = 1e-9)
  expect_s3_class(AngleClass$from_three_points(RIGHT, ORIGIN, UP), "Angle")
  l <- Line3D(ORIGIN, RIGHT)
  expect_equal(Line3DClass$parallel_to(l, UP, length = 2)$get_start(), UP + RIGHT, tolerance = 1e-6)
  expect_s3_class(Line3DClass$perpendicular_to(l, UP), "Line3D")
  sq <- Square()
  sq$`repeat`(2)
  expect_equal(nrow(sq$points), 32)
  expect_true(is.function(MobjectClass$set_default))
  expect_true("vim" %in% CodeClass$get_styles_list())
  f <- Flash(ORIGIN, num_lines = 6)
  expect_length(f$create_lines()$submobjects, 6)
  cas <- CurvesAsSubmobjects(Square())
  expect_equal(cas$point_from_proportion(1), Square()$points[16, ])
  expect_error(MoveToTarget(Square()), "target")
  expect_equal(ApplyMatrixClass$new(diag(2), Square())$initialize_matrix(diag(2)), diag(3))
  expect_equal(LinearBase()$`function`(2), 2)
  expect_length(VMobject()$set_points_as_corners(rbind(LEFT, RIGHT, UP))$get_curve_functions(), 2)
  tpl <- tempfile(fileext = ".tex")
  writeLines(c("\\documentclass{article}", "\\begin{document}", "YourTextHere", "\\end{document}"), tpl)
  expect_match(TexTemplateClass$from_file(tpl)$body(), "documentclass\\{article\\}")
})

test_that("the interactive window passes events to the scene", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("miniUI")
  sc <- ThreeDScene$new(camera_class = ThreeDCameraClass, pixel_width = 64, pixel_height = 36)
  sc$add(Cube())
  hit <- 0
  sc$set_key_function("k", function() hit <<- hit + 1)
  app <- manimR:::interactive_app(sc, fps = 2)
  on.exit(sc$renderer$close_device(), add = TRUE)
  th <- sc$camera$get_theta()
  shiny::testServer(app, {
    session$setInputs(key_press = list(key = "k", shift = FALSE))
    session$setInputs(mouse_drag = list(p = list(0.5, 0.5), d = list(0.1, 0), button = 1, shift = FALSE))
    session$setInputs(code = "self$add(Square())", run = 1)
    expect_match(output$out, "Scene|Square|ThreeD")
    img <- output$frame
    expect_match(img$src, "^data:image/png")
  })
  expect_equal(hit, 1)
  expect_lt(sc$camera$get_theta(), th)
  expect_true(any(vapply(sc$mobjects, inherits, NA, what = "Square")))
})

test_that("knitr videos are linked relative to the page", {
  expect_identical(video_src("/site/articles/a_files/figure-html/x.mp4", "/site/articles/a_files/figure-html"),
                   "a_files/figure-html/x.mp4")
  expect_identical(video_src("a_files/figure-html/x.mp4", "a_files/figure-html"), "a_files/figure-html/x.mp4")
  expect_identical(video_src("/abs/figures/x.mp4", "/abs/figures"), "/abs/figures/x.mp4")
})

test_that("scene_frame() steps updaters through earlier frames", {
  S <- function(self) {
    v <- ValueTracker(1)
    v$add_updater(function(m, dt) m$increment_value(m$get_value() * dt))
    self$add(v)
    assign("tracker", v, envir = parent.env(environment()))
    self$wait(1)
  }
  tracker <- NULL
  environment(S) <- environment()
  scene_frame(S, t = 0.5, frame_rate = 10)
  expect_equal(tracker$get_value(), 1.1^5)
})

test_that("scene_frame() closes its device when drawing fails", {
  before <- grDevices::dev.list()
  S <- function(self) {
    self$wait(0.1)
    im <- ImageMobject(matrix(c("red", "blue", "green", "white"), 2, 2), scale_to_resolution = FALSE)
    im$pixel_array <- "not an image"
    self$add(im)
  }
  expect_error(scene_frame(S, t = Inf))
  expect_identical(grDevices::dev.list(), before)
})

test_that("no_latex_cleanup keeps LaTeX intermediates", {
  skip_if_not(latex_works())
  skip_on_cran()
  td <- withr_tempdir()
  with_manim_config(list(tex_dir = td, no_latex_cleanup = TRUE), tex_to_svg_file("x^2+41", environment = "align*"))
  expect_true(any(grepl("\\.log$", list.files(td))))
})

test_that("knit_print copies outputs under chunk-specific names", {
  skip_if_not_installed("knitr")
  d <- withr_tempdir()
  f1 <- file.path(d, "a", "Scene.png")
  f2 <- file.path(d, "b", "Scene.png")
  dir.create(dirname(f1))
  dir.create(dirname(f2))
  png::writePNG(array(c(1, 0, 0), c(1, 1, 3)), f1)
  png::writePNG(array(c(0, 0, 1), c(1, 1, 3)), f2)
  out <- character()
  for (x in list(list("red", f1), list("blue", f2))) {
    opts <- list(label = x[[1]], fig.path = paste0(d, "/fig/"), out.width = "100%")
    res <- knit_print.manim_output(structure(x[[2]], class = "manim_output"), options = opts)
    out <- c(out, as.character(res))
  }
  expect_length(unique(out), 2)
  expect_length(list.files(file.path(d, "fig")), 2)
})

test_that("Shiny outputs of different sessions use separate files", {
  skip_if_not_installed("shiny")
  skip_on_cran()
  srcs <- character()
  for (col in c(RED, BLUE)) {
    server <- function(input, output, session) {
      output$scene <- renderManim(function(self) self$add(Square(fill_color = col, fill_opacity = 1)),
                                  format = "png", pixel_width = 64, pixel_height = 36)
    }
    shiny::testServer(server, {
      html <- as.character(output$scene$html)
      srcs <<- c(srcs, regmatches(html, regexpr('src="[^"]+"', html)))
    })
  }
  expect_length(unique(srcs), 2)
  expect_false(identical(dirname(srcs[1]), dirname(srcs[2])))
})

test_that("the knitr engine embeds a file that exists next to the document", {
  skip_if_not_installed("knitr")
  d <- withr_tempdir()
  rmd <- file.path(d, "doc.Rmd")
  writeLines(c(
    "```{manim, sq, format = 'png', quality = 'l'}",
    "Sq <- R6::R6Class('Sq', inherit = Scene, public = list(construct = function() self$add(Square())))",
    "```"
  ), rmd)
  old <- setwd(d)
  on.exit(setwd(old), add = TRUE)
  md <- knitr::knit(rmd, output = file.path(d, "doc.md"), quiet = TRUE, envir = new.env())
  ref <- regmatches(readLines(md), regexpr("\\(([^)]+\\.png)\\)", readLines(md)))
  expect_length(ref, 1)
  expect_true(file.exists(file.path(d, gsub("^\\(|\\)$", "", ref))))
})

test_that("video widths always carry a CSS unit", {
  expect_equal(manimR:::css_width(NULL), "100%")
  expect_equal(manimR:::css_width(672), "672px")
  expect_equal(manimR:::css_width("80%"), "80%")
})

test_that("a wait that stops early advances the clock by the frames it ran", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  for (renderer in c("cairo", "opengl")) {
    clock <- NULL
    construct <- function(self) {
      k <- 0
      self$add(Dot())
      self$wait(2, stop_condition = function() {
        k <<- k + 1
        k >= 4
      })
      clock <<- self$renderer$time
    }
    suppressMessages(render(construct, quality = "l", frame_rate = 10, renderer = renderer, media_dir = withr_tempdir(),
                            scene_name = "Stopped"))
    # Frames at 0, 0.1, 0.2 and 0.3 ran: four frames, 0.4 seconds.
    expect_equal(clock, 0.4, info = renderer)
  }
})

test_that("mesh updaters run while a scene plays", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  elapsed <- NULL
  construct <- function(self) {
    total <- 0
    quad <- FullScreenQuad(self$renderer$context, fragment_shader_source = paste(
      "#version 330", "out vec4 frag_color;", "void main() { frag_color = vec4(0.2, 0.4, 0.6, 1.0); }", sep = "\n"))
    quad$add_updater(function(m, dt) total <<- total + dt)
    self$add(quad)
    # The wait is not frozen: the mesh's updater depends on time.
    self$wait(1)
    elapsed <<- total
  }
  suppressMessages(render(construct, quality = "l", frame_rate = 10, renderer = "opengl", media_dir = withr_tempdir(),
                          scene_name = "MeshTime"))
  expect_equal(elapsed, 0.9, tolerance = 1e-9)
})

test_that("segments encoded in the background give the same video", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  construct <- function(self) {
    s <- Square()
    for (i in 1:4) self$play(s$animate$shift(0.2 * RIGHT), run_time = 0.4)
  }
  one <- suppressMessages(render(construct, quality = "l", media_dir = withr_tempdir(), scene_name = "Encoders",
                                 max_inflight_encoders = 1))
  dir <- withr_tempdir()
  three <- suppressMessages(render(construct, quality = "l", media_dir = dir, scene_name = "Encoders",
                                   max_inflight_encoders = 3))
  expect_equal(get_video_metadata(three)$nb_frames, get_video_metadata(one)$nb_frames)
  pdir <- file.path(dirname(three), "partial_movie_files", "Encoders")
  expect_length(list.files(pdir, pattern = "\\.mp4$"), 4)
  expect_length(list.files(pdir, pattern = "\\.part"), 0)
  # A second render finds every segment in the cache.
  expect_message(render(construct, quality = "l", media_dir = dir, scene_name = "Encoders", max_inflight_encoders = 3),
                 "Using cached data")
  # An encoder error is reported, and no unfinished file is left.
  bad <- withr_tempdir()
  expect_error(suppressMessages(render(construct, quality = "l", media_dir = bad, scene_name = "Encoders",
                                       max_inflight_encoders = 3, video_encoder_options = list(crf = "x"))),
               "ffmpeg")
  expect_length(list.files(bad, pattern = "\\.part", recursive = TRUE), 0)
})

test_that("renderManim(async = TRUE) renders through a future", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("promises")
  skip_if_not_installed("future")
  skip_on_cran()
  old <- future::plan(future::sequential)
  on.exit(future::plan(old), add = TRUE)
  server <- function(input, output, session) {
    output$scene <- renderManim(function(self) self$add(Square(fill_opacity = 1)), format = "png",
                                pixel_width = 64, pixel_height = 36, async = TRUE)
  }
  shiny::testServer(server, {
    html <- as.character(output$scene$html)
    src <- sub('^src="', "", sub('"$', "", regmatches(html, regexpr('src="[^"]+"', html))))
    expect_match(src, "[.]png$")
    expect_true(file.exists(file.path(tempdir(), "manimR-shiny-out", dirname(src), basename(src))))
  })
})

test_that("render_report() records plays, cache reasons and settings without effect", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  construct <- function(self) {
    s <- Square()
    self$play(Create(s))
    self$play(s$animate$shift(RIGHT))
  }
  dir <- withr_tempdir()
  first <- render_report(suppressMessages(render(construct, quality = "l", media_dir = dir)))
  expect_s3_class(first, "manim_render_report")
  expect_equal(first$renderer, "cairo")
  expect_equal(first$plays$reason, rep("new hash, rendered", 2))
  expect_equal(first$encoder$codec, "libx264")
  second <- render_report(suppressMessages(render(construct, quality = "l", media_dir = dir, encoder_queue_size = 4)))
  expect_true(all(second$plays$cached))
  expect_equal(second$plays$hash, first$plays$hash)
  expect_match(second$no_effect, "encoder_queue_size")
  expect_output(print(second), "2 hash found in cache")
  off <- render_report(suppressMessages(render(construct, quality = "l", media_dir = dir, disable_caching = TRUE)))
  expect_equal(off$plays$reason, rep("caching disabled", 2))
})

test_that("a sound added after a play from the cache is kept", {
  skip_if_not(nzchar(Sys.which("ffmpeg")) && nzchar(Sys.which("ffprobe")))
  skip_on_cran()
  wav <- tempfile(fileext = ".wav")
  system2("ffmpeg", c("-y", "-loglevel", "error", "-f", "lavfi", "-i", "sine=frequency=440:duration=0.3", wav))
  construct <- function(self) {
    self$play(Create(Square()), run_time = 0.4)
    self$add_sound(wav)
    self$wait(0.4)
  }
  streams <- function(out) {
    system2("ffprobe", c("-v", "error", "-show_entries", "stream=codec_type", "-of", "csv=p=0", out), stdout = TRUE)
  }
  for (renderer in c("cairo", "opengl")) {
    dir <- withr_tempdir()
    first <- suppressMessages(render(construct, quality = "l", media_dir = dir, renderer = renderer, scene_name = "Snd"))
    second <- suppressMessages(render(construct, quality = "l", media_dir = dir, renderer = renderer, scene_name = "Snd"))
    expect_true(all(render_report(second)$plays$cached))
    expect_true("audio" %in% streams(first))
    expect_true("audio" %in% streams(second))
  }
})

test_that("scene_frame() after a wait that stopped early shows what follows it", {
  construct <- function(self) {
    k <- 0
    self$wait(2, stop_condition = function() {
      k <<- k + 1
      k >= 3
    })
    self$add(Square(fill_color = RED, fill_opacity = 1))
    self$wait(1)
  }
  red <- function(f) {
    a <- native_raster_to_array(structure(f, class = "nativeRaster"))
    sum(a[, , 1] > 150 & a[, , 2] < 100)
  }
  for (renderer in c("cairo", "opengl")) {
    expect_equal(red(scene_frame(construct, t = 0.1, frame_rate = 10, renderer = renderer)), 0)
    expect_gt(red(scene_frame(construct, t = 0.5, frame_rate = 10, renderer = renderer)), 1000)
  }
})

test_that("async renders in separate sessions with the same scene name stay separate", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("promises")
  skip_if_not_installed("future")
  skip_on_cran()
  # The workers load the installed package, so this needs the version being
  # tested to be installed (as under R CMD check).
  skip_if(nzchar(Sys.getenv("DEVTOOLS_LOAD")) || "devtools_shims" %in% search(), "workers need the installed package")
  old <- future::plan(future::multisession, workers = 2)
  on.exit(future::plan(old), add = TRUE)
  colors <- c(RED, BLUE)
  files <- character()
  for (col in colors) {
    server <- function(input, output, session) {
      output$scene <- renderManim(function(self) self$add(Square(fill_color = col, fill_opacity = 1)),
                                  format = "png", pixel_width = 64, pixel_height = 36, scene_name = "Same",
                                  async = TRUE)
    }
    shiny::testServer(server, {
      html <- as.character(output$scene$html)
      src <- sub('^src="', "", sub('"$', "", regmatches(html, regexpr('src="[^"]+"', html))))
      files <<- c(files, file.path(tempdir(), "manimR-shiny-out", dirname(src), basename(src)))
      expect_true(file.exists(files[length(files)]))
      center <- png::readPNG(files[length(files)])[18, 32, 1:3]
      expect_equal(center, unname(grDevices::col2rgb(col)[, 1]) / 255, tolerance = 0.02)
    })
  }
  expect_false(identical(dirname(files[1]), dirname(files[2])))
})

test_that("render_report() keeps failed and dry runs and reads the scene's camera", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  x <- suppressMessages(render(function(self) self$play(Create(Square())), format = "none", quality = "l", seed = 7))
  expect_null(x)
  expect_equal(render_report()$status, "completed")
  expect_equal(render_report()$seed, 7)
  expect_error(suppressMessages(render(function(self) {
    self$play(Create(Square()), run_time = 0.2)
    stop("boom")
  }, quality = "l", media_dir = withr_tempdir())), "boom")
  failed <- render_report()
  expect_equal(failed$status, "failed")
  expect_equal(failed$error, "boom")
  expect_equal(nrow(failed$plays), 1)
  expect_output(print(failed), "failed: boom")
  # A scene object keeps its camera; the video is encoded at its size.
  obj <- with_manim_config(list(quality = "l"), manim_scene(function(self) self$play(Create(Square()), run_time = 0.2))$new())
  out <- suppressWarnings(suppressMessages(render(obj, quality = "h", media_dir = withr_tempdir())))
  expect_equal(unname(render_report(out)$size), c(854L, 480L))
  meta <- get_video_metadata(out)
  expect_equal(c(meta$width, meta$height), c(854, 480))
})

test_that("clean_cache() removes stale unfinished segments only", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  dir <- withr_tempdir()
  construct <- function(self) self$play(Create(Square()), run_time = 0.2)
  out <- suppressMessages(render(construct, quality = "l", media_dir = dir, scene_name = "Parts"))
  pdir <- file.path(dirname(out), "partial_movie_files", "Parts")
  old <- file.path(pdir, "killed.part.mp4")
  new <- file.path(pdir, "running.part.mp4")
  file.create(old, new)
  Sys.setFileTime(old, Sys.time() - 3 * 3600)
  suppressMessages(render(construct, quality = "l", media_dir = dir, scene_name = "Parts"))
  expect_false(file.exists(old))
  expect_true(file.exists(new))
})

test_that("scene_frames() captures several times from one run", {
  construct <- function(self) {
    self$add(Dot(c(stats::runif(1, -3, 3), 0, 0), color = RED))
    self$play(Create(Square()), run_time = 1)
  }
  fs <- scene_frames(construct, t = c(late = 0.8, early = 0.2, end = Inf), frame_rate = 10)
  expect_named(fs, c("late", "early", "end"))
  expect_true(all(vapply(fs, inherits, NA, "manim_frame_image")))
  same <- scene_frames(construct, t = c(0.2, 0.8), frame_rate = 10, seed = 5)
  expect_identical(unclass(scene_frame(construct, t = 0.2, frame_rate = 10, seed = 5)), unclass(same[[1]]))
  expect_false(identical(unclass(fs$early), unclass(fs$late)))
  expect_error(scene_frame(construct, t = c(1, 2)), "scene_frames")
})

test_that("scene frames and storyboards are written as PNG, PDF and SVG", {
  construct <- function(self) self$play(Create(Square()), run_time = 1)
  dir <- withr_tempdir()
  files <- file.path(dir, c("a.png", "a.pdf", "a.svg"))
  for (f in files[1:2]) scene_frame(construct, t = 0.5, file = f, frame_rate = 10)
  expect_true(all(file.size(files[1:2]) > 0))
  expect_equal(dim(png::readPNG(files[1]))[1:2], c(480, 854))
  expect_identical(readBin(files[2], "raw", 4), charToRaw("%PDF"))
  if (svg_available()) {
    scene_frame(construct, t = 0.5, file = files[3], frame_rate = 10)
    expect_true(any(grepl("<path", readLines(files[3], warn = FALSE))))
  } else {
    expect_error(scene_frame(construct, t = 0.5, file = files[3], frame_rate = 10), "cairo")
  }
  board <- file.path(dir, "board.png")
  expect_identical(storyboard(construct, t = c(a = 0.2, b = 0.9), board, frame_rate = 10), board)
  expect_equal(dim(png::readPNG(board))[2], 2 * 854)
  expect_error(scene_frame(construct, t = 0.5, file = file.path(dir, "x.pdf"), renderer = "opengl"), "Cairo renderer")
})

test_that("render_report() gives the frames and times of each play and section", {
  skip_if_not(nzchar(Sys.which("ffmpeg")) && nzchar(Sys.which("ffprobe")))
  skip_on_cran()
  construct <- function(self) {
    self$play(Create(Square()), run_time = 0.5)
    self$next_section("two")
    k <- 0
    self$wait(2, stop_condition = function() {
      k <<- k + 1
      k >= 3
    })
    self$wait(0.4)
  }
  for (renderer in c("cairo", "opengl")) {
    out <- suppressMessages(render(construct, quality = "l", media_dir = withr_tempdir(), renderer = renderer,
                                   frame_rate = 10))
    rep <- render_report(out)
    expect_equal(rep$plays$start_frame, c(0, 5, 8))
    expect_equal(rep$plays$frames, c(5, 3, 4))
    expect_equal(rep$plays$end, c(0.5, 0.8, 1.2))
    expect_equal(rep$sections$section, c("autocreated", "two"))
    expect_equal(rep$sections$frames, c(5, 7))
    n <- system2("ffprobe", c("-v", "error", "-count_frames", "-select_streams", "v:0", "-show_entries",
                              "stream=nb_read_frames", "-of", "csv=p=0", out), stdout = TRUE)
    expect_equal(as.integer(n), sum(rep$plays$frames))
  }
})

test_that("render() calls `progress` after each play", {
  seen <- list()
  render(function(self) {
    self$play(Create(Square()), run_time = 0.5)
    self$wait(0.3)
  }, quality = "l", format = "none", frame_rate = 10, progress = function(p) seen[[length(seen) + 1]] <<- p)
  expect_length(seen, 2)
  expect_equal(vapply(seen, function(p) p$play, 0), c(0, 1))
  expect_equal(seen[[2]]$end, 0.8)
  expect_error(render(function(self) NULL, format = "none", progress = 1), "must be a function")
})

test_that("write_render_report() writes JSON with digests of the output and inputs", {
  skip_if_not_installed("jsonlite")
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  out <- suppressMessages(render(function(self) self$play(Create(Square()), run_time = 0.3), quality = "l",
                                 media_dir = withr_tempdir(), seed = 2))
  file <- tempfile(fileext = ".json")
  write_render_report(out, file, inputs = list(data = mtcars, n = 3))
  j <- jsonlite::read_json(file)
  expect_equal(j$output_sha256, digest::digest(file = unclass(out), algo = "sha256"))
  expect_equal(j$inputs$data, digest::digest(mtcars, algo = "sha256"))
  expect_equal(j$seed, 2)
  expect_equal(j$status, "completed")
  expect_equal(j$plays[[1]]$frames, length(seq(0, 0.3 - 1e-9, by = 1 / 15)))
  expect_error(write_render_report(out, file, inputs = list(1)), "named list")
})

test_that("renderManim(progress = TRUE) renders inside a Shiny progress bar", {
  skip_if_not_installed("shiny")
  server <- function(input, output, session) {
    output$s <- renderManim(function(self) self$play(Create(Square()), run_time = 0.2), format = "png",
                            pixel_width = 64, pixel_height = 36, progress = TRUE)
  }
  shiny::testServer(server, expect_match(as.character(output$s$html), "<img src="))
})

test_that("render(workers = ) draws plays in forked workers with the same frames", {
  skip_if_not(nzchar(Sys.which("ffmpeg")))
  skip_on_cran()
  skip_on_os("windows")
  construct <- function(self) for (i in 1:3) self$play(Rotate(Square(side_length = i), PI / 2), run_time = 0.3)
  one <- suppressMessages(render(construct, quality = "l", media_dir = withr_tempdir()))
  two <- suppressMessages(render(construct, quality = "l", media_dir = withr_tempdir(), workers = 2))
  expect_true(all(render_report(two)$plays$cached))
  md5 <- function(f) system2("ffmpeg", c("-v", "error", "-i", f, "-f", "md5", "-"), stdout = TRUE)
  expect_identical(md5(two), md5(one))
  expect_error(render(construct, format = "none", workers = 0), "positive number")
})
