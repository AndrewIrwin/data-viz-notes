# find-packages.R
#
# Finds every R package needed to create these notes and writes the list to
# packages.csv, which install-packages.R uses to install them.
#
# Quarto runs this script before each render (see pre-render in _quarto.yml),
# so the list stays up to date without any work in the lessons. To run it
# yourself, from the main folder of the project: source("find-packages.R")
#
# The script reads the code without running it, and only uses packages that come
# with R, so it works before anything else is installed. It looks in each chapter
# listed in _quarto.yml for
#   * library(pkg), require(pkg), requireNamespace("pkg") and loadNamespace("pkg")
#   * pkg::function, in code blocks and in `code` within a paragraph
#   * functions that need an extra package, listed in needed_by_function

# Some functions stop with an error unless a package that is never mentioned
# in the code is installed. If you discover another one, add it here.
needed_by_function <- c(
  coord_map        = "mapproj",
  map_data         = "maps",
  geom_hex         = "hexbin",
  geom_quantile    = "quantreg",
  ne_countries     = "rnaturalearthdata",
  ne_states        = "rnaturalearthhires",
  animate          = "gifski"
)

# Quarto needs these to run R code and to link functions to their help pages
# (code-link in _quarto.yml).
needed_by_quarto <- c("knitr", "rmarkdown", "downlit", "xml2")

# Packages that are not on CRAN, and the repository to use instead.
other_repositories <- c(
  rnaturalearthhires = "https://ropensci.r-universe.dev"
)

# Chapters in the book, skipping any that are commented out
find_chapters <- function(quarto_yml = "_quarto.yml") {
  pattern <- "^\\s*-\\s+[\"']?([^#\"']+\\.[RrQq]md)[\"']?\\s*(#.*)?$"
  lines <- grep(pattern, readLines(quarto_yml, warn = FALSE), value = TRUE)
  trimws(sub(pattern, "\\1", lines))
}

# The code blocks in a chapter, and any `pkg::function()` within a paragraph
find_code <- function(lines) {
  opens <- grepl("^\\s*```+\\s*(\\{[Rr][ ,}].*|[Rr])\\s*$", lines)
  closes <- grepl("^\\s*```+\\s*$", lines)
  blocks <- list()
  start <- NA
  for (i in seq_along(lines)) {
    if (is.na(start) && opens[i]) {
      start <- i
    } else if (!is.na(start) && closes[i]) {
      blocks[[length(blocks) + 1]] <- lines[seq_len(i - 1)][-seq_len(start)]
      lines[start:i] <- ""
      start <- NA
    }
  }
  inline <- unlist(regmatches(lines, gregexpr("`[A-Za-z][A-Za-z0-9.]*::[^`]+`", lines)))
  c(blocks, as.list(gsub("`", "", inline)))
}

# Packages used in one block of code
packages_in_code <- function(code, chapter) {
  parsed <- tryCatch(parse(text = code, keep.source = TRUE), error = function(e) NULL)
  if (is.null(parsed)) {
    message("Packages not checked in ", chapter, ", in code that is not valid R:\n  ",
            trimws(code[nzchar(trimws(code))][1]))
    return(character())
  }
  tokens <- utils::getParseData(parsed)
  tokens <- tokens[tokens$terminal & tokens$token != "COMMENT", ]
  calls <- which(tokens$token == "SYMBOL_FUNCTION_CALL")

  # the first argument of library(pkg) is a name or a string; the Namespace
  # functions must be given a string
  first_argument <- function(functions, types) {
    i <- calls[tokens$text[calls] %in% functions] + 2
    tokens$text[i[tokens$token[i] %in% types]]
  }
  packages <- c(
    first_argument(c("library", "require"), c("SYMBOL", "STR_CONST")),
    first_argument(c("requireNamespace", "loadNamespace"), "STR_CONST"),
    tokens$text[tokens$token == "SYMBOL_PACKAGE"],
    needed_by_function[names(needed_by_function) %in% tokens$text[calls]]
  )
  gsub("[\"']", "", packages)
}

# A table with one row for each package and the chapters that use it
find_packages <- function(chapters = find_chapters()) {
  used <- lapply(chapters, function(chapter) {
    code <- find_code(readLines(chapter, warn = FALSE, encoding = "UTF-8"))
    unique(unlist(lapply(code, packages_in_code, chapter = chapter)))
  })
  used <- data.frame(
    package = c(unlist(used), needed_by_quarto),
    chapter = c(rep(sub("\\.[^.]*$", "", basename(chapters)), lengths(used)),
                rep("quarto", length(needed_by_quarto)))
  )
  # packages such as grid and splines are part of R and can't be installed
  part_of_r <- rownames(installed.packages(priority = "base"))
  used <- used[!used$package %in% part_of_r, ]

  # method = "radix" sorts the same way on every computer
  packages <- sort(unique(used$package), method = "radix")
  repository <- unname(other_repositories[packages])
  data.frame(
    package = packages,
    repository = ifelse(is.na(repository), "CRAN", repository),
    used_in = vapply(packages, function(p) paste(used$chapter[used$package == p], collapse = " "), "")
  )
}

notes_packages <- find_packages()
write.csv(notes_packages, "packages.csv", row.names = FALSE, quote = FALSE)

not_installed <- setdiff(notes_packages$package, rownames(installed.packages()))
if (length(not_installed) > 0) {
  message("These packages are needed for the notes but are not installed: ",
          paste(not_installed, collapse = ", "),
          "\nTo install them, start R in this folder and run source(\"install-packages.R\")")
}
