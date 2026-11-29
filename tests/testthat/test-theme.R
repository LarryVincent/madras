library(ggplot2)

test_that("theme_madras() is a complete theme on warm-white", {
  th <- test_theme()
  expect_true(is_theme(th))
  expect_true(isTRUE(attr(th, "complete")) || isTRUE(th@complete))
  expect_equal(th$plot.background@fill, madras_colors[["warm-white"]])
  expect_equal(th$text@colour, madras_colors[["ink"]])
  expect_equal(th$text@family, "sans")
  expect_equal(formals(theme_madras)$base_family, "Hanken Grotesk")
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
  expect_equal(as.numeric(th$plot.margin), rep(30, 4))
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

  expect_equal(formals(theme_madras)$legend_position, "top")
  expect_equal(test_theme(legend_position = "right")$legend.position, "right")
  expect_equal(test_theme(legend_position = "none")$legend.position, "none")
  expect_equal(test_theme(dark = TRUE)$legend.position, "top")
  expect_error(test_theme(legend_position = "middle"), "must be one of")
})

test_that("dark swaps the surface and keeps data colors readable", {
  th <- test_theme(dark = TRUE)
  expect_equal(th$plot.background@fill, madras_colors[["charcoal"]])
  expect_equal(th$text@colour, madras_colors[["warm-white"]])
  expect_equal(calc_element("axis.text.x", th)@colour, madras_colors[["warm-white"]])
  p <- ggplot(bars, aes(x, y, label = y)) + geom_col() + geom_text() + th
  expect_equal(resolved(p, 1)$fill, madras_colors[["mauve"]])
  expect_equal(resolved(p, 2)$colour, madras_colors[["warm-white"]])
  expect_error(test_theme(dark = "yes"), "`TRUE` or `FALSE`")
})

test_that("geom defaults come from the theme", {
  p <- ggplot(bars, aes(x, y, label = y)) +
    geom_col() + geom_text() + geom_label() + geom_point() + geom_line(aes(group = 1)) +
    test_theme()
  expect_equal(resolved(p, 1)$fill, madras_colors[["plum"]])
  expect_true(is.na(resolved(p, 1)$colour))

  text <- resolved(p, 2)
  expect_equal(text$colour, madras_colors[["ink"]])
  expect_equal(text$family, "sans")
  expect_equal(text$size, 11.5 / .pt)

  label <- resolved(p, 3)
  expect_equal(label$colour, madras_colors[["ink"]])
  expect_equal(label$fill, madras_colors[["warm-white"]])
  expect_equal(label$family, "sans")

  expect_equal(resolved(p, 4)$colour, madras_colors[["plum"]])
  expect_equal(resolved(p, 5)$colour, madras_colors[["plum"]])

  sized <- ggplot(bars, aes(x, y, label = y)) + geom_text() + test_theme(label_size = 9)
  expect_equal(resolved(sized)$size, 9 / .pt)
  explicit <- ggplot(bars, aes(x, y)) + geom_col(fill = "black") + test_theme()
  expect_equal(resolved(explicit)$fill, "black")
})

test_that("default palettes come from the theme, with no scale call", {
  discrete <- ggplot(bars, aes(x, y, fill = group)) + geom_col() + test_theme()
  expect_equal(resolved(discrete)$fill, madras_pal("categorical")(3))
  colour <- ggplot(bars, aes(x, y, colour = group)) + geom_point() + test_theme()
  expect_equal(resolved(colour)$colour, madras_pal("categorical")(3))

  continuous <- ggplot(bars, aes(x, y, fill = y)) + geom_col() + test_theme()
  expect_equal(
    resolved(continuous)$fill[1:2],
    unname(madras_colors[c("warm-white", "charcoal")])
  )

  six <- data.frame(x = letters[1:6], y = 1:6)
  too_many <- ggplot(six, aes(x, y, fill = x)) + geom_col() + test_theme()
  expect_error(ggplot_build(too_many), "has 5 colors, but 6 were requested")
})

test_that("building a madras plot leaves a later unthemed plot unchanged", {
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
  ggplot_gtable(ggplot_build(themed + scale_fill_madras_d("sequential")))
  ggplot_build(ggplot(likert, aes(share, item, fill = answer)) + geom_col() +
    scale_fill_madras_likert() + test_theme(dark = TRUE))

  expect_identical(plain(), before)
  expect_false(madras_colors[["plum"]] %in% before$bar$fill)
})
