############################################################
# Lesson 03: Case Closed — Rebuilding the Evidence
#            ("The Picture Is the Evidence" — Final Part)
# Module 3: Data Visualization with ggplot2
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani
# Date: 07.12.2026
#
# Dataset: EC_teaching
# Urban Climate Flux Tower, Berlin, Germany, 2019
# 8,759 rows x 12 columns
############################################################

############################################################
# 0. Lesson Plan (90 minutes)
############################################################

#  0–10  Setup + warm-up: spot the silent error
# 10–25  Global vs local aes(): one trend line or four?
# 25–35  A layer with its own data: highlight the hot days
# 35–55  Rebuild the trailer plot, layer by layer
# 55–62  labs() and ggsave()
# 62–80  Exercises
# 80–88  If time remains: a first look at facets
# 88–90  Summary


############################################################
# 1. Learning Objectives
############################################################

# By the end of this lesson, you should be able to:
# - check a new column with count() to catch silent errors
# - explain the difference between GLOBAL aes() (in ggplot())
#   and LOCAL aes() (in one geom)
# - give a single layer its own data with data = ...
# - build a multi-layer plot step by step, saved in an object
# - add titles and labels with labs()
# - save a plot to a file with ggsave()


############################################################
# 2. Setup — Recap from Lessons 01–02
############################################################

library(tidyverse)   # ggplot2, dplyr, readr ... (and lubridate in tidyverse 2.0+)
library(lubridate)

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


############################################################
# 3. Warm-up — Spot the Silent Error
############################################################

# This code runs WITHOUT any error or warning. But it is wrong.
# Can you see why?
#
#   season = case_when(
#     month(local) %in% c(3, 4, 5) ~ " Spring",   # <- ?
#     month(local) %in% c(6, 7, 8) ~ "Summer ",   # <- ?
#     ...
#   ),
#   season = factor(season,
#                   levels = c("Winter", "Spring", "Summer", "Autumn"))
#
# Answer: " Spring" has a space BEFORE, "Summer " a space AFTER.
# To R, " Spring" and "Spring" are different texts.
# factor() keeps only values that match a level EXACTLY —
# everything else silently becomes NA.
# Result: all spring and summer hours end up in an NA group.

# The habit that catches it: always check a new column
df |> count(season)

# Correct result: four seasons, and NO NA row.
# If you see NA here, compare the labels letter by letter.

# Tip: brackets make hidden spaces visible
unique(paste0("[", c(" Spring", "Summer ", "Autumn"), "]"))


############################################################
# 4. Global vs Local aes() — One Trend Line or Four?
############################################################

# We ended Lesson 02 with this plot:
ggplot(df, aes(x = Ta, y = RH, colour = season)) +
  geom_point(alpha = 0.1) +
  geom_smooth()

# We got FOUR trend lines — one per season. Why?
#
# aes() inside ggplot()  -> GLOBAL: EVERY layer uses it
# aes() inside geom_*()  -> LOCAL:  ONLY that layer uses it
#
# colour = season was GLOBAL, so geom_smooth() also split
# the data by season.

# What if we want coloured points, but ONE trend line for the
# whole year? Move colour into the points layer only:
ggplot(df, aes(x = Ta, y = RH)) +
  geom_point(aes(colour = season), alpha = 0.1) +
  geom_smooth(colour = "black")

# Now:
# - geom_point()  has colour = season  (LOCAL mapping)
# - geom_smooth() sees no season       -> one line for all data
# - colour = "black" is a SETTING      -> outside aes()

# Rule of thumb:
# - aes() that ALL layers share       -> in ggplot()
# - aes() that only ONE layer needs   -> in that geom
#
# Discuss: which version answers "is warm air drier?" best?
# Which version shows the differences between seasons?


############################################################
# 5. A Layer with Its Own Data — Highlight the Evidence
############################################################

# Each layer can use a DIFFERENT table with data = ...
# This is how we highlight a few special points on top of
# the full data.

# Step 1: prepare the evidence (Module 2 skill: filter)
hot_days <- daily |> filter(tmax > 30)
nrow(hot_days)   # 22 days crossed 30 °C in Berlin in 2019

# Step 2: the whole year in grey, the hot days in red on top
ggplot(daily, aes(x = date, y = tmax)) +
  geom_line(colour = "grey60") +                       # all 365 days
  geom_point(data = hot_days, colour = "red", size = 2)  # only 22 days

# The second layer uses hot_days instead of daily —
# but it still uses the GLOBAL aes(x = date, y = tmax).
#
# Grey for context, colour for the evidence: the eye goes
# straight to the red points.


############################################################
# 6. Case Closed — Rebuild the Trailer, Layer by Layer
############################################################

# Remember the "AFTER" plot from Lesson 01? You now know every
# piece of it. We save the plot in an object (p) and add one
# layer at a time — run each step and watch it grow.

# Colours used (name ~ hex code from Lesson 01):
#   "lightblue"   ~ "#9ecae1"  -> the band (daily min to max)
#   "dodgerblue4" ~ "#08519c"  -> the line (daily mean)
#   "grey50"                   -> the dashed 30 °C threshold
#   "firebrick3"  ~ "#d7301f"  -> the hot days (max > 30 °C)

# Layer 1: canvas + time on the x-axis (GLOBAL aes)
p <- ggplot(daily, aes(x = date))
p

# Layer 2: the daily range as a band
# A ribbon is a BAND: it needs ymin (floor) and ymax (ceiling)
p <- p + geom_ribbon(aes(ymin = tmin, ymax = tmax),
                     fill = "lightblue", alpha = 0.5)
p

# Layer 3: the daily mean as a line on top (LOCAL aes: y)
p <- p + geom_line(aes(y = tmean), colour = "dodgerblue4")
p

# Layer 4: a reference line at our heatwave threshold
p <- p + geom_hline(yintercept = 30, linetype = "dashed",
                    colour = "grey50")
p

# Layer 5: the evidence — hot days, with their OWN data
p <- p + geom_point(data = hot_days, aes(y = tmax),
                    colour = "firebrick3", size = 2)
p

# Layer 6: a clean theme
p <- p + theme_minimal(base_size = 12)
p

# Notice: x = date is GLOBAL (all layers share it), but each
# layer brings its own LOCAL y (ymin/ymax, tmean, tmax).

# Case question: how many separate heat spells do you see
# in 2019? In which months?
# (Answer: three — late June, late July, late August.)


############################################################
# 7. Labels and Saving — Making It Presentable
############################################################

# labs() sets the title, subtitle, axis titles and a caption
p <- p + labs(
  title    = "A year of air temperature in Berlin (2019)",
  subtitle = "Daily range (band), daily mean (line), hot days > 30 °C (red)",
  x        = NULL,                       # NULL removes the axis title
  y        = "Air temperature (°C)",
  caption  = "Data: EC flux tower Berlin-Roth"
)
p

# ggsave() writes the plot to a file — ready for a report,
# a thesis or a presentation
ggsave("berlin_temperature_2019.png", plot = p,
       width = 20, height = 12, units = "cm", dpi = 300)

list.files(pattern = "png")   # check: the file is there

# The file type follows the extension:
# .png (slides, web), .pdf (publications), .jpg, .svg ...

# CASE CLOSED: you have rebuilt the plot from the trailer.
# Same data as plot(df$timestamp, df$Ta) — but now the
# picture is the evidence.


############################################################
# 8. Exercises
############################################################

# ---- Exercise 1: Global or local? -------------------------
# Plot wind speed (ws, x) against air temperature (Ta, y)
# from the hourly data (df).
# a) Colour the points by season and add geom_smooth() so you
#    get ONE trend line PER SEASON.
# b) Change the code so the points are still coloured by
#    season, but there is only ONE black trend line.


# ---- Exercise 2: Highlight the evidence -------------------
# a) Make a table cold_days with all days where tmin < 0.
#    How many frost days did Berlin have in 2019?
# b) Plot tmin over the year as a grey line, and add the
#    frost days as blue points on top (their own data).
# c) Add a dashed horizontal line at 0 °C.


# ---- Exercise 3: The rain evidence ------------------------
# a) Plot the daily rain as columns (geom_col) in "steelblue".
# b) Add a second geom_col() layer that shows ONLY the days
#    with more than 10 mm, in "firebrick3".
#    Tip: use width = 1 in both layers so the bars match.
# c) Add a title, axis labels and a caption with labs().
# d) Save the plot as "rain_2019.png" with ggsave().


# ---- Challenge: Your own evidence plot --------------------
# Build a plot of SOIL temperature over the year:
# - first make a daily table with the daily mean of
#   soil_temp10cm (remember na.rm = TRUE)
# - draw the daily mean air temperature (tmean) as a grey line
# - draw the daily mean soil temperature on top in another
#   colour
# - add labs() with a title that states your finding
# Question: is the soil warmer or colder than the air in
# winter? And in summer?


############################################################
# 9. Summary
############################################################

# - Always check a new column with count(): a typo or an
#   extra space in a label is a SILENT error (NA, no warning)
# - aes() in ggplot()  = GLOBAL, shared by every layer
#   aes() in a geom    = LOCAL, only for that layer
# - A layer can use its own data: geom_point(data = hot_days)
#   -> grey for context, colour for the evidence
# - Build complex plots step by step in an object:
#   p <- p + layer
# - labs() for titles and labels, ggsave() to save
#
# "The Picture Is the Evidence" — case closed.

# Next lesson (Lesson 04):
# - facets: one panel per group with facet_wrap()
# - colours and themes: from "default" to "publication-ready"
# - customising axes, legends and scales

############################################################
# End of Lesson 03
############################################################
