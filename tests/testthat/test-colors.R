test_that("madras_colors is Twill's palette plus the 0.2.0 colors", {
  expect_named(
    madras_colors,
    c(
      "charcoal", "plum", "mauve", "red", "honey", "warm-white", "ink",
      "rust", "rust-light", "sand", "green-light", "green",
      "cobalt", "leaf", "berry", "olive"
    )
  )
  expect_equal(
    unname(madras_colors[c("cobalt", "leaf", "berry", "olive")]),
    c("#246A9B", "#609B71", "#9E4B6C", "#807B6C")
  )
  # the brand red is unchanged
  expect_equal(madras_colors[["red"]], "#C0292D")
  expect_equal(madras_colors[["plum"]], "#463752")
  expect_equal(madras_colors[["warm-white"]], "#FAF9F7")
  expect_equal(madras_colors[["green-light"]], "#7DAA8A")
  expect_match(madras_colors, "^#[0-9A-F]{6}$")
})

test_that("brand_color() looks colors up by name and rejects typos", {
  expect_equal(brand_color(c("red", "plum")), c("#C0292D", "#463752"))
  expect_error(brand_color("purple"), "Unknown brand color")
  expect_error(brand_color(1), "character vector")
})
