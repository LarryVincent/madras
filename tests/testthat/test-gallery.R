# One snapshot per chart in vignettes/gallery.Rmd, drawn from the vignette's
# own code. The data is simulated there with a fixed seed.
test_that("gallery recipes match their snapshots", {
  skip_if_not_installed("vdiffr")
  skip_if_not_installed("ggrepel")

  plots <- gallery_plots()
  expect_named(plots, c(
    "ranked-bars", "dumbbell", "boxplot", "likert", "likert-quiet", "heatmap",
    "dot-timeline", "time-series", "small-multiples", "zone-bands", "bubble",
    "donut"
  ))
  # ggrepel's label positions drift by fractions of a pixel between R
  # versions and platforms, so the bubble snapshot leaves that layer out and
  # the test checks the house values passed to it instead.
  repel <- vapply(plots$bubble$layers, function(l) inherits(l$geom, "GeomTextRepel"), logical(1))
  expect_equal(sum(repel), 1)
  expect_equal(
    plots$bubble$layers[[which(repel)]]$aes_params[c("family", "colour")],
    list(family = "Hanken Grotesk", colour = maison_colors[["ink"]])
  )
  plots$bubble$layers <- plots$bubble$layers[!repel]

  for (recipe in names(plots)) {
    vdiffr::expect_doppelganger(paste("gallery", recipe), plots[[recipe]])
  }
})
