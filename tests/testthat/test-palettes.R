categorical <- c("plum", "honey", "cobalt", "leaf", "rust", "berry", "mauve", "charcoal")

test_that("maison_pal() returns a function of n", {
  pal <- maison_pal("categorical")
  expect_type(pal, "closure")
  expect_equal(pal(8), unname(maison_colors[categorical]))
  expect_equal(maison_pal()(2), unname(maison_colors[c("plum", "honey")]))
  expect_equal(pal(0), character())
})

test_that("the categorical palette is the eight colors, in order, without red", {
  expect_equal(
    maison_pal("categorical")(8),
    c("#463752", "#DBA940", "#246A9B", "#609B71", "#D4663A", "#9E4B6C", "#7A6880", "#251E2B")
  )
  expect_false(maison_colors[["red"]] %in% maison_pal("categorical")(8))
  expect_equal(maison_pal("categorical")(3), unname(maison_colors[c("plum", "honey", "cobalt")]))
  expect_error(maison_pal("categorical")(9), "categorical palette has 8 colors, but 9 were requested")
})

test_that("categorical_dark is six colors that reach 3:1 on charcoal, by contrast", {
  dark <- maison_pal("categorical_dark")(6)
  expect_equal(dark, c("#DBA940", "#A99AAF", "#609B71", "#D4663A", "#5884AC", "#7A6880"))
  ratios <- contrast_ratio(dark, maison_colors[["charcoal"]])
  expect_true(all(ratios >= 3))
  expect_equal(round(ratios, 2), c(7.51, 6.10, 4.94, 4.43, 4.09, 3.17))
  expect_false(is.unsorted(rev(ratios)))

  # the categorical colors that pass are all there; the two extras are steps
  # of existing ramps
  passing <- contrast_ratio(maison_colors[categorical], maison_colors[["charcoal"]]) >= 3
  expect_equal(categorical[passing], c("honey", "leaf", "rust", "mauve"))
  expect_true(all(maison_colors[categorical[passing]] %in% dark))
  expect_equal(dark[2], maison_pal("quiet_purple")(5)[4])
  expect_equal(dark[5], maison_pal("seq_cobalt")(7)[6])

  expect_equal(maison_pal("categorical_dark")(2), c("#DBA940", "#A99AAF"))
  expect_error(
    maison_pal("categorical_dark")(7),
    "categorical_dark palette has 6 colors, but 7 were requested"
  )
})

test_that("the sequential ramps are the hand-tuned steps, copied exactly", {
  ramps <- list(
    seq_purple  = c("#FAF9F7", "#EFEAEF", "#DAD1DC", "#BEB2C3", "#9C8FA6", "#72637C", "#463752"),
    seq_neutral = c("#FAF9F7", "#EBE8ED", "#D5D0DB", "#B3ABBD", "#8A7F96", "#574A62", "#251E2B"),
    seq_gray    = c("#FAF9F7", "#EFEEEE", "#DADADA", "#B8B6B7", "#8E8B8D", "#57535A", "#251E2B"),
    seq_red     = c("#FAF9F7", "#F8E8E8", "#F0CBCC", "#E4A3A5", "#D6797C", "#CA5054", "#C0292D"),
    seq_honey   = c("#FAF9F7", "#F9F3E8", "#F3E5CA", "#EBD4A6", "#E5C37F", "#E0B65E", "#DBA940"),
    seq_green   = c("#FAF9F7", "#EAF0EB", "#CDDDD1", "#A5C4AD", "#7DAA8A", "#568767", "#3C6046"),
    seq_rust    = c("#FAF9F7", "#F9EBE6", "#F2D2C6", "#E9B5A0", "#E19478", "#DA7B56", "#D4663A")
  )
  for (name in names(ramps)) {
    expect_equal(maison_pal(name)(7), ramps[[name]], info = name)
  }
})

test_that("seq_cobalt runs from warm-white to cobalt, darker at every step", {
  cobalt <- maison_pal("seq_cobalt")(7)
  expect_equal(cobalt[c(1, 7)], unname(maison_colors[c("warm-white", "cobalt")]))
  lightness <- grDevices::convertColor(t(grDevices::col2rgb(cobalt)) / 255, "sRGB", "Lab")[, 1]
  expect_true(all(diff(lightness) < 0))
  # like the hand-tuned ramps, the steps lengthen away from warm-white
  expect_lt(abs(diff(lightness))[1], abs(diff(lightness))[3])
})

test_that("sequential is an alias for seq_purple", {
  expect_equal(maison_pal("sequential")(7), maison_pal("seq_purple")(7))
  expect_equal(maison_pal("sequential")(4), maison_pal("seq_purple")(4))
})

test_that("the diverging, quiet and likert palettes return their colors", {
  expect_equal(
    maison_pal("diverging")(4),
    unname(maison_colors[c("charcoal", "plum", "warm-white", "red")])
  )
  expect_equal(
    maison_pal("diverging_green")(5),
    c("#463752", "#8A7A8A", "#D9CFC7", "#609B71", "#3C6046")
  )
  expect_equal(maison_pal("quiet")(5), c("#514653", "#A99AAF", "#FAF9F7", "#9AAFA9", "#465351"))
  expect_equal(
    maison_pal("quiet_purple")(5),
    c("#251E2B", "#514653", "#7B6C80", "#A99AAF", "#D1C5D8")
  )
  expect_equal(
    maison_pal("quiet_sage")(5),
    c("#2B251E", "#465351", "#807B6C", "#9AAFA9", "#C5D8D1")
  )
  expect_equal(
    maison_pal("likert")(5),
    unname(maison_colors[c("rust", "rust-light", "sand", "green-light", "green")])
  )
})

test_that("the other palettes ramp to any length", {
  seq9 <- maison_pal("sequential")(9)
  expect_length(seq9, 9)
  expect_equal(seq9[c(1, 9)], unname(maison_colors[c("warm-white", "plum")]))
  expect_length(maison_pal("diverging")(11), 11)
  expect_length(maison_pal("quiet_sage")(3), 3)
  expect_false(anyNA(maison_pal("likert")(11)))
})

test_that("an odd likert count centers on sand; an even one has no sand", {
  sand <- maison_colors[["sand"]]
  for (n in c(3, 7, 9, 11)) {
    expect_equal(maison_pal("likert")(n)[(n + 1) / 2], sand)
  }
  expect_false(sand %in% maison_pal("likert")(4))
  expect_equal(maison_pal("likert")(2), unname(maison_colors[c("rust", "green")]))
})

test_that("an odd quiet count centers on warm-white", {
  white <- maison_colors[["warm-white"]]
  for (n in c(3, 5, 7, 9, 11)) {
    expect_equal(maison_pal("quiet")(n)[(n + 1) / 2], white)
  }
  expect_false(white %in% maison_pal("quiet")(4))
  expect_equal(maison_pal("quiet")(2), c("#514653", "#465351"))
})

test_that("reverse flips the order", {
  expect_equal(maison_pal("likert", reverse = TRUE)(5), rev(maison_pal("likert")(5)))
  expect_equal(maison_pal("categorical", reverse = TRUE)(2), unname(maison_colors[c("honey", "plum")]))
})

test_that("maison_pal() rejects bad input", {
  expect_error(maison_pal("rainbow"), "must be one of")
  expect_error(maison_pal("likert", reverse = "yes"), "`TRUE` or `FALSE`")
  expect_error(maison_pal("likert")(2.5), "single whole number")
  expect_error(maison_pal("likert")(-1), "single whole number")
  expect_error(maison_pal("likert")(c(2, 3)), "single whole number")
})

test_that("maison_highlight() names one color per category", {
  values <- maison_highlight(c("Acme", "Bolt", "Core", "Acme"), "Acme")
  expect_equal(
    values,
    c(Acme = maison_colors[["red"]], Bolt = maison_colors[["plum"]], Core = maison_colors[["plum"]])
  )
  two <- maison_highlight(factor(c("a", "b", "c")), c("a", "c"), color = "honey", base = "mauve")
  expect_equal(unname(two), unname(maison_colors[c("honey", "mauve", "honey")]))
})

test_that("maison_highlight() rejects unknown categories and colors", {
  olive <- maison_highlight(c("a", "b"), "a", base = "olive")
  expect_equal(olive, c(a = "#C0292D", b = "#807B6C"))
  expect_error(maison_highlight(c("a", "b"), "z"), "must be in `categories`")
  expect_error(maison_highlight(c("a", "b"), "a", color = "pink"), "Unknown brand color")
  expect_error(maison_highlight(c("a", "b"), "a", base = "#000000"), "Unknown brand color")
})
