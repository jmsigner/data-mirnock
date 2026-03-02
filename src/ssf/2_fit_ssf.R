# Purpose: Fit SSFs to mulitple animals
# Author: Johannes Signer (add yourself)
# Last updated: 2026-03-02

# Load packages
library(amt)
library(broom)
library(broom.mixed)
library(mgcv)
library(glmmTMB)
library(survival)
library(tidyverse)


# Research questions
# Does red deer selects/avoids human infrastructure at different times of days?

# Approaches
# 1. Individual models
# 2. Mixed effects with glmmTMB
# 3. Mixed effects with mgcv

# First load the data
dat <- read_rds("data/gps/gps_annotated.rds")
dat <- dat |> mutate(
  female = as.numeric(sex == "f"), 
  night = as.numeric(tod_end_ == "night"), 
  y = as.numeric(case_)
)

# Restrict to summer
dat.summer <- filter(dat, month(t1_) %in% 5:8)

# The model we want to fit

# 1. individual models (< 10 sec)
m.ind <- dat.summer |> nest(data = -c(id, sex)) |> 
  mutate(mod = map(data, ~ clogit(
    case_ ~ -1 + dist_built_up_end + dist_built_up_end:night + 
      strata(step_id_), data = .x) |> 
      tidy()
  ))

# 2. glmmTMB (approx 2 min)
m.mixed.glmmTMB <- glmmTMB(
  case_ ~ -1 + dist_built_up_end + dist_built_up_end:night + dist_built_up_end:female + 
    dist_built_up_end:female:night + (1 | step_id_) +
    (0 + dist_built_up_end + dist_built_up_end:night + dist_built_up_end:female | id),
  family = poisson(),
  data = dat.summer,
  map = list(theta = factor(c(NA, 1:6))),
  start = list(theta = c(log(1e3), rep(0, 6))))

# 3. mgcv (terminated after 20 min)

dat.summer$times <- 1
dat.summer$obs <- as.numeric(dat.summer$case_)
dat.summer$id <- factor(dat.summer$id)

m.mixed.mgcv <- gam(
  cbind(times, step_id_) ~
    dist_built_up_end +
    s(dist_built_up_end, id, bs = "re") ,
  data = dat.summer,
  family = cox.ph,
  weights = obs)

summary(m.mixed.mgcv)

# Comparing results

# Individual models
m.ind <- m.ind |> select(-data) |> unnest(cols = mod) |> 
  group_by(sex, term) |> 
  summarise(
    pop.effect = mean(estimate),  # mean
    se.boot = sd(replicate(1e4, sample(estimate, n(), TRUE)))
  )
m.ind

# glmmTMB
tidy(m.mixed2) |> 
  filter(effect == "fixed")


