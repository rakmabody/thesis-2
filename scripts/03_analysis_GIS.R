# step 3: analysis on clean data -> output/
library(dplyr)

# reads: data/clean/bra_dengue
# writes: output average annual dengue incidence by municipality 

# aggregate monhtly cases into annual totals
bra_dengue_annual <- bra_dengue %>%
  group_by(CD_GEOCMU, year, pop) %>%
  summarise(
    annual_cases = sum(dengue_cases, na.rm = FALSE),
    .groups = "drop"
  )

# calculate annual incidence per 100,000
bra_dengue_annual <- bra_dengue_annual %>%
  mutate(
    annual_incidence = (annual_cases / pop) * 100000
  )

# calculate average annual incidence by municipality
bra_dengue_avg <- bra_dengue_annual %>%
  group_by(CD_GEOCMU) %>%
  summarise(
    avg_annual_incidence = mean(annual_incidence, na.rm = TRUE),
    years_available = sum(!is.na(annual_incidence)),
    .groups = "drop"
  )

# join to shapefile with piped water data 
bra_combined <- bra_combined %>%
  left_join(bra_dengue_avg, by = "CD_GEOCMU")

# export admin 2 shapefile w/ piped water data and annual average dengue incidence
st_write(
  bra_combined,
  "/Users/rahmaiqbal/Downloads/BR_admin2_GIS_clean.shp",
  delete_dsn = TRUE
)
