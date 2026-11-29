test_that("register_madras_fonts() reports which families are available", {
  local_mocked_bindings(available_families = function() c("Hanken Grotesk", "ibm plex mono"))
  found <- register_madras_fonts()
  expect_equal(
    found,
    c("Hanken Grotesk" = TRUE, "Newsreader" = FALSE, "IBM Plex Mono" = TRUE)
  )
  expect_invisible(register_madras_fonts())
  expect_equal(register_madras_fonts("Aktiv Grotesk"), c("Aktiv Grotesk" = FALSE))
})

test_that("an installed licensed family counts as available", {
  local_mocked_bindings(available_families = function() "Aktiv Grotesk")
  expect_equal(register_madras_fonts("Aktiv Grotesk"), c("Aktiv Grotesk" = TRUE))
})

test_that("check_madras_fonts() returns the missing families and says how to install them", {
  local_mocked_bindings(available_families = function() c("Hanken Grotesk", "IBM Plex Mono"))
  expect_equal(suppressMessages(check_madras_fonts()), "Newsreader")
  expect_invisible(suppressMessages(check_madras_fonts()))
  expect_snapshot(check_madras_fonts())
  expect_snapshot(check_madras_fonts("Aktiv Grotesk"))
})

test_that("check_madras_fonts() is quiet about guidance when nothing is missing", {
  local_mocked_bindings(available_families = function() unname(madras_fonts))
  expect_snapshot(missing <- check_madras_fonts())
  expect_equal(missing, character())
})

test_that("font functions reject bad input", {
  expect_error(register_madras_fonts(1), "character vector of font family names")
  expect_error(check_madras_fonts(character()), "character vector of font family names")
  expect_error(check_madras_fonts(NA_character_), "character vector of font family names")
})

test_that("the real font lookup returns family names", {
  families <- available_families()
  expect_type(families, "character")
  expect_false(font_available("No Such Family 123"))
})
