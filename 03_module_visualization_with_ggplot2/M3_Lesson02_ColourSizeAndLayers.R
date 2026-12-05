############################################################
# Lesson 02: Colour, Size and Layers
#            ("The Picture Is the Evidence" — Part 2)
# Module 3: Data Visualization with ggplot2
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani
# Date: 30-11-2206
#
# Dataset: EC_teaching
# Urban Climate Flux Tower, Berlin, Germany, 2019
# 8,759 rows x 12 columns
############################################################

############################################################
# 1. Learning Objectives
############################################################

# By the end of this lesson, you should be able to:
# - change the geometry of a plot and choose the geom that
#   fits the question (line, point, area, columns)
# - combine |> (to prepare data) and + (to build a plot)
# - map a column to colour and to size inside aes()
# - set ONE fixed colour outside aes()
# - add a second layer (a trend line) with geom_smooth()


############################################################
# 2. Setup — Recap from Lessons 01–02
############################################################

library(tidyverse)   # ggplot2, dplyr, readr ... (and lubridate in tidyverse 2.0+)
library(lubridate)

# Check that EC_teaching.csv is in your working directory:
list.files()

df <- read_csv("EC_teaching.csv") |>
  rename(LE_filled = LE.filled)

df <- df |>
  mutate(local  = with_tz(timestamp, tzone = "Europe/Berlin"),
         date   = as_date(local),
         hour   = hour(local),
         season = case_when(
           month(local) %in% c(12, 1, 2)  ~ "Winter",
           month(local) %in% c(3, 4, 5)   ~ "Spring",
           month(local) %in% c(6, 7, 8)   ~ "Summer",
           month(local) %in% c(9, 10, 11) ~ "Autumn"
         ),
         season = factor(season,
                         levels = c("Winter", "Spring", "Summer", "Autumn")))

daily <- df |>
  group_by(date) |>
  summarise(tmin  = min(Ta,      na.rm = TRUE),
            tmean = mean(Ta,     na.rm = TRUE),
            tmax  = max(Ta,      na.rm = TRUE),
            rain  = sum(prec_mm, na.rm = TRUE))

dim(daily)     # 365 days x 5 columns
names(daily)   # date, tmin, tmean, tmax, rain

# Recap — every ggplot has three ingredients:
#   DATA        -> which table?               ggplot(daily)
#   AESTHETICS  -> which column goes where?   aes(x = ..., y = ...)
#   GEOMETRY    -> what shape draws the data? geom_line(), geom_point() ...

ggplot(data = daily, aes(x = date, y = tmean)) +
  geom_line()


############################################################
# 3. Same Data, Different Geometry
############################################################

# Only the geom changes — the data and aes() stay the same.

# Points: one dot per day
ggplot(data = daily, aes(x = date, y = tmean)) +
  geom_point()

# Area: the line, filled down to zero
ggplot(data = daily, aes(x = date, y = tmean)) +
  geom_area()

# Question: which one shows the seasonal cycle best? Why?
# Note: geom_area() fills down to 0 — on cold days below 0 °C
# the area goes under the axis. An area works best for values
# that are always positive (amounts, counts).

# ---- Rain: line or columns? -------------------------------

ggplot(data = daily, aes(x = date, y = rain)) +
  geom_line()

ggplot(data = daily, aes(x = date, y = rain)) +
  geom_col()

# With geom_col() each day is its own bar: the HEIGHT of the
# bar is the rain of that day. The rainiest day jumps out.

# Let the data confirm what the eye sees:
daily |> slice_max(rain, n = 1)
# 12 June 2019 — 50.6 mm in one day (a summer storm)

# Lesson: choose the geom that fits the QUESTION.
# - continuous change over time (temperature) -> geom_line()
# - amounts per day (rain)                    -> geom_col()


############################################################
# 4. |> and + Together
############################################################

# Rule:  |>  PREPARES the data   (dplyr: filter, mutate, ...)
#        +   BUILDS the plot     (ggplot2 layers)

# Spring only (March, April, May), then plot:
daily |>
  filter(month(date) %in% 3:5) |>        # |> prepares: spring only
  ggplot(aes(x = date, y = tmax)) +      # + builds the plot
  geom_line()

# Notice: when we pipe into ggplot(), we do NOT write
# data = daily — the pipe passes the data in for us.

# ---- Classic trap: |> instead of + -----------------------
# ggplot(daily, aes(x = date, y = tmean)) |>
#   geom_line()
# -> Error: ... Did you use %>% or |> instead of +?
#
# ---- Classic trap: + at the START of a line --------------
# ggplot(daily, aes(x = date, y = tmean))
# + geom_line()          # <- R thinks the plot ended above
#
# The + always goes at the END of a line.


############################################################
# 5. Colour - Adding a Third Variable
############################################################

# An aesthetic is ANY visual property: x, y, colour, size ...
# MAPPING means: let a COLUMN control that property.

# 5.1 colour with a NUMBER -> a continuous colour gradient
# Hourly data: temperature vs. relative humidity, coloured by hour
ggplot(df, aes(x = Ta, y = RH, colour = hour)) +
  geom_point(alpha = 0.3)

# alpha = transparency (0 = invisible, 1 = solid).
# With 8,759 points, transparency shows where points pile up.

# Read it:
# - hot hours are dry hours (top-left to bottom-right)
# - the hottest, driest points are in the lighter blues:
#   they happen in the afternoon (mostly 13:00–17:00)
# - early-morning hours (dark blue) are cooler and more humid

# 5.2 Setting ONE fixed colour -> OUTSIDE aes()
ggplot(daily, aes(x = date, y = tmean)) +
  geom_line(colour = "blue")

# Rule: "Does a COLUMN decide the colour?"
#   yes -> inside aes()    aes(colour = hour)
#   no  -> outside aes()   geom_line(colour = "blue")
#
# Try the WRONG way and see what happens:
# ggplot(daily, aes(x = date, y = tmean, colour = "blue")) +
#   geom_line()
# -> the line is NOT blue, and the legend says "blue".
#    ggplot treats "blue" as data (a column full of the word
#    "blue") and gives it its default colour.


############################################################
# 6. Size - Rain as Bubble Size
############################################################

ggplot(daily, aes(x = date, y = tmean, size = rain)) +
  geom_point(alpha = 0.2)

# Three variables in one 2-D plot:
#   x    = date
#   y    = mean temperature
#   size = daily rain
#
# Read it:
# - the arc: cold winter -> warm summer -> cold winter
# - most points are tiny: most days had little or no rain
# - winter/autumn: many medium points (frequent, light rain)
# - summer: few rainy days, but some huge points (storms)
#
# Limits of size:
# - the eye compares SIZES badly (20 mm or 30 mm?)
# - big points hide their neighbours
# For exact amounts, geom_col() (Section 3) is clearer.
# Position (x, y) is the most precise aesthetic;
# size and colour are for extra information.


############################################################
# 7. Layers - Points + a Trend Line
############################################################

# Every + adds a new LAYER on top of the previous one,
# like transparent sheets stacked on a table.

ggplot(df, aes(x = Ta, y = RH, colour = season)) +
  geom_point(alpha = 0.1) +
  geom_smooth()

# Two layers:
#   geom_point()  -> every hour as a dot, coloured by season
#   geom_smooth() -> a trend line through the dots
#
# Because colour = season is written inside ggplot(aes(...)),
# BOTH layers use it: we get one trend line PER SEASON.
#
# geom_smooth() prints a message such as
#   `geom_smooth()` using method = 'gam' ...
# That is information, not an error.
#
# Read it: in every season, warmer hours are drier hours —
# but the four lines do not sit at the same level.
# Question: at the same temperature (say 10 °C), which season
# is the most humid? (Look at autumn.)


############################################################
# 8. Exercises
############################################################

# ---- Exercise 1: Choose the geom --------------------------
# a) Plot daily MINIMUM temperature (tmin) over the year
#    with geom_line().
# b) Try geom_point() and geom_area().
#    Which one would you put in a report? Why?


# ---- Exercise 2: |> and + ---------------------------------
# a) Keep only the summer months (June, July, August) with
#    filter(), then plot the daily rain with geom_col().
# b) Which summer day had the most rain? Check with
#    slice_max().


# ---- Exercise 3: Mapping or setting? ----------------------
# a) Plot tmax over the year as points, and make ALL points
#    "darkgreen". Inside or outside aes()?
# b) Now colour the points by rain instead:
#    aes(colour = rain). What changed in the legend?


# ---- Exercise 4: Colour by a third variable ---------------
# Using the hourly data (df), plot incoming solar radiation
# (Rin, x) against air temperature (Ta, y).
# a) Use alpha = 0.2 to handle the many points.
# b) Colour the points by season.
# c) Why is the same sunshine (e.g. 400 W/m2) warmer in
#    summer than in spring?


# ---- Challenge: Wind and heat -----------------------------
# Plot wind speed (ws, x) against air temperature (Ta, y)
# for every hour, coloured by season, and add a trend line
# with geom_smooth().
# - Is the hottest weather windy or calm?
# - Does that match the "heat and calm travel together"
#   clue from Module 2?


############################################################
# 9. Summary
############################################################

# - The same data can be drawn with different geoms:
#   geom_line(), geom_point(), geom_area(), geom_col()
#   -> choose the geom that fits the question
# - |> prepares the data, + builds the plot
#   (and + goes at the END of a line)
# - Inside aes()  = MAPPING: a column decides
#   (colour = hour, size = rain)
# - Outside aes() = SETTING: one fixed value
#   (colour = "blue", alpha = 0.2)
# - Position is precise; size and colour add extra information
# - Each + adds a layer: geom_point() + geom_smooth()

# Next lesson (Lesson 04):
# - global vs local aes(): one trend line or one per season?
# - giving a layer its own data (highlight the hot days)
# - rebuild the trailer plot, layer by layer
# - labs() for titles, ggsave() to save your plot

############################################################
# End of Lesson 02
############################################################
