# madras

**House styling for ggplot2 and tinytable.**

madras is the presentation layer behind a family of reporting tools. It gives every chart and table the same typography, palette and spacing, whether it ends up in a long-form HTML report, a slide deck, or a one-off analysis. Load it once at the top of a document and everything downstream inherits the look.

> **Status: pre-alpha.** The package hasn't been built yet. The `dev/` folder holds design spikes. Function names below are planned and may change.

## Where it fits

| Project | Role |
| --- | --- |
| [tartan](https://github.com/LarryVincent/tartan) | Headless survey workflow: import, codebook, analysis, unstyled charts |
| **madras** | How charts and tables look |
| [Tweed](https://github.com/LarryVincent/tweed) | Quarto HTML report template |
| [Twill](https://github.com/LarryVincent/twill) | Quarto revealjs deck template |

Analysis packages such as tartan never set a color or a font. madras does, and only madras.

## Principles

- **Type first.** A strict typographic hierarchy (an 18 pt bold title, 12 pt subtitle, 9 pt axis titles and caption, flush-left headings) and almost no non-data ink. The approach owes a lot to [hrbrthemes](https://github.com/hrbrmstr/hrbrthemes); madras is built natively on ggplot2 rather than ported.
- **One theme, many arguments.** A single `theme_madras()` with arguments for font, size, grid and margins, not one function per variant.
- **Palettes ship with the theme.** Categorical, sequential, diverging and Likert palettes are defined once, so no report hard-codes a hex value.
- **Text on the chart matches the chart.** Labels drawn with `geom_text()` and `geom_label()` inherit the theme's font and type scale.
- **Tables follow the same scale.** The tinytable theme tags tables for Tweed and Twill's stylesheet and handles number formatting; the visual table design stays in CSS.
- **Free fonts by default.** A free Google sans and IBM Plex Mono work out of the box, and a licensed face such as Aktiv Grotesk can be swapped in. Fonts are handled through systemfonts and ragg.
- **Light dependencies.** ggplot2, scales and tinytable, and little else.

## Install

```r
# install.packages("remotes")
remotes::install_github("LarryVincent/madras")
```

## Planned usage

```r
library(madras)

use_madras()      # ggplot theme, default palettes and tinytable theme, in one line

ggplot(df, aes(share, item, fill = segment)) +
  geom_col()      # picks up the madras theme and palette, no extra calls

tinytable::tt(summary_tbl)   # styled to match
```

Individual pieces will also be available on their own: `theme_madras()`, `scale_fill_madras_d()`, `madras_pal()`, `theme_madras_tt()`.

## Roadmap

| Phase | Scope |
| --- | --- |
| 0 | Technical spike in `dev/`: confirm how far a ggplot2 theme alone can set geom and palette defaults |
| 1 | `theme_madras()`, palettes and scales, Likert and highlight palettes, font registration, tinytable theme, `use_madras()`, visual snapshot tests |
| 2 | Dark theme for slides, reading colors and fonts from a shared `_brand.yml`, label helpers, palette swatch viewer |
| 3 | Quarto figure defaults and a gallery vignette |

## License

MIT © Larry Vincent
