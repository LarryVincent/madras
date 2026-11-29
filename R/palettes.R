# Each palette is a short list of anchor colors, by brand name.
madras_palettes <- list(
  categorical = c("red", "plum", "mauve", "honey", "charcoal"),
  sequential  = c("warm-white", "mauve", "plum", "charcoal"),
  diverging   = c("charcoal", "plum", "warm-white", "red"),
  likert      = c("rust", "rust-light", "sand", "green-light", "green")
)

palette_anchors <- function(palette) brand_color(madras_palettes[[palette]])

#' madras palettes
#'
#' Returns a palette as a `function(n)`, the form ggplot2 scales and theme
#' palettes expect. Asking for the number of anchor colors returns the anchors
#' themselves; any other `n` follows the palette's rule.
#'
#' | Palette | Anchors | Other lengths |
#' | --- | --- | --- |
#' | `"categorical"` | red, plum, mauve, honey, charcoal | the first `n`, in order; more than five is an error |
#' | `"sequential"` | warm-white, mauve, plum, charcoal | ramped |
#' | `"diverging"` | charcoal, plum, warm-white, red | ramped |
#' | `"likert"` | rust, rust-light, sand, green-light, green | ramped; an odd `n` centers on sand |
#'
#' The categorical palette never ramps: unordered groups need colors that are
#' clearly different, so a sixth group is an error, not an in-between shade.
#'
#' @param palette One of `"categorical"`, `"sequential"`, `"diverging"` or
#'   `"likert"`.
#' @param reverse `TRUE` flips the order of the colors.
#' @return A function that takes `n` and returns `n` hex codes.
#' @seealso [scale_fill_madras_d()] and friends for ready-made scales.
#' @examples
#' madras_pal("categorical")(3)
#' madras_pal("likert")(7)
#' madras_pal("sequential", reverse = TRUE)(4)
#' @export
madras_pal <- function(palette = c("categorical", "sequential", "diverging", "likert"),
                       reverse = FALSE) {
  palette <- rlang::arg_match(palette)
  check_flag(reverse)
  anchors <- palette_anchors(palette)

  function(n) {
    if (!rlang::is_scalar_integerish(n, finite = TRUE) || n < 0) {
      cli::cli_abort("{.arg n} must be a single whole number, not {.obj_type_friendly {n}}.")
    }
    colors <- if (n == length(anchors)) {
      anchors
    } else if (palette == "categorical") {
      if (n > length(anchors)) {
        cli::cli_abort(c(
          "The categorical palette has {length(anchors)} colors, but {n} were requested.",
          i = "Combine or highlight groups (see {.fn madras_highlight}), or use a ramped palette such as {.code madras_pal(\"sequential\")}."
        ))
      }
      anchors[seq_len(n)]
    } else {
      grDevices::colorRampPalette(anchors)(n)
    }
    if (reverse) rev(colors) else colors
  }
}

#' Highlight one category and mute the rest
#'
#' Builds a named vector for `ggplot2::scale_fill_manual(values = )`: the
#' highlighted categories in one color, everything else in another.
#'
#' @param categories The categories on the chart, as a vector or factor.
#'   Duplicates are dropped.
#' @param highlight The category or categories to pick out.
#' @param color,base Brand color names (see [madras_colors]) for the
#'   highlighted and the muted categories.
#' @return A named character vector of hex codes, one per category.
#' @examples
#' madras_highlight(c("Acme", "Bolt", "Core"), "Acme")
#'
#' library(ggplot2)
#' df <- data.frame(brand = c("Acme", "Bolt", "Core"), share = c(42, 31, 27))
#' ggplot(df, aes(brand, share, fill = brand)) +
#'   geom_col(show.legend = FALSE) +
#'   scale_fill_manual(values = madras_highlight(df$brand, "Acme")) +
#'   theme_madras(base_family = "sans")
#' @export
madras_highlight <- function(categories, highlight, color = "red", base = "plum") {
  categories <- unique(as.character(categories))
  highlight <- as.character(highlight)
  missing <- setdiff(highlight, categories)
  if (length(missing) > 0) {
    cli::cli_abort("{.arg highlight} must be in {.arg categories}; {.val {missing}} {?is/are} not.")
  }
  values <- stats::setNames(rep(brand_color(base), length(categories)), categories)
  values[highlight] <- brand_color(color)
  values
}
