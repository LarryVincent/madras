library(ggplot2)

test_that("use_madras() sets the ggplot theme and the tinytable theme", {
  local_madras_state()
  withr::local_options(tinytable_tt_theme = NULL)
  before <- theme_get()

  old <- use_madras(family = "sans")
  expect_equal(theme_get()$plot.background@fill, madras_colors[["warm-white"]])
  expect_equal(theme_get()$text@family, "sans")
  expect_identical(getOption("tinytable_tt_theme"), theme_madras_tt)
  expect_identical(old$theme, before)
  expect_named(old, c("theme", "options"))
  expect_null(old$options$tinytable_tt_theme)

  # plots and tables pick the style up with no further calls
  p <- ggplot(bars, aes(x, y, fill = group)) + geom_col()
  expect_equal(resolved(p)$fill, madras_pal("categorical")(3))
  file <- withr::local_tempfile(fileext = ".html")
  tinytable::save_tt(tinytable::tt(head(mtcars[1:3])), file)
  expect_match(paste(readLines(file), collapse = ""), "compact-design-tbl", fixed = TRUE)
})

test_that("use_madras() can be undone from its return value", {
  local_madras_state()
  withr::local_options(tinytable_tt_theme = NULL)
  before <- theme_get()
  old <- use_madras(family = "sans")
  theme_set(old$theme)
  options(old$options)
  expect_identical(theme_get(), before)
  expect_null(getOption("tinytable_tt_theme"))
})

test_that("use_madras() changes nothing but the theme and the tinytable option", {
  local_madras_state()
  snapshot <- function() {
    opts <- options()
    list(
      options = opts[setdiff(names(opts), "tinytable_tt_theme")],
      text = GeomText$default_aes,
      col = GeomCol$default_aes
    )
  }
  before <- snapshot()
  use_madras(family = "sans")
  expect_identical(snapshot(), before)
})

test_that("dark applies to charts and tables", {
  local_madras_state()
  use_madras(family = "sans", dark = TRUE)
  expect_equal(theme_get()$plot.background@fill, madras_colors[["charcoal"]])
  file <- withr::local_tempfile(fileext = ".html")
  tinytable::save_tt(tinytable::tt(head(mtcars[1:3])), file)
  expect_match(
    paste(readLines(file), collapse = ""),
    paste0("--line-color-bottom: ", madras_colors[["warm-white"]]),
    fixed = TRUE
  )
})

test_that("use_madras() warns about options that override theme palettes", {
  local_madras_state()
  withr::local_options(ggplot2.discrete.fill = NULL, ggplot2.continuous.colour = NULL)
  expect_no_warning(use_madras(family = "sans"))

  withr::local_options(ggplot2.discrete.fill = c("red", "blue", "green"))
  expect_warning(use_madras(family = "sans"), "ggplot2.discrete.fill")
  withr::local_options(ggplot2.continuous.colour = "viridis")
  expect_snapshot(invisible(use_madras(family = "sans")))
})

test_that("use_madras() warns once when the family is missing and falls back to sans", {
  local_madras_state()
  withr::local_options(rlib_warning_verbosity = "verbose")
  local_mocked_bindings(available_families = function() "Newsreader")
  expect_warning(use_madras(), "\"Hanken Grotesk\" is not available")
  expect_equal(theme_get()$text@family, "sans")
  expect_warning(use_madras("Aktiv Grotesk"), "install it on this machine")
  expect_no_warning(use_madras("Newsreader"))
  expect_equal(theme_get()$text@family, "Newsreader")
  expect_no_warning(use_madras("sans"))

  # one warning, not one from use_madras() and another from the theme
  family <- "No Such Family 0f3a9c"
  warnings <- character()
  withCallingHandlers(
    use_madras(family),
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  expect_length(warnings, 1)
  expect_equal(theme_get()$text@family, "sans")
  expect_snapshot(invisible(use_madras(family)))
})

test_that("use_madras(fallback = FALSE) keeps the requested family", {
  local_madras_state()
  withr::local_options(rlib_warning_verbosity = "verbose")
  family <- "No Such Family 0f3a9c"
  expect_warning(use_madras(family, fallback = FALSE), "`fallback = FALSE` keeps it")
  expect_equal(theme_get()$text@family, family)
  expect_error(use_madras(fallback = "no"), "`TRUE` or `FALSE`")
})

test_that("use_madras() passes background on to the theme", {
  local_madras_state()
  use_madras(family = "sans", background = "transparent")
  expect_equal(theme_get()$plot.background@fill, "transparent")
  expect_s3_class(theme_get()$panel.background, "ggplot2::element_blank")
  use_madras(family = "sans", background = "#FFFFFF", dark = TRUE)
  expect_equal(theme_get()$plot.background@fill, "#FFFFFF")
  expect_equal(theme_get()$text@colour, madras_colors[["warm-white"]])
  use_madras(family = "sans")
  expect_equal(theme_get()$plot.background@fill, madras_colors[["warm-white"]])
  expect_error(use_madras(family = "sans", background = "nope"), "`background` must be")
})

test_that("use_madras() rejects bad input", {
  local_madras_state()
  expect_error(use_madras(family = c("a", "b")), "single font family name")
  expect_error(use_madras(family = NULL), "single font family name")
  expect_error(use_madras(dark = NA), "`TRUE` or `FALSE`")
})
