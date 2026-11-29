#' Use madras for a document
#'
#' One call in a document's setup chunk: checks the fonts, makes
#' [theme_madras()] the default ggplot2 theme and [theme_madras_tt()] the
#' default tinytable theme. Every chart and table after it picks up the house
#' style with no further calls.
#'
#' @details
#' `use_madras()` sets exactly two pieces of session state: the default
#' ggplot2 theme, with [ggplot2::theme_set()], and the `tinytable_tt_theme`
#' option. It never calls `update_geom_defaults()` or sets `ggplot2.*`
#' options; geom defaults and palettes travel inside the theme.
#'
#' It warns when the session already has `ggplot2.discrete.*` or
#' `ggplot2.continuous.*` options set, because ggplot2 lets those override a
#' theme's palettes, and when `family` is not available.
#'
#' @param family The font family for charts. Any installed family works.
#' @param dark `TRUE` sets charts and table rules for dark slides.
#' @return Invisibly, a list with the previous `theme` and `options`, so the
#'   call can be undone with `ggplot2::theme_set(old$theme)` and
#'   `options(old$options)`.
#' @examples
#' old <- use_madras(family = "sans")
#'
#' library(ggplot2)
#' ggplot(mpg, aes(class, fill = drv)) + geom_bar()
#' tinytable::tt(head(mtcars[1:4]))
#'
#' # put things back
#' theme_set(old$theme)
#' options(old$options)
#' @export
use_madras <- function(family = "Hanken Grotesk", dark = FALSE) {
  if (!rlang::is_string(family)) {
    cli::cli_abort("{.arg family} must be a single font family name.")
  }
  check_flag(dark)

  found <- register_madras_fonts(family)
  if (!found && !family %in% c("", "sans", "serif", "mono")) {
    cli::cli_warn(c(
      "Font family {.val {family}} is not available, so charts will be drawn in a fallback font.",
      i = font_guidance(family)
    ))
  }
  warn_palette_options()

  table_theme <- if (dark) {
    function(x, ...) theme_madras_tt(x, dark = TRUE, ...)
  } else {
    theme_madras_tt
  }
  # ggplot2 repeats the palette-option warning while the theme is built; the
  # one above already said it, with the fix.
  theme <- withCallingHandlers(
    theme_madras(base_family = family, dark = dark),
    warning = function(w) {
      if (grepl("is incompatible with the", conditionMessage(w), fixed = TRUE)) {
        rlang::cnd_muffle(w)
      }
    }
  )
  old_theme <- ggplot2::theme_set(theme)
  old_options <- options(tinytable_tt_theme = table_theme)
  invisible(list(theme = old_theme, options = old_options))
}

# ggplot2 lets these options outrank a theme's palettes: the discrete ones
# silently, the continuous ones with a warning at draw time.
warn_palette_options <- function() {
  set <- grep("^ggplot2\\.(discrete|continuous)\\.", names(options()), value = TRUE)
  if (length(set) > 0) {
    cli::cli_warn(c(
      "{cli::qty(length(set))}The option{?s} {.code {set}} {?is/are} set and will override the madras palettes.",
      i = "Remove {cli::qty(length(set))}{?it/them} with {.code options({paste0(set, ' = NULL', collapse = ', ')})}."
    ))
  }
  invisible(set)
}
