
# Juha Heikkinen, Natural Resources Institute Finland (Luke), Dec 11, 2026
#
# R function KalmanSmoothing() in file KalmanSmoothing.R performs
# Kalman filtering and smoothing as explained in manuscript draft
# Heikkinen & al.: "Kalman smoothing for estimating change in forest growing stock volume
# based on time-series of remotely sensed and field data"
#
# REQUIRES
#
# R ≥ 4.1, packages dplyr, tidyr, and stringr
#
# ARGUMENTS
#
# RS_predictions, a data frame including variables "id", "year", and "volume",
#   where "id" refers to a location and "volume" to a remote-sensing predicted volume at that location
#
# growth_predictors, a data frame including the id, as above, and values of the predictor variables of the applied
#   growth model at each location.
#   NOTE: If stand age is included as a predictor, its value should give the age at the first year included in RS_predictions
#
# training_validation_data, a data frame includeing variables "id", "year", and "volume",
#   similar to RS_predictions, but with "volume" referring to the ground truth at location "id"
#
# predict_next_year, an R function with argument "current_state", a data frame containing variable "volume" and the 
#   predictor variables of the applied growth model. predict_next_year should return a data frame that is identical to the 
#   input, except that the values of variable "volume" are replaced by growth model predictions of volume one year ahead.
#   NOTE: If stand age is used as a predictor in the applied growth model, then predict_next_year should advance age by one year.
#
# derivative_predict_next_year, an R function similar to predict_next_year, but returning the derivatives of the function
#   returning next year's volume predictions evaluated at the current "volume"s.
#   NOTE: The return value of derivative_predict_next_year should be a vector with i'th element corresponding to the i'th
#   row of "current_state", whereas predict_next_year should return a data frame as explained above
#
# DETAILS
#
# The assimilation will run from min(RS_predictions$year) to max(RS_predictions$year). The locations included in the assimilation
# are those, for which RS_prediction contains a non-NA value for the first year.
# NOTE: For subsequent years, (all) RS-predictions are not mandatory; for (id,year) with missing RS_prediction, the Kalman
# filtering prediction is obtained simply by applying the growth model to the previous year's Kalman filtering prediction.
#
# If all "volume"s in training_validation_data are non-NA, then we get an internal validation in a sense that all
# included locations are used to estimate the assimilation weights.
# If you want independent validation, then simply set "volume"s of validation locations to NA in training_validation_data.
#
# VALUE
#
# KalmanSmoothing() returns a data frame containing one row for each combination of locations and years included in the assimilation
# (see DETAILS) and variables
#    id, year,
#    RS: remote sensing predictions as given in argument RS_predictions
#    KF: predictions obtained with Kalman filtering
#    KS: predictions from the backward recursion of Kalman smoothing
#
# EXAMPLE
#
# See file examples.R
#
