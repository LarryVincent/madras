library(ggplot2)

test_that("set_maison() sets the ggplot theme and the tinytable theme", {
  local_maison_state()
  withr::local_options(tinytable_tt_theme = NULL)
  before <- theme_get()

  old <- set_maison(base_family = "sans")
  expect_equal(theme_get()$plot.background@fill, maison_colors[["warm_white"]])
  expect_equal(theme_get()$text@family, "sans")
  expect_identical(getOption("tinytable_tt_theme"), theme_maison_tt)
  expect_identical(old$theme, before)
  expect_named(old, c("theme", "options"))
  expect_null(old$options$tinytable_tt_theme)

  # plots and tables pick the style up with no further calls
  p <- ggplot(bars, aes(x, y, fill = group)) + geom_col()
  expect_equal(resolved(p)$fill, maison_pal("categorical")(3))
  file <- withr::local_tempfile(fileext = ".html")
  tinytable::save_tt(tinytable::tt(head(mtcars[1:3])), file)
  expect_match(paste(readLines(file), collapse = ""), "compact-design-tbl", fixed = TRUE)
})

test_that("set_maison() can be undone from its return value", {
  local_maison_state()
  withr::local_options(tinytable_tt_theme = NULL)
  before <- theme_get()
  old <- set_maison(base_family = "sans")
  theme_set(old$theme)
  options(old$options)
  expect_identical(theme_get(), before)
  expect_null(getOption("tinytable_tt_theme"))
})

test_that("set_maison() changes nothing but the theme and the tinytable option", {
  local_maison_state()
  snapshot <- function() {
    opts <- options()
    list(
      options = opts[setdiff(names(opts), "tinytable_tt_theme")],
      text = GeomText$default_aes,
      col = GeomCol$default_aes
    )
  }
  before <- snapshot()
  set_maison(base_family = "sans")
  expect_identical(snapshot(), before)
})

test_that("dark applies to charts and tables", {
  local_maison_state()
  set_maison(base_family = "sans", dark = TRUE)
  expect_equal(theme_get()$plot.background@fill, maison_colors[["charcoal"]])
  file <- withr::local_tempfile(fileext = ".html")
  tinytable::save_tt(tinytable::tt(head(mtcars[1:3])), file)
  expect_match(
    paste(readLines(file), collapse = ""),
    paste0("--line-color-bottom: ", maison_colors[["warm_white"]]),
    fixed = TRUE
  )
})

test_that("set_maison() warns about options that override theme palettes", {
  local_maison_state()
  withr::local_options(ggplot2.discrete.fill = NULL, ggplot2.continuous.colour = NULL)
  expect_no_warning(set_maison(base_family = "sans"))

  withr::local_options(ggplot2.discrete.fill = c("red", "blue", "green"))
  expect_warning(set_maison(base_family = "sans"), "ggplot2.discrete.fill")
  withr::local_options(ggplot2.continuous.colour = "viridis")
  expect_snapshot(invisible(set_maison(base_family = "sans")))
})

test_that("set_maison() warns once when the family is missing and falls back to sans", {
  local_maison_state()
  withr::local_options(rlib_warning_verbosity = "verbose")
  local_mocked_bindings(available_families = function() "Newsreader")
  expect_warning(set_maison(), "\"Hanken Grotesk\" is not available")
  expect_equal(theme_get()$text@family, "sans")
  expect_warning(set_maison("Aktiv Grotesk"), "install it on this machine")
  expect_no_warning(set_maison("Newsreader"))
  expect_equal(theme_get()$text@family, "Newsreader")
  expect_no_warning(set_maison("sans"))

  # one warning, not one from set_maison() and another from the theme
  family <- "No Such Family 0f3a9c"
  warnings <- character()
  withCallingHandlers(
    set_maison(family),
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  expect_length(warnings, 1)
  expect_equal(theme_get()$text@family, "sans")
  expect_snapshot(invisible(set_maison(family)))
})

test_that("set_maison(fallback = FALSE) keeps the requested family", {
  local_maison_state()
  withr::local_options(rlib_warning_verbosity = "verbose")
  family <- "No Such Family 0f3a9c"
  expect_warning(set_maison(family, fallback = FALSE), "`fallback = FALSE` keeps it")
  expect_equal(theme_get()$text@family, family)
  expect_error(set_maison(fallback = "no"), "`TRUE` or `FALSE`")
})

test_that("set_maison() passes background on to the theme", {
  local_maison_state()
  set_maison(base_family = "sans", background = "transparent")
  expect_equal(theme_get()$plot.background@fill, "transparent")
  expect_s3_class(theme_get()$panel.background, "ggplot2::element_blank")
  set_maison(base_family = "sans", background = "#FFFFFF", dark = TRUE)
  expect_equal(theme_get()$plot.background@fill, "#FFFFFF")
  expect_equal(theme_get()$text@colour, maison_colors[["warm_white"]])
  set_maison(base_family = "sans")
  expect_equal(theme_get()$plot.background@fill, maison_colors[["warm_white"]])
  expect_error(set_maison(base_family = "sans", background = "nope"), "`background` must be")
})

test_that("set_maison() rejects bad input", {
  local_maison_state()
  expect_error(set_maison(base_family = c("a", "b")), "single font family name")
  expect_error(set_maison(base_family = NULL), "single font family name")
  expect_error(set_maison(dark = NA), "`TRUE` or `FALSE`")
})

test_that("set_maison() passes plot_margin to the theme", {
  local_maison_state()
  set_maison(base_family = "sans")
  expect_equal(as.numeric(ggplot2::theme_get()$plot.margin), rep(0, 4))
  set_maison(base_family = "sans", plot_margin = ggplot2::margin(10, 20, 10, 20))
  expect_equal(as.numeric(ggplot2::theme_get()$plot.margin), c(10, 20, 10, 20))
})
