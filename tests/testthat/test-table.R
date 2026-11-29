library(tinytable)

html <- function(tab) {
  file <- withr::local_tempfile(fileext = ".html", .local_envir = parent.frame())
  save_tt(tab, file, overwrite = TRUE)
  paste(readLines(file), collapse = "\n")
}

# The bottom rules drawn in the HTML, as "color width" strings.
rules <- function(page) {
  hits <- regmatches(
    page,
    gregexpr("--line-color-bottom: (#[0-9A-Fa-f]{6});[^}]*?--line-width-bottom: ([0-9.]+)em", page, perl = TRUE)
  )[[1]]
  unique(sub(".*bottom: (#[0-9A-Fa-f]{6});.*bottom: ([0-9.]+)em", "\\1 \\2", hits))
}

test_that("theme_madras_tt() works as tt(theme = )", {
  tab <- tt(head(mtcars[1:3], 4), theme = theme_madras_tt)
  expect_s4_class(tab, "tinytable")
  page <- html(tab)
  expect_match(page, 'class="tinytable compact-design-tbl"', fixed = TRUE)
  expect_match(page, "font-weight: bold", fixed = TRUE)
  expect_match(page, "text-align: left", fixed = TRUE)
  expect_match(page, "text-align: right", fixed = TRUE)
})

test_that("rules are hairlines, with a heavier rule under the last row", {
  page <- html(tt(head(mtcars[1:3], 4), theme = theme_madras_tt))
  ink <- madras_colors[["ink"]]
  hairline <- mix_color(madras_colors[["warm-white"]], ink, 3)
  expect_setequal(rules(page), c(paste(ink, "0.05"), paste(hairline, "0.05"), paste(ink, "0.15")))
})

test_that("typeface and size are left to the stylesheet", {
  page <- html(tt(head(mtcars[1:3], 4), theme = theme_madras_tt))
  body <- sub(".*<table", "", page)
  expect_no_match(body, "font-family", fixed = TRUE)
  expect_no_match(body, "font-size", fixed = TRUE)
})

test_that("the first column is left-aligned and the rest right-aligned", {
  out <- save_tt(tt(head(mtcars[1:3], 2), theme = theme_madras_tt), "typst")
  expect_match(out, "(bold: true, align: left,)", fixed = TRUE)
  expect_match(out, "(bold: true, align: right,)", fixed = TRUE)
  restyled <- tt(head(mtcars[1:3], 2), theme = theme_madras_tt) |> style_tt(j = 2:3, align = "l")
  expect_no_match(save_tt(restyled, "typst"), "align: right", fixed = TRUE)
})

test_that("dark draws the rules in warm-white", {
  page <- html(tt(head(mtcars[1:3], 4), theme = function(x, ...) theme_madras_tt(x, dark = TRUE)))
  expect_true(paste(madras_colors[["warm-white"]], "0.15") %in% rules(page))
  expect_false(any(grepl(madras_colors[["ink"]], rules(page), fixed = TRUE)))
})

test_that("one-row and one-column tables work", {
  expect_no_error(html(tt(mtcars[1, 1:3], theme = theme_madras_tt)))
  expect_no_error(html(tt(mtcars[1:3, 1, drop = FALSE], theme = theme_madras_tt)))
  expect_no_error(save_tt(tt(head(mtcars[1:3]), theme = theme_madras_tt, notes = "A note"), "markdown"))
})

test_that("theme_madras_tt() rejects bad input", {
  expect_error(theme_madras_tt(mtcars), "must be a table made by")
  expect_error(theme_madras_tt(tt(mtcars[1:2, 1:2]), dark = 1), "`TRUE` or `FALSE`")
})
