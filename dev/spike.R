# madras technical spike (roadmap phase 0)
# How far can a ggplot2 theme alone set geom and palette defaults?
# Run from the repo root:  Rscript dev/spike.R
# Findings are summarised in dev/spike-findings.md.

source(file.path(if (dir.exists("dev")) "dev" else ".", "spike-setup.R"))

results <- list()
check <- function(label, ok) {
  results[[label]] <<- isTRUE(ok)
  cat(sprintf("  [%s] %s\n", if (isTRUE(ok)) "PASS" else "FAIL", label))
}

cat("ggplot2", format(packageVersion("ggplot2")),
    "| ragg", format(packageVersion("ragg")),
    "| systemfonts", format(packageVersion("systemfonts")),
    "|", R.version.string, "\n")

family <- spike_font()
df <- spike_df

# ---- Q1: geom defaults from the theme alone --------------------------------
cat("\nQ1. geom_text / geom_label / geom_col defaults from a complete theme\n")

p1 <- ggplot(df, aes(x, y, label = lab)) +
  geom_col() +
  geom_text(vjust = -0.6) +
  geom_label(aes(y = 1)) +
  ylim(0, 6) +
  theme_spike()

col <- resolved(p1, 1); txt <- resolved(p1, 2); lab <- resolved(p1, 3)
check("theme_spike() is a complete theme", isTRUE(attr(theme_spike(), "complete")) || isTRUE(theme_spike()@complete))
check("geom_col fill from theme",      col$fill == "#0055AA")
check("geom_text colour from theme",   txt$colour == "#AA0000")
check("geom_text family from theme",   txt$family == family)
check("geom_text size from theme (14 pt)", isTRUE(all.equal(txt$size, 14 / .pt)))
check("geom_label colour/fill from theme", lab$colour == "white" && lab$fill == "#333333")
check("geom_label family from theme",  lab$family == family)
check("geom_label size from theme (10 pt)", isTRUE(all.equal(lab$size, 10 / .pt)))
check("annotate('text') follows too",
      resolved(ggplot(df, aes(x, y)) + annotate("text", x = 1, y = 1, label = "hi") + theme_spike())$colour == "#AA0000")
check("explicit geom_text(colour =) still wins",
      resolved(ggplot(df, aes(x, y, label = y)) + geom_text(colour = "blue") + theme_spike())$colour == "blue")

# Caveat: the single root element is shared by every geom. Its `colour` and
# `fill` hit all layers at once, so it cannot give text one colour and bars
# another. That is why theme_spike() uses per-geom elements instead.
root_only <- theme_minimal() + theme(geom = element_geom(colour = "#AA0000", fill = "#0055AA"))
p1b <- ggplot(df, aes(x, y, label = y)) + geom_col() + geom_label() + root_only
check("caveat: root `geom` colour also outlines the bars", resolved(p1b, 1)$colour == "#AA0000")
check("caveat: root `geom` fill also fills the labels",    resolved(p1b, 2)$fill == "#0055AA")

# ---- Q2: default palettes from the theme alone -----------------------------
cat("\nQ2. default discrete and continuous palettes from the theme\n")

p2d <- ggplot(df, aes(x, y, fill = group)) + geom_col() + theme_spike()
p2c <- ggplot(df, aes(x, y, fill = y)) + geom_col() + theme_spike()
check("discrete fill palette",   identical(resolved(p2d)$fill, spike_pal[1:3]))
check("continuous fill palette", identical(sort(resolved(p2c)$fill)[c(1, 3)], sort(spike_seq)))
check("discrete colour palette",
      identical(resolved(ggplot(df, aes(x, y, colour = group)) + geom_point() + theme_spike())$colour, spike_pal[1:3]))
check("continuous colour palette",
      all(spike_seq %in% resolved(ggplot(df, aes(x, y, colour = y)) + geom_point() + theme_spike())$colour))
check("survives a later partial theme()",
      identical(resolved(p2d + theme(legend.position = "bottom"))$fill, spike_pal[1:3]))

old <- theme_set(theme_spike())
check("works through theme_set() as well",
      identical(resolved(ggplot(df, aes(x, y, fill = group)) + geom_col())$fill, spike_pal[1:3]))
theme_set(old)

# Caveats.
df6 <- data.frame(x = letters[1:6], y = 1:6)
too_many <- tryCatch(resolved(ggplot(df6, aes(x, y, fill = x)) + geom_col() + theme_spike()),
                     warning = function(w) conditionMessage(w))
check("caveat: a vector palette warns (and gives NA) past its length",
      is.character(too_many) && grepl("maximum of 4 values", too_many))
ramp <- theme_spike() + theme(palette.fill.discrete = function(n) grDevices::colorRampPalette(spike_pal)(n))
check("  ...a function(n) palette has no such limit",
      !anyNA(resolved(ggplot(df6, aes(x, y, fill = x)) + geom_col() + ramp)$fill))
df$ord <- factor(df$x, ordered = TRUE)
check("caveat: ordered factors ignore the palette (viridis)",
      !any(resolved(ggplot(df, aes(x, y, fill = ord)) + geom_col() + theme_spike())$fill %in% spike_pal))
options(ggplot2.discrete.fill = c("#000001", "#000002", "#000003"))
check("caveat: a user's options(ggplot2.discrete.fill) silently beats the theme",
      identical(resolved(p2d)$fill, c("#000001", "#000002", "#000003")))
options(ggplot2.discrete.fill = NULL)

# ---- Q3: ragg_png + systemfonts::register_font() ---------------------------
# The Quarto half of this question lives in dev/spike-html.qmd and
# dev/spike-revealjs.qmd. Here: the same device and font, outside knitr.
cat("\nQ3. ragg_png with a font registered through systemfonts::register_font()\n")

check("alias resolves to the downloaded Bitter file",
      basename(systemfonts::font_info(family)$path) == "Bitter-regular.ttf")
draw <- function(fam) {
  f <- tempfile(fileext = ".png")
  ragg::agg_png(f, width = 900, height = 240, res = 150)
  grid::grid.text("Madras spike 0123", gp = grid::gpar(fontfamily = fam, fontsize = 24))
  dev.off()
  unname(tools::md5sum(f))
}
check("ragg draws the alias differently from 'sans'", draw(family) != draw("sans"))
check("ragg draws the alias differently from an unregistered name", draw(family) != draw("No Such Family"))

out <- file.path(tempdir(), c("spike-q1.png", "spike-q2.png"))
ggsave(out[1], p1,  device = ragg::agg_png, width = 6, height = 4, dpi = 150)
ggsave(out[2], p2d, device = ragg::agg_png, width = 6, height = 4, dpi = 150)
cat("  wrote", out, sep = "\n    ")

# ---- Q4: the fallbacks, and what they cost ---------------------------------
# Nothing above failed, so no fallback is needed. They are recorded here
# because they are what madras must NOT reach for, and why.
cat("\nQ4. fallbacks and their side effects\n")

pristine_text <- resolved(ggplot(df, aes(x, y, label = y)) + geom_text())
pristine_fill <- resolved(ggplot(df, aes(x, y, fill = group)) + geom_col())$fill

# "Document A" styles itself with session-global state.
update_geom_defaults("text", list(colour = "#AA0000", family = family, size = 14 / .pt))
update_geom_defaults("col",  list(fill = "#0055AA"))
old_opts <- options(ggplot2.discrete.fill = spike_pal, ggplot2.continuous.fill = "viridis")

pa <- ggplot(df, aes(x, y, label = y)) + geom_col() + geom_text()
check("fallback works: update_geom_defaults()",
      resolved(pa, 2)$colour == "#AA0000" && resolved(pa, 1)$fill == "#0055AA")
check("fallback works: options(ggplot2.discrete.fill)",
      identical(resolved(ggplot(df, aes(x, y, fill = group)) + geom_col())$fill, spike_pal[1:3]))

# "Document B", later in the same R session, asks for a plain theme_bw() plot.
pb <- ggplot(df, aes(x, y, label = y)) + geom_col() + geom_text() + theme_bw()
check("side effect: A's text defaults leak into B",
      resolved(pb, 2)$colour == "#AA0000" && resolved(pb, 2)$family == family)
check("side effect: A's bar fill leaks into B", resolved(pb, 1)$fill == "#0055AA")
check("side effect: A's palette option leaks into B",
      identical(resolved(ggplot(df, aes(x, y, fill = group)) + geom_col() + theme_bw())$fill, spike_pal[1:3]))
# The globals also outrank any theme, so B cannot even opt back out with one.
other <- theme_bw() + theme(geom.text = element_geom(colour = "#00AA00"),
                            palette.fill.continuous = c("white", "black"))
check("side effect: update_geom_defaults() overrides B's own theme",
      resolved(ggplot(df, aes(x, y, label = y)) + geom_text() + other)$colour == "#AA0000")
# (ggplot2 also prints an "incompatible with the theme setting" warning here.)
check("side effect: options(ggplot2.continuous.fill) overrides B's theme palette",
      !any(c("white", "black") %in% resolved(ggplot(df, aes(x, y, fill = y)) + geom_col() + other)$fill))

# Clean-up has to be explicit and per geom.
update_geom_defaults("text", NULL)
update_geom_defaults("col", NULL)
options(old_opts)
check("reset: update_geom_defaults(geom, NULL) and options() restore the session",
      identical(resolved(ggplot(df, aes(x, y, label = y)) + geom_text()), pristine_text) &&
        identical(resolved(ggplot(df, aes(x, y, fill = group)) + geom_col())$fill, pristine_fill))

# The theme route, by contrast, leaves nothing behind.
invisible(ggplot_build(p1)); invisible(ggplot_build(p2d))
check("theme route: no leak into an unthemed plot",
      identical(resolved(ggplot(df, aes(x, y, label = y)) + geom_text()), pristine_text) &&
        identical(resolved(ggplot(df, aes(x, y, fill = group)) + geom_col())$fill, pristine_fill))

failed <- names(results)[!unlist(results)]
cat(sprintf("\n%d checks, %d failed\n", length(results), length(failed)))
if (length(failed)) stop("Failed: ", paste(failed, collapse = "; "))
