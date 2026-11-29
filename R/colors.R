#' madras brand colors
#'
#' The house palette: Twill's `_brand.yml` colors, plus the four added in
#' madras 0.2.0. Charts and tables take every color from here, so no report
#' hard-codes a hex value.
#'
#' | Name | Role |
#' | --- | --- |
#' | `charcoal` | violet-black: dark slides, strongest text |
#' | `plum` | the workhorse data color |
#' | `mauve` | secondary data color, quiet annotation |
#' | `red` | the highlight: one thing per chart. Reserved for emphasis, so not a categorical color |
#' | `honey` | second categorical color |
#' | `cobalt`, `leaf`, `berry` | categorical colors |
#' | `olive` | context color for highlight charts: `madras_highlight(base = "olive")` |
#' | `warm-white` | slide and plot background |
#' | `ink` | body text and titles |
#' | `rust`, `rust-light`, `sand`, `green-light`, `green` | the five Likert steps, disagree to agree. Rust is also a categorical color |
#'
#' @format A named character vector of 16 hex codes.
#' @seealso [madras_pal()] for the palettes built from these colors.
#' @examples
#' madras_colors
#' madras_colors[["plum"]]
#' @export
madras_colors <- c(
  charcoal      = "#251E2B",
  plum          = "#463752",
  mauve         = "#7A6880",
  red           = "#C0292D",
  honey         = "#DBA940",
  `warm-white`  = "#FAF9F7",
  ink           = "#28282B",
  rust          = "#D4663A",
  `rust-light`  = "#E19478",
  sand          = "#EBD4A6",
  `green-light` = "#7DAA8A",
  green         = "#3C6046",
  cobalt        = "#246A9B",
  leaf          = "#609B71",
  berry         = "#9E4B6C",
  olive         = "#807B6C"
)

# Brand colors by name. Stops on an unknown name, so a typo can't silently
# draw the wrong color.
brand_color <- function(name, arg = rlang::caller_arg(name), call = rlang::caller_env()) {
  if (!is.character(name) || anyNA(name)) {
    cli::cli_abort("{.arg {arg}} must be a character vector of brand color names.", call = call)
  }
  unknown <- setdiff(name, names(madras_colors))
  if (length(unknown) > 0) {
    cli::cli_abort(
      c(
        "{cli::qty(length(unknown))}Unknown brand color{?s} in {.arg {arg}}: {.val {unknown}}.",
        i = "Choose from {.val {names(madras_colors)}}."
      ),
      call = call
    )
  }
  unname(madras_colors[name])
}

# Step `step` of a 10-step ramp from `from` to `to`. Twill's rule for the
# greys it needs (grid lines, table hairlines): the text color mixed most of
# the way into the background.
mix_color <- function(from, to, step) {
  grDevices::colorRampPalette(c(from, to))(10)[step]
}

# The two surfaces a chart or table can sit on.
surface <- function(dark = FALSE) {
  if (dark) {
    list(background = madras_colors[["charcoal"]], text = madras_colors[["warm-white"]])
  } else {
    list(background = madras_colors[["warm-white"]], text = madras_colors[["ink"]])
  }
}

check_flag <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort("{.arg {arg}} must be `TRUE` or `FALSE`.", call = call)
  }
}
