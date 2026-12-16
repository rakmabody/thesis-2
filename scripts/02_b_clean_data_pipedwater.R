# step 2: clean raw data -> analysis-ready data in data/clean/
library(data.table)

# reads: 2010 IBGE dataset
# writes: 2010 IBGE piped water data with updated identifier
water <- fread(
  "/Users/rahmaiqbal/Downloads/IBGE_CENSO-2010_DOMICILIO01_BRASIL_2010.csv",
  sep = ";"
)

# keep only piped-water related columns
water_subset <- water[, .(setor_code, V001, V002, V012)]

# clean suppressed piped water data 
water_subset[V012 == -1, V012 := NA_integer_]

# extract municipality IDs
water_subset[, setor_code := as.character(setor_code)]

water_subset[, municipio_code := substr(setor_code, 1, 7)]


# aggregate census tracts to municipalities
water_admin2 <- water_subset[, {
  
  # V002 counts, independent of V001
  valid_V002 <- !is.na(V002) &
    V002 >= 0
  
  # housing counts in V001 and V002
  valid_housing <- !is.na(V001) &
    V001 > 0 &
    valid_V002 &
    V002 <= V001
  
  # piped-water data for census tracts
  # independent of V001
  valid_water <- valid_V002 &
    V002 > 0 &
    !is.na(V012) &
    V012 >= 0 &
    V012 <= V002
  
  # V002, total permanent private dwellings
  perm_pr_hs <- sum(V002[valid_V002])
  
  # housing counts for housing percentage
  all_housing <- sum(V001[valid_housing])
  perm_pr_hs_valid <- sum(V002[valid_housing])
  
  # permanent private dwellings in census tracts
  # with valid piped-water data
  perm_pr_piped <- sum(V002[valid_water])
  
  # permanent private dwellings connected to
  # the general water network
  piped_water_hs <- sum(V012[valid_water])
  
  .(
    n_census_tracts = .N,
    n_tracts_housing = sum(valid_housing),
    n_tracts_water = sum(valid_water),
    
    all_housing = all_housing,
    perm_pr_hs = perm_pr_hs,
    perm_pr_piped = perm_pr_piped,
    piped_water_hs = piped_water_hs,
    
    # V012/V002 x 100
    piped_water_pct = if (perm_pr_piped > 0) {
      (piped_water_hs / perm_pr_piped) * 100
    } else {
      NA_real_
    },
    
    # V002 with valid water data / total valid V002 x 100
    data_completeness_pct = if (perm_pr_hs > 0) {
      (perm_pr_piped / perm_pr_hs) * 100
    } else {
      NA_real_
    },
    
    # V002/V001 x 100, using matched valid housing counts
    housing_pct = if (all_housing > 0) {
      (perm_pr_hs_valid / all_housing) * 100
    } else {
      NA_real_
    },
    
    n_missing_V001 = sum(is.na(V001)),
    n_missing_V002 = sum(is.na(V002)),
    n_valid_V002 = sum(valid_V002),
    n_missing_V012 = sum(is.na(V012))
  )
  
}, by = municipio_code]

# create six-digit ID to match shapefile
water_admin2[, CD_GEOCMU := substr(municipio_code, 1, 6)]

# export final dataset
fwrite(
  water_admin2,
  "/Users/rahmaiqbal/Downloads/IBGE_CENSO_2010_piped_water_ADMIN2.csv"
)
