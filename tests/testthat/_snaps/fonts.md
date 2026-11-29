# check_madras_fonts() returns the missing families and says how to install them

    Code
      check_madras_fonts()
    Message
      v Available: "Hanken Grotesk" and "IBM Plex Mono".
      x Missing: "Newsreader". Text set in a missing family is drawn in a fallback font.
      i Newsreader: install it from https://fonts.google.com/specimen/Newsreader, or run `systemfonts::get_from_google_fonts("Newsreader")`.

---

    Code
      check_madras_fonts("Aktiv Grotesk")
    Message
      x Missing: "Aktiv Grotesk". Text set in a missing family is drawn in a fallback font.
      i Aktiv Grotesk: install it on this machine, then restart R.

# check_madras_fonts() is quiet about guidance when nothing is missing

    Code
      missing <- check_madras_fonts()
    Message
      v Available: "Hanken Grotesk", "Newsreader", and "IBM Plex Mono".

