library(ggplot2)

test_that("discrete scales apply the chosen palette", {
  p <- ggplot(bars, aes(x, y, fill = group)) + geom_col()
  expect_equal(resolved(p + scale_fill_madras_d())$fill, madras_pal("categorical")(3))
  expect_equal(
    resolved(p + scale_fill_madras_d("sequential", reverse = TRUE))$fill,
    madras_pal("sequential", reverse = TRUE)(3)
  )
  q <- ggplot(bars, aes(x, y, colour = group)) + geom_point()
  expect_equal(resolved(q + scale_colour_madras_d())$colour, madras_pal("categorical")(3))
  expect_identical(scale_color_madras_d, scale_colour_madras_d)
})

test_that("discrete scales pass arguments on and reject unknown palettes", {
  sc <- scale_fill_madras_d(name = "Segment", labels = toupper)
  expect_s3_class(sc, "ScaleDiscrete")
  expect_equal(sc$name, "Segment")
  expect_error(scale_fill_madras_d("rainbow"), "must be one of")
  expect_error(scale_colour_madras_d(reverse = NA), "`TRUE` or `FALSE`")
})

test_that("a categorical scale with too many groups fails clearly at draw time", {
  df <- data.frame(x = letters[1:6], y = 1:6)
  p <- ggplot(df, aes(x, y, fill = x)) + geom_col() + scale_fill_madras_d()
  expect_error(ggplot_build(p), "has 5 colors, but 6 were requested")
})

test_that("continuous scales run through the palette's anchors", {
  p <- ggplot(bars, aes(x, y, fill = y)) + geom_col()
  fill <- resolved(p + scale_fill_madras_c())$fill
  expect_equal(fill[c(1, 2)], unname(madras_colors[c("warm-white", "charcoal")]))
  rev_fill <- resolved(p + scale_fill_madras_c(reverse = TRUE))$fill
  expect_equal(rev_fill[c(1, 2)], unname(madras_colors[c("charcoal", "warm-white")]))

  q <- ggplot(bars, aes(x, y, colour = y)) + geom_point()
  expect_equal(resolved(q + scale_colour_madras_c())$colour[2], madras_colors[["charcoal"]])
  expect_identical(scale_color_madras_c, scale_colour_madras_c)
  expect_error(scale_fill_madras_c("rainbow"), "must be one of")
  expect_error(scale_colour_madras_c(reverse = 1), "`TRUE` or `FALSE`")
})

test_that("diverging scales put the neutral color on the midpoint", {
  df <- data.frame(x = 1:4, y = 1, z = c(-30, -15, 0, 30))
  p <- ggplot(df, aes(x, y, fill = z)) + geom_tile()
  fill <- layer_data(p + scale_fill_madras_div())$fill
  expect_equal(fill, unname(madras_colors[c("charcoal", "plum", "warm-white", "red")]))

  # lopsided data: the neutral color stays on the midpoint, and the short arm
  # stops partway to its pole
  lopsided <- data.frame(x = 1:3, y = 1, z = c(-10, 0, 30))
  short <- layer_data(ggplot(lopsided, aes(x, y, fill = z)) + geom_tile() + scale_fill_madras_div())$fill
  expect_equal(short[2:3], unname(madras_colors[c("warm-white", "red")]))
  expect_false(short[1] %in% madras_colors[c("charcoal", "plum")])

  shifted <- layer_data(p + scale_fill_madras_div(midpoint = 30))$fill
  expect_equal(shifted[4], madras_colors[["warm-white"]])

  flipped <- layer_data(p + scale_fill_madras_div(reverse = TRUE))$fill
  expect_equal(flipped[c(1, 3, 4)], unname(madras_colors[c("red", "warm-white", "charcoal")]))

  q <- ggplot(df, aes(x, y, colour = z)) + geom_point()
  expect_equal(layer_data(q + scale_colour_madras_div())$colour[3], madras_colors[["warm-white"]])
  expect_identical(scale_color_madras_div, scale_colour_madras_div)
})

test_that("diverging scales reject bad input", {
  expect_error(scale_fill_madras_div(midpoint = "0"), "single number")
  expect_error(scale_fill_madras_div(midpoint = c(0, 1)), "single number")
  expect_error(scale_colour_madras_div(reverse = "no"), "`TRUE` or `FALSE`")
})

test_that("the Likert scale colors an ordered factor, which theme palettes skip", {
  p <- ggplot(likert, aes(share, item, fill = answer)) + geom_col()
  # without the scale, the theme's palette is not used
  expect_false(any(resolved(p + test_theme())$fill %in% madras_colors))
  fill <- unique(layer_data(p + scale_fill_madras_likert())$fill)
  expect_setequal(fill, madras_pal("likert")(5))
  reversed <- layer_data(p + scale_fill_madras_likert(reverse = TRUE))
  expect_equal(reversed$fill[reversed$group == 1][1], madras_colors[["green"]])
})

test_that("the Likert scale keeps unused levels and works from 2 to 11 points", {
  partial <- droplevels(likert[likert$answer != "Neither", ], except = "answer")
  p <- ggplot(partial, aes(share, item, fill = answer)) + geom_col()
  expect_false(madras_colors[["sand"]] %in% layer_data(p + scale_fill_madras_likert())$fill)
  expect_equal(
    sort(unique(layer_data(p + scale_fill_madras_likert())$fill)),
    sort(madras_pal("likert")(5)[-3])
  )

  for (n in c(2, 11)) {
    df <- data.frame(x = 1, y = 1, a = factor(seq_len(n), ordered = TRUE))
    q <- ggplot(df, aes(x, y, fill = a)) + geom_col() + scale_fill_madras_likert()
    expect_equal(layer_data(q)$fill, madras_pal("likert")(n))
  }
  for (n in c(1, 12)) {
    df <- data.frame(x = 1, y = 1, a = factor(seq_len(n), ordered = TRUE))
    q <- ggplot(df, aes(x, y, fill = a)) + geom_col() + scale_fill_madras_likert()
    expect_error(ggplot_build(q), "works for 2 to 11 points")
  }
  expect_error(scale_fill_madras_likert(reverse = "yes"), "`TRUE` or `FALSE`")
})
