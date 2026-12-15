# step 2: clean raw data -> analysis-ready data in data/clean/
library(data.table)

# reads: 2010 IBGE dataset
# writes: 2010 IBGE piped water data with updated identifier
water <- fread(
  "/Users/rahmaiqbal/Downloads/IBGE_CENSO-2010_DOMICILIO01_BRASIL_2010.csv",
  sep = ";"
)

# keep only piped-water related columns
water_subset <- water[, .(setor_code, V002, V012)]

# clean suppressed data and extract municipality IDs 
water_subset[V012 == -1, V012 := NA_integer_]

water_subset[, setor_code := as.character(setor_code)]

water_subset[, municipio_code := substr(setor_code, 1, 7)]

# aggregate census tracts to municipalities 
water_admin2 <- water_subset[, {
  
  # identify census tracts with valid piped water data
  valid <- !is.na(V002) &
    V002 > 0 &
    !is.na(V012) &
    V012 >= 0 &
    V012 <= V002
  
  # total dwellings across all census tracts
  total_dwellings <- sum(V002, na.rm = TRUE)
  
  # dwellings in census tracts with valid water data
  valid_dwellings <- sum(V002[valid])
  
  # dwellings connected to the general water network
  piped_water_dwellings <- sum(V012[valid])
  
  .(
    n_census_tracts = .N,
    n_valid_tracts = sum(valid),
    
    total_dwellings = total_dwellings,
    valid_dwellings = valid_dwellings,
    piped_water_dwellings = piped_water_dwellings,
    
    piped_water_pct = if (valid_dwellings > 0) {
      (piped_water_dwellings / valid_dwellings) * 100
    } else {
      NA_real_
    },
    
    data_completeness_pct = if (total_dwellings > 0) {
      (valid_dwellings / total_dwellings) * 100
    } else {
      NA_real_
    },
    
    n_missing_V002 = sum(is.na(V002))
  )
  
}, by = municipio_code]

# create six-digit ID to match shapefile
water_admin2[, CD_GEOCMU := substr(municipio_code, 1, 6)]

# export final dataset
fwrite(
  water_admin2,
  "/Users/rahmaiqbal/Downloads/IBGE_CENSO_2010_piped_water_ADMIN2.csv"
)
