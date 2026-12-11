library(stringr)
growth_models <- readRDS("growth_models.rds")

increment_fun <- function(d, par) {
  a1 <- par[str_detect(names(par),'a1')]
  a2 <- par['a2']
  a3 <- par['a3']
  a4 <- par['a4']
  a5 <- par[str_detect(names(par),'a5')]
  a1[d$sitetype] *
    d$age^a2 *
    exp(a3 * d$volume) *
    d$volume^(a4 + a5[d$sitetype] * d$age)
}

increment_derivative <- function(d, par) {
  a1 <- par[str_detect(names(par),'a1')]
  a2 <- par['a2']
  a3 <- par['a3']
  a4 <- par['a4']
  a5 <- par[str_detect(names(par),'a5')]
  a1[d$sitetype] *
    d$age^a2 *
    exp(a3 * d$volume) *
    (a3+(a4+a5[d$sitetype]*d$age)/d$volume) *
    d$volume^(a4+a5[d$sitetype]*d$age)
}

predict_next_year <- function(current_state){
  res <- current_state
  for(sp in 1:3){
    current_sp <- current_state |> filter(species==sp)
    res[res$species==sp,"volume"] <-
      current_sp$volume + increment_fun(current_sp, growth_models[[sp]])
  }
  res |> mutate(age=age+1)
}

derivative_predict_next_year <- function(current_state){
  res <- numeric(nrow(current_state))
  for(sp in 1:3){
    current_sp <- current_state |> filter(species==sp)
    res[current_state$species==sp] <-
      1 + increment_derivative(current_sp, growth_models[[sp]])
    
  }
  res
}
