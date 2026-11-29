#' The madras ggplot2 theme
#'
#' A complete theme, built on [ggplot2::theme_minimal()], that carries the
#' whole house style: the type scale, the background, defaults for the geoms
#' that draw labels, bars, points and lines, and the default color palettes.
#' Nothing global is changed, so a plot without the theme is unaffected.
#'
#' @section What travels with the theme:
#' * **Geom defaults.** `geom_text()` and `geom_label()` use the base family
#'   and the text color at `label_size`; bars are plum; points and lines are
#'   plum. An explicit argument such as `geom_col(fill = )` still wins.
#' * **Palettes.** Discrete fills and colors use the categorical palette, and
#'   continuous ones the `seq_purple` ramp, with no `scale_*()` call. The
#'   categorical palette stops at eight groups. With `dark = TRUE` it is
#'   `categorical_dark`, the four colors that stay readable on charcoal; see
#'   [madras_pal()].
#' * **Ordered factors are the exception.** ggplot2 does not apply theme
#'   palettes to them, so Likert charts need [scale_fill_madras_likert()].
#'
#' @section Type scale:
#' The scale is hrbrthemes' `theme_ipsum()`: an 18 pt bold title flush with
#' the plot edge, a 12 pt subtitle, 11.5 pt axis text, 9 pt axis titles set at
#' the axis ends, and a 9 pt italic caption at the right. Every value is an
#' argument.
#'
#' @section Legend:
#' The legend sits above the chart, flush left with the plot edge, and has no
#' title: the chart's title or subtitle says what the colors mean. Move it
#' with `legend_position`; to bring a title back, add
#' `theme(legend.title = element_text())`.
#'
#' @section Margins and background:
#' The plot has no outer margin, so a chart's edges line up with whatever it
#' is placed beside on a slide or page. Text that reaches past the panel can
#' then be cut off at the plot edge. The usual case is the last x-axis label
#' when it sits on or near the end of the axis, as with `expand = c(0, 0)`,
#' wide labels such as `"100%"`, or a narrow chart. Give that chart some room:
#' `theme_madras(plot_margin = ggplot2::margin(r = 12))`.
#'
#' The background is warm-white, or charcoal with `dark = TRUE`.
#' `background = "transparent"` removes it, so the chart sits on any slide
#' color; the device must support transparency, as `ragg::agg_png()` does with
#' `background = "transparent"` (in knitr, `dev.args = list(bg =
#' "transparent")`).
#'
#' @section Missing fonts:
#' When `base_family` is not available in the session, the theme warns once
#' per session, with install guidance, and falls back to `"sans"`. Without the
#' fallback, grid warns about the missing family for every piece of text it
#' draws. `fallback = FALSE` keeps the requested family regardless.
#'
#' @param base_family The font family for all text, including geom labels.
#'   The default is the free Hanken Grotesk; any installed family works, for
#'   example `"Aktiv Grotesk"`. See [check_madras_fonts()].
#' @param fallback What to do when `base_family` is not available. `TRUE`
#'   (the default) draws in `"sans"` instead; `FALSE` keeps `base_family`.
#'   Either way there is one warning per session.
#' @param background The background color. `NULL` (the default) is warm-white,
#'   or charcoal when `dark = TRUE`. `"transparent"` makes the plot, panel and
#'   legend backgrounds transparent. Any other color is used as given.
#'   Text stays ink, or warm-white when `dark = TRUE`.
#' @param base_size Base font size in points; axis text is drawn at this size.
#' @param grid Which grid lines to draw: `"X"` and `"Y"` for major lines, `"x"`
#'   and `"y"` for minor lines, in any combination, or `""` for none. `TRUE`
#'   means `"XY"` and `FALSE` means none.
#' @param axis Which axis lines to draw: `TRUE`, `FALSE`, or `"x"`, `"y"` or
#'   `"xy"`.
#' @param dark `TRUE` draws on charcoal with warm-white text, for charts on
#'   dark slides.
#' @param legend_position Where the legend goes: `"top"` (the house default),
#'   `"bottom"`, `"left"`, `"right"`, `"inside"` or `"none"`. The legend is
#'   set flush left with the plot edge, like the title, and has no title.
#' @param plot_title_size,plot_title_face,plot_title_margin Title size, face
#'   and the space below it, in points.
#' @param subtitle_size,subtitle_face,subtitle_margin The same for the
#'   subtitle.
#' @param strip_text_size,strip_text_face Facet strip text.
#' @param axis_text_size Axis text size.
#' @param axis_title_size,axis_title_face Axis titles.
#' @param caption_size,caption_face,caption_margin Caption size, face and the
#'   space above it.
#' @param label_size Size in points of text drawn by `geom_text()` and
#'   `geom_label()`.
#' @param grid_major_width,grid_minor_width Grid line widths.
#' @param plot_margin Margin around the whole plot. None by default.
#' @param panel_spacing Space between facet panels.
#' @return A complete ggplot2 theme.
#' @seealso [use_madras()] to make this the default for a document.
#' @examples
#' library(ggplot2)
#' p <- ggplot(mpg, aes(class, fill = drv)) +
#'   geom_bar() +
#'   labs(title = "Cars by class", subtitle = "Colored by drive train")
#'
#' # base_family = "sans" keeps the examples independent of installed fonts
#' p + theme_madras(base_family = "sans")
#' p + theme_madras(base_family = "sans", dark = TRUE, grid = "XY")
#' p + theme_madras(base_family = "sans", background = "transparent")
#' @export
theme_madras <- function(base_family = "Hanken Grotesk",
                         base_size = 11.5,
                         grid = "Y",
                         axis = FALSE,
                         dark = FALSE,
                         legend_position = "top",
                         background = NULL,
                         fallback = TRUE,
                         plot_title_size = 18,
                         plot_title_face = "bold",
                         plot_title_margin = 10,
                         subtitle_size = 12,
                         subtitle_face = "plain",
                         subtitle_margin = 15,
                         strip_text_size = 12,
                         strip_text_face = "plain",
                         axis_text_size = base_size,
                         axis_title_size = 9,
                         axis_title_face = "plain",
                         caption_size = 9,
                         caption_face = "italic",
                         caption_margin = 10,
                         label_size = base_size,
                         grid_major_width = 0.2,
                         grid_minor_width = 0.15,
                         plot_margin = ggplot2::margin(0, 0, 0, 0),
                         panel_spacing = grid::unit(2, "lines")) {
  check_flag(dark)
  check_flag(fallback)
  if (!rlang::is_string(base_family)) {
    cli::cli_abort("{.arg base_family} must be a single font family name.")
  }
  base_family <- resolve_family(base_family, fallback)
  legend_position <- rlang::arg_match(
    legend_position, c("top", "bottom", "left", "right", "inside", "none")
  )
  grid <- parse_letters(grid, "XYxy", if_true = "XY")
  axis <- parse_letters(if (is.character(axis)) tolower(axis) else axis, "xy", if_true = "xy", arg = "axis")

  on <- surface(dark)
  fill <- check_background(background)
  transparent <- !is.null(fill) && grDevices::col2rgb(fill, alpha = TRUE)[4] == 0
  if (is.null(fill)) fill <- on$background
  # A transparent background has no color to mix greys from, so the greys
  # assume the light or dark slide that `dark` says the chart is for.
  paper <- if (transparent) on$background else fill
  # Grid lines: the text color mixed most of the way into the background.
  grid_col <- mix_color(paper, on$text, if (dark) 3 else 2)
  axis_col <- mix_color(paper, on$text, 5)
  # Plum is too close to charcoal to read, so dark charts lead with mauve.
  data_col <- madras_colors[[if (dark) "mauve" else "plum"]]

  blank <- ggplot2::element_blank()
  grid_line <- function(letter, width) {
    if (grepl(letter, grid, fixed = TRUE)) {
      ggplot2::element_line(colour = grid_col, linewidth = width)
    } else {
      blank
    }
  }
  axis_line <- function(letter) {
    if (grepl(letter, axis, fixed = TRUE)) {
      ggplot2::element_line(colour = axis_col, linewidth = 0.15)
    } else {
      blank
    }
  }
  sequential <- scales::pal_gradient_n(palette_anchors("seq_purple"))
  categorical <- madras_pal(if (dark) "categorical_dark" else "categorical")

  ggplot2::theme_minimal(
    base_size = base_size, base_family = base_family,
    ink = on$text, paper = paper
  ) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = fill, colour = NA),
      # Blank, so the panel and legend show whatever the plot background is,
      # including nothing at all when it is transparent.
      panel.background = blank,
      legend.background = blank,
      legend.key = blank,
      # The house legend: above the chart, flush left with the plot edge like
      # the title, and untitled.
      legend.position = legend_position,
      legend.justification = "left",
      legend.location = "plot",
      # No left margin, so the first key lines up with the title's left edge.
      legend.margin = ggplot2::margin(base_size / 2, base_size / 2, base_size / 2, 0),
      legend.title = blank,

      panel.grid.major.x = grid_line("X", grid_major_width),
      panel.grid.major.y = grid_line("Y", grid_major_width),
      panel.grid.minor.x = grid_line("x", grid_minor_width),
      panel.grid.minor.y = grid_line("y", grid_minor_width),
      axis.line.x = axis_line("x"),
      axis.line.y = axis_line("y"),
      axis.ticks = blank,

      axis.text = ggplot2::element_text(size = axis_text_size, colour = on$text),
      axis.text.x = ggplot2::element_text(margin = ggplot2::margin(t = 0)),
      axis.text.y = ggplot2::element_text(margin = ggplot2::margin(r = 0)),
      axis.title = ggplot2::element_text(size = axis_title_size, face = axis_title_face),
      axis.title.x = ggplot2::element_text(hjust = 1),
      axis.title.y = ggplot2::element_text(hjust = 1),
      axis.title.y.right = ggplot2::element_text(hjust = 1, angle = 90),

      strip.text = ggplot2::element_text(
        hjust = 0, size = strip_text_size, face = strip_text_face, colour = on$text
      ),
      panel.spacing = panel_spacing,

      plot.title.position = "plot",
      plot.title = ggplot2::element_text(
        hjust = 0, size = plot_title_size, face = plot_title_face,
        margin = ggplot2::margin(b = plot_title_margin)
      ),
      plot.subtitle = ggplot2::element_text(
        hjust = 0, size = subtitle_size, face = subtitle_face,
        margin = ggplot2::margin(b = subtitle_margin)
      ),
      plot.caption = ggplot2::element_text(
        hjust = 1, size = caption_size, face = caption_face,
        margin = ggplot2::margin(t = caption_margin)
      ),
      plot.margin = plot_margin,

      # Per-geom elements, not the root `geom`: the root's colour and fill
      # apply to every geom at once (see dev/spike-findings.md). The family
      # reaches them through the root element that theme_minimal() fills in.
      geom.text = ggplot2::element_geom(colour = on$text, fontsize = label_size),
      geom.label = ggplot2::element_geom(
        colour = on$text, fill = fill, fontsize = label_size
      ),
      geom.bar = ggplot2::element_geom(fill = data_col),
      geom.point = ggplot2::element_geom(colour = data_col),
      geom.line = ggplot2::element_geom(colour = data_col),

      palette.fill.discrete = categorical,
      palette.colour.discrete = categorical,
      palette.fill.continuous = sequential,
      palette.colour.continuous = sequential
    )
}

# `background` is NULL (the surface color for `dark`) or one color.
check_background <- function(background, call = rlang::caller_env()) {
  if (is.null(background)) {
    return(NULL)
  }
  valid <- rlang::is_string(background) &&
    !inherits(try(grDevices::col2rgb(background), silent = TRUE), "try-error")
  if (!valid) {
    cli::cli_abort(
      "{.arg background} must be `NULL`, {.val transparent} or a single color such as {.val #FFFFFF}.",
      call = call
    )
  }
  background
}

# `grid` and `axis` are strings of letters; TRUE and FALSE are shorthands.
parse_letters <- function(x, allowed, if_true, arg = "grid", call = rlang::caller_env()) {
  if (rlang::is_bool(x)) {
    return(if (x) if_true else "")
  }
  letters <- strsplit(allowed, "")[[1]]
  if (!rlang::is_string(x) || !all(strsplit(x, "")[[1]] %in% letters)) {
    cli::cli_abort(
      "{.arg {arg}} must be `TRUE`, `FALSE`, or a string made of the letters {.val {letters}}.",
      call = call
    )
  }
  x
}
