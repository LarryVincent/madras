# The house families, by role. Free Google fonts, from Twill's _brand.yml.
maison_fonts <- c(
  sans = "Hanken Grotesk",
  serif = "Newsreader",
  mono = "IBM Plex Mono"
)

# Every family systemfonts can match by name in this session: installed on the
# system, side-loaded from a fonts folder, or registered by hand.
available_families <- function() {
  unique(c(systemfonts::system_fonts()$family, systemfonts::registry_fonts()$family))
}

font_available <- function(family) {
  tolower(family) %in% tolower(available_families())
}

# Families every graphics device resolves by itself.
generic_families <- c("", "sans", "serif", "mono", "symbol")

# The family a theme should draw with. A family that is not available gets
# one warning per session; left alone, grid would warn for every piece of
# text it draws.
resolve_family <- function(family, fallback = TRUE, call = rlang::caller_env()) {
  if (family %in% generic_families || font_available(family)) {
    return(family)
  }
  cli::cli_warn(
    c(
      "Font family {.val {family}} is not available.",
      i = if (fallback) {
        "Charts are drawn in the default sans font instead."
      } else {
        "{.code fallback = FALSE} keeps it, so the graphics device will warn and substitute a font."
      },
      i = font_guidance(family)
    ),
    .frequency = "once",
    .frequency_id = paste0("maison_missing_font_", tolower(family)),
    call = call
  )
  if (fallback) "sans" else family
}

font_guidance <- function(family) {
  url <- paste0("https://fonts.google.com/specimen/", gsub(" ", "+", family, fixed = TRUE))
  ifelse(
    family %in% maison_fonts,
    sprintf(
      "%s: install it from %s, or run `systemfonts::get_from_google_fonts(\"%s\")`.",
      family, url, family
    ),
    sprintf("%s: install it on this machine, then restart R.", family)
  )
}

#' Fonts for maison
#'
#' maison uses three free Google families: Hanken Grotesk (sans, the default
#' for charts), Newsreader (serif) and IBM Plex Mono (monospace). It draws
#' text through systemfonts, which devices such as ragg use, and never bundles
#' font files.
#'
#' `register_maison_fonts()` makes the families available to the current R
#' session and returns which of them it found. `check_maison_fonts()` reports
#' on them and says how to install any that are missing.
#'
#' @details
#' A font installed on the machine needs no registration: systemfonts finds it
#' by family name. That is also why a licensed face such as Aktiv Grotesk
#' works whenever it is installed. What `register_maison_fonts()` adds is a
#' fresh scan of the two folders systemfonts side-loads fonts from, `./fonts`
#' in the project and `~/fonts` for the user, so fonts placed there are
#' picked up without installing them system-wide.
#' `systemfonts::get_from_google_fonts()` downloads to `~/fonts` by default.
#'
#' Fonts are resolved per R session, and `quarto render` starts a new session
#' for each document, so call [use_maison()] (which calls
#' `register_maison_fonts()`) in each document's setup chunk. To see the fonts
#' in rendered figures, use a systemfonts-aware device such as
#' `ragg::agg_png()` (`dev: ragg_png` in knitr).
#'
#' @param families Font families to look for. The default is the three maison
#'   families.
#' @return `register_maison_fonts()` returns, invisibly, a named logical
#'   vector: `TRUE` for each family that is available. `check_maison_fonts()`
#'   returns, invisibly, the names of the missing families.
#' @examples
#' check_maison_fonts()
#' check_maison_fonts("Aktiv Grotesk")
#' @export
register_maison_fonts <- function(families = maison_fonts) {
  check_families(families)
  systemfonts::scan_local_fonts()
  found <- font_available(families)
  names(found) <- families
  invisible(found)
}

#' @rdname register_maison_fonts
#' @export
check_maison_fonts <- function(families = maison_fonts) {
  found <- register_maison_fonts(families)
  missing <- names(found)[!found]
  if (any(found)) {
    cli::cli_inform(c(v = "Available: {.val {names(found)[found]}}."))
  }
  if (length(missing) > 0) {
    cli::cli_inform(c(
      x = "Missing: {.val {missing}}. Text set in a missing family is drawn in a fallback font.",
      rlang::set_names(font_guidance(missing), "i")
    ))
  }
  invisible(missing)
}

check_families <- function(families, call = rlang::caller_env()) {
  if (!is.character(families) || anyNA(families) || length(families) == 0) {
    cli::cli_abort("{.arg families} must be a character vector of font family names.", call = call)
  }
}
