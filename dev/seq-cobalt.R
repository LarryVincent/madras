# How seq_cobalt was generated (maison 0.2.0). A design record; not shipped.
#
# The hand-tuned ramps are not even steps: in CIELAB lightness they start with
# small steps near warm_white and lengthen toward the full color. seq_cobalt
# copies that spacing from the two hand-tuned ramps whose end colors are
# closest to cobalt in lightness (seq_red and seq_green), then walks a
# straight CIELAB line from warm_white to cobalt at those positions.

to_lab <- function(hex) grDevices::convertColor(t(grDevices::col2rgb(hex)) / 255, "sRGB", "Lab")
to_hex <- function(lab) {
  rgb <- grDevices::convertColor(lab, "Lab", "sRGB")
  grDevices::rgb(rgb[, 1], rgb[, 2], rgb[, 3])
}

seq_red   <- c("#FAF9F7", "#F8E8E8", "#F0CBCC", "#E4A3A5", "#D6797C", "#CA5054", "#C0292D")
seq_green <- c("#FAF9F7", "#EAF0EB", "#CDDDD1", "#A5C4AD", "#7DAA8A", "#568767", "#3C6046")

# Each step's share of the total drop in lightness, 0 at warm_white, 1 at the end.
progress <- function(ramp) {
  l <- to_lab(ramp)[, 1]
  (l[1] - l) / (l[1] - l[length(l)])
}
spacing <- (progress(seq_red) + progress(seq_green)) / 2

ends <- to_lab(c("#FAF9F7", "#246A9B"))
steps <- t(vapply(spacing, function(t) ends[1, ] + t * (ends[2, ] - ends[1, ]), numeric(3)))
seq_cobalt <- to_hex(steps)

print(round(spacing, 3))
print(round(to_lab(seq_cobalt)[, 1], 1))
print(seq_cobalt)
