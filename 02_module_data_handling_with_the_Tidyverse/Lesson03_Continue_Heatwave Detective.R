
############################################################
# Lesson 03: continue on The Heatwave Detective
# Module 2: Data Handling with the Tidyverse
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani
# Date: 8.9.2026


############################################################
# 1. Setup — Recap from Lesson 01
############################################################

library(tidyverse)
library(lubridate)

df <- read_csv("EC_teaching.csv")

# Quick recap — six-command checklist from Lesson 01
dim(df)
names(df)


############################################################
# 2. rename() — Cleaning Up Column Names Before We Start
############################################################

names(df)  # spot the odd one out: LE.filled

df <- df |>
  rename(LE_filled = LE.filled)

names(df)
# LE.filled is now LE_filled — consistent naming going forward


############################################################
# 3. filter() — Narrowing Down the Suspects
############################################################

summer <- df |>
  filter(month(timestamp) %in% c(6, 7, 8))

dim(summer)
# 2,208 rows — one quarter of the year, our summer suspect pool


hot_hours <- summer |>
  filter(between(Ta, 28, 40))

nrow(hot_hours)
nrow(hot_hours) / nrow(summer) * 100
# 232 hours were hot — about 10.5% of all summer hours


############################################################
# 4. arrange() + slice_max() / slice_min() — Finding the Extremes
############################################################

df |>
  arrange(desc(Ta)) |>
  select(timestamp, Ta, RH, ws, Rin) |>
  slice(1:5)

# Same result, more direct:
df |>
  slice_max(Ta, n = 5) |>
  select(timestamp, Ta, RH, ws, Rin)



summer |>
  slice_min(ws, n = 5) |>
  select(timestamp, ws, Ta)
summer |>
  slice_min(ws, n = 5, with_ties = FALSE) |>
  select(timestamp, ws, Ta)
# Calm days (ws = 0.5 m/s, the sensor's minimum reading) occur
# scattered through summer — heat and calm often travel together,
# because still air lets the surface heat up undisturbed.


############################################################
# 5. if_else() — A Simple Two-Outcome Label
############################################################

# case_when() (Lesson 01 preview) handles MANY outcomes.
# if_else(condition, value_if_true, value_if_false) is the
# simpler tool when there are only TWO outcomes.

# Step 5: label every hour of the year as "Hot" or "Normal"
df <- df |>
  mutate(heat_flag = if_else(Ta > 28, "Hot", "Normal"))

df |> count(heat_flag)

# Expected output:
#   heat_flag     n
#   Hot         235
#   Normal     8524
#
# Only 2.7% of the entire year crosses our heatwave threshold —
# rare events, which is exactly why they're worth investigating.


############################################################
# 6. across() — Summarising Many Columns in One Line
############################################################

# across() lets summarise() (or mutate()) apply the SAME
# function to SEVERAL columns at once, instead of writing
# mean(x), mean(y), mean(z) by hand.

# Step 6: how did the urban surface behave during Hot vs
# Normal hours? Compare four variables at once.

df |>
  group_by(heat_flag) |>
  summarise(across(c(ET_filled, LE_filled, soil_temp10cm, RH),
                   ~round(mean(.x, na.rm = TRUE), 2)))


############################################################
# 7. lag() — Catching the Moment the Heatwave Broke
############################################################

# lag(x) shifts a column down by one row, so you can compare
# "this hour" to "the previous hour" — essential for spotting
# sudden jumps in a time series.

# Step 7: calculate the hour-to-hour temperature change
df <- df |>
  mutate(
    Ta_previous_hour = lag(Ta),
    Ta_change         = Ta - Ta_previous_hour
  )

# The three sharpest temperature DROPS all year:
df |>
  arrange(Ta_change) |>
  select(timestamp, Ta, Ta_previous_hour, Ta_change) |>
  slice(1:3)


############################################################
# 8. Case Closed — Putting It All Together
############################################################

# The full investigation in one pipeline:

df |>
  filter(between(month(timestamp), 6, 8)) |>          # filter()
  mutate(heat_flag = if_else(Ta > 28, "Hot", "Normal")) |>  # if_else()
  group_by(heat_flag) |>
  summarise(
    hours       = n(),
    across(c(ET_filled, LE_filled, soil_temp10cm),      # across()
           ~round(mean(.x, na.rm = TRUE), 2))
  ) |>
  arrange(desc(hours))                                  # arrange()


############################################################
# End of Lesson 03
############################################################
