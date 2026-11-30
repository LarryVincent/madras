library(ggplot2)

test_that("discrete scales apply the chosen palette", {
  p <- ggplot(bars, aes(x, y, fill = group)) + geom_col()
  expect_equal(resolved(p + scale_fill_maison_d())$fill, maison_pal("categorical")(3))
  expect_equal(
    resolved(p + scale_fill_maison_d("seq_purple", reverse = TRUE))$fill,
    maison_pal("seq_purple", reverse = TRUE)(3)
  )
  q <- ggplot(bars, aes(x, y, colour = group)) + geom_point()
  expect_equal(resolved(q + scale_colour_maison_d())$colour, maison_pal("categorical")(3))
  expect_identical(scale_color_maison_d, scale_colour_maison_d)
})

test_that("discrete scales pass arguments on and reject unknown palettes", {
  sc <- scale_fill_maison_d(name = "Segment", labels = toupper)
  expect_s3_class(sc, "ScaleDiscrete")
  expect_equal(sc$name, "Segment")
  expect_error(scale_fill_maison_d("rainbow"), "must be one of")
  expect_error(scale_colour_maison_d(reverse = NA), "`TRUE` or `FALSE`")
})

test_that("a categorical scale with too many groups fails clearly at draw time", {
  groups <- function(n) {
    df <- data.frame(x = letters[seq_len(n)], y = seq_len(n))
    ggplot(df, aes(x, y, fill = x)) + geom_col() + scale_fill_maison_d()
  }
  expect_error(ggplot_build(groups(9)), "has 8 colors, but 9 were requested")
  expect_no_error(ggplot_build(groups(8)))
})

test_that("continuous scales run through the palette's anchors", {
  p <- ggplot(bars, aes(x, y, fill = y)) + geom_col()
  fill <- resolved(p + scale_fill_maison_c())$fill
  expect_equal(fill[c(1, 2)], unname(maison_colors[c("warm_white", "plum")]))
  rev_fill <- resolved(p + scale_fill_maison_c(reverse = TRUE))$fill
  expect_equal(rev_fill[c(1, 2)], unname(maison_colors[c("plum", "warm_white")]))
  # the default is seq_purple, under either name
  expect_equal(resolved(p + scale_fill_maison_c("seq_purple"))$fill, fill)

  # a ramp is drawn through every one of its steps
  for (name in c("seq_purple", "seq_red", "seq_cobalt", "quiet_sage")) {
    steps <- data.frame(x = seq_along(maison_palettes[[name]]), y = 1)
    ramp <- ggplot(steps, aes(x, y, fill = x)) + geom_tile() + scale_fill_maison_c(name)
    expect_equal(layer_data(ramp)$fill, maison_palettes[[name]], info = name)
  }

  q <- ggplot(bars, aes(x, y, colour = y)) + geom_point()
  expect_equal(resolved(q + scale_colour_maison_c("seq_neutral"))$colour[2], maison_colors[["charcoal"]])
  expect_identical(scale_color_maison_c, scale_colour_maison_c)
  expect_error(scale_fill_maison_c("rainbow"), "must be one of")
  expect_error(scale_colour_maison_c(reverse = 1), "`TRUE` or `FALSE`")
})

test_that("diverging scales put the neutral color on the midpoint", {
  df <- data.frame(x = 1:4, y = 1, z = c(-30, -15, 0, 30))
  p <- ggplot(df, aes(x, y, fill = z)) + geom_tile()
  fill <- layer_data(p + scale_fill_maison_div())$fill
  expect_equal(fill, unname(maison_colors[c("charcoal", "plum", "warm_white", "red")]))

  # lopsided data: the neutral color stays on the midpoint, and the short arm
  # stops partway to its pole
  lopsided <- data.frame(x = 1:3, y = 1, z = c(-10, 0, 30))
  short <- layer_data(ggplot(lopsided, aes(x, y, fill = z)) + geom_tile() + scale_fill_maison_div())$fill
  expect_equal(short[2:3], unname(maison_colors[c("warm_white", "red")]))
  expect_false(short[1] %in% maison_colors[c("charcoal", "plum")])

  shifted <- layer_data(p + scale_fill_maison_div(midpoint = 30))$fill
  expect_equal(shifted[4], maison_colors[["warm_white"]])

  flipped <- layer_data(p + scale_fill_maison_div(reverse = TRUE))$fill
  expect_equal(flipped[c(1, 3, 4)], unname(maison_colors[c("red", "warm_white", "charcoal")]))

  q <- ggplot(df, aes(x, y, colour = z)) + geom_point()
  expect_equal(layer_data(q + scale_colour_maison_div())$colour[3], maison_colors[["warm_white"]])
})

test_that("diverging_green and quiet center on their neutral color", {
  df <- data.frame(x = 1:5, y = 1, z = c(-2, -1, 0, 1, 2))
  p <- ggplot(df, aes(x, y, fill = z)) + geom_tile()
  green <- layer_data(p + scale_fill_maison_div(palette = "diverging_green"))$fill
  expect_equal(green, maison_pal("diverging_green")(5))
  quiet <- layer_data(p + scale_fill_maison_div(palette = "quiet"))$fill
  expect_equal(quiet, maison_pal("quiet")(5))

  # lopsided data and a moved midpoint keep the neutral color on the midpoint
  lopsided <- data.frame(x = 1:3, y = 1, z = c(-1, 0, 8))
  short <- layer_data(
    ggplot(lopsided, aes(x, y, fill = z)) + geom_tile() +
      scale_fill_maison_div(palette = "diverging_green")
  )$fill
  expect_equal(short[2:3], c("#D9CFC7", "#3C6046"))
  expect_false(short[1] %in% c("#463752", "#8A7A8A"))
  shifted <- layer_data(p + scale_fill_maison_div(midpoint = 2, palette = "diverging_green"))$fill
  expect_equal(shifted[5], "#D9CFC7")
  flipped <- layer_data(p + scale_fill_maison_div(reverse = TRUE, palette = "quiet"))$fill
  expect_equal(flipped, rev(maison_pal("quiet")(5)))

  q <- ggplot(df, aes(x, y, colour = z)) + geom_point()
  expect_equal(layer_data(q + scale_colour_maison_div(palette = "quiet"))$colour[3], "#FAF9F7")
  expect_identical(scale_color_maison_div, scale_colour_maison_div)
})

test_that("diverging scales reject bad input", {
  expect_error(scale_fill_maison_div(midpoint = "0"), "single number")
  expect_error(scale_fill_maison_div(midpoint = c(0, 1)), "single number")
  expect_error(scale_colour_maison_div(reverse = "no"), "`TRUE` or `FALSE`")
  expect_error(scale_fill_maison_div(palette = "seq_purple"), "must be one of")
})

test_that("the Likert scale colors an ordered factor, which theme palettes skip", {
  p <- ggplot(likert, aes(share, item, fill = answer)) + geom_col()
  # without the scale, the theme's palette is not used
  expect_false(any(resolved(p + test_theme())$fill %in% maison_colors))
  fill <- unique(layer_data(p + scale_fill_maison_likert())$fill)
  expect_setequal(fill, maison_pal("likert")(5))
  reversed <- layer_data(p + scale_fill_maison_likert(reverse = TRUE))
  expect_equal(reversed$fill[reversed$group == 1][1], maison_colors[["green"]])
})

test_that("the Likert scale keeps unused levels and works from 2 to 11 points", {
  partial <- droplevels(likert[likert$answer != "Neither", ], except = "answer")
  p <- ggplot(partial, aes(share, item, fill = answer)) + geom_col()
  expect_false(maison_colors[["sand"]] %in% layer_data(p + scale_fill_maison_likert())$fill)
  expect_equal(
    sort(unique(layer_data(p + scale_fill_maison_likert())$fill)),
    sort(maison_pal("likert")(5)[-3])
  )

  points <- function(n, ...) {
    df <- data.frame(x = 1, y = 1, a = factor(seq_len(n), ordered = TRUE))
    ggplot(df, aes(x, y, fill = a)) + geom_col() + scale_fill_maison_likert(...)
  }
  for (palette in c("likert", "quiet")) {
    for (n in 2:11) {
      expect_equal(layer_data(points(n, palette = palette))$fill, maison_pal(palette)(n))
    }
    for (n in c(1, 12)) {
      expect_error(ggplot_build(points(n, palette = palette)), "works for 2 to 11 points")
    }
  }
  expect_error(scale_fill_maison_likert(reverse = "yes"), "`TRUE` or `FALSE`")
})

test_that("the quiet Likert scale centers an odd count on warm_white", {
  p <- ggplot(likert, aes(share, item, fill = answer)) + geom_col()
  fill <- layer_data(p + scale_fill_maison_likert(palette = "quiet"))
  expect_setequal(fill$fill, maison_pal("quiet")(5))
  expect_equal(fill$fill[fill$group == 3][1], maison_colors[["warm_white"]])
  reversed <- layer_data(p + scale_fill_maison_likert(palette = "quiet", reverse = TRUE))
  expect_equal(reversed$fill[reversed$group == 1][1], "#465351")
  expect_error(scale_fill_maison_likert(palette = "diverging"), "must be one of")
})

test_that("palette is the first argument of every scale", {
  scales <- list(
    scale_fill_maison_d, scale_colour_maison_d, scale_fill_maison_c, scale_colour_maison_c,
    scale_fill_maison_div, scale_colour_maison_div, scale_fill_maison_likert
  )
  for (scale in scales) expect_equal(names(formals(scale))[1], "palette")
  expect_no_error(scale_fill_maison_likert("quiet"))
  expect_no_error(scale_fill_maison_div("diverging_green"))
})
