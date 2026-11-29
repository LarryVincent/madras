test_that("madras_pal() returns a function of n", {
  pal <- madras_pal("categorical")
  expect_type(pal, "closure")
  expect_equal(pal(5), unname(madras_colors[c("red", "plum", "mauve", "honey", "charcoal")]))
  expect_equal(madras_pal()(2), unname(madras_colors[c("red", "plum")]))
  expect_equal(pal(0), character())
})

test_that("each palette returns its anchors at its natural length", {
  expect_equal(
    madras_pal("sequential")(4),
    unname(madras_colors[c("warm-white", "mauve", "plum", "charcoal")])
  )
  expect_equal(
    madras_pal("diverging")(4),
    unname(madras_colors[c("charcoal", "plum", "warm-white", "red")])
  )
  expect_equal(
    madras_pal("likert")(5),
    unname(madras_colors[c("rust", "rust-light", "sand", "green-light", "green")])
  )
})

test_that("categorical takes the first n and errors past its anchors", {
  expect_equal(madras_pal("categorical")(3), unname(madras_colors[c("red", "plum", "mauve")]))
  expect_error(madras_pal("categorical")(6), "has 5 colors, but 6 were requested")
})

test_that("the other palettes ramp to any length", {
  seq9 <- madras_pal("sequential")(9)
  expect_length(seq9, 9)
  expect_equal(seq9[c(1, 9)], unname(madras_colors[c("warm-white", "charcoal")]))
  expect_length(madras_pal("diverging")(11), 11)
  expect_false(anyNA(madras_pal("likert")(11)))
})

test_that("an odd likert count centers on sand; an even one has no sand", {
  sand <- madras_colors[["sand"]]
  for (n in c(3, 7, 9, 11)) {
    expect_equal(madras_pal("likert")(n)[(n + 1) / 2], sand)
  }
  expect_false(sand %in% madras_pal("likert")(4))
  expect_equal(madras_pal("likert")(2), unname(madras_colors[c("rust", "green")]))
})

test_that("reverse flips the order", {
  expect_equal(madras_pal("likert", reverse = TRUE)(5), rev(madras_pal("likert")(5)))
  expect_equal(madras_pal("categorical", reverse = TRUE)(2), unname(madras_colors[c("plum", "red")]))
})

test_that("madras_pal() rejects bad input", {
  expect_error(madras_pal("rainbow"), "must be one of")
  expect_error(madras_pal("likert", reverse = "yes"), "`TRUE` or `FALSE`")
  expect_error(madras_pal("likert")(2.5), "single whole number")
  expect_error(madras_pal("likert")(-1), "single whole number")
  expect_error(madras_pal("likert")(c(2, 3)), "single whole number")
})

test_that("madras_highlight() names one color per category", {
  values <- madras_highlight(c("Acme", "Bolt", "Core", "Acme"), "Acme")
  expect_equal(
    values,
    c(Acme = madras_colors[["red"]], Bolt = madras_colors[["plum"]], Core = madras_colors[["plum"]])
  )
  two <- madras_highlight(factor(c("a", "b", "c")), c("a", "c"), color = "honey", base = "mauve")
  expect_equal(unname(two), unname(madras_colors[c("honey", "mauve", "honey")]))
})

test_that("madras_highlight() rejects unknown categories and colors", {
  expect_error(madras_highlight(c("a", "b"), "z"), "must be in `categories`")
  expect_error(madras_highlight(c("a", "b"), "a", color = "pink"), "Unknown brand color")
  expect_error(madras_highlight(c("a", "b"), "a", base = "#000000"), "Unknown brand color")
})
