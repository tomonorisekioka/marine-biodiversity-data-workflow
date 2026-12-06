# Offline QC module extracted from the workshop speciesQC script.
# Run from the project root after extracting the original data archive.
library(dplyr)
library(readr)
OUT_DIR <- "bigdata_demo_output"
# PART E: QGISで海域抽出したデータをRへ戻す
# ============================================================
#
# QGISでは Natural Earth の Ocean polygon を使い、
# 「場所による抽出」で海域の点だけを抽出してGeoPackage保存。
#
# 例:
# bigdata_demo_output/
# OBIS_GBIF_Peracarida_2023_2025_marine.gpkg
# ============================================================

library(sf)
library(ggplot2)
library(stringr)

MARINE_GPKG <- file.path(
  OUT_DIR,
  "OBIS_GBIF_Peracarida_2023_2025_marine.gpkg"
)

marine <- sf::st_read(
  MARINE_GPKG,
  quiet = FALSE
)

cat("\n========================================\n")
cat("Marine records imported from QGIS\n")
cat("========================================\n")
cat(
  "Marine records: ",
  format(nrow(marine), big.mark = ","),
  "\n",
  sep = ""
)

# geometryを落とし、通常のdata.frameとして扱う
marine_df <- marine |>
  sf::st_drop_geometry()


# ------------------------------------------------------------
# 15. QGIS往復後の文字列 "NA" を本来の NA に戻す
# ------------------------------------------------------------
#
# GeoPackage / CSV の往復などで、欠損値が文字列 "NA" として
# 保存される場合があるため、ここで明示的に戻す。
# ------------------------------------------------------------

character_fields <- intersect(
  c(
    "species",
    "scientificName",
    "eventDate",
    "source",
    "order"
  ),
  names(marine_df)
)

marine_df <- marine_df |>
  dplyr::mutate(
    dplyr::across(
      dplyr::all_of(character_fields),
      ~ dplyr::na_if(as.character(.x), "NA")
    )
  )

# year はQGIS往復で文字列化している可能性もあるので数値化
marine_df <- marine_df |>
  dplyr::mutate(
    year = suppressWarnings(as.integer(
      dplyr::na_if(as.character(year), "NA")
    ))
  )


# ------------------------------------------------------------
# 16. year が欠損している場合は eventDate から年だけ補完
# ------------------------------------------------------------
#
# eventDate には
# 2023-04-30
# 2023-10
# 2023
# 2024-07-16T14:38:00Z/...
# など様々な精度・形式がある。
#
# 今回のduplicate判定には「年」だけ使うので、
# eventDateの先頭に現れる4桁の年だけを安全に抽出する。
# 月日を勝手に補完しない。
# ------------------------------------------------------------

marine_df <- marine_df |>
  dplyr::mutate(
    event_year = suppressWarnings(
      as.integer(
        stringr::str_extract(eventDate, "\\b\\d{4}\\b")
      )
    ),
    year = dplyr::coalesce(year, event_year)
  )

cat("\n--- Missing values after normalization ---\n")

missing_check <- marine_df |>
  dplyr::summarise(
    n = dplyr::n(),
    species_na = sum(is.na(species) | species == ""),
    year_na = sum(is.na(year)),
    eventDate_na = sum(is.na(eventDate))
  )

print(missing_check)


# ------------------------------------------------------------
# 17. rawデータをざっくり確認
# ------------------------------------------------------------
#
# ここではまだspecies-level限定もduplicate除去もしていない。
# OBIS / GBIFの収録傾向をざっくり比較する。
# ------------------------------------------------------------

cat("\n--- Raw records by source ---\n")
print(
  table(
    marine_df$source,
    useNA = "ifany"
  )
)

cat("\n--- Raw records by order ---\n")
print(
  table(
    marine_df$order,
    useNA = "ifany"
  )
)

cat("\n--- Raw records by year x source ---\n")
print(
  table(
    marine_df$year,
    marine_df$source,
    useNA = "ifany"
  )
)

raw_counts <- marine_df |>
  dplyr::filter(
    !is.na(year),
    !is.na(order),
    !is.na(source)
  ) |>
  dplyr::count(
    source,
    year,
    order,
    name = "n"
  )

print(
  ggplot(
    raw_counts,
    aes(
      x = factor(year),
      y = n,
      fill = order
    )
  ) +
    geom_col(
      position = "dodge"
    ) +
    facet_wrap(
      ~ source,
      scales = "free_y"
    ) +
    labs(
      x = "Year",
      y = "Number of records",
      fill = "Order",
      title = "Raw marine occurrence records"
    ) +
    theme_classic()
)


# ------------------------------------------------------------
# 18. species-level のレコードだけ残す
# ------------------------------------------------------------
#
# ここから先の生物地理解析では、種まで同定されたレコードのみ使用。
# ------------------------------------------------------------

marine_species <- marine_df |>
  dplyr::filter(
    !is.na(species),
    species != "",
    !is.na(year)
  )

cat("\n========================================\n")
cat("Species-level filtering\n")
cat("========================================\n")

cat(
  "Before: ",
  format(nrow(marine_df), big.mark = ","),
  "\n",
  sep = ""
)

cat(
  "Species-level records: ",
  format(nrow(marine_species), big.mark = ","),
  "\n",
  sep = ""
)

cat(
  "Removed (not species-level / year missing): ",
  format(nrow(marine_df) - nrow(marine_species), big.mark = ","),
  "\n",
  sep = ""
)


# ------------------------------------------------------------
# 19. duplicateを確認
# ------------------------------------------------------------
#
# 今回のduplicate判定:
#
# 同一 species
# × 同一 decimalLongitude
# × 同一 decimalLatitude
# × 同一年
#
# は1レコードにまとめる。
#
# source は判定キーに入れないため、
# OBISとGBIFの間に存在する同一記録も同じ条件で整理できる。
#
# ※ このルールは全球分布・生物地理解析向けの単純化。
#    同一地点・同一年の独立した複数採集も1件にまとめられる点には注意。
# ------------------------------------------------------------

dup_check <- marine_species |>
  dplyr::count(
    species,
    decimalLongitude,
    decimalLatitude,
    year,
    name = "n"
  ) |>
  dplyr::filter(
    n > 1
  ) |>
  dplyr::arrange(
    dplyr::desc(n)
  )

cat("\n--- Duplicate groups ---\n")

cat(
  "Number of duplicate groups: ",
  format(nrow(dup_check), big.mark = ","),
  "\n",
  sep = ""
)

cat(
  "Records to be removed as duplicates: ",
  format(sum(dup_check$n - 1), big.mark = ","),
  "\n",
  sep = ""
)

cat("\nTop duplicate groups:\n")
print(
  head(dup_check, 20)
)


# ------------------------------------------------------------
# 20. duplicateを除去
# ------------------------------------------------------------

marine_clean <- marine_species |>
  dplyr::distinct(
    species,
    decimalLongitude,
    decimalLatitude,
    year,
    .keep_all = TRUE
  )

cat("\n========================================\n")
cat("Duplicate removal summary\n")
cat("========================================\n")

cat(
  "Before deduplication: ",
  format(nrow(marine_species), big.mark = ","),
  "\n",
  sep = ""
)

cat(
  "After deduplication : ",
  format(nrow(marine_clean), big.mark = ","),
  "\n",
  sep = ""
)

cat(
  "Removed             : ",
  format(
    nrow(marine_species) - nrow(marine_clean),
    big.mark = ","
  ),
  "\n",
  sep = ""
)


# ------------------------------------------------------------
# 21. cleanedデータを保存
# ------------------------------------------------------------

CLEAN_RDS <- file.path(
  OUT_DIR,
  "OBIS_GBIF_Peracarida_2023_2025_marine_species_deduplicated.rds"
)

CLEAN_CSV <- file.path(
  OUT_DIR,
  "OBIS_GBIF_Peracarida_2023_2025_marine_species_deduplicated.csv"
)

saveRDS(
  marine_clean,
  CLEAN_RDS
)

readr::write_csv(
  marine_clean,
  CLEAN_CSV
)

cat(
  "\nCleaned CSV saved to:\n  ",
  CLEAN_CSV,
  "\n",
  sep = ""
)


# ------------------------------------------------------------
# 22. cleanedデータ：年 × タクソンの件数
# ------------------------------------------------------------

clean_counts <- marine_clean |>
  dplyr::filter(
    !is.na(order)
  ) |>
  dplyr::count(
    year,
    order,
    name = "n"
  )

print(
  ggplot(
    clean_counts,
    aes(
      x = factor(year),
      y = n,
      fill = order
    )
  ) +
    geom_col(
      position = "dodge"
    ) +
    labs(
      x = "Year",
      y = "Number of records",
      fill = "Order",
      title = "Species-level deduplicated marine records"
    ) +
    theme_classic()
)


# ------------------------------------------------------------
# 23. cleanedデータ：タクソンごとの緯度 × 経度ヒートマップ
# ------------------------------------------------------------
#
# これは「生物量」ではなく occurrence record density。
# サンプリング努力の偏りも含むため、分布そのものと同一視しない。
# ------------------------------------------------------------

print(
  ggplot(
    marine_clean,
    aes(
      x = decimalLongitude,
      y = decimalLatitude
    )
  ) +
    stat_bin_2d(
      bins = 100
    ) +
    facet_wrap(
      ~ order
    ) +
    coord_quickmap(
      xlim = c(-180, 180),
      ylim = c(-90, 90),
      expand = FALSE
    ) +
    scale_fill_viridis_c(
      trans = "log1p"
    ) +
    labs(
      x = "Longitude",
      y = "Latitude",
      fill = "Records",
      title = "Occurrence record density by order"
    ) +
    theme_classic()
)


# ------------------------------------------------------------
# 24. 次の解析候補
# ------------------------------------------------------------
#
# - taxonomyの追加QC
# - より高精度な海陸判定 / GEBCO水深付加
# - 環境データとの結合
# - 緯度×水深などの生物地理解析
#
# ============================================================
