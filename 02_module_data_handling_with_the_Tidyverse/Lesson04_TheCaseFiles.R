############################################################
# Lesson 04: The Case Files
# Module 2: Data Handling with the Tidyverse
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani
# Date: 19.9.2026

# Dataset: EC_teaching
# Urban Climate Flux Tower, Berlin, Germany, 2019
# 8,759 rows x 12 columns
###########################################################
############################################################
# 1. Learning Objectives
############################################################

# By the end of this lesson, you should be able to:
# - build a list with list() and inspect it with str()
# - access list elements with $ and [[ ]], and explain why
#   single-bracket [ ] behaves differently
# - label list elements using names()
# - split a data frame into a list of data frames using split()
# - run the same function on every element of a list using map()
# - pull a single value out of every element using map_dbl() /
#   map_int()
# - reassemble a list of data frames into one tibble using
#   bind_rows(.id = ...)
# - recognise when a list — not a data frame — is the right tool


############################################################
# 2. Setup — Recap from Lessons 01–02
############################################################

library(tidyverse)   # includes purrr — map(), map_dbl(), map_int()
library(lubridate)

df <- read_csv("EC_teaching.csv") |>
  rename(LE_filled = LE.filled)

# Quick recap
dim(df)
names(df)

# Clue already on file from Lesson 01/02:
# The single hottest hour of 2019 was 30 June, 14:00 — 37.8 C.


############################################################
# 3. list() — Meet R's Filing Cabinet
############################################################

# A vector (c()) can only hold ONE type of thing — all numbers,
# or all text. A data frame can only hold RECTANGLES — same
# number of rows in every column. A LIST has no such rule: it
# can hold anything, of any shape, all mixed together.

# Let's open a simple case notebook — not from the dataset yet,
# just to see how list() behaves.

case_notes <- list(
  investigator     = "Case Agent Berlin-01",
  year_investigated = 2019,
  hottest_day      = "2019-06-30",
  seasons_checked  = c("Winter", "Spring", "Summer", "Autumn")
)

# str() = "structure" — the single best command for understanding
# ANY object in R, not just lists. Use it constantly.
str(case_notes)



############################################################
# 4. $ and [[ ]] — Opening a Specific Folder
############################################################

# Two ways to pull ONE named element out, unwrapped:
case_notes$investigator
case_notes[["hottest_day"]]

# $ only works with a name you can type; [[ ]] also accepts a
# variable, which matters once names are stored in a variable:
field <- "hottest_day"
case_notes[[field]]     # works
# case_notes$field       # would NOT work — $ takes the name literally

# Now the classic beginner trap: single bracket [ ] vs double [[ ]]

single <- case_notes["hottest_day"]
double <- case_notes[["hottest_day"]]

class(single)   # "list"       — single bracket keeps it wrapped
class(double)   # "character"  — double bracket unwraps the contents

############################################################
# 5. names() — Labeling the Folders
############################################################

names(case_notes)

# names() also works as a way to RENAME:
names(case_notes)[2] <- "year"
names(case_notes)

# A list with no names still works — you just index it by
# position instead of by label:
unnamed <- list("Berlin", 52.5, TRUE)
unnamed[[1]]     # "Berlin" — position 1, no name needed


############################################################
# 6. split() — Building the Real Case-File System
############################################################

# Time to open the actual case files. We reuse the season
# label from Lesson 01, then split() the whole tibble into
# one smaller tibble PER season — automatically.

df <- df |>
  mutate(season = case_when(
    month(timestamp) %in% c(12, 1, 2) ~ "Winter",
    month(timestamp) %in% c(3, 4, 5)  ~ "Spring",
    month(timestamp) %in% c(6, 7, 8)  ~ "Summer",
    month(timestamp) %in% c(9, 10, 11) ~ "Autumn"
  ))

seasons_list <- split(df, df$season)

# split() hands back a LIST of data frames — one per unique
# value of the grouping column.
class(seasons_list)      # "list"
length(seasons_list)     # 4 — four folders
names(seasons_list)      # split() names them alphabetically:
                          # "Autumn" "Spring" "Summer" "Winter"

# Alphabetical isn't the order we think in — put the folders
# back in calendar order by indexing the list with a name vector:
seasons_list <- seasons_list[c("Winter", "Spring", "Summer", "Autumn")]
names(seasons_list)

# Peek inside one folder exactly like any tibble:
dim(seasons_list$Summer)
seasons_list[["Winter"]] |> dim()

# str() with max.level keeps the preview short for a list of
# big tibbles — otherwise it would print all 8,759 rows:
str(seasons_list, max.level = 1)

############################################################
# 7. map() — Running One Investigation on Every Folder
############################################################

# map(list, function) applies the SAME function to every
# element and hands back a new list, same length, same order.
# This replaces four hand-written copies of the same code.

# Step: find the single hottest hour in EACH season at once —
# no more copy-pasting slice_max() four times.

hottest_per_season <- map(seasons_list, ~ slice_max(.x, Ta, n = 1))

# The result is a LIST of four one-row tibbles:
str(hottest_per_season, max.level = 1)

# Open one folder to check it worked:
hottest_per_season$Summer |> select(timestamp, Ta, RH, ws)

############################################################
# 8. map_dbl() / map_int() — Pulling One Number Out of Every Folder
############################################################

# map() always returns a LIST, even for one number per element.
# When you know each result IS a single number, map_dbl() (or
# map_int() for whole numbers) skips the list and hands back a
# plain, named vector instead — much easier to read and plot.

max_temps <- map_dbl(seasons_list, ~ max(.x$Ta, na.rm = TRUE))
max_temps


hours_per_season <- map_int(seasons_list, nrow)
hours_per_season


############################################################
# 9. bind_rows(.id = ...) — Stapling the Folders Back Together
############################################################

# hottest_per_season is a list of four SEPARATE one-row tibbles.
# For a clean report, headquarters wants ONE table. bind_rows()
# stacks a list of data frames; .id = "season" adds the list's
# names as a brand-new column, so we don't lose track of which
# row came from which folder.

seasonal_report <- bind_rows(hottest_per_season, .id = "season") |>
  select(season, timestamp, Ta, RH, ws)

seasonal_report


############################################################
# 10. Saving the Case Files — A Practical Add-On
############################################################
# saveRDS() — save ONE R object, any shape at all (a vector, a
# data frame, or a whole LIST of tibbles), to a single .rds file:
saveRDS(seasons_list, "seasons_list.rds")

# readRDS() — load it back later, unchanged:
seasons_list <- readRDS("seasons_list.rds")


# What about SEVERAL related objects at once — say the case
# files AND the final report, saved together as one bundle?
# save() writes many named objects into one file:
save(seasons_list, hottest_per_season, seasonal_report,
     file = "heatwave_case_2019.RData")

# load() brings them ALL back, under their original names:
load("heatwave_case_2019.RData")
# seasons_list, hottest_per_season, and seasonal_report all
# reappear in the Environment, ready to use — no re-running
# the pipeline required.

# Tidyverse equivalents (same idea as read_csv() vs read.csv()
# in Lesson 01): readr's write_rds() / read_rds() do the same
# job as saveRDS() / readRDS(), just named tidyverse-style:
# write_rds(seasons_list, "seasons_list.rds")
# seasons_list <- read_rds("seasons_list.rds")

# Rule of thumb:
# - ONE object, including a whole list  -> saveRDS() / readRDS()
# - SEVERAL named objects together      -> save() / load()
# - Never save a list as .csv — a CSV is one rectangle; it
#   cannot represent four differently-sized tibbles at once.


############################################################
# 11. Case Closed — The Split/Map/Bind Pipeline
############################################################

# The whole case-file system in one readable block:

df |>
  split(df$season) |>                              # split()
  (\(x) x[c("Winter","Spring","Summer","Autumn")])() |>  # reorder
  map(~ slice_max(.x, Ta, n = 1)) |>                # map()
  bind_rows(.id = "season") |>                      # bind_rows()
  select(season, timestamp, Ta, RH, ws)

# Summary of the case:
# - Built one case file (list element) per season using split()
# - Ran the identical "find the hottest hour" query on all four
#   at once using map() — zero copy-pasted code
# - Pulled single numbers (max temp, hour count) straight out of
#   every folder using map_dbl() / map_int()
# - Reassembled the four separate findings into one tidy report
#   using bind_rows(.id = "season")
# - Confirmed: every season's peak heat hour was also dry and
#   calm — a pattern that held across all of 2019

############################################################
# End of Lesson 04
############################################################
