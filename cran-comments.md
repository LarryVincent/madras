## Submission

This is a new submission.

## R CMD check results

0 errors | 0 warnings | 1 note

* checking CRAN incoming feasibility ... NOTE: New submission.

## Test environments

* Local: Ubuntu 24.04, R 4.3.3, `devtools::check(cran = TRUE)` with the PDF
  manual: 0 errors, 0 warnings. Two notes came from the check machine and
  not from the package: "unable to verify current time" (no time server
  reachable) and "no command 'tidy' found".
* GitHub Actions (R-CMD-check): macOS (release), Windows (release), Ubuntu
  (devel, release, oldrel-1).
* win-builder (release and devel), macOS builder and R-hub: to be run by the
  maintainer before submission; results recorded here.

## Notes for the reviewer

* Visual snapshot tests (vdiffr) are skipped on CRAN.
* The examples, tests and vignette use `base_family = "sans"`, so nothing
  depends on fonts installed on the check machine.
* No example, test or vignette leaves session state changed. `set_maison()`
  returns the previous theme and options, and its example restores them.

## Reverse dependencies

None: this is a new package.
