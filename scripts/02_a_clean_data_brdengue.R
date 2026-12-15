# step 2: clean raw data -> analysis-ready data in data/clean/
library(tidyverse)
library(sf)

# reads: dengue case data (2000-2019)
# writes: bra_dengue_clean; brazil dengue case data (2000-2019)
dengue <- readRDS("/Users/rahmaiqbal/downloads/dengue-data/dengue_temp_limited.rds")

# keep only data related to brazil
# mutute ids to match shapefile
# rename id column to match shapefile
bra_dengue <- dengue %>%
  filter(country == "BRA") %>%
  mutate(id = sub("^br", "", id)) %>%
  rename(CD_GEOCMU = id)
  
# remove climate and pop variables - will be adding in my own later 
bra_dengue <- bra_dengue %>%
  select(
    -mean_2m_air_temp_degree1,
    -mean_2m_air_temp_degree2,
    -mean_2m_air_temp_degree3,
    -mean_2m_air_temp_degree4,
    -mean_2m_air_temp_degree5,
    -mean_2m_air_temp_degree6,
    -total_precipitation,
    -pop,
    -mid_year
  )

# export final dataset
write_csv(
  bra_dengue,
  "/Users/rahmaiqbal/Downloads/bra_dengue_clean.csv"
)

