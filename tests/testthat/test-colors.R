test_that("maison_colors is Twill's palette plus the 0.2.0 colors and the 0.3.0 extras", {
  expect_named(
    maison_colors,
    c(
      "charcoal", "plum", "mauve", "red", "honey", "warm-white", "ink",
      "rust", "rust-light", "sand", "green-light", "green",
      "cobalt", "leaf", "berry", "olive", "indigo", "petrol"
    )
  )
  expect_equal(unname(maison_colors[c("indigo", "petrol")]), c("#264884", "#2D7F9A"))
  # the extras are in no palette
  expect_false(any(maison_colors[c("indigo", "petrol")] %in% unlist(maison_palettes)))
  expect_equal(
    unname(maison_colors[c("cobalt", "leaf", "berry", "olive")]),
    c("#246A9B", "#609B71", "#9E4B6C", "#807B6C")
  )
  # the brand red is unchanged
  expect_equal(maison_colors[["red"]], "#C0292D")
  expect_equal(maison_colors[["plum"]], "#463752")
  expect_equal(maison_colors[["warm-white"]], "#FAF9F7")
  expect_equal(maison_colors[["green-light"]], "#7DAA8A")
  expect_match(maison_colors, "^#[0-9A-F]{6}$")
})

test_that("brand_color() looks colors up by name and rejects typos", {
  expect_equal(brand_color(c("red", "plum")), c("#C0292D", "#463752"))
  expect_error(brand_color("purple"), "Unknown brand color")
  expect_error(brand_color(1), "character vector")
})

test_that("contrast_ratio() is the WCAG ratio, vectorized", {
  expect_equal(contrast_ratio("#000000", "#FFFFFF"), 21)
  expect_equal(contrast_ratio("#FFFFFF", "#000000"), 21)
  expect_equal(contrast_ratio("#777777", "#777777"), 1)
  expect_equal(round(contrast_ratio(c("#246A9B", "#9E4B6C"), "#251E2B"), 2), c(2.78, 2.83))
})

test_that("maison_label_color() returns ink on light fills and warm-white on dark ones", {
  ink <- maison_colors[["ink"]]
  white <- maison_colors[["warm-white"]]
  expect_equal(maison_label_color("#FAF9F7"), ink)
  expect_equal(maison_label_color("#251E2B"), white)
  expect_equal(maison_label_color(c("white", "black")), c(ink, white))
  expect_equal(maison_label_color(character()), character())
  expect_equal(maison_label_color(factor("black")), white)

  # each choice is the higher-contrast one, for every palette color
  fills <- unique(unlist(maison_palettes))
  chosen <- maison_label_color(fills)
  other <- ifelse(chosen == ink, white, ink)
  expect_true(all(contrast_ratio(fills, chosen) >= contrast_ratio(fills, other)))
  expect_equal(
    maison_label_color(maison_pal("likert")(5)),
    c(ink, ink, ink, ink, white)
  )
})

test_that("maison_label_color() rejects anything that is not a color", {
  expect_error(maison_label_color("not-a-color"), "must be a vector of colors")
  expect_error(maison_label_color(NA_character_), "must be a vector of colors")
  expect_error(maison_label_color(c("#FFFFFF", NA)), "must be a vector of colors")
  expect_error(maison_label_color(1), "must be a vector of colors")
})
