library(data.table)

# 1. Import original IBGE dataset
water <- fread(
  "/Users/rahmaiqbal/downloads/IBGE_CENSO-2010_DOMICILIO01_BRASIL_2010.csv",
  sep = ";"
)

# 2. Keep only necessary columns
water_subset <- water[, .(setor_code, V002, V012)]

# 3. Clean data and extract municipality IDs
water_subset[V012 == -1, V012 := NA_integer_]
water_subset[, setor_code := as.character(setor_code)]
water_subset[, municipio_code := substr(setor_code, 1, 7)]

# 4. Aggregate census tracts to municipalities
water_admin2 <- water_subset[, {
  
  # Identify census tracts with valid piped-water data
  valid <- V002 > 0 & 
    !is.na(V012) & 
    V012 >= 0 & 
    V012 <= V002
  
  # Total dwellings across all census tracts
  total_dwellings <- sum(V002, na.rm = TRUE)
  
  # Dwellings in census tracts with valid water data
  valid_dwellings <- sum(V002[valid])
  
  # Dwellings connected to the general water network
  piped_water_dwellings <- sum(V012[valid])
  
  .(
    n_census_tracts = .N,
    n_valid_tracts = sum(valid),
    
    total_dwellings = total_dwellings,
    valid_dwellings = valid_dwellings,
    piped_water_dwellings = piped_water_dwellings,
    
    # Percentage of dwellings connected to the general water network
    piped_water_pct = if (valid_dwellings > 0) {
      (piped_water_dwellings / valid_dwellings) * 100
    } else {
      NA_real_
    },
    
    # Percentage of all dwellings represented by valid water data
    data_completeness_pct = if (total_dwellings > 0) {
      (valid_dwellings / total_dwellings) * 100
    } else {
      NA_real_
    }
  )
  
}, by = municipio_code]

water_admin2[, CD_GEOCMU := substr(municipio_code, 1, 6)]

# 5. Export final dataset
fwrite(
  water_admin2,
  "/Users/rahmaiqbal/Downloads/IBGE_CENSO_2010_piped_water_ADMIN2.csv"
)
