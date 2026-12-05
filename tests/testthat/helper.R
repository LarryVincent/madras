# Aesthetics of one layer as the plot would draw them.
resolved <- function(plot, layer = 1, cols = c("colour", "fill", "family", "size")) {
  d <- ggplot2::layer_data(plot, layer)
  unique(d[intersect(cols, names(d))])
}

# "sans" keeps tests independent of the fonts installed on the machine.
test_theme <- function(...) theme_maison(base_family = "sans", ...)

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

# Undo set_maison() when the calling test ends.
local_maison_state <- function(env = parent.frame()) {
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

# The charts of the gallery vignette, by chunk label. The vignette is the
# only copy of the recipes, so the snapshots are of what the reader sees.
gallery_plots <- function() {
  path <- c(
    test_path("..", "..", "vignettes", "gallery.Rmd"),
    system.file("doc", "gallery.Rmd", package = "maison")
  )
  path <- path[file.exists(path)]
  if (length(path) == 0) {
    testthat::skip("The gallery vignette source is not available.")
  }
  lines <- readLines(path[1], encoding = "UTF-8")
  # Labelled R chunks only: the knitr options chunk has no label.
  start <- grep("^```\\{r [a-z-]+", lines)
  end <- vapply(start, function(i) i + which(lines[-seq_len(i)] == "```")[1], numeric(1))
  env <- new.env(parent = globalenv())
  # The recipes use the house font. Treat it as missing so every chart falls
  # back to "sans" and the snapshots don't depend on the fonts installed on
  # the machine; the one fallback warning is expected.
  testthat::local_mocked_bindings(available_families = function() character(), .package = "maison")
  # The vignette calls set.seed(); keep that out of the session's RNG state.
  values <- withCallingHandlers(
    withr::with_preserve_seed(
      Map(function(s, e) eval(parse(text = lines[(s + 1):(e - 1)]), env), start, end)
    ),
    warning = function(w) {
      if (grepl("is not available", conditionMessage(w))) invokeRestart("muffleWarning")
    }
  )
  names(values) <- sub("^```\\{r ([a-z-]+).*", "\\1", lines[start])
  Filter(ggplot2::is_ggplot, values)
}
