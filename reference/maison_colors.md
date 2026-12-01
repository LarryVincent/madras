# maison brand colors

The house palette: Twill's `_brand.yml` colors, the four added in maison
0.2.0 and two extras added in 0.3.0. Charts and tables take every color
from here, so no report hard-codes a hex value.

## Usage

``` r
maison_colors
```

## Format

A named character vector of 18 hex codes.

## Details

|  |  |
|----|----|
| Name | Role |
| `charcoal` | violet-black: dark slides, strongest text |
| `plum` | the workhorse data color |
| `mauve` | secondary data color, quiet annotation |
| `red` | the highlight: one thing per chart. Reserved for emphasis, so not a categorical color |
| `honey` | second categorical color |
| `cobalt`, `leaf`, `berry` | categorical colors |
| `olive` | context color for highlight charts: `maison_highlight(base = "olive")` |
| `warm_white` | slide and plot background |
| `ink` | body text and titles |
| `rust`, `rust_light`, `sand`, `green_light`, `green` | the five Likert steps, disagree to agree. Rust is also a categorical color |
| `indigo`, `petrol` | extras for one-off use, such as a single annotation or a second highlight. Not in any palette, so no chart uses them unless asked |

## See also

[`maison_pal()`](https://maison.profvincent.com/reference/maison_pal.md)
for the palettes built from these colors.

## Examples

``` r
maison_colors
#>    charcoal        plum       mauve         red       honey  warm_white 
#>   "#251E2B"   "#463752"   "#7A6880"   "#C0292D"   "#DBA940"   "#FAF9F7" 
#>         ink        rust  rust_light        sand green_light       green 
#>   "#28282B"   "#D4663A"   "#E19478"   "#EBD4A6"   "#7DAA8A"   "#3C6046" 
#>      cobalt        leaf       berry       olive      indigo      petrol 
#>   "#246A9B"   "#609B71"   "#9E4B6C"   "#807B6C"   "#264884"   "#2D7F9A" 
maison_colors[["plum"]]
#> [1] "#463752"
```
