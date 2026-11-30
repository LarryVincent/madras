# Spike findings: can a theme alone carry maison's defaults?

2026-11-28 · ggplot2 4.0.4, ragg 1.5.2, systemfonts 1.3.4, Quarto 1.10.19, R 4.6.0 (macOS).
Reproduce with `Rscript dev/spike.R` (34 checks, all pass) and `quarto render dev/spike-html.qmd` / `dev/spike-revealjs.qmd` (each stops on a failed assertion).

**Yes. One complete theme object is enough; maison needs no global state.**

| # | Question | Verdict | Notes |
|---|---|---|---|
| 1 | Geom defaults (text/label family, colour, size; col fill) from the theme | **Works with caveat** | Use per-geom elements (`geom.text`, `geom.label`, `geom.bar`). The single root `geom` element is shared: its `colour` also outlines bars and its `fill` also fills labels. |
| 2 | Default discrete and continuous colour/fill palettes from the theme | **Works with caveat** | `palette.{fill,colour}.{discrete,continuous}`, via `+ theme_x()` or `theme_set()`. Three limits, below. |
| 3 | Same, in Quarto HTML and revealjs, `ragg_png`, font via `register_font()` | **Works** | Identical in both formats; no warnings. Bitter (Google) registered under an alias that exists nowhere else, so only `register_font()` can explain the result. Checked by in-document assertions and by eye on the rendered PNGs. |
| 4 | Fallbacks | **Not needed** | `update_geom_defaults()` and `options(ggplot2.*)` work but leak and outrank themes. |

```r
theme_spike <- function(base_family = "Maison Spike", base_size = 11) {
  theme_minimal(base_family = base_family, base_size = base_size) +  # family reaches geoms from here
    theme(
      geom.text  = element_geom(colour = "#AA0000", fontsize = 14),  # fontsize is in pt
      geom.label = element_geom(colour = "white", fill = "#333333", fontsize = 10),
      geom.bar   = element_geom(fill = "#0055AA"),                   # covers geom_col and geom_bar
      palette.fill.discrete     = spike_pal,   palette.colour.discrete   = spike_pal,
      palette.fill.continuous   = spike_seq,   palette.colour.continuous = spike_seq
    )
}
ggplot(df, aes(x, y, fill = group)) + geom_col() + theme_spike()     # custom colours, no scale_*()
```

```yaml
knitr:                      # Quarto front matter used for question 3
  opts_chunk: {dev: ragg_png, dpi: 150}
```

## Caveats that shape the design

- **Per-geom elements are keyed by Geom class** (`GeomText` → `geom.text`) and follow class inheritance. Explicit arguments such as `geom_text(colour = )` still win; `annotate("text")` follows the theme.
- **A vector palette has a hard length.** Six levels on a four-colour palette warns and draws `NA`. A `function(n)` palette has no limit, so maison should ship palettes as functions.
- **Ordered factors ignore the theme palette** and get viridis; there is no `palette.*.ordinal` element. Likert scales will need an explicit `scale_fill_maison_*()`.
- **A user's `options(ggplot2.discrete.fill)` silently beats the theme**; `ggplot2.continuous.fill` beats it with a warning. `set_maison()` could check for these.
- **Fonts are registered per R session.** Each document (or `set_maison()`) must call `register_font()` itself; `quarto render` starts a new R process per document.

## Fallbacks and their side effects (what maison should avoid)

```r
update_geom_defaults("text", list(colour = "#AA0000", family = fam, size = 14 / .pt))
options(ggplot2.discrete.fill = spike_pal)
```

- Both are session-global. A later `ggplot() + theme_bw()` in the same session still gets the red text, the font and the palette. This bites wherever documents share a session: interactive work, `rmarkdown::render()` loops, targets, test suites.
- Both outrank themes, so the later document cannot opt out by setting its own theme.
- Undo is manual and per geom: `update_geom_defaults("text", NULL)` and restoring the old `options()`.
- The theme route leaves nothing behind: after building themed plots, an unthemed plot is unchanged.
