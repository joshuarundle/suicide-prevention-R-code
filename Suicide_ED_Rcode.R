#Necessary Packages

#install.packages("tidyverse")
#install.packages("lubridate")
#install.packages("httr")
#install.packages("MMWRweek")
#install.packages("ggthemes")
#install.packages("padr")
#install.packages("janitor")
#install.packages("stringr")
#install.packages("openxlsx")
#install.packages("Rnssp")

library(tidyverse)
library(MMWRweek)
library(ggthemes)
library(padr)
library(janitor)
library(openxlsx)
library(Rnssp)

#RUN CODE TO PROMPT PROFILE INPUT
myProfile <- Credentials$new(
  username = askme("Enter your username: "), #DO NOT EDIT, just run, this generates prompt box where you will enter your username
  password = askme("Enter your password: ") #DO NOT EDIT, just run, this generates prompt box where you will enter your password
)

#Saves above profile to "Files":
#save(myProfile, file="~/myProfile.Rda")
##Can be reloaded via:
#load("~/myProfile.Rda")

##################################
########## Parameters: ###########
##################################

#Replace endDate & startDate in API URL with the dates we want data.
endDate <- format(Sys.Date(), format="30Nov2024") #replaces endDate
startDate <- format(Sys.Date(), format="1Jan2020") #replaces startDate

################################################
######### END PARAMETERS #######################
################################################

{
  # URL from CSV ESSENCE Data Details (line level) API- Suicidal Ideation
  url <- paste0("https://essence.syndromicsurveillance.org/nssp_essence/api/dataDetails/csv?geography=id&datasource=va_er&startDate=", startDate, "&medicalGroupingSystem=essencesyndromes&userId=5987&endDate=", endDate, "&ageschool=unknown&ageschool=00-04&ageschool=05-11&ageschool=12-17&ageschool=18-25&ageschool=26-34&ageschool=35-44&ageschool=45-54&ageschool=55-64&ageschool=65-1000&percentParam=noPercent&aqtTarget=DataDetails&ccddCategory=cdc%20suicidal%20ideation%20v1&geographySystem=state&detector=nodetectordetector&timeResolution=monthly")
  
  # Rnssp option---------------------------------------------------------------------------------------------------
  suicidal_ideation_data <- myProfile$get_api_data(url, fromCSV = TRUE)
  suicidal_ideation_count <- suicidal_ideation_data %>% separate(Region, c("Region", "County"), "_")
  suicidal_ideation_count$SuicideIdeationCount <- 1
  suicidal_ideation <- suicidal_ideation_count
  
  # URL from CSV ESSENCE Data Details (line level) API- Suicide Attempt
  url <- paste0("https://essence.syndromicsurveillance.org/nssp_essence/api/dataDetails/csv?geography=id&datasource=va_er&startDate=", startDate, "&medicalGroupingSystem=essencesyndromes&userId=5987&endDate=", endDate, "&ageschool=unknown&ageschool=00-04&ageschool=05-11&ageschool=12-17&ageschool=18-25&ageschool=26-34&ageschool=35-44&ageschool=45-54&ageschool=55-64&ageschool=65-1000&percentParam=noPercent&aqtTarget=DataDetails&ccddCategory=cdc%20suicide%20attempt%20v2&geographySystem=state&detector=nodetectordetector&timeResolution=monthly")
  
  # Rnssp option---------------------------------------------------------------------------------------------------
  suicide_attempt_data <- myProfile$get_api_data(url, fromCSV = TRUE)
  suicide_attempt_count <- suicide_attempt_data %>% separate(Region, c("Region", "County"), "_")
  suicide_attempt_count$SuicideAttemptCount <- 1
  suicide_attempt <- suicide_attempt_count
}

require(openxlsx)
list_of_datasets <- list("Suicide Ideation - Data" = suicidal_ideation, "Suicide Attempt - Data" = suicide_attempt)

# Write the data frame to an Excel file
write.xlsx(list_of_datasets, file = "Suicide Prevention Data.xlsx")

# Print a confirmation message
cat("Data saved")