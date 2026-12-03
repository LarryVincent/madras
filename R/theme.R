#' The maison ggplot2 theme
#'
#' A complete theme, built on [ggplot2::theme_minimal()], that carries the
#' whole house style: the type scale, the background, defaults for the geoms
#' that draw labels, bars, points and lines, and the default color palettes.
#' Nothing global is changed, so a plot without the theme is unaffected.
#'
#' @section What travels with the theme:
#' * **Geom defaults.** `geom_text()` and `geom_label()` use the base family
#'   and the text color at `label_size`; bars, points, lines and segments are
#'   plum. Points are large (size 3.75) and lines and segments thick
#'   (linewidth 1.25) and faded to 60%, so a dot timeline reads well on a
#'   small screen with the line lighter than its dots. The chart types below have house defaults too. An explicit
#'   argument such as `geom_col(fill = )` still wins.
#' * **Palettes.** Discrete fills and colors use the categorical palette, and
#'   continuous ones the `seq_purple` ramp, with no `scale_*()` call. The
#'   categorical palette stops at eight groups. With `dark = TRUE` it is
#'   `categorical_dark`, the six colors that stay readable on charcoal; see
#'   [maison_pal()].
#' * **Ordered factors are the exception.** ggplot2 does not apply theme
#'   palettes to them, so Likert charts need [scale_fill_maison_likert()].
#'
#' @section House defaults by chart type:
#' | Geoms | Default |
#' | --- | --- |
#' | `geom_hline()`, `geom_vline()`, `geom_abline()` | reference lines: thin, dashed, mid-gray, quieter than the data |
#' | `geom_rect()`, `annotate("rect")` | shaded periods: a light neutral fill with no outline. Put the layer before the data so it sits behind |
#' | `geom_boxplot()` | a light plum fill with a hairline outline in the text color |
#' | `geom_errorbar()`, `geom_linerange()`, `geom_pointrange()` | thin, in the text color |
#' | `geom_ribbon()`, `geom_area()`, `geom_density()` | a translucent plum fill with no outline |
#' | `geom_smooth()` | a line in the text color over a light band |
#' | `geom_segment()` | thick, faded plum, like `geom_line()`, so dumbbells match dot timelines |
#' | `geom_curve()` | thin plum, which suits an annotation arrow |
#' | `geom_tile()` | plum, like bars, when `fill` is not mapped |
#'
#' With `dark = TRUE`, plum becomes mauve and the text color is warm_white.
#'
#' Four things a theme cannot set, so they stay arguments:
#' * **Boxplot outliers** are a layer parameter: `geom_boxplot(outliers =
#'   FALSE)` hides them.
#' * **Error bar caps** come from the `width` aesthetic: `geom_errorbar(width
#'   = 0)` removes them.
#' * **Translucency of mapped fills.** A theme has no `alpha`, so the
#'   translucent fill applies only when `fill` is not mapped. With
#'   `aes(fill = )`, add `alpha = 0.35` to the layer.
#' * **`annotate("segment")`** is the same geom as `geom_segment()`, so it
#'   takes the thick, faded line default. For an annotation arrow or a
#'   reference segment, pass `linewidth = 0.3` and a quiet color such as
#'   `maison_colors[["mauve"]]`.
#'
#' A label for a shaded period is an ordinary `annotate("text")`; make it
#' small and quiet with `size = 9 / .pt` and `colour =
#' maison_colors[["mauve"]]`.
#'
#' @section Horizontal bars:
#' **A horizontal chart needs `grid = "X"`.** The default, `grid = "Y"`, draws
#' horizontal grid lines, which suit vertical bars and lines over time. When
#' the values run along the x axis, as with `geom_col(aes(value, category))`
#' or `coord_flip()`, the default lines fall between the bars and say nothing:
#' use `theme_maison(grid = "X")`. With `coord_flip()` the letters name the
#' axes as drawn, so it is still `"X"`.
#'
#' @section Axis-free charts:
#' `void = TRUE` is for donuts, maps and other charts with no axes. It removes
#' the axis text, axis titles, axis lines and grid lines, whatever `grid` and
#' `axis` say, and keeps the title, subtitle, caption, legend and facet strips
#' on the house type scale.
#'
#' @section ggrepel:
#' `ggrepel::geom_text_repel()` and `ggrepel::geom_label_repel()` do not read
#' theme defaults (as of ggrepel 0.9.8): they draw black text in the device's
#' default font at their own size. Pass the house values to the layer:
#'
#' ```r
#' ggrepel::geom_text_repel(
#'   family = "Hanken Grotesk",
#'   colour = maison_colors[["ink"]],
#'   size = 11.5 / ggplot2::.pt
#' )
#' ```
#'
#' For `geom_label_repel()` add `fill = maison_colors[["warm_white"]]`. On a
#' dark chart swap ink for warm_white and warm_white for charcoal.
#'
#' @section patchwork:
#' A patchwork's own title, subtitle and caption, set with
#' `patchwork::plot_annotation()`, take their style from the session's default
#' theme, not from the themes of the plots inside. After [set_maison()] they
#' match with no further code. Otherwise pass the theme to the annotation,
#' and to every panel with `&`:
#'
#' ```r
#' (p1 | p2) +
#'   patchwork::plot_annotation(title = "One title for both") &
#'   theme_maison()
#' ```
#'
#' The zero plot margin means side-by-side panels touch. patchwork has no gap
#' setting of its own, so give each panel some room with
#' `& theme(plot.margin = ggplot2::margin(r = 12))`, or put
#' `patchwork::plot_spacer()` between them.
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
#' When a chart has long labels on the y axis, as a Likert stack with one row
#' per statement does, the plot edge is a long way left of the bars.
#' `legend_location = "panel"` starts the legend at the panel's left edge.
#' Bars start exactly there when the x scale has no expansion:
#' `scale_x_continuous(expand = c(0, 0))`. A legend wider than the panel is
#' centered on it. The title and subtitle stay flush with the plot edge.
#'
#' @section Margins and background:
#' The plot has no outer margin, so a chart's edges line up with whatever it
#' is placed beside on a slide or page. Text that reaches past the panel can
#' then be cut off at the plot edge. The usual case is the last x-axis label
#' when it sits on or near the end of the axis, as with `expand = c(0, 0)`,
#' wide labels such as `"100%"`, or a narrow chart. Give that chart some room:
#' `theme_maison(plot_margin = ggplot2::margin(r = 12))`.
#'
#' The background is warm_white, or charcoal with `dark = TRUE`.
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
#'   example `"Aktiv Grotesk"`. See [check_maison_fonts()].
#' @param fallback What to do when `base_family` is not available. `TRUE`
#'   (the default) draws in `"sans"` instead; `FALSE` keeps `base_family`.
#'   Either way there is one warning per session.
#' @param background The background color. `NULL` (the default) is warm_white,
#'   or charcoal when `dark = TRUE`. `"transparent"` makes the plot, panel and
#'   legend backgrounds transparent. Any other color is used as given.
#'   Text stays ink, or warm_white when `dark = TRUE`.
#' @param base_size Base font size in points; axis text is drawn at this size.
#' @param grid Which grid lines to draw: `"X"` and `"Y"` for major lines, `"x"`
#'   and `"y"` for minor lines, in any combination, or `""` for none. `TRUE`
#'   means `"XY"` and `FALSE` means none.
#' @param axis Which axis lines to draw: `TRUE`, `FALSE`, or `"x"`, `"y"` or
#'   `"xy"`.
#' @param dark `TRUE` draws on charcoal with warm_white text, for charts on
#'   dark slides.
#' @param void `TRUE` removes the axes, axis text, axis titles and grid lines,
#'   for donuts and other axis-free charts. Titles, legend and caption keep
#'   the house type scale.
#' @param legend_position Where the legend goes: `"top"` (the house default),
#'   `"bottom"`, `"left"`, `"right"`, `"inside"` or `"none"`. The legend is
#'   set flush left with the plot edge, like the title, and has no title.
#' @param legend_location What a legend above or below the chart lines up
#'   with: `"plot"` (the default) is the plot edge, where the title starts;
#'   `"panel"` is the edge of the panel, where the bars start.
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
#' @param plot_margin Margin around the whole plot, from
#'   [ggplot2::margin()]. None by default, so the chart's edges line up with
#'   what is beside it; `ggplot2::margin(10, 10, 10, 10)` gives the usual
#'   breathing room.
#' @param panel_spacing Space between facet panels.
#' @return A complete ggplot2 theme.
#' @seealso [set_maison()] to make this the default for a document.
#' @examples
#' library(ggplot2)
#' p <- ggplot(mpg, aes(class, fill = drv)) +
#'   geom_bar() +
#'   labs(title = "Cars by class", subtitle = "Colored by drive train")
#'
#' # base_family = "sans" keeps the examples independent of installed fonts
#' p + theme_maison(base_family = "sans")
#' p + theme_maison(base_family = "sans", dark = TRUE, grid = "XY")
#' p + theme_maison(base_family = "sans", background = "transparent")
#'
#' # horizontal bars need grid = "X"
#' ggplot(mpg, aes(y = class)) +
#'   geom_bar() +
#'   theme_maison(base_family = "sans", grid = "X")
#'
#' # an axis-free chart: a donut
#' ggplot(mpg, aes(x = 2, fill = drv)) +
#'   geom_bar(width = 1) +
#'   coord_polar(theta = "y") +
#'   xlim(0.5, 2.5) +
#'   theme_maison(base_family = "sans", void = TRUE)
#' @export
theme_maison <- function(base_family = "Hanken Grotesk",
                         base_size = 11.5,
                         grid = "Y",
                         axis = FALSE,
                         dark = FALSE,
                         void = FALSE,
                         legend_position = "top",
                         legend_location = "plot",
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
  check_flag(void)
  check_flag(fallback)
  if (!rlang::is_string(base_family)) {
    cli::cli_abort("{.arg base_family} must be a single font family name.")
  }
  base_family <- resolve_family(base_family, fallback)
  legend_position <- rlang::arg_match(
    legend_position, c("top", "bottom", "left", "right", "inside", "none")
  )
  legend_location <- rlang::arg_match(legend_location, c("plot", "panel"))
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
  data_col <- maison_colors[[if (dark) "mauve" else "plum"]]
  # Reference lines are mid-grey and shaded periods a light neutral: both
  # must stay quieter than the data.
  reference_col <- mix_color(paper, on$text, 6)
  shade_col <- mix_color(paper, on$text, 2)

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
  reference_line <- ggplot2::element_geom(
    colour = reference_col, linewidth = 0.3, linetype = "dashed"
  )
  interval <- ggplot2::element_geom(colour = on$text, linewidth = 0.3)
  timeline_line <- ggplot2::element_geom(
    colour = scales::alpha(data_col, 0.6), linewidth = 1.25
  )
  seq_purple <- scales::pal_gradient_n(palette_anchors("seq_purple"))
  categorical <- maison_pal(if (dark) "categorical_dark" else "categorical")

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
      legend.location = legend_location,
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
      # Dot timelines: big dots, and a thick line faded to 60% so it reads
      # lighter than the dots it joins. A theme has no alpha, so the fade is
      # in the line color itself.
      geom.point = ggplot2::element_geom(colour = data_col, pointsize = 3.75),
      geom.line = timeline_line,
      # Dumbbells match lines. annotate("segment") is the same geom, so it
      # cannot have the reference-line defaults as well.
      geom.segment = timeline_line,
      # GeomTile inherits from GeomRect; without this an unmapped tile would
      # take the shaded-period fill.
      geom.tile = ggplot2::element_geom(fill = data_col),

      geom.hline = reference_line,
      geom.vline = reference_line,
      geom.abline = reference_line,
      geom.rect = ggplot2::element_geom(fill = shade_col, colour = NA),
      geom.boxplot = ggplot2::element_geom(
        fill = mix_color(paper, data_col, 3), colour = on$text, borderwidth = 0.25
      ),
      geom.errorbar = interval,
      geom.linerange = interval,
      geom.pointrange = interval,
      # geom_area() and geom_density() inherit from the ribbon. A theme has
      # no alpha, so the translucency is in the fill color itself. Mauve on
      # charcoal needs more of it to stay visible.
      geom.ribbon = ggplot2::element_geom(
        fill = scales::alpha(data_col, if (dark) 0.5 else 0.35), colour = NA
      ),
      geom.smooth = ggplot2::element_geom(
        colour = on$text, fill = mix_color(paper, on$text, 5)
      ),

      palette.fill.discrete = categorical,
      palette.colour.discrete = categorical,
      palette.fill.continuous = seq_purple,
      palette.colour.continuous = seq_purple
    ) +
    if (void) {
      ggplot2::theme(
        panel.grid = blank,
        panel.grid.major.x = blank, panel.grid.major.y = blank,
        panel.grid.minor.x = blank, panel.grid.minor.y = blank,
        axis.line = blank, axis.line.x = blank, axis.line.y = blank,
        axis.text = blank, axis.text.x = blank, axis.text.y = blank,
        axis.title = blank, axis.title.x = blank, axis.title.y = blank,
        axis.title.y.right = blank
      )
    }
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
