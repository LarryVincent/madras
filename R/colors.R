#' maison brand colors
#'
#' The house palette: Twill's `_brand.yml` colors, the four added in maison
#' 0.2.0 and two extras added in 0.3.0. Charts and tables take every color
#' from here, so no report hard-codes a hex value.
#'
#' | Name | Role |
#' | --- | --- |
#' | `charcoal` | violet-black: dark slides, strongest text |
#' | `plum` | the workhorse data color |
#' | `mauve` | secondary data color, quiet annotation |
#' | `red` | the highlight: one thing per chart. Reserved for emphasis, so not a categorical color |
#' | `honey` | second categorical color |
#' | `cobalt`, `leaf`, `berry` | categorical colors |
#' | `olive` | context color for highlight charts: `maison_highlight(base = "olive")` |
#' | `warm_white` | slide and plot background |
#' | `ink` | body text and titles |
#' | `rust`, `rust_light`, `sand`, `green_light`, `green` | the five Likert steps, disagree to agree. Rust is also a categorical color |
#' | `indigo`, `petrol` | extras for one-off use, such as a single annotation or a second highlight. Not in any palette, so no chart uses them unless asked |
#'
#' @format A named character vector of 18 hex codes.
#' @seealso [maison_pal()] for the palettes built from these colors.
#' @examples
#' maison_colors
#' maison_colors[["plum"]]
#' @export
maison_colors <- c(
  charcoal      = "#251E2B",
  plum          = "#463752",
  mauve         = "#7A6880",
  red           = "#C0292D",
  honey         = "#DBA940",
  `warm_white`  = "#FAF9F7",
  ink           = "#28282B",
  rust          = "#D4663A",
  `rust_light`  = "#E19478",
  sand          = "#EBD4A6",
  `green_light` = "#7DAA8A",
  green         = "#3C6046",
  cobalt        = "#246A9B",
  leaf          = "#609B71",
  berry         = "#9E4B6C",
  olive         = "#807B6C",
  indigo        = "#264884",
  petrol        = "#2D7F9A"
)

# Brand colors by name. Stops on an unknown name, so a typo can't silently
# draw the wrong color.
brand_color <- function(name, arg = rlang::caller_arg(name), call = rlang::caller_env()) {
  if (!is.character(name) || anyNA(name)) {
    cli::cli_abort("{.arg {arg}} must be a character vector of brand color names.", call = call)
  }
  unknown <- setdiff(name, names(maison_colors))
  if (length(unknown) > 0) {
    cli::cli_abort(
      c(
        "{cli::qty(length(unknown))}Unknown brand color{?s} in {.arg {arg}}: {.val {unknown}}.",
        i = "Choose from {.val {names(maison_colors)}}."
      ),
      call = call
    )
  }
  unname(maison_colors[name])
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
    list(background = maison_colors[["charcoal"]], text = maison_colors[["warm_white"]])
  } else {
    list(background = maison_colors[["warm_white"]], text = maison_colors[["ink"]])
  }
}

# WCAG 2 relative luminance of each color, from 0 (black) to 1 (white).
luminance <- function(color) {
  channel <- grDevices::col2rgb(color) / 255
  channel <- ifelse(channel <= 0.04045, channel / 12.92, ((channel + 0.055) / 1.055)^2.4)
  drop(c(0.2126, 0.7152, 0.0722) %*% channel)
}

# WCAG 2 contrast ratio, from 1 (the same color) to 21 (black on white).
# Vectorized over both arguments.
contrast_ratio <- function(a, b) {
  la <- luminance(a)
  lb <- luminance(b)
  (pmax(la, lb) + 0.05) / (pmin(la, lb) + 0.05)
}

#' Pick a readable label color for a fill
#'
#' For labels drawn inside bars, tiles or other filled shapes: returns ink
#' for a light fill and warm_white for a dark one, whichever has the higher
#' WCAG contrast ratio against that fill. It is vectorized, so it works on a
#' whole column of fills.
#'
#' @details
#' Inside `aes()`, wrap the call in [ggplot2::after_scale()] so it sees the
#' fill colors the scale has chosen:
#' `aes(colour = after_scale(maison_label_color(fill)))`. The label layer
#' needs the same `fill` mapping as the bars, even though text draws no fill;
#' ggplot2 notes that `geom_text()` ignores it.
#'
#' A translucent fill is judged as if it were opaque, because the function
#' cannot know what is behind it.
#'
#' @param fill A vector of colors: hex codes or R color names.
#' @return A character vector of hex codes, the same length as `fill`.
#' @seealso [maison_colors] for the two label colors.
#' @examples
#' maison_label_color(c("#463752", "#DBA940", "#FAF9F7"))
#' maison_label_color(maison_pal("likert")(5))
#'
#' library(ggplot2)
#' df <- data.frame(brand = c("Acme", "Bolt", "Core"), share = c(42, 31, 27))
#' ggplot(df, aes(share, brand, fill = brand)) +
#'   geom_col(show.legend = FALSE) +
#'   geom_text(
#'     aes(label = share, colour = after_scale(maison_label_color(fill))),
#'     hjust = 1.4
#'   ) +
#'   theme_maison(base_family = "sans", grid = "X")
#' @export
maison_label_color <- function(fill) {
  valid <- (is.character(fill) || is.factor(fill)) && !anyNA(fill) &&
    !inherits(try(grDevices::col2rgb(fill), silent = TRUE), "try-error")
  if (!valid) {
    cli::cli_abort(
      "{.arg fill} must be a vector of colors, such as {.val #463752} or {.val white}, with no missing values."
    )
  }
  fill <- as.character(fill)
  ink <- maison_colors[["ink"]]
  white <- maison_colors[["warm_white"]]
  label <- rep(white, length(fill))
  label[contrast_ratio(fill, ink) >= contrast_ratio(fill, white)] <- ink
  label
}

check_flag <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort("{.arg {arg}} must be `TRUE` or `FALSE`.", call = call)
  }
}
