rm(list = ls())

# Libraries
#install.packages("paletteer")
library(tidyverse)
library(ggsignif)

## REPETITION ##
#load data
Accu_press <- read.csv('/Volumes/aebusch/aebuschgold/ecesnait/Corenats/2024/Matlab code/Output/Accuracy_presentations.csv')
#Accu_press <- Accu_press[-14,] # remove the participant who was eliminated due to poor behavioral performance

# add participant info
Accu_press$participant <- c(1:31)
Accu_press$participant <- factor(Accu_press$participant)

# transform to long format
names <- colnames(Accu_press)
long_accu <- Accu_press %>% 
  pivot_longer(cols = names[1:3], 
               names_to = "presentation",
               names_prefix = "accuracy_plot_niko",
               values_to = "accuracy")

# linear model specification
Acc_model1 <- lmer(accuracy ~ presentation + (1 | participant) , data = long_accu)
summary(Acc_model1)

## LAGS ##

data_dir <- c('/Volumes/aebusch/aebuschgold/ecesnait/Corenats/2024/Matlab code/Output/')
files <- c('Accuracy_lag_2nd.csv','Accuracy_lag_3rd.csv')

# Create an empty list to store the models
model_list <- list()

for (i in 1:2) {
  current_pres <- read.csv(paste0(data_dir,files[i])) 
  #current_pres <- current_pres[-14,] # remove the outlier
  
  #add participant info
  current_pres$participant <- c(1:31)

  lag_names <- colnames(current_pres)
  
  #transform to the long format
  long_accu_lag <- current_pres %>% 
  pivot_longer(cols = lag_names[1:5], 
               names_to = "lag",
               values_to = "accuracy")

  long_accu_lag$lag <- rep(c(1:5), 31) # assign lags from 1 to 5

  # linear models linking accuracy to the lag in the 2nd presentation of a stimulus
  model_list[[i]] <- lmer(accuracy ~ lag + (1 | participant) , data = long_accu_lag)
}

summary(model_list[[2]])


