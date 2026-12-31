This forms part of the STAT 2430 Data Visualization course in Winter 2026 at Dalhousie University.

This repository contains course notes for students.

The course notes are at

* https://andrewirwin.github.io/data-viz-notes/

The course web page is at

* https://andrewirwin.github.io/data-viz-course/

The course notes get revised each time the course is offered.
Versions for previous offerings are tagged on github.

Other information about the course can be accessed by registered students through Brightspace at Dalhousie.

## Installing packages

To install all the packages needed to create these notes, open the project in RStudio and run this in the console:

```r
source("install-packages.R")
```

Packages you already have are skipped. If you haven't downloaded the notes, use the web address of the script instead:

```r
source("https://raw.githubusercontent.com/andrewirwin/data-viz-notes/main/install-packages.R")
```

## Keeping the list of packages up to date

There is no list to edit by hand. Each time the notes are rendered, Quarto runs `find-packages.R`, which reads the code in every chapter listed in `_quarto.yml` and writes the packages it finds to `packages.csv`, with the chapters that use each one. Commit `packages.csv` when it changes, because the installer reads it.

Two kinds of packages need a line at the top of `find-packages.R`:

* packages needed by a function but never named in the code, for example `mapproj` for `coord_map`
* packages that are not on CRAN
