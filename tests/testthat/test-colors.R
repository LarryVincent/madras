test_that("madras_colors is Twill's palette, transcribed exactly", {
  expect_named(
    madras_colors,
    c(
      "charcoal", "plum", "mauve", "red", "honey", "warm-white", "ink",
      "rust", "rust-light", "sand", "green-light", "green"
    )
  )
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
