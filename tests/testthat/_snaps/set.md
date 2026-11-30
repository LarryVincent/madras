# set_maison() warns about options that override theme palettes

    Code
      invisible(set_maison(base_family = "sans"))
    Condition
      Warning:
      The options `ggplot2.continuous.colour` and `ggplot2.discrete.fill` are set and will override the maison palettes.
      i Remove them with `options(ggplot2.continuous.colour = NULL, ggplot2.discrete.fill = NULL)`.

# set_maison() warns once when the family is missing and falls back to sans

    Code
      invisible(set_maison(family))
    Condition
      Warning in `theme_maison()`:
      Font family "No Such Family 0f3a9c" is not available.
      i Charts are drawn in the default sans font instead.
      i No Such Family 0f3a9c: install it on this machine, then restart R.
      This warning is displayed once per session.

