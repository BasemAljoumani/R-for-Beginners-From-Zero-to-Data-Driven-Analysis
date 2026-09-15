
############################################################
# Lesson 02: The Heatwave Detective
# Module 2: Data Handling with the Tidyverse
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani
# Date: 8.9.2026

# Dataset: EC_teaching
# Urban Climate Flux Tower, Berlin, Germany, 2019
# 8,759 rows x 12 columns
#
# ############################################################


############################################################
# THE MYSTERY
############################################################

# Berlin's Deutscher Wetterdienst recorded 2019 as one of the
# hottest summers on record. Somewhere in our 8,759 hours of
# data there is a heatwave hiding.
#
# Our job as data detectives:
#   1. Find it.
#   2. Measure how hot, how long, how calm.
#   3. Show how the urban surface (soil, plants, energy fluxes)
#      reacted to it.
#   4. Find the moment it broke.
#
# Every new function below is a "tool" we pick up to solve
# one part of this case.


############################################################
# 1. Learning Objectives
############################################################

# By the end of this lesson, you should be able to:
# - subset rows with a logical condition using filter()
# - test whether a value falls inside a range using between()
# - sort a dataset from highest/lowest using arrange()
# - pull out the most extreme rows using slice_max() / slice_min()
# - rename messy column names using rename()
# - create a simple two-outcome label using if_else()
# - apply the same summary function to many columns at once
#   using across()
# - compare a value to its previous row using lag()


############################################################
# 2. Setup — Recap from Lesson 01
############################################################

library(tidyverse)
library(lubridate)

df <- read_csv("EC_teaching.csv")

# Quick recap — six-command checklist from Lesson 01
dim(df)
names(df)


############################################################
# 3. rename() — Cleaning Up Column Names Before We Start
############################################################

# Notice the column "LE.filled" uses a dot — inconsistent with
# the rest of our snake_case names (ET_filled, soil_temp10cm).
# Dots in names can behave unexpectedly in some R functions.

names(df)  # spot the odd one out: LE.filled

df <- df |>
  rename(LE_filled = LE.filled)

names(df)
# LE.filled is now LE_filled — consistent naming going forward


############################################################
# 4. filter() — Narrowing Down the Suspects
############################################################

# filter() keeps only the ROWS that match a condition.
# (select() from Lesson 01 kept COLUMNS — don't mix them up.)

# Step 1: narrow the case to summer months only
summer <- df |>
  filter(month(timestamp) %in% c(6, 7, 8))

dim(summer)
# 2,208 rows — one quarter of the year, our summer suspect pool


############################################################
# 5. between() — Defining "Hot" With a Range
############################################################

# between(x, left, right) is a shortcut for: x >= left & x <= right
# Cleaner than writing two comparisons by hand.

# Step 2: how many summer hours were properly hot?
# Let's define "hot" as air temperature between 28 and 40 C.

hot_hours <- summer |>
  filter(between(Ta, 28, 40))

nrow(hot_hours)
nrow(hot_hours) / nrow(summer) * 100
# 232 hours were hot — about 10.5% of all summer hours


############################################################
# 6. arrange() + slice_max() / slice_min() — Finding the Extremes
############################################################

# arrange() sorts rows. Add desc() to sort from highest to lowest.
# slice_max(column, n) jumps straight to the top n rows —
# no need to arrange first, but seeing both is useful.

# Step 3: the single hottest hours of the whole year
df |>
  arrange(desc(Ta)) |>
  select(timestamp, Ta, RH, ws, Rin) |>
  slice(1:5)

# Same result, more direct:
df |>
  slice_max(Ta, n = 5) |>
  select(timestamp, Ta, RH, ws, Rin)

