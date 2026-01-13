# read in files 

library(dplyr)
library(data.table)
library(tidyr)
library(stringr)
library(janitor)
library(lubridate)

# https://www.gov.uk/government/statistical-data-sets/vehicle-licensing-statistics-data-files#download-data-files
# df_VEH012

veh <- fread("https://assets.publishing.service.gov.uk/media/68ed0b7fe7b6794c076bbd9e/df_VEH0125.csv")

veh2 <- veh %>%
  pivot_longer(cols = -c(LSOA11CD: LicenceStatus), 
               names_to = "date", values_to = "value") %>%
  clean_names() %>%
  mutate(
    msoa_name = str_sub(lsoa11nm, 1, -2),
    la_name = str_sub(lsoa11nm, 1, -6),
    date = yq(date),
    year = as.numeric(str_sub(date, 1, 4)),
    quarter = as.numeric(str_sub(date, -1, -1))                
    ) %>%
  relocate(c(msoa_name, la_name), .after = lsoa11nm) %>%
  relocate(c(year, quarter), .after = date)

# msoa names
# https://houseofcommonslibrary.github.io/msoanames/

msoa <- fread("https://houseofcommonslibrary.github.io/msoanames/MSOA-Names-Latest.csv") %>%
  clean_names()


# joins

veh3 <- veh2 %>% 
  full_join(msoa %>%
            select(msoa11nm, msoa11hclnm),
            by = c("msoa_name" = "msoa11nm")
            )
