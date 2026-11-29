# Aesthetics of one layer as the plot would draw them.
resolved <- function(plot, layer = 1, cols = c("colour", "fill", "family", "size")) {
  d <- ggplot2::layer_data(plot, layer)
  unique(d[intersect(cols, names(d))])
}

# "sans" keeps tests independent of the fonts installed on the machine.
test_theme <- function(...) theme_madras(base_family = "sans", ...)

bars <- data.frame(
  x = c("a", "b", "c"),
  y = c(3, 5, 4),
  group = c("g1", "g2", "g3")
)

likert_levels <- c("Strongly disagree", "Disagree", "Neither", "Agree", "Strongly agree")
likert <- data.frame(
  item = rep(c("Easy to use", "Good value", "Would recommend"), each = 5),
  answer = factor(rep(likert_levels, 3), levels = likert_levels, ordered = TRUE),
  share = c(4, 10, 16, 42, 28, 9, 18, 25, 33, 15, 6, 9, 20, 35, 30)
)

# Undo use_madras() when the calling test ends.
local_madras_state <- function(env = parent.frame()) {
  old_theme <- ggplot2::theme_get()
  old_option <- getOption("tinytable_tt_theme")
  withr::defer(
    {
      ggplot2::theme_set(old_theme)
      options(tinytable_tt_theme = old_option)
    },
    envir = env
  )
}
