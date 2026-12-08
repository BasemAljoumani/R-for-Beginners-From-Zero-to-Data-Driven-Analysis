############################################################
# Module 2 — Mini-Assessment: "The Rain Case"
# Module 2: Data Handling with the Tidyverse
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani
#
# Dataset: EC_teaching (Urban Climate Flux Tower, Berlin, 2019)
#
# Time:   45–60 minutes
# Points: 20 (Part A = 5, Part B = 15)
#
# Rules:
# - Write your code directly below each task.
# - Write short answers as comments (# ...).
# - Use the native pipe |> wherever possible.
# - Always ask yourself: does my result make PHYSICAL sense?
#
# Name: ______________________
############################################################


############################################################
# THE CASE
############################################################

# The heatwave case is closed. But headquarters has a new file:
# somewhere in 2019 Berlin was hit by an extreme rainstorm.
# Your job: find it, describe it, and build a monthly rain
# report — using only the tools from Lessons 01–04.


############################################################
# PART A — Quick Questions (5 points, 1 point each)
# Answer as a comment. One line is enough.
############################################################

# A1. What is the difference between filter() and select()?
# Answer:

# A2. case_notes is a list. What does class() return for
#     case_notes["hottest_day"]  and for  case_notes[["hottest_day"]] ?
# Answer:

# A3. When would you use if_else() instead of case_when()?
# Answer:

# A4. You have a LIST of 12 tibbles (one per month). Can you save it
#     with write_csv()? If not, which function would you use?
# Answer:

# A5. What does lag(Ta) return for the FIRST row of the dataset? Why?
# Answer:


############################################################
# PART B — The Investigation (15 points)
############################################################

library(tidyverse)
library(lubridate)


# ----------------------------------------------------------
# Task 1 — Open the case file (3 points)
# ----------------------------------------------------------
# a) Import EC_teaching.csv with read_csv() and store it as df.
# b) Rename LE.filled to LE_filled.
# c) Using across(), count the missing values in EVERY column.
#    Which column has missing values, and how many?

df <- read_csv('EC_teaching.csv')
df <- df |> 
  rename(LE_filled = LE.filled)
 df |> 
  summarise(across(everything(), ~ sum(is.na(.))))


# Answer (c):


# ----------------------------------------------------------
# Task 2 — Frost hours in winter (2 points)
# ----------------------------------------------------------
# a) Keep only winter hours (December, January, February).
# b) Using between(), count how many winter hours had
#    Ta between -5 and 0 degrees C.
# c) What percentage of all winter hours is that?

dfw <- df |> 
   mutate(season = case_when(
     month(timestamp) %in% c(12,1,2) ~"Winter"
   ))

dfwh <- dfw |> 
  mutate( cold = hour(timestamp) %in% between(Ta, -5,0)) 
sum(dfwh$cold) /sum(nrow(dfwh))*100
# Answer:


# ----------------------------------------------------------
# Task 3 — Find the storm (2 points)
# ----------------------------------------------------------
# a) Use slice_max() to find the 3 hours with the highest
#    precipitation (prec_mm). Show timestamp, prec_mm, Ta, RH, ws.
# b) Look at the date of the rainiest hour. Does it connect to
#    anything we found in the Heatwave Detective lessons?

df |> select(timestamp, prec_mm, Ta, RH, ws) |> 
  slice_max(prec_mm, n =3)


# Answer (b):


# ----------------------------------------------------------
# Task 4 — Day vs Night (3 points)
# ----------------------------------------------------------
# a) Use if_else() to create a column day_night:
#    "Day" when Rin > 0, otherwise "Night".
# b) Count the hours in each group.
# c) Using group_by() + summarise(across(...)), calculate the
#    mean of Ta, RH and ws for Day and Night (round to 2 digits).
# d) Physical check: is the result what you expect? Explain in
#    one sentence why RH is higher at night.




# Answer (d):


# ----------------------------------------------------------
# Task 5 — Who reacts faster: air or soil? (2 points)
# ----------------------------------------------------------
# a) Use lag() to calculate the hour-to-hour change of
#    Ta and of soil_temp10cm (two new columns).
# b) Calculate the MEAN ABSOLUTE hourly change of both.
#    Hint: mean(abs(...), na.rm = TRUE)
# c) Which one changes faster? Why does that make physical sense?




# Answer (c):


# ----------------------------------------------------------
# Task 6 — The monthly case files (3 points)
# ----------------------------------------------------------
# a) Use split() to split df into a list with ONE tibble per
#    month. Hint: split(df, month(df$timestamp))
# b) Use map_dbl() to calculate the TOTAL precipitation of
#    every month. Which month was the wettest, which the driest?
# c) Use map() + slice_max() to find the hottest hour of every
#    month, then bind_rows(.id = "month") to build ONE report
#    table with: month, timestamp, Ta, RH.




# Answer (b):


############################################################
# End of Mini-Assessment — Good luck, detectives!
############################################################
