
# An example including 75 NFI sample plots from Finland, measured in NFI10 (2004 - 2008),
# NFI11 (2009 - 2013), NFI12 (2014 - 2018), NFI13 (2019 - 2023), and NFI14 (2024 - 2025; some of the plots)
# Only plots with latest measurement in year 2022 or later were included and the volumes were lineraly interpolated
# to years 2011 - 2021.
#
training_validation_data <- readRDS('training_validation_data.rds')
#
# For years 2011, 2013, ..., 2019 we have volume predictions based on satellite data,
# for year 2021, more precise predictions based on 3D remote sensing.
#
RS_predictions <- readRDS('RS_predictions.rds')
#
# The predictors of the applied growth models,
#   (dominant) species (1=pine, 2=spruce, 3=deciduous species),
#   sitetype: 1 = most fertile, 2, ..., 5 = least fertile, and
#   (stand) age in year 2011 NB!
# were extracted for the plot locations in training_validation_data from the multisource national forest inventory of Finland.
#
growth_predictors <- readRDS('growth_predictors.rds')
#
# The applied species and site dependent growth models and their derivatives are coded in file growth_models.R
#
source('growth_models.R')
source('KalmanSmoothing.R')

# Internal validation using all 75 plots to estimate the assimilation weights, because all volumes in
# training_validation_data are non-NA
#
internal_validation <- KalmanSmoothing(
  RS_predictions, growth_predictors, training_validation_data,
  predict_next_year, derivative_predict_next_year
)
# RMSE's of state estimates
internal_validation |> 
  left_join(training_validation_data) |> 
  summarise(across(c(RS,KF,KS),~sqrt(mean((.x-volume)^2))),.by=year)
# RMSE's for change between 2011 and 2021
internal_validation |> 
  left_join(training_validation_data) |> 
  filter(year %in% c(2011,2021)) |> 
  summarise(across(c(volume,RS,KF,KS),diff),.by=id) |> 
  summarise(across(c(RS,KF,KS),~sqrt(mean((.x-volume)^2))))

# Independent validation using first 40 plots to estimate the assimilation weights
assimilation_plots <- training_validation_data |> distinct(id) |> slice(1:40)
independent_validation <- KalmanSmoothing(
  RS_predictions, growth_predictors, 
  training_validation_data |> mutate(volume=ifelse(id %in% assimilation_plots$id, volume, NA)),
  predict_next_year, derivative_predict_next_year
)
# RMSE's of state estimates
independent_validation |> 
  left_join(training_validation_data |> filter(!(id %in% assimilation_plots$id))) |> 
  summarise(across(c(RS,KF,KS),~sqrt(mean((.x-volume)^2, na.rm=TRUE))),.by=year)
# RMSE's for change between 2011 and 2021
independent_validation |> 
  left_join(training_validation_data |> filter(!(id %in% assimilation_plots$id))) |> 
  filter(year %in% c(2011,2021)) |> 
  summarise(across(c(volume,RS,KF,KS),diff),.by=id) |> 
  summarise(across(c(RS,KF,KS),~sqrt(mean((.x-volume)^2,na.rm=TRUE))))

