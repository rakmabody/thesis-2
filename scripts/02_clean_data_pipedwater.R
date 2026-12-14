library(data.table)

# 1. Import original IBGE dataset
water <- fread(
  "IBGE_CENSO-2010_DOMICILIO01_BRASIL_2010.csv",
  sep = ";"
)

# 2. Keep only the columns we need
water_subset <- water[, .(
  setor_code,
  V002,
  V012
)]

# 3. Calculate piped water access (%)
water_subset[, piped_water_pct :=
               (V012 / V002) * 100
]

# 4. Export new dataset
fwrite(
  water_subset,
  "IBGE_CENSO_2010_piped_water_subset.csv"
)

# Replace suppressed values with NA
water_subset[V012 == -1, V012 := NA_integer_]

# Calculate piped water access
water_subset[, piped_water_pct :=
               fifelse(
                 V002 > 0 & !is.na(V012),
                 (V012 / V002) * 100,
                 NA_real_
               )
]

# Check results
summary(water_subset$piped_water_pct)

fwrite(
  water_subset,
  "/Users/rahmaiqbal/Downloads/IBGE_CENSO_2010_piped_water_subset.csv"
)
