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
      scale_fill_madras_likert() +
      labs(title = "Agreement by statement", x = NULL, y = NULL) +
      test_theme(grid = "X")
  )

  vdiffr::expect_doppelganger(
    "highlight chart",
    ggplot(survey, aes(share, region, fill = region)) +
      geom_col(show.legend = FALSE) +
      scale_fill_manual(values = madras_highlight(survey$region, "North")) +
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
