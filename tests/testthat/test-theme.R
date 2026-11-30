library(ggplot2)

test_that("theme_maison() is a complete theme on warm-white", {
  th <- test_theme()
  expect_true(is_theme(th))
  expect_true(isTRUE(attr(th, "complete")) || isTRUE(th@complete))
  expect_equal(th$plot.background@fill, maison_colors[["warm-white"]])
  expect_equal(th$text@colour, maison_colors[["ink"]])
  expect_equal(th$text@family, "sans")
  expect_equal(formals(theme_maison)$base_family, "Hanken Grotesk")
})

test_that("the type scale matches the brief", {
  th <- test_theme()
  el <- function(name) calc_element(name, th)
  expect_equal(el("plot.title")@size, 18)
  expect_equal(el("plot.title")@face, "bold")
  expect_equal(el("plot.title")@hjust, 0)
  expect_equal(as.numeric(el("plot.title")@margin)[3], 10)
  expect_equal(th$plot.title.position, "plot")
  expect_equal(el("plot.subtitle")@size, 12)
  expect_equal(as.numeric(el("plot.subtitle")@margin)[3], 15)
  expect_equal(el("strip.text")@size, 12)
  expect_equal(el("strip.text")@hjust, 0)
  expect_equal(el("axis.text.x")@size, 11.5)
  expect_equal(el("axis.title.x")@size, 9)
  expect_equal(el("axis.title.x")@hjust, 1)
  expect_equal(el("axis.title.y")@hjust, 1)
  expect_equal(el("plot.caption")@size, 9)
  expect_equal(el("plot.caption")@face, "italic")
  expect_equal(el("plot.caption")@hjust, 1)
  expect_equal(as.numeric(el("plot.caption")@margin)[1], 10)
  expect_equal(as.numeric(th$plot.margin), rep(0, 4))
  expect_equal(as.numeric(test_theme(plot_margin = margin(30, 30, 30, 30))$plot.margin), rep(30, 4))
  expect_equal(as.numeric(th$panel.spacing), 2)
  expect_s3_class(el("axis.ticks"), "ggplot2::element_blank")
})

test_that("type scale arguments override the defaults", {
  th <- test_theme(base_size = 14, plot_title_size = 24, caption_face = "plain", axis_title_size = 11)
  expect_equal(calc_element("plot.title", th)@size, 24)
  expect_equal(calc_element("axis.text.x", th)@size, 14)
  expect_equal(calc_element("axis.title.y", th)@size, 11)
  expect_equal(calc_element("plot.caption", th)@face, "plain")
})

test_that("grid letters pick the grid lines", {
  drawn <- function(th) {
    names <- c("panel.grid.major.x", "panel.grid.major.y", "panel.grid.minor.x", "panel.grid.minor.y")
    !vapply(names, function(n) inherits(calc_element(n, th), "ggplot2::element_blank"), logical(1))
  }
  expect_equal(unname(drawn(test_theme())), c(FALSE, TRUE, FALSE, FALSE))
  expect_equal(unname(drawn(test_theme(grid = "XY"))), c(TRUE, TRUE, FALSE, FALSE))
  expect_equal(unname(drawn(test_theme(grid = "X"))), c(TRUE, FALSE, FALSE, FALSE))
  expect_equal(unname(drawn(test_theme(grid = ""))), rep(FALSE, 4))
  expect_equal(unname(drawn(test_theme(grid = "XYxy"))), rep(TRUE, 4))
  expect_equal(unname(drawn(test_theme(grid = TRUE))), c(TRUE, TRUE, FALSE, FALSE))
  expect_equal(unname(drawn(test_theme(grid = FALSE))), rep(FALSE, 4))

  th <- test_theme(grid = "Yy")
  expect_equal(calc_element("panel.grid.major.y", th)@linewidth, 0.2)
  expect_equal(calc_element("panel.grid.minor.y", th)@linewidth, 0.15)
  expect_error(test_theme(grid = "Z"), "`grid` must be")
  expect_error(test_theme(grid = 1), "`grid` must be")
})

test_that("axis lines are off unless asked for", {
  blank <- function(th, name) inherits(calc_element(name, th), "ggplot2::element_blank")
  expect_true(blank(test_theme(), "axis.line.x"))
  expect_true(blank(test_theme(), "axis.line.y"))
  expect_false(blank(test_theme(axis = TRUE), "axis.line.x"))
  expect_false(blank(test_theme(axis = TRUE), "axis.line.y"))
  expect_false(blank(test_theme(axis = "X"), "axis.line.x"))
  expect_true(blank(test_theme(axis = "x"), "axis.line.y"))
  expect_error(test_theme(axis = "z"), "`axis` must be")
})

test_that("the house legend is on top, flush left with the plot, and untitled", {
  th <- test_theme()
  expect_equal(th$legend.position, "top")
  expect_equal(th$legend.justification, "left")
  expect_equal(th$legend.location, "plot")
  expect_s3_class(th$legend.title, "ggplot2::element_blank")
  # no left margin: the keys start at the title's left edge
  expect_equal(as.numeric(th$legend.margin), c(5.75, 5.75, 5.75, 0))

  expect_equal(formals(theme_maison)$legend_position, "top")
  expect_equal(test_theme(legend_position = "right")$legend.position, "right")
  expect_equal(test_theme(legend_position = "none")$legend.position, "none")
  expect_equal(test_theme(dark = TRUE)$legend.position, "top")
  expect_error(test_theme(legend_position = "middle"), "must be one of")
})

test_that("dark swaps the surface and keeps data colors readable", {
  th <- test_theme(dark = TRUE)
  expect_equal(th$plot.background@fill, maison_colors[["charcoal"]])
  expect_equal(th$text@colour, maison_colors[["warm-white"]])
  expect_equal(calc_element("axis.text.x", th)@colour, maison_colors[["warm-white"]])
  p <- ggplot(bars, aes(x, y, label = y)) + geom_col() + geom_text() + th
  expect_equal(resolved(p, 1)$fill, maison_colors[["mauve"]])
  expect_equal(resolved(p, 2)$colour, maison_colors[["warm-white"]])
  expect_error(test_theme(dark = "yes"), "`TRUE` or `FALSE`")
})

test_that("dark uses the categorical_dark palette", {
  p <- ggplot(bars, aes(x, y, fill = group)) + geom_col() + test_theme(dark = TRUE)
  expect_equal(resolved(p)$fill, unname(maison_colors[c("honey", "leaf", "rust")]))
  q <- ggplot(bars, aes(x, y, colour = group)) + geom_point() + test_theme(dark = TRUE)
  expect_equal(resolved(q)$colour, maison_pal("categorical_dark")(3))

  five <- data.frame(x = letters[1:5], y = 1:5)
  too_many <- ggplot(five, aes(x, y, fill = x)) + geom_col() + test_theme(dark = TRUE)
  expect_error(ggplot_build(too_many), "categorical_dark palette has 4 colors, but 5 were requested")
})

test_that("background is the surface color by default", {
  expect_null(formals(theme_maison)$background)
  light <- test_theme()
  expect_equal(light$plot.background@fill, maison_colors[["warm-white"]])
  expect_s3_class(light$panel.background, "ggplot2::element_blank")
  expect_s3_class(light$legend.background, "ggplot2::element_blank")
  expect_equal(test_theme(dark = TRUE)$plot.background@fill, maison_colors[["charcoal"]])
})

test_that("background = 'transparent' clears the plot, panel and legend", {
  th <- test_theme(background = "transparent")
  expect_equal(th$plot.background@fill, "transparent")
  # the panel and legend draw no background of their own
  expect_s3_class(th$panel.background, "ggplot2::element_blank")
  expect_s3_class(th$legend.background, "ggplot2::element_blank")
  expect_s3_class(th$legend.key, "ggplot2::element_blank")
  expect_true(is.na(th$plot.background@colour))
  # text and grid keep the colors of the surface `dark` names
  expect_equal(th$text@colour, maison_colors[["ink"]])
  expect_equal(
    calc_element("panel.grid.major.y", th)@colour,
    calc_element("panel.grid.major.y", test_theme())@colour
  )
  dark <- test_theme(background = "transparent", dark = TRUE)
  expect_equal(dark$plot.background@fill, "transparent")
  expect_equal(dark$text@colour, maison_colors[["warm-white"]])

  label <- ggplot(bars, aes(x, y, label = y)) + geom_label() + th
  expect_equal(resolved(label)$fill, "transparent")
})

test_that("background takes any color as given, and rejects anything else", {
  th <- test_theme(background = "#FFFFFF")
  expect_equal(th$plot.background@fill, "#FFFFFF")
  expect_s3_class(th$panel.background, "ggplot2::element_blank")
  expect_equal(test_theme(background = "grey90")$plot.background@fill, "grey90")
  label <- ggplot(bars, aes(x, y, label = y)) + geom_label() + th
  expect_equal(resolved(label)$fill, "#FFFFFF")

  expect_error(test_theme(background = "not-a-color"), "`background` must be")
  expect_error(test_theme(background = c("#FFFFFF", "#000000")), "`background` must be")
  expect_error(test_theme(background = TRUE), "`background` must be")
})

test_that("a missing font warns once and falls back to sans", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  family <- "No Such Family 0f3a9c"
  expect_warning(th <- theme_maison(base_family = family), "\"No Such Family 0f3a9c\" is not available")
  expect_equal(th$text@family, "sans")
  expect_snapshot(th <- theme_maison(base_family = family))

  # the fallback draws with no font warnings from the graphics device
  p <- ggplot(bars, aes(x, y, label = y)) + geom_col() + geom_text() + labs(title = "Title") + th
  expect_equal(resolved(p, 2)$family, "sans")
  file <- withr::local_tempfile(fileext = ".pdf")
  grDevices::pdf(file)
  withr::defer(grDevices::dev.off())
  expect_no_warning(print(p))
})

test_that("the missing-font warning is shown once per session", {
  rlang::reset_warning_verbosity("maison_missing_font_no such family 7b21de")
  withr::local_options(rlib_warning_verbosity = NULL)
  family <- "No Such Family 7b21de"
  expect_warning(theme_maison(base_family = family), "is not available")
  expect_no_warning(theme_maison(base_family = family))
  expect_no_warning(th <- theme_maison(base_family = family))
  expect_equal(th$text@family, "sans")
})

test_that("fallback = FALSE keeps the requested family", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  family <- "No Such Family 0f3a9c"
  expect_warning(
    th <- theme_maison(base_family = family, fallback = FALSE),
    "`fallback = FALSE` keeps it"
  )
  expect_equal(th$text@family, family)
  p <- ggplot(bars, aes(x, y, label = y)) + geom_text() + th
  expect_equal(resolved(p)$family, family)
  expect_error(theme_maison(fallback = NA), "`TRUE` or `FALSE`")
  expect_error(theme_maison(base_family = c("a", "b")), "single font family name")
})

test_that("an available or generic family is used without a warning", {
  withr::local_options(rlib_warning_verbosity = "verbose")
  local_mocked_bindings(available_families = function() "Aktiv Grotesk")
  expect_no_warning(th <- theme_maison(base_family = "Aktiv Grotesk"))
  expect_equal(th$text@family, "Aktiv Grotesk")
  for (family in c("sans", "serif", "mono")) {
    expect_no_warning(th <- theme_maison(base_family = family))
    expect_equal(th$text@family, family)
  }
})

test_that("geom defaults come from the theme", {
  p <- ggplot(bars, aes(x, y, label = y)) +
    geom_col() + geom_text() + geom_label() + geom_point() + geom_line(aes(group = 1)) +
    test_theme()
  expect_equal(resolved(p, 1)$fill, maison_colors[["plum"]])
  expect_true(is.na(resolved(p, 1)$colour))

  text <- resolved(p, 2)
  expect_equal(text$colour, maison_colors[["ink"]])
  expect_equal(text$family, "sans")
  expect_equal(text$size, 11.5 / .pt)

  label <- resolved(p, 3)
  expect_equal(label$colour, maison_colors[["ink"]])
  expect_equal(label$fill, maison_colors[["warm-white"]])
  expect_equal(label$family, "sans")

  expect_equal(resolved(p, 4)$colour, maison_colors[["plum"]])
  expect_equal(resolved(p, 5)$colour, maison_colors[["plum"]])

  sized <- ggplot(bars, aes(x, y, label = y)) + geom_text() + test_theme(label_size = 9)
  expect_equal(resolved(sized)$size, 9 / .pt)
  explicit <- ggplot(bars, aes(x, y)) + geom_col(fill = "black") + test_theme()
  expect_equal(resolved(explicit)$fill, "black")
})

test_that("default palettes come from the theme, with no scale call", {
  discrete <- ggplot(bars, aes(x, y, fill = group)) + geom_col() + test_theme()
  expect_equal(resolved(discrete)$fill, maison_pal("categorical")(3))
  colour <- ggplot(bars, aes(x, y, colour = group)) + geom_point() + test_theme()
  expect_equal(resolved(colour)$colour, maison_pal("categorical")(3))

  continuous <- ggplot(bars, aes(x, y, fill = y)) + geom_col() + test_theme()
  expect_equal(
    resolved(continuous)$fill[1:2],
    unname(maison_colors[c("warm-white", "plum")])
  )

  nine <- data.frame(x = letters[1:9], y = 1:9)
  too_many <- ggplot(nine, aes(x, y, fill = x)) + geom_col() + test_theme()
  expect_error(ggplot_build(too_many), "has 8 colors, but 9 were requested")
})

test_that("building a maison plot leaves a later unthemed plot unchanged", {
  plain <- function() {
    list(
      text = resolved(ggplot(bars, aes(x, y, label = y)) + geom_text()),
      label = resolved(ggplot(bars, aes(x, y, label = y)) + geom_label()),
      bar = resolved(ggplot(bars, aes(x, y)) + geom_col()),
      point = resolved(ggplot(bars, aes(x, y)) + geom_point()),
      discrete = resolved(ggplot(bars, aes(x, y, fill = group)) + geom_col()),
      continuous = resolved(ggplot(bars, aes(x, y, colour = y)) + geom_point()),
      theme = theme_get(),
      options = options()[grep("^ggplot2\\.|^tinytable", names(options()))]
    )
  }
  before <- plain()

  themed <- ggplot(bars, aes(x, y, fill = group, label = y)) +
    geom_col() + geom_text() + geom_label() + geom_point() +
    test_theme()
  ggplot_build(themed)
  ggplot_gtable(ggplot_build(themed + scale_fill_maison_d("sequential")))
  ggplot_build(ggplot(likert, aes(share, item, fill = answer)) + geom_col() +
    scale_fill_maison_likert() + test_theme(dark = TRUE))

  expect_identical(plain(), before)
  expect_false(maison_colors[["plum"]] %in% before$bar$fill)
})
