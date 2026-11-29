# Shared by dev/spike.R and the two Quarto spike documents.
# Defines the test font and the throwaway theme under test. Not package code.

suppressPackageStartupMessages(library(ggplot2))

spike_pal <- c("#E63946", "#457B9D", "#2A9D8F", "#F4A261")
spike_seq <- c("#F1FAEE", "#1D3557")

# Download a free Google font (Bitter, a slab serif that is easy to tell apart
# from the sans fallback) into the user cache, then register it under an alias
# that exists nowhere else on the system. If text renders in Bitter when the
# family is "Madras Spike", only systemfonts::register_font() can be the reason.
spike_font <- function(family = "Bitter", alias = "Madras Spike") {
  dir <- file.path(tools::R_user_dir("madras", "cache"), "fonts")
  ttf <- function(style) file.path(dir, sprintf("%s-%s.ttf", family, style))
  if (!file.exists(ttf("regular"))) {
    dir.create(dir, recursive = TRUE, showWarnings = FALSE)
    systemfonts::get_from_google_fonts(family, dir = dir)
  }
  if (!alias %in% systemfonts::registry_fonts()$family) {
    systemfonts::register_font(
      alias,
      plain = ttf("regular"), bold = ttf("700"),
      italic = ttf("italic"), bolditalic = ttf("700italic")
    )
  }
  alias
}

# The theme under test: one complete theme object carrying geom defaults
# (question 1) and default palettes (question 2). No update_geom_defaults(),
# no options(), no scale_*() anywhere.
theme_spike <- function(base_family = "Madras Spike", base_size = 11) {
  theme_minimal(base_family = base_family, base_size = base_size) +
    theme(
      # Per-geom elements, named after the Geom class (GeomText -> geom.text).
      # They inherit from the root `geom` element, which theme_minimal() has
      # already filled with base_family, so the family arrives without help.
      geom.text  = element_geom(colour = "#AA0000", fontsize = 14),
      geom.label = element_geom(colour = "white", fill = "#333333", fontsize = 10),
      geom.bar   = element_geom(fill = "#0055AA"), # GeomCol inherits from GeomBar
      palette.fill.discrete     = spike_pal,
      palette.colour.discrete   = spike_pal,
      palette.fill.continuous   = spike_seq,
      palette.colour.continuous = spike_seq
    )
}

spike_df <- data.frame(
  x = c("a", "b", "c"), y = c(3, 5, 4), group = c("g1", "g2", "g3")
)
# Labels with letters: digits alone do not show which typeface was drawn.
spike_df$lab <- paste("Rag", spike_df$y)

# Resolved aesthetics of one layer, as the plot would draw them.
resolved <- function(plot, layer = 1, cols = c("colour", "fill", "family", "size")) {
  d <- layer_data(plot, layer)
  unique(d[intersect(cols, names(d))])
}
