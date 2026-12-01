# Gallery

Fifteen charts drawn with maison, each with the code that makes it. The
theme carries the fonts, colors and per-geom defaults, so the code below
is mostly about the chart’s form and very little about its styling.

All the data is simulated in the next chunk. Every chart ends with
`theme_maison(base_family = "sans")` so the vignette builds without the
house fonts. In a report, call
[`set_maison()`](https://maison.profvincent.com/reference/set_maison.md)
once in the setup chunk and add
[`theme_maison()`](https://maison.profvincent.com/reference/theme_maison.md)
only to the charts that need an argument, such as `grid = "X"`.

``` r

library(ggplot2)
library(maison)

set.seed(1127)

months <- seq(as.Date("2024-01-01"), by = "month", length.out = 36)
quiet <- maison_colors[["mauve"]]
small <- 9 / .pt
```

## 1. Distribution boxplot

The concept-test chart. Light horizontal boxes show the spread, faint
points show every answer, and a large dot with a boxed label marks the
mean. Outliers are hidden because the points already show them.
Horizontal layouts take `grid = "X"`.

``` r

concepts <- data.frame(
  concept = rep(paste("Concept", LETTERS[4:1]), each = 60),
  score = rnorm(240, mean = rep(c(4.6, 5.4, 6.1, 6.9), each = 60), sd = 1.5)
)
concepts$score <- pmin(pmax(concepts$score, 0), 10)
concepts$concept <- factor(concepts$concept, levels = paste("Concept", LETTERS[4:1]))
means <- aggregate(score ~ concept, concepts, mean)

ggplot(concepts, aes(score, concept)) +
  geom_boxplot(outliers = FALSE, width = 0.45) +
  geom_point(
    position = position_jitter(width = 0, height = 0.12, seed = 1),
    size = 1, alpha = 0.25
  ) +
  geom_point(data = means, size = 4) +
  geom_label(
    aes(label = sprintf("%.1f", score)),
    data = means, fontface = "bold", size = small,
    position = position_nudge(y = 0.4)
  ) +
  scale_x_continuous(limits = c(0, 10), breaks = seq(0, 10, 2)) +
  labs(
    title = "Concept A leads on appeal",
    subtitle = "Appeal, 0 to 10. The dot is the mean.",
    x = NULL, y = NULL
  ) +
  theme_maison(base_family = "sans", grid = "X") +
  theme(axis.text.y = element_text(face = "bold", hjust = 0))
```

![](gallery_files/figure-html/boxplot-1.png)

## 2. Annotated time series

Raw points, a smoothed line, and a dashed straight-line trend. The event
marker is a
[`geom_vline()`](https://ggplot2.tidyverse.org/reference/geom_abline.html)
and the shaded period an `annotate("rect")`, both on their house
defaults. The lines are labeled where they end, so there is no legend.

``` r

tracker <- data.frame(month = months, t = 1:36)
tracker$index <- 52 + 0.35 * tracker$t + 4 * sin(tracker$t / 4) + rnorm(36, sd = 2)
tracker$smooth <- fitted(loess(index ~ t, tracker, span = 0.5))
tracker$trend <- fitted(lm(index ~ t, tracker))
last <- tracker[36, ]

ggplot(tracker, aes(month, index)) +
  annotate(
    "rect",
    xmin = as.Date("2025-03-01"), xmax = as.Date("2025-08-01"),
    ymin = -Inf, ymax = Inf
  ) +
  annotate(
    "text", x = as.Date("2025-03-15"), y = 72, label = "Campaign",
    hjust = 0, size = small, colour = quiet
  ) +
  geom_vline(xintercept = as.Date("2024-09-01")) +
  annotate(
    "text", x = as.Date("2024-09-15"), y = 72, label = "Relaunch",
    hjust = 0, size = small, colour = quiet
  ) +
  geom_point(alpha = 0.35) +
  geom_line(aes(y = trend), linetype = "dashed", colour = quiet) +
  geom_line(aes(y = smooth), linewidth = 0.9) +
  annotate(
    "text", x = last$month + 20, y = c(last$smooth, last$trend),
    label = c("Smoothed", "Trend"), hjust = 0, size = small,
    colour = c(maison_colors[["plum"]], quiet)
  ) +
  scale_x_date(date_labels = "%Y", date_breaks = "1 year") +
  coord_cartesian(clip = "off") +
  labs(title = "Awareness ends the period at its high", subtitle = "Monthly index", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", plot_margin = margin(r = 55))
```

![](gallery_files/figure-html/time-series-1.png)

## 3. Small multiples with inline stats

One panel per group, each with a one-line statistic under its title in
the accent color. The statistic is a
[`geom_text()`](https://ggplot2.tidyverse.org/reference/geom_text.html)
pinned to the panel’s top left corner with `-Inf` and `Inf`.

``` r

regions <- expand.grid(t = 1:24, region = c("North", "South", "East", "West"))
regions$score <- 60 + c(0.5, -0.2, 0.2, 0)[regions$region] * regions$t +
  3 * sin(regions$t / 3 + as.integer(regions$region)) + rnorm(96, sd = 1)
first <- regions$score[regions$t == 1]
latest <- regions$score[regions$t == 24]
stats <- data.frame(
  region = factor(levels(regions$region), levels = levels(regions$region)),
  label = sprintf("Now %.0f, %+.0f since launch", latest, round(latest - first) + 0)
)

ggplot(regions, aes(t, score)) +
  geom_line() +
  geom_text(
    aes(x = -Inf, y = Inf, label = label),
    data = stats, hjust = 0, vjust = 1, size = small,
    colour = maison_colors[["red"]]
  ) +
  facet_wrap(~region, nrow = 1) +
  scale_x_continuous(breaks = c(6, 12, 18)) +
  scale_y_continuous(limits = c(50, 85), breaks = seq(50, 80, 10)) +
  labs(title = "The North pulls away", subtitle = "Satisfaction by month since launch", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", panel_spacing = grid::unit(1, "lines"))
```

![](gallery_files/figure-html/small-multiples-1.png)

## 4. Zone bands

Horizontal bands name the ranges a score can fall in. The bands are a
[`geom_rect()`](https://ggplot2.tidyverse.org/reference/geom_tile.html)
with a mapped fill, drawn before the line so they sit behind it. A theme
cannot make a mapped fill translucent, so `alpha` is set on the layer.

``` r

zones <- data.frame(
  zone = factor(c("Weak", "Fair", "Strong"), levels = c("Weak", "Fair", "Strong")),
  ymin = c(0, 30, 50), ymax = c(30, 50, 80)
)
health <- data.frame(month = months)
health$score <- 28 + 1.1 * seq_along(months) + rnorm(36, sd = 3)

ggplot(health) +
  geom_rect(
    aes(xmin = min(months), xmax = max(months), ymin = ymin, ymax = ymax, fill = zone),
    data = zones, alpha = 0.3, show.legend = FALSE
  ) +
  geom_text(
    aes(x = min(months) + 15, y = ymax - 3, label = zone),
    data = zones, hjust = 0, vjust = 1, size = small
  ) +
  geom_line(aes(month, score), linewidth = 0.9) +
  scale_fill_manual(values = unname(maison_colors[c("rust_light", "sand", "green_light")])) +
  scale_x_date(date_labels = "%Y", date_breaks = "1 year", expand = c(0, 0)) +
  scale_y_continuous(expand = c(0, 0)) +
  labs(title = "From weak to strong in three years", subtitle = "Brand health score", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", grid = "", plot_margin = margin(r = 12))
```

![](gallery_files/figure-html/zone-bands-1.png)

## 5. Dot timeline

Connected dots, with a different marker for the points that need a
second look. Here the flagged quarters get a red ring: one highlight
color, used once.

``` r

quarters <- data.frame(quarter = seq(as.Date("2022-01-01"), by = "quarter", length.out = 16))
quarters$launch <- 1:16 %in% c(5, 11)
quarters$share <- 18 + cumsum(rnorm(16, sd = 0.4)) + 2.5 * (1:16 > 5) + 2.5 * (1:16 > 11)
launches <- quarters[quarters$launch, ]

ggplot(quarters, aes(quarter, share)) +
  geom_line() +
  geom_point(size = 2.5) +
  geom_point(data = launches, shape = 21, size = 6, stroke = 1, colour = maison_colors[["red"]]) +
  geom_text(
    aes(label = "Launch"),
    data = launches, vjust = 2.8, size = small, colour = maison_colors[["red"]]
  ) +
  scale_y_continuous(expand = expansion(mult = c(0.15, 0.05))) +
  labs(title = "Share steps up after each launch", subtitle = "Market share by quarter, percent", x = NULL, y = NULL) +
  theme_maison(base_family = "sans")
```

![](gallery_files/figure-html/dot-timeline-1.png)

## 6. Bars with in-bar labels

[`maison_label_color()`](https://maison.profvincent.com/reference/maison_label_color.md)
picks ink or warm white for each label, whichever reads better on its
bar. It goes inside
[`after_scale()`](https://ggplot2.tidyverse.org/reference/aes_eval.html)
so that it sees the fill colors the scale chose. The text layer needs
the same `fill` mapping as the bars. The palette is reversed so that the
top bar takes the first color.

``` r

channels <- data.frame(
  channel = c("Search", "Social", "Email", "Referral", "Direct", "Display"),
  share = c(31, 24, 17, 12, 10, 6)
)
channels$channel <- factor(channels$channel, levels = rev(channels$channel))

p_bars <- ggplot(channels, aes(share, channel, fill = channel)) +
  geom_col(show.legend = FALSE) +
  geom_text(
    aes(label = paste0(share, "%"), colour = after_scale(maison_label_color(fill))),
    hjust = 1.2
  ) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(title = "Search brings in the most visits", subtitle = "Share of visits by channel", x = NULL, y = NULL)

p_bars +
  scale_fill_maison_d(reverse = TRUE) +
  theme_maison(base_family = "sans", grid = "X")
```

![](gallery_files/figure-html/in-bar-labels-1.png)

## 7. Stacked bars with shaded periods

The shaded period goes in first and runs the full height of the panel,
so it frames the bars without touching them. Its label is small and
gray.

``` r

sales <- expand.grid(month = months[1:18], product = c("Core", "Plus", "Pro"))
sales$units <- round(c(40, 22, 10)[sales$product] + rnorm(54, sd = 4))
promo <- sales$month >= as.Date("2024-10-01") & sales$month <= as.Date("2024-12-01")
sales$units[promo] <- sales$units[promo] + 12

ggplot(sales, aes(month, units, fill = product)) +
  annotate(
    "rect",
    xmin = as.Date("2024-09-16"), xmax = as.Date("2024-12-16"),
    ymin = -Inf, ymax = Inf
  ) +
  annotate(
    "text", x = as.Date("2024-09-20"), y = 126, label = "Promotion",
    hjust = 0, size = small, colour = quiet
  ) +
  geom_col() +
  scale_x_date(date_labels = "%b %Y", date_breaks = "6 months") +
  scale_y_continuous(limits = c(0, 130), expand = c(0, 0)) +
  labs(title = "The promotion lifted every product", subtitle = "Units sold by month, thousands", x = NULL, y = NULL) +
  theme_maison(base_family = "sans")
```

![](gallery_files/figure-html/stacked-bars-1.png)

## 8. Bubble scatter

Sized points, labels that move out of each other’s way, and a reference
line at zero. ggrepel does not read theme defaults, so the label layer
is given the family, color and size.

``` r

brands <- data.frame(
  brand = paste("Brand", LETTERS[1:12]),
  awareness = runif(12, 20, 85),
  buyers = runif(12, 5, 60)
)
brands$change <- 6 - 0.1 * brands$awareness + rnorm(12, sd = 1.5)

ggplot(brands, aes(awareness, change)) +
  geom_hline(yintercept = 0) +
  geom_point(aes(size = buyers), alpha = 0.7, show.legend = FALSE) +
  ggrepel::geom_text_repel(
    aes(label = brand),
    family = "sans", colour = maison_colors[["ink"]], size = small,
    box.padding = 0.5, point.padding = 12, min.segment.length = 0.3, seed = 1
  ) +
  scale_size_area(max_size = 10) +
  labs(
    title = "The best-known brands are losing share",
    subtitle = "Bubble size is the number of buyers",
    x = "Awareness, percent", y = "Change in share, points"
  ) +
  theme_maison(base_family = "sans", grid = "XY")
```

![](gallery_files/figure-html/bubble-1.png)

## 9. Dumbbell

Two points per row joined by a segment.
[`geom_segment()`](https://ggplot2.tidyverse.org/reference/geom_segment.html)
takes the same color as lines and points, so the three layers match with
no arguments. The earlier point is hollow.

``` r

attributes <- data.frame(
  attribute = c("Trustworthy", "Good value", "Easy to use", "Innovative", "For people like me"),
  before = c(48, 55, 61, 33, 41),
  after = c(63, 58, 72, 51, 44)
)
attributes$attribute <- reorder(attributes$attribute, attributes$after)

ggplot(attributes, aes(y = attribute)) +
  geom_segment(aes(x = before, xend = after)) +
  geom_point(aes(x = before), shape = 21, size = 3, fill = maison_colors[["warm_white"]]) +
  geom_point(aes(x = after), size = 3) +
  labs(
    title = "Innovation moved the most",
    subtitle = "Percent agreeing, before (hollow) and after (solid) the campaign",
    x = NULL, y = NULL
  ) +
  theme_maison(base_family = "sans", grid = "X")
```

![](gallery_files/figure-html/dumbbell-1.png)

## 10. Likert stack

ggplot2 does not apply theme palettes to ordered factors, so an
agreement chart always needs
[`scale_fill_maison_likert()`](https://maison.profvincent.com/reference/scale_fill_maison_likert.md).
The default runs from rust to green. `legend_location = "panel"` starts
the legend where the bars start, not at the plot edge, which is well to
the left when the statements are long. The x scale has no expansion, so
the bars start exactly at the panel’s edge.

``` r

answers <- c("Strongly disagree", "Disagree", "Neither", "Agree", "Strongly agree")
survey <- data.frame(
  item = rep(c("Easy to use", "Good value", "Would recommend"), each = 5),
  answer = factor(rep(answers, 3), levels = answers, ordered = TRUE),
  share = c(4, 10, 16, 42, 28, 9, 18, 25, 33, 15, 6, 9, 20, 35, 30)
)

p_likert <- ggplot(survey, aes(share, item, fill = answer)) +
  geom_col(position = position_stack(reverse = TRUE)) +
  geom_text(
    aes(label = share, colour = after_scale(maison_label_color(fill))),
    position = position_stack(vjust = 0.5, reverse = TRUE), size = small
  ) +
  scale_x_continuous(expand = c(0, 0)) +
  labs(title = "Most agree it is easy to use", subtitle = "Percent of respondents", x = NULL, y = NULL) +
  theme_maison(
    base_family = "sans", grid = "", legend_location = "panel",
    plot_margin = margin(r = 12)
  )

p_likert + scale_fill_maison_likert()
```

![](gallery_files/figure-html/likert-1.png)

When neither end of the scale is good or bad, such as “prefer A” against
“prefer B”, the `"quiet"` palette avoids the red-and-green judgment.

``` r

p_likert + scale_fill_maison_likert("quiet")
```

![](gallery_files/figure-html/likert-quiet-1.png)

## 11. Highlight chart

One bar in red and the rest in olive, a quieter context color than plum.
[`maison_highlight()`](https://maison.profvincent.com/reference/maison_highlight.md)
builds the named vector that
[`scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
wants. The plot has no outer margin, so `plot_margin` makes room for the
last axis label.

``` r

cities <- data.frame(
  city = c("Austin", "Boston", "Chicago", "Denver", "Seattle", "Miami"),
  score = c(71, 64, 58, 77, 69, 52)
)
cities$city <- reorder(cities$city, cities$score)

ggplot(cities, aes(score, city, fill = city)) +
  geom_col(show.legend = FALSE) +
  scale_fill_manual(values = maison_highlight(cities$city, "Denver", base = "olive")) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(title = "Denver is the most satisfied market", subtitle = "Satisfaction score", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", grid = "X", plot_margin = margin(r = 12))
```

![](gallery_files/figure-html/highlight-1.png)

## 12. Heatmap

A continuous fill takes the `seq_purple` ramp from the theme. Any other
ramp is one scale away; this one is `seq_cobalt`.

``` r

visits <- expand.grid(
  hour = 8:19,
  day = factor(c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"),
    levels = c("Sun", "Sat", "Fri", "Thu", "Wed", "Tue", "Mon")
  )
)
weekend <- visits$day %in% c("Sat", "Sun")
visits$visits <- round(
  100 * dnorm(visits$hour, mean = ifelse(weekend, 14, 12), sd = 3) * ifelse(weekend, 14, 9) +
    runif(nrow(visits), 0, 6)
)

ggplot(visits, aes(hour, day, fill = visits)) +
  geom_tile(colour = maison_colors[["warm_white"]], linewidth = 0.5) +
  scale_fill_maison_c("seq_cobalt") +
  scale_x_continuous(breaks = seq(8, 18, 2), labels = function(h) paste0(h, ":00"), expand = c(0, 0)) +
  labs(title = "Weekends peak after lunch", subtitle = "Store visits by day and hour", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", grid = "", legend_position = "right")
```

![](gallery_files/figure-html/heatmap-1.png)

## 13. Donut

`void = TRUE` removes the axes and grid lines and keeps the type scale
for the title, legend and caption. The number in the middle is an
`annotate("text")`. A donut keeps its shape, so the figure is taller
than it is wide (`fig.width = 4.5, fig.height = 6`); in a wide figure
the plot background stops at the donut’s width.

``` r

intent <- data.frame(
  answer = factor(c("Very likely", "Likely", "Unsure", "Unlikely"),
    levels = c("Very likely", "Likely", "Unsure", "Unlikely")
  ),
  share = c(42, 31, 18, 9)
)

ggplot(intent, aes(2, share, fill = answer)) +
  geom_col(width = 1, position = position_stack(reverse = TRUE)) +
  annotate("text", x = 0.5, y = 0, label = "73%", size = 28 / .pt, fontface = "bold") +
  coord_polar(theta = "y") +
  xlim(0.5, 2.5) +
  labs(
    title = "Three in four would buy", subtitle = "Purchase intent",
    caption = "Simulated data"
  ) +
  theme_maison(base_family = "sans", void = TRUE)
```

![](gallery_files/figure-html/donut-1.png)

## 14. Dark slide

The bars from recipe 6 with `dark = TRUE`. The background becomes
charcoal and the text warm white. A discrete fill with no scale takes
`categorical_dark`, the six colors that stay readable on charcoal, from
the theme; this chart reverses the palette, so it names it. The label
colors follow, because
[`maison_label_color()`](https://maison.profvincent.com/reference/maison_label_color.md)
reads whatever fill is drawn.

``` r

p_bars +
  scale_fill_maison_d("categorical_dark", reverse = TRUE) +
  theme_maison(base_family = "sans", grid = "X", dark = TRUE)
```

![](gallery_files/figure-html/dark-1.png)

## 15. Transparent background

`background = "transparent"` removes the plot background so the chart
sits on any slide color. The graphics device has to keep the
transparency too. In knitr and Quarto that is the chunk option
`dev.args = list(bg = "transparent")`:

```` default
```{r}
#| dev.args: !expr list(bg = "transparent")
p + theme_maison(background = "transparent")
```
````

The chart below is drawn that way and placed on a stone-colored block.

``` r

ggplot(cities, aes(score, city)) +
  geom_col() +
  scale_x_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(title = "Satisfaction by market", x = NULL, y = NULL) +
  theme_maison(base_family = "sans", grid = "X", background = "transparent", plot_margin = margin(r = 12))
```

![](gallery_files/figure-html/transparent-1.png)
