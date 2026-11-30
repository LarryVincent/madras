library(ggplot2)

# Reference charts. vdiffr draws text with its own embedded font, so these
# compare layout, color and the type scale, not the typeface.

test_that("reference charts match their snapshots", {
  skip_if_not_installed("vdiffr")

  survey <- data.frame(
    region = c("North", "South", "East", "West"),
    share = c(42, 31, 18, 9)
  )

  vdiffr::expect_doppelganger(
    "categorical bar chart",
    ggplot(survey, aes(region, share, fill = region)) +
      geom_col() +
      geom_text(aes(label = share), vjust = -0.6) +
      labs(
        title = "Share by region", subtitle = "Percent of respondents",
        caption = "Source: example data", x = "Region", y = "Share"
      ) +
      test_theme()
  )

  vdiffr::expect_doppelganger(
    "likert stack",
    ggplot(likert, aes(share, item, fill = answer)) +
      geom_col(position = position_stack(reverse = TRUE)) +
      scale_fill_maison_likert() +
      labs(title = "Agreement by statement", x = NULL, y = NULL) +
      test_theme(grid = "X")
  )

  vdiffr::expect_doppelganger(
    "highlight chart",
    ggplot(survey, aes(share, region, fill = region)) +
      geom_col(show.legend = FALSE) +
      scale_fill_manual(values = maison_highlight(survey$region, "North")) +
      labs(title = "North leads", x = "Share", y = NULL) +
      test_theme(grid = "X")
  )

  trend <- data.frame(
    year = rep(2019:2026, 2),
    brand = rep(c("Acme", "Bolt"), each = 8),
    score = c(52, 54, 55, 59, 61, 60, 64, 67, 48, 47, 49, 46, 45, 47, 44, 43)
  )
  vdiffr::expect_doppelganger(
    "line chart",
    ggplot(trend, aes(year, score, colour = brand)) +
      geom_line() +
      geom_point() +
      labs(title = "Brand score", subtitle = "Index, 2019 to 2026", x = "Year", y = "Score") +
      test_theme(grid = "XY", axis = "x")
  )

  vdiffr::expect_doppelganger(
    "dark variant",
    ggplot(survey, aes(region, share)) +
      geom_col() +
      geom_label(aes(label = share), vjust = 1.4) +
      facet_wrap(~ region %in% c("North", "South"), scales = "free_x") +
      labs(title = "Share by region", caption = "Source: example data", x = "Region", y = "Share") +
      test_theme(dark = TRUE)
  )

  vdiffr::expect_doppelganger(
    "dark categorical",
    ggplot(survey, aes(region, share, fill = region)) +
      geom_col() +
      labs(title = "Share by region", x = "Region", y = "Share") +
      test_theme(dark = TRUE)
  )

  vdiffr::expect_doppelganger(
    "transparent background",
    ggplot(survey, aes(region, share)) +
      geom_col(aes(fill = region)) +
      geom_label(aes(label = share), vjust = -0.4) +
      labs(title = "Share by region", caption = "Source: example data", x = "Region", y = "Share") +
      test_theme(background = "transparent")
  )

  heat <- expand.grid(day = 1:7, hour = 1:6)
  heat$visits <- heat$day * heat$hour
  vdiffr::expect_doppelganger(
    "heatmap",
    ggplot(heat, aes(day, hour, fill = visits)) +
      geom_tile() +
      labs(title = "Visits by day and hour", x = "Day", y = "Hour") +
      test_theme(grid = "")
  )
})

# One snapshot per chart type with a house default, drawn with no styling
# arguments beyond the ones a theme cannot set.
test_that("chart-type defaults match their snapshots", {
  skip_if_not_installed("vdiffr")

  # Simulated, and fixed: no random numbers, so the snapshots are stable.
  months <- data.frame(month = 1:24)
  months$index <- 50 + 8 * sin(months$month / 4) + months$month / 3
  groups <- data.frame(
    group = rep(c("Concept A", "Concept B", "Concept C"), each = 9),
    score = c(2, 3, 4, 4, 5, 5, 6, 7, 12, 3, 4, 5, 6, 6, 7, 8, 8, 9, 1, 2, 2, 3, 3, 4, 4, 5, 5)
  )
  estimates <- data.frame(
    group = c("Concept A", "Concept B", "Concept C"),
    mean = c(5.3, 6.2, 3.2), low = c(4.1, 5.4, 2.5), high = c(6.5, 7.0, 3.9),
    before = c(3.8, 5.9, 2.9)
  )

  curve <- data.frame(score = seq(0, 12, by = 0.25))
  curve$density <- 0.7 * dnorm(curve$score, 4, 1.5) + 0.3 * dnorm(curve$score, 8, 1)

  reference <- ggplot(months, aes(month, index)) +
    annotate("rect", xmin = 8, xmax = 13, ymin = -Inf, ymax = Inf) +
    annotate("text", x = 8.3, y = 66, label = "Campaign", hjust = 0, size = 9 / .pt) +
    geom_line() +
    geom_hline(yintercept = 55) +
    geom_vline(xintercept = 18) +
    geom_abline(intercept = 48, slope = 0.5) +
    labs(title = "Index by month", x = "Month", y = "Index")
  vdiffr::expect_doppelganger("reference lines and shaded period", reference + test_theme())
  vdiffr::expect_doppelganger("dark reference lines and shaded period", reference + test_theme(dark = TRUE))

  vdiffr::expect_doppelganger(
    "boxplot",
    ggplot(groups, aes(score, group)) +
      geom_boxplot(outliers = FALSE) +
      labs(title = "Score by concept", x = "Score", y = NULL) +
      test_theme(grid = "X")
  )

  vdiffr::expect_doppelganger(
    "error bars and point ranges",
    ggplot(estimates, aes(group, mean)) +
      geom_col() +
      geom_errorbar(aes(ymin = low, ymax = high), width = 0) +
      geom_pointrange(aes(y = before, ymin = before - 1, ymax = before + 1),
        position = position_nudge(x = 0.3)
      ) +
      geom_linerange(aes(ymin = low - 1, ymax = low), position = position_nudge(x = -0.3)) +
      labs(title = "Mean score", x = NULL, y = "Score") +
      test_theme()
  )

  vdiffr::expect_doppelganger(
    "ribbon and area",
    ggplot(months, aes(month, index)) +
      geom_area(aes(y = index / 4)) +
      geom_ribbon(aes(ymin = index - 4, ymax = index + 4)) +
      geom_line() +
      labs(title = "Index with a band", x = "Month", y = "Index") +
      test_theme()
  )

  vdiffr::expect_doppelganger(
    "density",
    # A computed curve, not stat_density(): density() changed its numbers in
    # R 4.4, which would make the snapshot depend on the R version.
    ggplot(curve, aes(score, density)) +
      geom_density(stat = "identity") +
      labs(title = "Distribution of scores", x = "Score", y = NULL) +
      test_theme()
  )

  vdiffr::expect_doppelganger(
    "smooth",
    ggplot(months, aes(month, index)) +
      geom_point() +
      geom_smooth(method = "lm", formula = y ~ x) +
      labs(title = "Index with a trend", x = "Month", y = "Index") +
      test_theme()
  )

  vdiffr::expect_doppelganger(
    "dumbbell",
    ggplot(estimates, aes(y = group)) +
      geom_segment(aes(x = before, xend = mean)) +
      geom_point(aes(x = before), shape = 21, fill = maison_colors[["warm-white"]]) +
      geom_point(aes(x = mean)) +
      labs(title = "Before and after", x = "Score", y = NULL) +
      test_theme(grid = "X")
  )

  shares <- data.frame(
    answer = c("Very likely", "Likely", "Unsure", "Unlikely"),
    share = c(42, 31, 18, 9)
  )
  vdiffr::expect_doppelganger(
    "donut with void",
    ggplot(shares, aes(2, share, fill = answer)) +
      geom_col(width = 1) +
      coord_polar(theta = "y") +
      xlim(0.5, 2.5) +
      labs(title = "Likelihood to buy", caption = "Source: example data") +
      test_theme(void = TRUE)
  )

  vdiffr::expect_doppelganger(
    "in-bar labels",
    ggplot(shares, aes(share, answer, fill = answer)) +
      geom_col(show.legend = FALSE) +
      geom_text(
        aes(label = share, colour = after_scale(maison_label_color(fill))),
        hjust = 1.4
      ) +
      labs(title = "Likelihood to buy", x = "Share", y = NULL) +
      test_theme(grid = "X")
  )

  six <- data.frame(group = paste("Group", 1:6), share = c(30, 24, 18, 13, 9, 6))
  vdiffr::expect_doppelganger(
    "dark categorical six",
    ggplot(six, aes(group, share, fill = group)) +
      geom_col() +
      labs(title = "Share by group", x = NULL, y = "Share") +
      test_theme(dark = TRUE)
  )
})
