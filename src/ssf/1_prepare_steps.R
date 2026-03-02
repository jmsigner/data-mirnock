# Purpose: Prepare data for SSF
# Author: Johannes Signer (add yourself)
# Last updated: 2026-02-28

library(amt)
library(terra)
library(tidyverse)

# Loading data 

## Load GPS data 

dat <- read_csv("data/gps/gps.csv")
head(dat)

## Load environmental data
ele <- rast("data/env/elevation.tif")
esa <- rast("data/env/esa_worldmap.tif")

# Create derived quantities from elevation (slope, aspect and terrain ruggedness index)
ter <- terrain(ele, v = c("slope", "TRI", "aspect"))
ter

# And we want the distance to the next urban area
unique(esa)

# Landcover clases: https://collections.sentinel-hub.com/worldcover/readme.html
#  10: Tree cover
#  20: Shrubland
#  30: Grassland
#  40: Cropland
#  50: Built up
#  60: Bare, sparse vegetation
#  70: Snow and ice
#  80: permanent water
#  90: Wetland
# 100: Moss and lichen

# We are interested in class 50
built_up <- terra::subst(esa == 50, FALSE, NA)
dist_built_up <- distance(built_up)
names(dist_built_up) <- "dist_built_up"

# And distance to forest
forest <- terra::subst(esa == 10, FALSE, NA)
dist_forest <- distance(forest)
names(dist_forest) <- "dist_forest"
plot(dist_forest)

# Prepare data for an iSSF. We have to take the following steps:

# 1) Create a track
trk <- make_track(dat, x_, y_, t_, id = id, sex = sex, crs = 3035)

# 2) Resample data
summarize_sampling_rate_many(trk, "id", time_unit = "min")

# Lets resample to 200 min with a tolerance of 10 min, but before doing this, 
# we have to nest the data set, so we can work on each individual.

steps <- trk |> nest(data = -c(id, sex)) |> 
  mutate(
    data_resample = map(
      data, ~ track_resample(
        .x, rate = minutes(200), tolerance = minutes(10)) |> 
        filter_min_n_burst()), 
    # Calculate the number of relocations per animal
    n = map_int(data_resample, nrow)
  ) |> 
  filter(
    n > 1000
  ) |> 
  # Create steps by burst
  mutate(
    steps = map(data_resample, steps_by_burst)
  ) |> 
  # Select only relevant columns
  select(id, sex, steps) |> 
  # Unnest
  unnest(cols = steps)

# Create random steps, by pairing each observed step with 10 random steps. 
rs <- steps |> 
  random_steps()

# Just check everything is correct (we should have 11 points per stratum)
count(rs, id, step_id_) |> count(n)

# Get rid of two steps
steps_to_rm <- filter(rs, is.na(x2_)) |> pull(step_id_) |> unique()
rs <- rs |> filter(!step_id_ %in% steps_to_rm)

# Annotate data with covars
rs <- rs |> 
  extract_covariates(esa, where = "both") |> 
  extract_covariates(dist_built_up, where = "both") |> 
  extract_covariates(ter, where = "both") |> 
  time_of_day(where = "both")

# Save for later
write_rds(rs, "data/gps/gps_annotated.rds", compress = "gz")
