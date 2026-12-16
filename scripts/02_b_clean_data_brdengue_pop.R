# step 2: clean raw data -> analysis-ready data in data/clean/
library(data.table)
library(dplyr)

# reads: 2010 midpoint brazil population data from GHS 
# writes: bra_dengue_clean with population data
bra_pop <- fread(
  "/Users/rahmaiqbal/Downloads/BRA_pop_by_unit.csv"
)

# remove water features
bra_pop <- bra_pop %>%
  filter(CD_GEOCMU != "430000")

# make sure both IDs are character variables
bra_dengue <- bra_dengue %>%
  mutate(CD_GEOCMU = as.character(CD_GEOCMU))

bra_pop <- bra_pop %>%
  mutate(CD_GEOCMU = as.character(CD_GEOCMU))

# join population data
bra_dengue <- bra_dengue %>%
  left_join(
    bra_pop %>% select(CD_GEOCMU, pop),
    by = "CD_GEOCMU"
  )

# export final dataset
write_csv(
  bra_dengue,
  "/Users/rahmaiqbal/Downloads/bra_dengue_clean.csv"
)
