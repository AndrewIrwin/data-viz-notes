# install-packages.R
#
# Installs the packages needed for these notes. Packages you already have are
# skipped, so it is safe to run this more than once.
#
# From the main folder of the project:
#   source("install-packages.R")
# Or, without downloading the notes:
#   source("https://raw.githubusercontent.com/andrewirwin/data-viz-notes/main/install-packages.R")
#
# The list of packages is in packages.csv, which is made by find-packages.R.

local({
  package_list <- "packages.csv"
  if (!file.exists("find-packages.R") || !file.exists(package_list)) {
    package_list <- "https://raw.githubusercontent.com/andrewirwin/data-viz-notes/main/packages.csv"
  }
  packages <- read.csv(package_list)
  find_missing <- function() {
    packages[!packages$package %in% rownames(installed.packages()), ]
  }

  # Use ready-to-install packages when there is a choice, without asking, and
  # allow 10 minutes for each download because a few packages are large
  old_options <- options(install.packages.check.source = "no",
                         timeout = max(600, getOption("timeout")))
  on.exit(options(old_options))

  cran <- getOption("repos")
  cran[cran == "@CRAN@"] <- "https://cloud.r-project.org"

  missing <- find_missing()
  if (nrow(missing) > 0) {
    message("Installing ", nrow(missing), " of ", nrow(packages),
            " packages. This can take several minutes.")
    for (repository in unique(missing$repository)) {
      wanted <- missing$package[missing$repository == repository]
      repos <- if (repository == "CRAN") cran else c(repository, cran)
      # keep going if one repository can't be reached
      tryCatch(install.packages(wanted, repos = repos),
               error = function(e) message(conditionMessage(e)))
    }
  }

  still_missing <- find_missing()$package
  if (length(still_missing) == 0) {
    message("All ", nrow(packages), " packages needed for the notes are installed.")
  } else {
    message("These packages could not be installed: ", paste(still_missing, collapse = ", "),
            "\nRestart R and run this again. If that doesn't work, try one at a time, for example",
            "\n  install.packages(\"", still_missing[1], "\")",
            "\nand look for the word \"error\" in the output.")
  }
})
