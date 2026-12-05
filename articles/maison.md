# Get started with maison

maison was developed to support the presentation layer of documents
created for [Conclusive](https://www.conclusivegroup.com) and for the
[research work](https://www.profvincent.com) of [Larry
Vincent](https://www.linkedin.com/in/laurencevincent). It includes one
ggplot2 theme, its palettes and scales, and a matching tinytable theme.
This page provides a high-level overview. For full chart recipes, see
[`vignette("gallery")`](https://maison.profvincent.com/articles/gallery.md).

## One call in the setup chunk

``` r

library(ggplot2)
library(maison)

set_maison(base_family = "sans")
```

[`set_maison()`](https://maison.profvincent.com/reference/set_maison.md)
makes
[`theme_maison()`](https://maison.profvincent.com/reference/theme_maison.md)
the default ggplot2 theme and
[`theme_maison_tt()`](https://maison.profvincent.com/reference/theme_maison_tt.md)
the default tinytable theme. Every chart and table after it will be in
“the house style.”

The `base_family` option allows you to specify the font that will be
used throughout. It defaults to `"sans"`. It is compatible with any font
installed on your system.

``` r

sales <- data.frame(
  region = c("North", "South", "East", "West"),
  units = c(42, 31, 27, 18)
)

ggplot(sales, aes(region, units)) +
  geom_col() +
  labs(title = "The North sells the most", subtitle = "Units sold, thousands", x = NULL, y = NULL)
```

![](maison_files/figure-html/first-chart-1.png)

maison has opinions about design. Color, alignment, and non-data axis
ticks and guidelines are all preset.

If you didn’t call
[`set_maison()`](https://maison.profvincent.com/reference/set_maison.md)
upfront, simply add
[`theme_maison()`](https://maison.profvincent.com/reference/theme_maison.md)
to a chart and the styling will be applied. You can also use
[`theme_maison()`](https://maison.profvincent.com/reference/theme_maison.md)
to revise some plot arguments. The most common one is `grid = "X"` for
horizontal bars, so the gridlines run along the values:

``` r

ggplot(sales, aes(units, region)) +
  geom_col() +
  labs(title = "The North sells the most", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", grid = "X")
```

![](maison_files/figure-html/horizontal-1.png)

## Fonts

maison defaults to Hanken Grotesk, a free Google sans-serif font, but
you can set the default font to any font installed on your system. Check
what is installed:

``` r

check_maison_fonts()
```

If the family is missing, maison warns once and falls back to `"sans"`.
To see custom fonts in rendered figures, use a device that finds system
fonts, such as
[`ragg::agg_png()`](https://ragg.r-lib.org/reference/agg_png.html)
(`dev = "ragg_png"` in knitr).

## Colors and palettes

`maison_colors` holds every house color by name. Use names, not hex
codes:

``` r

maison_colors[c("plum", "red", "olive", "warm_white")]
#>       plum        red      olive warm_white 
#>  "#463752"  "#C0292D"  "#807B6C"  "#FAF9F7"
```

These are the palettes, each at its full length. A swatch shows its
`maison_colors` name when it has one, otherwise its hex code:

![](maison_files/figure-html/palettes-1.png)

`maison_pal("seq_cobalt")(5)` returns any palette as hex codes.

## Scales

The theme already colors a discrete fill with the categorical palette
and a continuous fill with `seq_purple`, so most charts need no scale
call:

``` r

mix <- data.frame(
  wave = rep(c("Wave 1", "Wave 2", "Wave 3"), each = 3),
  segment = factor(rep(c("Loyal", "Switcher", "New"), 3), levels = c("Loyal", "Switcher", "New")),
  share = c(50, 30, 20, 46, 31, 23, 41, 33, 26)
)

ggplot(mix, aes(wave, share, fill = segment)) +
  geom_col() +
  labs(title = "New buyers grow each wave", subtitle = "Share of buyers, percent", x = NULL, y = NULL)
```

![](maison_files/figure-html/discrete-1.png)

Use a scale to pick another palette. Each takes the palette name first:

| Data | Scale |
|----|----|
| Unordered groups | [`scale_fill_maison_d()`](https://maison.profvincent.com/reference/scale_fill_maison_d.md), [`scale_colour_maison_d()`](https://maison.profvincent.com/reference/scale_fill_maison_d.md) |
| A continuous measure | `scale_fill_maison_c("seq_cobalt")` |
| A measure with a meaningful middle | `scale_fill_maison_div(midpoint = 0)` |
| An agreement scale (ordered factor) | [`scale_fill_maison_likert()`](https://maison.profvincent.com/reference/scale_fill_maison_likert.md), always needed |
| One highlighted bar | `scale_fill_manual(values = maison_highlight(x, "Denver"))` |

``` r

grid_data <- expand.grid(x = 1:12, y = 1:4)
grid_data$value <- grid_data$x * grid_data$y

ggplot(grid_data, aes(x, factor(y), fill = value)) +
  geom_tile() +
  scale_fill_maison_c("seq_cobalt") +
  labs(title = "Tints and gradients are easy", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", grid = "", legend_position = "none")
```

![](maison_files/figure-html/continuous-1.png)

## Tables

After
[`set_maison()`](https://maison.profvincent.com/reference/set_maison.md),
every
[`tinytable::tt()`](https://vincentarelbundock.github.io/tinytable/man/tt.html)
gets the house rules: hairline rows, a heavier closing rule, bold
headers, the first column left and the rest right. Typeface and size
come from the document’s stylesheet.

``` r

tinytable::tt(sales)
```

| region | units |
|--------|-------|
| North  | 42    |
| South  | 31    |
| East   | 27    |
| West   | 18    |

## Dark slides

`dark = TRUE` draws on charcoal with warm white text and switches
discrete fills to `categorical_dark`, six colors that stay readable on
charcoal. Use it on one chart with `theme_maison(dark = TRUE)`, or for a
whole dark deck with `set_maison(dark = TRUE)`, which also sets the
table rules for dark slides.

``` r

ggplot(mix, aes(wave, share, fill = segment)) +
  geom_col() +
  labs(title = "New buyers grow each wave", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", dark = TRUE)
```

![](maison_files/figure-html/dark-1.png)

## Next

[`vignette("gallery")`](https://maison.profvincent.com/articles/gallery.md)
has the chart types we use on client work, with the house rules and code
you can copy.
