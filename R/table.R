#' The maison tinytable theme
#'
#' The house table: hairline rules between rows, a heavier rule under the last
#' row, bold column headers, and the first column left-aligned with the rest
#' right-aligned. Use it for one table with `tt(df, theme = theme_maison_tt)`,
#' or for every table in a document with [set_maison()].
#'
#' @details
#' The theme draws only what a stylesheet cannot know: where the rules go, the
#' bold header row and the column alignment. Typeface and size are left to
#' CSS. In HTML the table carries the classes `tinytable` and
#' `compact-design-tbl`, which the Tweed and Twill stylesheets set in IBM Plex
#' Mono; elsewhere the table inherits the document's font.
#'
#' The rules are placed when the theme is applied, from the table's size at
#' that moment. Rows added afterwards, for example with
#' `tinytable::group_tt(i = )`, do not move the heavier closing rule.
#'
#' To change the alignment, style the table afterwards, for example
#' `tinytable::style_tt(tab, j = 2, align = "l")`.
#'
#' @param x A table made by [tinytable::tt()].
#' @param dark `TRUE` draws the rules in warm_white, for tables on dark
#'   slides.
#' @param ... Ignored. Present because tinytable calls a theme as
#'   `theme(x, ...)`.
#' @return The styled tinytable.
#' @examples
#' library(tinytable)
#' tt(head(mtcars[1:4]), theme = theme_maison_tt)
#' @export
theme_maison_tt <- function(x, dark = FALSE, ...) {
  if (!inherits(x, "tinytable")) {
    cli::cli_abort("{.arg x} must be a table made by {.fn tinytable::tt}, not {.obj_type_friendly {x}}.")
  }
  check_flag(dark)
  n <- nrow(x)
  k <- ncol(x)
  on <- surface(dark)
  hairline <- mix_color(on$background, on$text, 3)

  x <- tinytable::theme_html(x, class = "tinytable compact-design-tbl")
  x <- tinytable::style_tt(x, i = 0, bold = TRUE)
  x <- tinytable::style_tt(x, i = 0, line = "b", line_width = 0.05, line_color = on$text)
  if (n > 1) {
    x <- tinytable::style_tt(
      x, i = seq_len(n - 1), line = "b", line_width = 0.05, line_color = hairline
    )
  }
  x <- tinytable::style_tt(x, i = n, line = "b", line_width = 0.15, line_color = on$text)
  x <- tinytable::style_tt(x, i = 0:n, j = 1, align = "l")
  if (k > 1) {
    x <- tinytable::style_tt(x, i = 0:n, j = 2:k, align = "r")
  }
  x
}
