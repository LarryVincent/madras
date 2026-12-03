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
  for (recipe in names(plots)) {
    vdiffr::expect_doppelganger(paste("gallery", recipe), plots[[recipe]])
  }
})
