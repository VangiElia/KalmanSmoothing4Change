KalmanSmoothing <- function(
    RS_predictions,
    growth_predictors,
    training_validation_data,
    predict_next_year,
    derivative_predict_next_year
){
  require(dplyr)
  require(tidyr)

  first_year <- min(RS_predictions$year)
  last_year <- max(RS_predictions$year)

  direction <- "forwards"
  current_predictions <- 
    RS_predictions |> 
      filter(year==first_year) |> 
      left_join(growth_predictors,by='id')
  assimilated_predictions <- 
    current_predictions |> 
    select(id) |> 
    mutate(KF=NA,KS=NA,gKF=NA) |> 
    expand_grid(year=first_year:last_year)
  assimilated_predictions[assimilated_predictions$year==first_year,"RS"] <- current_predictions$volume

  
  for(current_year in c(first_year:last_year,(last_year-1):first_year)){
    if(direction=="forwards"){
      if(current_year>first_year){
        current_predictions <- current_predictions |> 
          mutate(year=current_year) |> 
          left_join(
              RS_predictions |> 
              filter(year==current_year) |> select(-year) |> 
              rename(volume.RS=volume),
            by='id') |> 
          left_join(
              training_validation_data |> 
              filter(year==current_year) |> select(-year) |> 
              rename(volume.obs=volume),
            by='id')
      kalman_gain <- current_predictions |> 
        summarise(
          var_new = var(volume.RS-volume.obs, na.rm=TRUE),
          var_current = var(volume-volume.obs, na.rm=TRUE),
          covar = cov(volume.RS-volume.obs,volume-volume.obs,use="pairwise.complete.obs")
        ) |> 
        mutate(
          w = (var_current-covar)/(var_current + var_new - 2 * covar)
        )
      if(!is.na(kalman_gain$w))
        current_predictions <- current_predictions |> 
          mutate(
            volume=ifelse(is.na(volume.RS),
              volume,
              kalman_gain$w*volume.RS+(1-kalman_gain$w)*volume
              )
          )
      assimilated_predictions[assimilated_predictions$year==current_year,"RS"] <- current_predictions$volume.RS
      current_predictions <- current_predictions |> select(-c(volume.obs,volume.RS))
    }
  } else {
    current_predictions <- current_predictions |> 
      left_join(assimilated_predictions |> filter(year==current_year) |> select(id,KF,gKF), by="id") |> 
      left_join(training_validation_data |> filter(year==current_year) |> select(id,volume.obs=volume),by='id') |> 
      left_join(training_validation_data |> filter(year==current_year+1) |> select(id,volume.obs_next.year=volume),by='id') |> 
      mutate(
        eKF = KF - volume.obs,
        eGrowth = (gKF-KF) - (volume.obs_next.year-volume.obs)
      )
    current_predictions$dg <- derivative_predict_next_year(current_predictions)
    current_predictions <- current_predictions |> 
      bind_cols(
        current_predictions |>
          summarise(
            var_KF = var(eKF, na.rm=TRUE),
            var_Growth = var(eGrowth, na.rm=TRUE)
          )
        ) |> 
      mutate(
        u = dg*var_KF/(dg^2*var_KF+var_Growth),
        volume=KF+u*(volume-gKF)
      ) |> 
      select(names(growth_predictors), year, volume)
  }
  if(direction=="forwards") 
    assimilated_predictions[assimilated_predictions$year==current_year,"KF"] <- current_predictions$volume else 
    assimilated_predictions[assimilated_predictions$year==current_year,"KS"] <- current_predictions$volume 
  if(current_year==last_year){ 
    assimilated_predictions[assimilated_predictions$year==current_year,"KS"] <- current_predictions$volume 
    direction <- "backwards"
    }
  if(direction=="forwards"){
    current_predictions <- predict_next_year(current_predictions)
    assimilated_predictions[assimilated_predictions$year==current_year,"gKF"] <- current_predictions$volume
    }
  }
  assimilated_predictions |> select(id,year,RS,KF,KS)
}

