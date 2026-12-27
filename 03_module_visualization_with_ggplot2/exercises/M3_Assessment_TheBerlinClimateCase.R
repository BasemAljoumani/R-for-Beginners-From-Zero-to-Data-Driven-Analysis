############################################################
# Module 3 — Mini-Assessment: The Berlin Climate Case
# Module 3: Data Visualization with ggplot2
# Course: R for Beginners — From Zero to Data-Driven Analysis
# Dr. Basem Aljoumani 
#
# Dataset: EC_teaching
# Urban Climate Flux Tower, Berlin, Germany, 2019
# 8,759 rows x 12 columns
############################################################

############################################################
# READ THIS FIRST
############################################################

# The case:
# A city office in Berlin asks you to describe the climate of
# 2019 with clear, honest plots. You have the data from our
# flux tower. Your plots are the evidence.
#
# The assessment has TWO parts:
#
#   PART A — Lessons 01–03   (75 points)
#            You can start NOW.
#
#   PART B — Lesson 04       (25 points)
#            Solve it AFTER Lesson 04.
#
# How to submit:
# 1. Write your code in THIS file, under each task.
# 2. Answer the questions as comments (# ...) in your own words.
# 3. Rename the file:  M3_Assessment_FirstName_LastName.R
# 4. Send the R file AND the two PNG files you saved:
#      summer_heat_2019.png        (Part A, Task A5)
#      humidity_by_season.png      (Part B, Task B1)
#
# Deadline (Part A + Part B together): [DD.MM.2027]
#
# Rules:
# - Your script must run from the TOP to the BOTTOM without
#   errors (test it: Ctrl + Shift + Enter in RStudio).
# - Use only what we learned in Modules 1–3.
# - You may use your lesson files and notes.
# - Work on your own — but you may ask questions in our group
#   about error messages.
#
# Total: 100 points. A certificate requires at least 60 points.


############################################################
# PART A — Lessons 01–03 (75 points)
############################################################

# ==========================================================
# Task A1: Prepare the evidence (10 points)
# ==========================================================
# a) Load the tidyverse and read "EC_teaching.csv" into df.
# b) Add the columns local (Berlin time), date, hour and
#    season (Winter, Spring, Summer, Autumn — as a factor in
#    this order). Use the same code as in our lessons.
# c) Check the season column with count().
#    Question: how many hours does each season have? Is there
#    any NA?
# d) Make a table called daily with ONE row per day and these
#    columns:
#      tmin  = daily minimum of Ta
#      tmean = daily mean of Ta
#      tmax  = daily maximum of Ta
#      rain  = daily sum of prec_mm
#      rh    = daily mean of RH
#    (remember na.rm = TRUE)
#    Question: how many rows does daily have? Why?

# Your code:



# Your answers:
# c)
# d)


# ==========================================================
# Task A2: Choose the right geom (15 points)
# ==========================================================
# a) Plot the daily mean temperature (tmean) over the year.
#    Choose a fitting geom.
# b) Plot the daily rain over the year. Choose a fitting geom.
# c) How many days in 2019 had rain (rain > 0.1 mm)?
#    Use filter() and nrow().
# d) Question: why did you choose a different geom for rain
#    than for temperature? (1–2 sentences)

# Your code:



# Your answers:
# c)
# d)


# ==========================================================
# Task A3: Mapping or setting? (15 points)
# ==========================================================
# Use the HOURLY data (df).
# a) Plot air temperature (Ta, x) against relative humidity
#    (RH, y) as points. Use alpha so overlapping points are
#    visible.
# b) Colour the points by season.
# c) Now make a second version where ALL points have the same
#    colour "darkorange".
# d) Question: in b) and c), where did you write colour —
#    inside or outside aes()? Explain the difference in your
#    own words. (2–3 sentences)
# e) Question: what does the plot tell you about the link
#    between temperature and humidity? (1 sentence)

# Your code:



# Your answers:
# d)
# e)


# ==========================================================
# Task A4: Highlight the evidence — tropical nights (20 points)
# ==========================================================
# In climate science, a "tropical night" is a night when the
# temperature does not fall below 20 °C. We use the daily
# minimum: a day with tmin >= 20 counts as a tropical night.
#
# a) Make a table called tropical_nights with all days where
#    tmin >= 20.
#    Question: how many tropical nights did Berlin have in 2019?
# b) Plot tmin over the whole year as a grey line.
# c) Add a dashed horizontal line at 20 °C.
# d) Add the tropical nights as red points on top
#    (a layer with its OWN data).
# e) Question: in which months did the tropical nights happen?

# Your code:



# Your answers:
# a)
# e)


# ==========================================================
# Task A5: Your evidence figure — summer heat (15 points)
# ==========================================================
# a) Keep only the summer months (June, July, August) of the
#    daily table, using |> and filter().
# b) Plot the daily maximum temperature (tmax) of the summer
#    as a line.
# c) Add the hot days (tmax > 30) as points in another colour,
#    as a layer with its own data.
# d) Add labs(): a title that STATES your finding, axis titles
#    with units, and a caption with the data source.
# e) Use theme_minimal().
# f) Save the plot with ggsave() as "summer_heat_2019.png".
# Questions:
# g) How many hot days (tmax > 30) were there in summer 2019?
# h) Which was the hottest day, and how hot was it?
#    (Tip: slice_max())

# Your code:



# Your answers:
# g)
# h)


############################################################
# PART B — Lesson 04 (25 points)
# Solve this part AFTER Lesson 04.
############################################################

# ==========================================================
# Task B1: Compare the seasons — boxplot (15 points)
# ==========================================================
# Use the HOURLY data (df).
# a) Make a boxplot of relative humidity (RH) by season.
# b) Fill the boxes with these colours:
#      season_colours <- c(Winter = "steelblue",
#                          Spring = "seagreen",
#                          Summer = "firebrick3",
#                          Autumn = "darkorange")
# c) Add labs() with a title that states your finding, axis
#    titles with units, and a caption.
# d) Use theme_classic() and hide the legend.
# e) Save it with ggsave() as "humidity_by_season.png".
# Questions:
# f) Which season has the LOWEST median humidity?
#    Which has the HIGHEST? (Check with group_by() + summarise()
#    and median().)
# g) What do the points above and below the boxes mean?

# Your code:



# Your answers:
# f)
# g)


# ==========================================================
# Task B2: One panel per season — histogram (10 points)
# ==========================================================
# a) Make a histogram of hourly relative humidity (RH).
#    Choose binwidth = 5.
# b) Split it into one panel per season with facet_wrap(),
#    with the panels on top of each other (ncol = 1).
# c) Question: in which season are very humid hours (above
#    90 %) most common? In which season do dry hours (below
#    50 %) appear most often?

# Your code:



# Your answers:
# c)


############################################################
# Final check before you submit
############################################################
# [ ] My script runs from top to bottom without errors
# [ ] All questions are answered as comments
# [ ] summer_heat_2019.png and humidity_by_season.png are saved
# [ ] The file is renamed: M3_Assessment_FirstName_LastName.R
#
# Good luck — and remember: the picture is the evidence!
############################################################
