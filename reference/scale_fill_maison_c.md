# Continuous maison scales

Gradients through a palette's colors, for heatmaps and other continuous
fills.
[`theme_maison()`](https://maison.profvincent.com/reference/theme_maison.md)
already makes `"seq_purple"` the default; use these to reverse it, pick
another ramp such as `"seq_cobalt"` or `"quiet_sage"`, or pass scale
arguments.

## Usage

``` r
scale_fill_maison_c(palette = "seq_purple", reverse = FALSE, ...)

scale_colour_maison_c(palette = "seq_purple", reverse = FALSE, ...)

scale_color_maison_c(palette = "seq_purple", reverse = FALSE, ...)
```

## Arguments

- palette:

  A palette name; see
  [`maison_pal()`](https://maison.profvincent.com/reference/maison_pal.md).
  For a scale centered on a midpoint, use
  [`scale_fill_maison_div()`](https://maison.profvincent.com/reference/scale_fill_maison_div.md).

- reverse:

  `TRUE` flips the order of the colors.

- ...:

  Passed to
  [`ggplot2::scale_fill_gradientn()`](https://ggplot2.tidyverse.org/reference/scale_gradient.html)
  or
  [`ggplot2::scale_colour_gradientn()`](https://ggplot2.tidyverse.org/reference/scale_gradient.html).

## Value

A ggplot2 scale.

## Examples

``` r
library(ggplot2)
ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_raster() +
  scale_fill_maison_c("seq_cobalt") +
  theme_maison(base_family = "sans", grid = "")
```
