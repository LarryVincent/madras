# madras 0.2.0

## Breaking changes

* The categorical palette is now eight colors, in a new order: plum, honey,
  cobalt, leaf, rust, berry, mauve, charcoal. It was red, plum, mauve, honey,
  charcoal. Every chart that takes its colors from the theme or from
  `scale_*_madras_d()` changes color, and the limit is eight groups, not five.
* Red is no longer a categorical color. It is reserved for
  `madras_highlight()` and emphasis.
* `theme_madras(dark = TRUE)` uses the new `categorical_dark` palette: honey,
  leaf, rust, mauve. These are the categorical colors with at least 3:1
  contrast against charcoal, so a dark chart now stops at four groups.
* The default sequential palette is the `seq_purple` ramp, which ends at plum.
  It ended at charcoal. `"sequential"` still works, as an alias for
  `"seq_purple"`; `"seq_neutral"` is the ramp that ends at charcoal.
* `theme_madras()` has no outer margin by default: `plot_margin` is
  `margin(0, 0, 0, 0)`, where it was 30 pt on every side. Pass `plot_margin`
  to get the room back.
* A font family that is not available now falls back to `"sans"`, with one
  warning per session. Before, the family was kept and grid warned for every
  piece of text. `fallback = FALSE` restores the old behavior.

## New

* `madras_colors` gains `cobalt`, `leaf`, `berry` and `olive`. Olive is a
  context color for highlight charts: `madras_highlight(base = "olive")`.
* Sequential ramps, each seven steps from warm-white: `seq_purple`,
  `seq_neutral`, `seq_gray`, `seq_red`, `seq_honey`, `seq_green`, `seq_rust`
  and `seq_cobalt`. The first seven are hand-tuned; `seq_cobalt` is generated
  to match their step spacing (`dev/seq-cobalt.R`).
* `diverging_green`, a plum to green diverging palette, and the `quiet`
  family (`quiet`, `quiet_purple`, `quiet_sage`) for scales with no good or
  bad direction.
* `scale_fill_madras_div()` and its `colour` versions gain `palette`:
  `"diverging"`, `"diverging_green"` or `"quiet"`.
* `scale_fill_madras_likert()` gains `palette`: `"likert"` or `"quiet"`.
* `theme_madras()` and `use_madras()` gain `background` (`NULL`,
  `"transparent"` or a color) and `fallback`.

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
