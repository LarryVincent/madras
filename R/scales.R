#' Discrete maison scales
#'
#' [theme_maison()] already makes the categorical palette the default for
#' discrete fills and colors. Use these scales when a chart needs a different
#' palette, a reversed one, or scale arguments such as `labels` or `limits`.
#'
#' @param palette A palette name; see [maison_pal()].
#' @param reverse `TRUE` flips the order of the colors.
#' @param ... Passed to [ggplot2::discrete_scale()].
#' @return A ggplot2 scale.
#' @seealso [scale_fill_maison_likert()] for agreement scales.
#' @examples
#' library(ggplot2)
#' ggplot(mpg, aes(class, fill = drv)) +
#'   geom_bar() +
#'   scale_fill_maison_d(reverse = TRUE) +
#'   theme_maison(base_family = "sans")
#' @export
scale_fill_maison_d <- function(palette = "categorical", reverse = FALSE, ...) {
  ggplot2::discrete_scale("fill", palette = maison_pal(palette, reverse), ...)
}

#' @rdname scale_fill_maison_d
#' @export
scale_colour_maison_d <- function(palette = "categorical", reverse = FALSE, ...) {
  ggplot2::discrete_scale("colour", palette = maison_pal(palette, reverse), ...)
}

#' @rdname scale_fill_maison_d
#' @export
scale_color_maison_d <- scale_colour_maison_d

#' Continuous maison scales
#'
#' Gradients through a palette's colors, for heatmaps and other continuous
#' fills. [theme_maison()] already makes `"seq_purple"` the default; use these
#' to reverse it, pick another ramp such as `"seq_cobalt"` or `"quiet_sage"`,
#' or pass scale arguments.
#'
#' @param palette A palette name; see [maison_pal()]. For a scale centered on
#'   a midpoint, use [scale_fill_maison_div()].
#' @inheritParams scale_fill_maison_d
#' @param ... Passed to [ggplot2::scale_fill_gradientn()] or
#'   [ggplot2::scale_colour_gradientn()].
#' @return A ggplot2 scale.
#' @examples
#' library(ggplot2)
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_raster() +
#'   scale_fill_maison_c("seq_cobalt") +
#'   theme_maison(base_family = "sans", grid = "")
#' @export
scale_fill_maison_c <- function(palette = "seq_purple", reverse = FALSE, ...) {
  ggplot2::scale_fill_gradientn(colours = gradient_colors(palette, reverse), ...)
}

#' @rdname scale_fill_maison_c
#' @export
scale_colour_maison_c <- function(palette = "seq_purple", reverse = FALSE, ...) {
  ggplot2::scale_colour_gradientn(colours = gradient_colors(palette, reverse), ...)
}

#' @rdname scale_fill_maison_c
#' @export
scale_color_maison_c <- scale_colour_maison_c

gradient_colors <- function(palette, reverse, call = rlang::caller_env()) {
  palette <- resolve_palette(palette, call = call)
  check_flag(reverse, call = call)
  anchors <- palette_anchors(palette)
  if (reverse) rev(anchors) else anchors
}

#' Diverging maison scales
#'
#' A gradient with two poles around a neutral color. The neutral color always
#' lands on `midpoint`, however lopsided the data.
#'
#' | Palette | Poles | Use |
#' | --- | --- | --- |
#' | `"diverging"` | charcoal and red, around warm_white | the default |
#' | `"diverging_green"` | plum and green | when the high end is good news |
#' | `"quiet"` | muted purple and muted sage, around a light gray | no good or bad direction, such as "prefer A" against "prefer B" |
#'
#' @param palette `"diverging"`, `"diverging_green"` or `"quiet"`.
#' @param midpoint The data value drawn in the neutral color.
#' @param reverse `TRUE` swaps the poles.
#' @param ... Passed to [ggplot2::scale_fill_gradientn()] or
#'   [ggplot2::scale_colour_gradientn()].
#' @return A ggplot2 scale.
#' @examples
#' library(ggplot2)
#' df <- expand.grid(x = 1:6, y = 1:4)
#' df$change <- seq(-10, 30, length.out = nrow(df))
#' ggplot(df, aes(x, y, fill = change)) +
#'   geom_tile() +
#'   scale_fill_maison_div("diverging_green") +
#'   theme_maison(base_family = "sans", grid = "")
#' @export
scale_fill_maison_div <- function(palette = "diverging", midpoint = 0, reverse = FALSE, ...) {
  diverging_scale(ggplot2::scale_fill_gradientn, midpoint, reverse, palette, ...)
}

#' @rdname scale_fill_maison_div
#' @export
scale_colour_maison_div <- function(palette = "diverging", midpoint = 0, reverse = FALSE, ...) {
  diverging_scale(ggplot2::scale_colour_gradientn, midpoint, reverse, palette, ...)
}

#' @rdname scale_fill_maison_div
#' @export
scale_color_maison_div <- scale_colour_maison_div

# Diverging palettes need not be symmetric (`diverging` has two dark steps and
# one red), so the colors are positioned by hand: the neutral color at 0.5,
# the rest spread evenly on each side of it.
diverging_scale <- function(scale, midpoint, reverse, palette, ..., call = rlang::caller_env()) {
  if (!rlang::is_scalar_double(midpoint) && !rlang::is_scalar_integer(midpoint) || is.na(midpoint)) {
    cli::cli_abort("{.arg midpoint} must be a single number.", call = call)
  }
  check_flag(reverse, call = call)
  palette <- resolve_palette(palette, names(diverging_centers), call = call)
  colors <- palette_anchors(palette)
  center <- diverging_centers[[palette]]
  positions <- c(
    seq(0, 0.5, length.out = center),
    seq(0.5, 1, length.out = length(colors) - center + 1)[-1]
  )
  if (reverse) {
    colors <- rev(colors)
    positions <- rev(1 - positions)
  }
  scale(
    colours = colors,
    values = positions,
    rescaler = function(x, to = c(0, 1), from = range(x, na.rm = TRUE)) {
      scales::rescale_mid(x, to, from, mid = midpoint)
    },
    ...
  )
}

#' Likert scale
#'
#' The agreement palette, from rust (disagree) through sand (neutral) to green
#' (agree). ggplot2 does not apply theme palettes to ordered factors, so a
#' Likert chart always needs this scale.
#'
#' A 5-point scale gets the five hand-picked colors. Other lengths from 2 to
#' 11 are ramped through them; an odd count centers on the neutral color, an
#' even count has no neutral step.
#'
#' `palette = "quiet"` swaps in muted purple and muted sage around a light gray,
#' for scales with no good or bad end, such as "prefer A" against "prefer B".
#'
#' @param palette `"likert"` (rust to green, the default) or `"quiet"`.
#' @param reverse `TRUE` flips the colors, for data ordered from agree to
#'   disagree.
#' @param drop Drop unused factor levels? The default `FALSE` keeps every
#'   level, so a response nobody chose still holds its place and the colors
#'   stay put.
#' @param ... Passed to [ggplot2::discrete_scale()].
#' @return A ggplot2 scale.
#' @examples
#' library(ggplot2)
#' levels <- c("Strongly disagree", "Disagree", "Neither", "Agree", "Strongly agree")
#' df <- data.frame(
#'   item = rep(c("Easy to use", "Good value"), each = 5),
#'   answer = factor(rep(levels, 2), levels = levels, ordered = TRUE),
#'   share = c(4, 10, 16, 42, 28, 9, 18, 25, 33, 15)
#' )
#' ggplot(df, aes(share, item, fill = answer)) +
#'   geom_col(position = position_stack(reverse = TRUE)) +
#'   scale_fill_maison_likert() +
#'   scale_x_continuous(expand = c(0, 0)) +
#'   theme_maison(base_family = "sans", grid = "X", legend_location = "panel")
#' @export
scale_fill_maison_likert <- function(palette = "likert", reverse = FALSE, drop = FALSE, ...) {
  palette <- rlang::arg_match(palette, c("likert", "quiet"))
  pal <- maison_pal(palette, reverse)
  ggplot2::discrete_scale(
    "fill",
    palette = function(n) {
      if (n < 2 || n > 11) {
        cli::cli_abort(c(
          "The Likert scale works for 2 to 11 points, not {n}.",
          i = "Map {.field fill} to a factor that has every response level."
        ))
      }
      pal(n)
    },
    drop = drop,
    ...
  )
}
