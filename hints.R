# helpful hints

# To preview quarto document from terminal

## quarto preview

# to compile and make available using github pages

## quarto publish gh-pages

# to find all the packages needed and update packages.csv (quarto does this before each render)
## source("find-packages.R")

# to install any that are missing
## source("install-packages.R")

## ggheatmap not available in R 4.5

## count words

# extract_non_chunks("lessons/101-introduction.Rmd") |> paste(collapse= " ") |> text_stats_chr()

library(tidyverse)

# devtools::install_github("benmarwick/wordcountaddin", type = "source", dependencies = TRUE)
library(wordcountaddin)

getWordCount <- function(directory = "lessons") {
  fl_qmd <- list.files(here::here(directory), ".Rmd", full.names=TRUE)
  map_dfr(fl_qmd, function(fn) {
       extract_non_chunks(fn) |> paste(collapse= " ") |> 
       text_stats_fn_() |> as_tibble() |>
       mutate(source = fn)
  })
}
# getWordCount() |> summarize(sumwords = sum(n_words_korp))
# 49916 words (korp) as at 2022-09-03
# 57477 words as at 2026-01-02

