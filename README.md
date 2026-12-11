# KalmanSmoothing4Change

Kalman filtering and smoothing of forest growing stock volume from time series of remote-sensing predictions,
growth models and field data.

Code by Juha Heikkinen, Natural Resources Institute Finland (Luke), December 2026. It implements the method described in
the manuscript draft Heikkinen et al., "Kalman smoothing for estimating change in forest growing stock volume based on
time-series of remotely sensed and field data".

This repository is a contribution to the NextGenCarbon project (Work Package 6, Milestone 14 "Shared toolbox of land
surface DA codes").

## Contents

| File | Description |
|---|---|
| `KalmanSmoothing.R` | The generic function `KalmanSmoothing()` (forward Kalman filtering and backward smoothing) |
| `growth_models.R`, `growth_models.rds` | Case-specific growth models of the Finnish example and their derivatives |
| `examples.R` | Worked example with internal and independent validation |
| `documentation.R` | Documentation of the arguments, details and return value of `KalmanSmoothing()` |
| `training_validation_data.rds` | Field volumes of 75 Finnish NFI sample plots, linearly interpolated to the years 2011–2021 |
| `RS_predictions.rds` | Remote-sensing volume predictions for the same plots (satellite data in 2011, 2013, ..., 2019; 3D remote sensing in 2021) |
| `growth_predictors.rds` | Predictors of the growth models (dominant species, site type, stand age in 2011) |

## Requirements

R ≥ 4.1 and the packages `dplyr`, `tidyr` and `stringr`.

## Usage

Download or clone the repository, set the working directory to its folder and run

```r
source("examples.R", print.eval = TRUE)
```

The function is called as

```r
KalmanSmoothing(RS_predictions, growth_predictors, training_validation_data,
                predict_next_year, derivative_predict_next_year)
```

and returns a data frame with one row per location and year and the variables `id`, `year`, `RS` (remote-sensing
prediction), `KF` (Kalman filtering prediction) and `KS` (Kalman smoothing prediction). If all volumes in
`training_validation_data` are non-missing, all locations are used to estimate the assimilation weights (internal
validation). For an independent validation, set the volumes of the validation locations to `NA`. See `documentation.R`
for the full description of the arguments.

To apply the function to another case study, provide the three data frames in the same format and replace
`predict_next_year()` and `derivative_predict_next_year()` in `growth_models.R` with the growth model of the case study.

## Expected results of the example

Root mean square errors (m³/ha) of the change in volume between 2011 and 2021:

| Validation | RS | KF | KS |
|---|---|---|---|
| Internal (weights estimated with all 75 plots) | 63.6 | 61.2 | 35.4 |
| Independent (weights estimated with the first 40 plots, errors on the other 35) | 65.1 | 62.1 | 34.9 |

`examples.R` also prints the yearly root mean square errors of the state estimates.

## Licence

MIT, see `LICENSE`.

## Contact

Juha Heikkinen, Natural Resources Institute Finland (Luke).
