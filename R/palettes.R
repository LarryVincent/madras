# Every palette, as hex codes. Colors that have a brand name are written by
# name; the hand-tuned ramps are written out, because their in-between steps
# are not brand colors.
maison_palettes <- list(
  categorical = brand_color(c(
    "plum", "honey", "cobalt", "leaf", "rust", "berry", "mauve", "charcoal"
  )),
  # Colors with at least 3:1 contrast against charcoal (WCAG 1.4.11), highest
  # contrast first: honey 7.51, lilac 6.10, leaf 4.94, rust 4.43, light blue
  # 4.09, mauve 3.17. Cobalt (2.78) and berry (2.83) miss it, so their hues
  # come from lighter steps maison already has: lilac is step 4 of
  # `quiet_purple` and the blue is step 6 of `seq_cobalt`.
  categorical_dark = c(
    brand_color("honey"), "#A99AAF", brand_color(c("leaf", "rust")), "#5884AC",
    brand_color("mauve")
  ),

  seq_purple  = c("#FAF9F7", "#EFEAEF", "#DAD1DC", "#BEB2C3", "#9C8FA6", "#72637C", "#463752"),
  seq_neutral = c("#FAF9F7", "#EBE8ED", "#D5D0DB", "#B3ABBD", "#8A7F96", "#574A62", "#251E2B"),
  seq_gray    = c("#FAF9F7", "#EFEEEE", "#DADADA", "#B8B6B7", "#8E8B8D", "#57535A", "#251E2B"),
  seq_red     = c("#FAF9F7", "#F8E8E8", "#F0CBCC", "#E4A3A5", "#D6797C", "#CA5054", "#C0292D"),
  seq_honey   = c("#FAF9F7", "#F9F3E8", "#F3E5CA", "#EBD4A6", "#E5C37F", "#E0B65E", "#DBA940"),
  seq_green   = c("#FAF9F7", "#EAF0EB", "#CDDDD1", "#A5C4AD", "#7DAA8A", "#568767", "#3C6046"),
  seq_rust    = c("#FAF9F7", "#F9EBE6", "#F2D2C6", "#E9B5A0", "#E19478", "#DA7B56", "#D4663A"),
  # Generated, not hand-tuned: see dev/seq-cobalt.R.
  seq_cobalt  = c("#FAF9F7", "#EBEEF0", "#D0D9E3", "#ABBDD2", "#84A0BF", "#5884AC", "#246A9B"),

  diverging       = brand_color(c("charcoal", "plum", "warm-white", "red")),
  diverging_green = c("#463752", "#8A7A8A", "#D9CFC7", "#609B71", "#3C6046"),
  quiet           = c("#514653", "#A99AAF", "#FAF9F7", "#9AAFA9", "#465351"),
  quiet_purple    = c("#251E2B", "#514653", "#7B6C80", "#A99AAF", "#D1C5D8"),
  quiet_sage      = c("#2B251E", "#465351", "#807B6C", "#9AAFA9", "#C5D8D1"),

  likert = brand_color(c("rust", "rust-light", "sand", "green-light", "green"))
)

# Names that stand for another palette, kept so older code still runs.
palette_aliases <- c(sequential = "seq_purple")

palette_names <- c(names(maison_palettes), names(palette_aliases))

# Palettes that never ramp: unordered groups need clearly different colors.
categorical_palettes <- c("categorical", "categorical_dark")

# Diverging palettes, with the position of the neutral color. Not always the
# middle: `diverging` has two dark steps and one red.
diverging_centers <- c(diverging = 3, diverging_green = 3, quiet = 3)

resolve_palette <- function(palette, values = palette_names, arg = rlang::caller_arg(palette),
                            call = rlang::caller_env()) {
  palette <- rlang::arg_match(palette, values, error_arg = arg, error_call = call)
  if (palette %in% names(palette_aliases)) palette_aliases[[palette]] else palette
}

palette_anchors <- function(palette) maison_palettes[[palette]]

#' maison palettes
#'
#' Returns a palette as a `function(n)`, the form ggplot2 scales and theme
#' palettes expect. Asking for the number of anchor colors returns the anchors
#' themselves; any other `n` follows the palette's rule.
#'
#' | Palette | Colors | Other lengths |
#' | --- | --- | --- |
#' | `"categorical"` | plum, honey, cobalt, leaf, rust, berry, mauve, charcoal | the first `n`, in order; more than eight is an error |
#' | `"categorical_dark"` | honey, lilac, leaf, rust, light blue, mauve | the first `n`; more than six is an error |
#' | `"seq_purple"`, `"seq_neutral"`, `"seq_gray"`, `"seq_red"`, `"seq_honey"`, `"seq_green"`, `"seq_rust"`, `"seq_cobalt"` | seven steps from warm-white to the named color | ramped |
#' | `"sequential"` | an alias for `"seq_purple"` | |
#' | `"diverging"` | charcoal, plum, warm-white, red | ramped |
#' | `"diverging_green"` | plum to green, five steps | ramped |
#' | `"quiet"` | muted purple to muted sage around warm-white, five steps | ramped |
#' | `"quiet_purple"`, `"quiet_sage"` | five steps, dark to light | ramped |
#' | `"likert"` | rust, rust-light, sand, green-light, green | ramped; an odd `n` centers on sand |
#'
#' @section Categorical palettes:
#' The categorical palettes never ramp: unordered groups need colors that are
#' clearly different, so one group too many is an error, not an in-between
#' shade. Red is not a categorical color. It is reserved for emphasis; see
#' [maison_highlight()].
#'
#' `"categorical_dark"` is for charcoal backgrounds, and
#' `theme_maison(dark = TRUE)` uses it. Every color has at least 3:1 contrast
#' against charcoal, and they run from the highest contrast to the lowest.
#' Four are categorical colors: honey, leaf, rust and mauve. Plum and charcoal
#' vanish on charcoal, and cobalt and berry fall just short, so blue and
#' purple come from lighter steps of maison's own ramps: `#5884AC` from
#' `"seq_cobalt"` and lilac `#A99AAF` from `"quiet_purple"`.
#'
#' @section Sequential ramps:
#' Seven of the `seq_*` ramps are hand-tuned. `"seq_cobalt"` is generated to
#' match their step spacing.
#'
#' @section Quiet palettes:
#' The `quiet` family is for scales with no good or bad direction, such as
#' "prefer A" against "prefer B".
#'
#' @param palette A palette name from the table above.
#' @param reverse `TRUE` flips the order of the colors.
#' @return A function that takes `n` and returns `n` hex codes.
#' @seealso [scale_fill_maison_d()] and friends for ready-made scales.
#' @examples
#' maison_pal("categorical")(3)
#' maison_pal("likert")(7)
#' maison_pal("seq_cobalt")(7)
#' maison_pal("quiet", reverse = TRUE)(5)
#' @export
maison_pal <- function(palette = "categorical", reverse = FALSE) {
  palette <- resolve_palette(palette)
  check_flag(reverse)
  anchors <- palette_anchors(palette)

  function(n) {
    if (!rlang::is_scalar_integerish(n, finite = TRUE) || n < 0) {
      cli::cli_abort("{.arg n} must be a single whole number, not {.obj_type_friendly {n}}.")
    }
    colors <- if (n == length(anchors)) {
      anchors
    } else if (palette %in% categorical_palettes) {
      if (n > length(anchors)) {
        cli::cli_abort(c(
          "The {palette} palette has {length(anchors)} colors, but {n} were requested.",
          i = "Combine or highlight groups (see {.fn maison_highlight}), or use a ramped palette such as {.code maison_pal(\"sequential\")}."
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
#' highlighted categories in one color, everything else in another. Red is
#' reserved for this; it is not in the categorical palette.
#'
#' @param categories The categories on the chart, as a vector or factor.
#'   Duplicates are dropped.
#' @param highlight The category or categories to pick out.
#' @param color,base Brand color names (see [maison_colors]) for the
#'   highlighted and the muted categories. `base = "olive"` gives a quieter
#'   context color than plum.
#' @return A named character vector of hex codes, one per category.
#' @examples
#' maison_highlight(c("Acme", "Bolt", "Core"), "Acme")
#' maison_highlight(c("Acme", "Bolt", "Core"), "Acme", base = "olive")
#'
#' library(ggplot2)
#' df <- data.frame(brand = c("Acme", "Bolt", "Core"), share = c(42, 31, 27))
#' ggplot(df, aes(brand, share, fill = brand)) +
#'   geom_col(show.legend = FALSE) +
#'   scale_fill_manual(values = maison_highlight(df$brand, "Acme")) +
#'   theme_maison(base_family = "sans")
#' @export
maison_highlight <- function(categories, highlight, color = "red", base = "plum") {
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
