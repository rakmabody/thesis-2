# step 2: clean raw data -> analysis-ready data in data/clean/
library(sf)
library(dplyr)

# reads: 2017 IBGE admin 2 shapefile
# writes: brazil admin 2 shapefile w/ piped water data
shapefile <- st_read("/Users/rahmaiqbal/downloads/br_municipios/BRMUE250GC_SIR.shp")

shapefile <- shapefile %>%
  mutate(CD_GEOCMU = as.character(CD_GEOCMU)) %>%
  filter(!CD_GEOCMU %in% c("4300001", "4300002"))

# make sure all municipality IDs are character variables
# match municipality IDs to dengue and piped water data
shapefile <- shapefile %>%
  mutate(CD_GEOCMU = substr(CD_GEOCMU, 1, 6))

# check for duplicate municipality IDs
# check piped-water data
water_admin2 %>%
  count(CD_GEOCMU) %>%
  filter(n > 1)

# check dengue data
bra_dengue %>%
  count(CD_GEOCMU) %>%
  filter(n > 1)

# check shapefile
shapefile %>%
  st_drop_geometry() %>%
  count(CD_GEOCMU) %>%
  filter(n > 1)

# join piped-water data
bra_combined <- shapefile %>%
  left_join(
    water_admin2,
    by = "CD_GEOCMU"
  )

# export admin 2 shapefile w/ piped water data
st_write(
  bra_combined,
  "/Users/rahmaiqbal/Downloads/BR_admin2_clean.shp",
  delete_dsn = TRUE
)


