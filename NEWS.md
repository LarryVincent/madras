# madras 0.1.0

First version. madras replaces the styling code that lived in `twill.R`,
`R/tweed.R` and `new-palette.R`.

* `theme_madras()` is a complete ggplot2 theme built on `theme_minimal()`. It
  carries the type scale, the warm-white (or, with `dark = TRUE`, charcoal)
  background, per-geom defaults for text, labels, bars, points and lines, and
  the default discrete and continuous palettes. The legend sits above the
  chart, flush left with the plot edge and untitled; `legend_position` moves
  it. It needs ggplot2 4.0.0 or later and changes no global state.
* `madras_colors` holds the brand colors. `madras_pal()` returns the
  categorical, sequential, diverging and Likert palettes as functions of `n`.
* `scale_fill_madras_d()`, `scale_fill_madras_c()` and
  `scale_fill_madras_div()`, with `colour` and `color` versions, are explicit
  scales for when a chart needs something other than the theme default.
* `scale_fill_madras_likert()` colors agreement scales of 2 to 11 points.
  Ordered factors bypass theme palettes, so Likert charts need it.
* `madras_highlight()` builds the values for a highlight chart.
* `register_madras_fonts()` and `check_madras_fonts()` find the house fonts
  (Hanken Grotesk, Newsreader, IBM Plex Mono) and say how to install any that
  are missing.
* `theme_madras_tt()` is the house tinytable theme.
* `use_madras()` sets the ggplot2 theme and the tinytable theme for a
  document in one call.
