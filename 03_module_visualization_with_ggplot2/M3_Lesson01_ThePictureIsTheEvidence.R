############################################################
# Lesson 01: The Picture Is the Evidence
# Module 3: Data Visualization with ggplot2
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani
# Date: 24.11.2026
#
# Dataset: EC_teaching
# Urban Climate Flux Tower, Berlin, Germany, 2019
# 8,759 rows x 12 columns
############################################################

############################################################
# 1. Learning Objectives
############################################################

# By the end of this lesson, you should be able to:
# - explain why we visualize data, and not only summarise it
# - prepare a daily summary table for plotting (Module 2 recap)
# - name the three ingredients of every ggplot:
#   DATA, AESTHETICS (aes) and GEOMETRY (geom)
# - build your first ggplot step by step:
#   ggplot() -> + aes() -> + geom_line()


############################################################
# 2. Why Visualize? — Florence Nightingale (1820–1910)
############################################################

# Before writing any code, remember the story from our slides:
#
# - Florence Nightingale was chief nurse for the British army
#   in the Crimean War (1854–1856).
# - She found that most soldiers in her hospital died from
#   PREVENTABLE DISEASES caused by poor sanitation —
#   not from battle wounds.
# - After her reforms, the death rate at her hospital fell
#   from 42.7% to 2.2%
#   (David S. Moore, The Basic Practice of Statistics, p. 8).
# - Her chief weapon was DATA, drawn as graphs that even
#   generals and members of Parliament could understand.
#
# Lesson: a good plot does not only show data —
#         it can change decisions.
#
# Her famous "rose" diagram can be rebuilt in R with ggplot2
# and her original data (package HistData). By the end of this
# module, you will be able to build it yourself.


############################################################
# 3. Setup — Recap from Module 2
############################################################

library(tidyverse)   # ggplot2, dplyr, readr ... (and lubridate in tidyverse 2.0+)
library(lubridate)   # safe to load explicitly for with_tz(), hour(), ...

# Check that EC_teaching.csv is in your working directory:
list.files()

df <- read_csv("EC_teaching.csv") |>
  rename(LE_filled = LE.filled)

# Module 2 skills, all in one pipe:
# - with_tz()   -> convert UTC to Berlin local time
# - as_date()   -> keep only the day
# - hour()      -> keep only the hour
# - case_when() -> season labels
# - factor()    -> seasons in calendar order, not alphabetical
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

# Module 2 skills: group_by() + summarise()
# From 8,759 HOURS to 365 DAYS:
# daily minimum, mean and maximum temperature, and daily rain
daily <- df |>
  group_by(date) |>
  summarise(tmin  = min(Ta,       na.rm = TRUE),
            tmean = mean(Ta,      na.rm = TRUE),
            tmax  = max(Ta,       na.rm = TRUE),
            rain  = sum(prec_mm,  na.rm = TRUE))

dim(daily)   # 365 rows (days) x 5 columns
head(daily)


############################################################
# 4. The Trailer — Where Module 3 Will Take You
############################################################

# ---- BEFORE: what Module 1 gave us -----------------------

plot(df$timestamp, df$Ta)

# Questions:
# - Where is the heatwave you hunted in Module 2?
# - What was the hottest day of 2019?
# 8,759 points — but the picture answers nothing.

# ---- AFTER: same data, telling a story -------------------
# Do NOT try to read this code yet — just run it.
# In the coming lessons you will build it yourself,
# layer by layer.
# Colours used in this plot (hex code = colour):
#   "#9ecae1" = light blue  -> the band (daily min to max)
#   "#08519c" = dark blue   -> the line (daily mean)
#   "grey50"  = medium grey -> the dashed 30 °C threshold
#   "#d7301f" = red         -> the hot days (max > 30 °C)

ggplot(daily, aes(x = date)) +
  geom_ribbon(aes(ymin = tmin, ymax = tmax),
              fill = "#9ecae1", alpha = 0.5) +            # daily range (band)
  geom_line(aes(y = tmean), colour = "#08519c") +          # daily mean (line)
  geom_hline(yintercept = 30, linetype = "dashed",
             colour = "grey50") +                          # heat threshold
  geom_point(data = filter(daily, tmax > 30), aes(y = tmax),
             colour = "#d7301f", size = 2) +               # hot days
  labs(title    = "A year of air temperature in Berlin (2019)",
       subtitle = "Daily range (band), daily mean (line), hot days > 30 °C (red)",
       x = NULL, y = "Air temperature (°C)") +
  theme_minimal(base_size = 12)

# The data did not change. Only the PICTURE changed.
# A good plot is evidence: it shows the answer at one glance.

# Two questions from class:
#
# Q1: Why aes(ymin = tmin, ymax = tmax) and not aes(x = , y = )?
#     A line needs ONE value per day (y). A ribbon is a BAND:
#     it needs TWO values per day — where it starts (ymin)
#     and where it ends (ymax). x is already given once in
#     ggplot(daily, aes(x = date)), so every layer uses it.
#     Look it up: ?geom_ribbon -> section "Aesthetics"
#     (required aesthetics are shown in bold).
#
# Q2: Can we write colour names instead of codes like "#d7301f"?
#     Yes. R knows 657 colour names, for example:
#       "#d7301f" ~ "firebrick3"   "#9ecae1" ~ "lightblue"
#       "#08519c" ~ "dodgerblue4"
#     colors()                            # all names
#     colors()[grep("blue", colors())]    # only the blues
#     Hex codes are exact — we will use them in the lesson on
#     colours and themes.


############################################################
# 5. The Grammar of Graphics — Every Plot Has a Recipe
############################################################

# "gg" in ggplot2 = Grammar of Graphics.
# Every ggplot is built from the same three ingredients:
#
#   DATA        -> which table?               ggplot(daily)
#   AESTHETICS  -> which column goes where?   aes(x = ..., y = ...)
#   GEOMETRY    -> what shape draws the data? geom_line(), geom_point() ...
#
# The template we will use for the rest of the module:
#
#   ggplot(data = <DATA>, aes(<MAPPINGS>)) +
#     <GEOM_FUNCTION>()

# Let's build it one ingredient at a time and watch what happens.

# Step 1: DATA only -> an empty canvas
ggplot(data = daily)

# Step 2: + AESTHETICS -> the axes appear, but nothing is drawn
ggplot(data = daily, aes(x = date, y = tmean))

# Step 3: + GEOMETRY -> now we see the data
ggplot(data = daily, aes(x = date, y = tmean)) +
  geom_line()

# Notice:
# - ggplot() alone knows the data, but not what to draw
# - aes() tells ggplot WHICH COLUMN goes on WHICH AXIS
# - geom_line() tells ggplot HOW to draw it
# - the + adds a new layer to the plot


############################################################
# 6. Practice at Home
############################################################

# ---- Exercise 1 -------------------------------------------
# Build the plot again in three steps (canvas, axes, line),
# but this time for the daily MAXIMUM temperature (tmax).


# ---- Exercise 2 -------------------------------------------
# Same data, same aes(), different geometry.
# Replace geom_line() with:
#   a) geom_point()
#   b) geom_area()
# Which one shows the seasonal cycle best? Why?


# ---- Exercise 3 -------------------------------------------
# Plot the daily rain (rain) over the year with geom_line().
# Then try geom_col() instead.
# Which picture makes it easier to find the rainiest day?


############################################################
# 7. Summary
############################################################

# - Florence Nightingale showed that a good plot can change
#   decisions — and save lives
# - We prepared the data with Module 2 skills:
#   mutate(), with_tz(), case_when(), group_by(), summarise()
# - plot() gives a quick look; ggplot2 tells a story
# - Every ggplot has three ingredients:
#     DATA + AESTHETICS + GEOMETRY
#     ggplot(daily, aes(x = date, y = tmean)) + geom_line()

# Next lesson (Lesson 02):
# - the + is not |> (a classic beginner trap)
# - aesthetic mapping: colour, size, alpha
# - mapping vs setting: colour inside or outside aes()?
# - layers: points + trend lines, global vs local aes()
# - rebuild the trailer plot, layer by layer
# - labs() and ggsave()

############################################################
# End of Lesson 01
############################################################
