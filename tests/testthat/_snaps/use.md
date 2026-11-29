# use_madras() warns about options that override theme palettes

    Code
      invisible(use_madras(family = "sans"))
    Condition
      Warning:
      The options `ggplot2.continuous.colour` and `ggplot2.discrete.fill` are set and will override the madras palettes.
      i Remove them with `options(ggplot2.continuous.colour = NULL, ggplot2.discrete.fill = NULL)`.

