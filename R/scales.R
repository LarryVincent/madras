#' Discrete madras scales
#'
#' [theme_madras()] already makes the categorical palette the default for
#' discrete fills and colors. Use these scales when a chart needs a different
#' palette, a reversed one, or scale arguments such as `labels` or `limits`.
#'
#' @param palette A palette name; see [madras_pal()].
#' @param reverse `TRUE` flips the order of the colors.
#' @param ... Passed to [ggplot2::discrete_scale()].
#' @return A ggplot2 scale.
#' @seealso [scale_fill_madras_likert()] for agreement scales.
#' @examples
#' library(ggplot2)
#' ggplot(mpg, aes(class, fill = drv)) +
#'   geom_bar() +
#'   scale_fill_madras_d(reverse = TRUE) +
#'   theme_madras(base_family = "sans")
#' @export
scale_fill_madras_d <- function(palette = "categorical", reverse = FALSE, ...) {
  ggplot2::discrete_scale("fill", palette = madras_pal(palette, reverse), ...)
}

#' @rdname scale_fill_madras_d
#' @export
scale_colour_madras_d <- function(palette = "categorical", reverse = FALSE, ...) {
  ggplot2::discrete_scale("colour", palette = madras_pal(palette, reverse), ...)
}

#' @rdname scale_fill_madras_d
#' @export
scale_color_madras_d <- scale_colour_madras_d

#' Continuous madras scales
#'
#' Gradients through a palette's anchor colors, for heatmaps and other
#' continuous fills. [theme_madras()] already makes the sequential palette the
#' default; use these to reverse it, pick another palette, or pass scale
#' arguments.
#'
#' @param palette A palette name; see [madras_pal()]. For a scale centered on
#'   a midpoint, use [scale_fill_madras_div()].
#' @inheritParams scale_fill_madras_d
#' @param ... Passed to [ggplot2::scale_fill_gradientn()] or
#'   [ggplot2::scale_colour_gradientn()].
#' @return A ggplot2 scale.
#' @examples
#' library(ggplot2)
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_raster() +
#'   scale_fill_madras_c(reverse = TRUE) +
#'   theme_madras(base_family = "sans", grid = "")
#' @export
scale_fill_madras_c <- function(palette = "sequential", reverse = FALSE, ...) {
  ggplot2::scale_fill_gradientn(colours = gradient_colors(palette, reverse), ...)
}

#' @rdname scale_fill_madras_c
#' @export
scale_colour_madras_c <- function(palette = "sequential", reverse = FALSE, ...) {
  ggplot2::scale_colour_gradientn(colours = gradient_colors(palette, reverse), ...)
}

#' @rdname scale_fill_madras_c
#' @export
scale_color_madras_c <- scale_colour_madras_c

gradient_colors <- function(palette, reverse, call = rlang::caller_env()) {
  palette <- rlang::arg_match(palette, names(madras_palettes), error_call = call)
  check_flag(reverse, call = call)
  anchors <- palette_anchors(palette)
  if (reverse) rev(anchors) else anchors
}

#' Diverging madras scales
#'
#' A gradient with two poles, charcoal and red, around the warm-white
#' background color. The neutral color always lands on `midpoint`, however
#' lopsided the data.
#'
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
#'   scale_fill_madras_div() +
#'   theme_madras(base_family = "sans", grid = "")
#' @export
scale_fill_madras_div <- function(midpoint = 0, reverse = FALSE, ...) {
  diverging_scale(ggplot2::scale_fill_gradientn, midpoint, reverse, ...)
}

#' @rdname scale_fill_madras_div
#' @export
scale_colour_madras_div <- function(midpoint = 0, reverse = FALSE, ...) {
  diverging_scale(ggplot2::scale_colour_gradientn, midpoint, reverse, ...)
}

#' @rdname scale_fill_madras_div
#' @export
scale_color_madras_div <- scale_colour_madras_div

# The diverging anchors are not symmetric (two dark steps, one red), so they
# are positioned by hand: the neutral color at 0.5, the rest spread evenly on
# each side of it.
diverging_scale <- function(scale, midpoint, reverse, ..., call = rlang::caller_env()) {
  if (!rlang::is_scalar_double(midpoint) && !rlang::is_scalar_integer(midpoint) || is.na(midpoint)) {
    cli::cli_abort("{.arg midpoint} must be a single number.", call = call)
  }
  check_flag(reverse, call = call)
  names <- madras_palettes$diverging
  center <- match("warm-white", names)
  positions <- c(
    seq(0, 0.5, length.out = center),
    seq(0.5, 1, length.out = length(names) - center + 1)[-1]
  )
  colors <- brand_color(names)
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
#' 11 are ramped through them; an odd count centers on sand, an even count has
#' no neutral step.
#'
#' @param reverse `TRUE` runs from green to rust, for data ordered from agree
#'   to disagree.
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
#'   scale_fill_madras_likert() +
#'   theme_madras(base_family = "sans", grid = "X")
#' @export
scale_fill_madras_likert <- function(reverse = FALSE, drop = FALSE, ...) {
  pal <- madras_pal("likert", reverse)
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
