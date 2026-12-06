# ============================================================
# 自由集会デモ：QC済み出現データから群集クラスタリング
# 5°グリッド × species presence/absence × Jaccard × UPGMA
# cluster数 = 15
# ============================================================

# install.packages(c("sf", "dplyr", "tidyr", "vegan", "ggplot2"))

library(sf)
library(dplyr)
library(tidyr)
library(vegan)
library(ggplot2)
# map_data("world") requires the maps package.
if (!requireNamespace("maps", quietly = TRUE)) stop("Install package maps.")

# ---- 設定 ----
input_file  <- "QGIS_checked_temp.gpkg"
grid_size   <- 5
min_species <- 5
k_cluster   <- 15

# ---- 1. 読み込み ----
dat_sf <- st_read(input_file, quiet = TRUE)
dat <- dat_sf %>% st_drop_geometry()

required_cols <- c(
  "species",
  "decimalLongitude",
  "decimalLatitude",
  "temperature1"
)

missing_cols <- setdiff(required_cols, names(dat))

if (length(missing_cols) > 0) {
  stop(
    "必要な列がありません: ",
    paste(missing_cols, collapse = ", ")
  )
}

# ---- 2. 種レベル記録を5°グリッドへ ----
dat_grid <- dat %>%
  mutate(
    lon = as.numeric(decimalLongitude),
    lat = as.numeric(decimalLatitude),
    temperature1 = as.numeric(temperature1)
  ) %>%
  filter(
    !is.na(species),
    species != "",
    species != "NA",
    !is.na(lon),
    !is.na(lat),
    between(lon, -180, 180),
    between(lat, -90, 90)
  ) %>%
  mutate(
    grid_lon = pmin(
      180 - grid_size,
      floor((lon + 180) / grid_size) * grid_size - 180
    ),
    grid_lat = pmin(
      90 - grid_size,
      floor((lat + 90) / grid_size) * grid_size - 90
    ),
    grid_id = paste(grid_lon, grid_lat, sep = "_")
  )

# ---- 3. グリッドごとの種数を確認 ----
grid_summary <- dat_grid %>%
  group_by(grid_id, grid_lon, grid_lat) %>%
  summarise(
    n_records = n(),
    n_species = n_distinct(species),
    .groups = "drop"
  )

print(summary(grid_summary$n_species))

keep_grids <- grid_summary %>%
  filter(n_species >= min_species) %>%
  pull(grid_id)

cat("使用するグリッド数:", length(keep_grids), "\n")

if (length(keep_grids) < k_cluster) {
  stop(
    "使用可能なグリッド数が k = ",
    k_cluster,
    " 未満です。min_species または k_cluster を調整してください。"
  )
}

# ---- 4. species presence/absence 行列 ----
comm <- dat_grid %>%
  filter(grid_id %in% keep_grids) %>%
  distinct(grid_id, species) %>%
  mutate(presence = 1) %>%
  pivot_wider(
    names_from = species,
    values_from = presence,
    values_fill = 0
  )

comm_mat <- as.data.frame(comm)
rownames(comm_mat) <- comm_mat$grid_id
comm_mat$grid_id <- NULL

cat(
  "Community matrix:",
  nrow(comm_mat), "grids ×",
  ncol(comm_mat), "species\n"
)

# ---- 5. Jaccard距離 → UPGMA ----
dist_jaccard <- vegdist(
  comm_mat,
  method = "jaccard",
  binary = TRUE
)

hc <- hclust(
  dist_jaccard,
  method = "average"
)

png(
  "fig_cluster_dendrogram_k15.png",
  width = 1800,
  height = 1000,
  res = 180
)

plot(
  hc,
  labels = FALSE,
  hang = -1,
  main = "Community clustering: Jaccard + UPGMA"
)

rect.hclust(
  hc,
  k = k_cluster
)

dev.off()

clusters <- tibble(
  grid_id = rownames(comm_mat),
  cluster = factor(
    cutree(hc, k = k_cluster),
    levels = seq_len(k_cluster)
  )
)

print(table(clusters$cluster))

# ---- 6. 各グリッドの水温とクラスター ----
grid_env <- dat_grid %>%
  filter(grid_id %in% keep_grids) %>%
  group_by(
    grid_id,
    grid_lon,
    grid_lat
  ) %>%
  summarise(
    n_records = n(),
    n_species = n_distinct(species),
    bottom_temperature = if (
      all(is.na(temperature1))
    ) {
      NA_real_
    } else {
      median(temperature1, na.rm = TRUE)
    },
    .groups = "drop"
  )

cluster_grid <- grid_env %>%
  left_join(
    clusters,
    by = "grid_id"
  )

write.csv(
  cluster_grid,
  "cluster_grid_5deg_k15.csv",
  row.names = FALSE
)

saveRDS(
  list(
    community_matrix = comm_mat,
    jaccard_distance = dist_jaccard,
    hclust = hc,
    cluster_grid = cluster_grid
  ),
  "cluster_analysis_5deg_k15.rds"
)

# ---- 7. クラスターの全球分布 ----
world <- map_data("world")

p_cluster <- ggplot() +
  geom_polygon(
    data = world,
    aes(
      x = long,
      y = lat,
      group = group
    ),
    fill = "grey90",
    colour = "grey60",
    linewidth = 0.2
  ) +
  geom_tile(
    data = cluster_grid,
    aes(
      x = grid_lon + grid_size / 2,
      y = grid_lat + grid_size / 2,
      fill = cluster
    ),
    width = grid_size,
    height = grid_size
  ) +
  coord_quickmap(
    xlim = c(-180, 180),
    ylim = c(-90, 90),
    expand = FALSE
  ) +
  theme_bw() +
  labs(
    title = "Assemblage clusters",
    subtitle = "5° grid, species presence/absence, Jaccard + UPGMA",
    x = "Longitude",
    y = "Latitude",
    fill = "Cluster"
  )

print(p_cluster)

ggsave(
  "fig_cluster_map_5deg_k15.png",
  p_cluster,
  width = 10,
  height = 5.5,
  dpi = 300
)

# ---- 8. クラスターと低層水温の関係 ----
p_cluster_temp <- ggplot(
  cluster_grid,
  aes(
    x = cluster,
    y = bottom_temperature
  )
) +
  geom_boxplot(
    outlier.alpha = 0.25
  ) +
  theme_bw() +
  labs(
    title = "Bottom temperature among assemblage clusters",
    x = "Assemblage cluster",
    y = "Bottom temperature (°C)"
  )

print(p_cluster_temp)

ggsave(
  "fig_cluster_bottom_temperature_k15.png",
  p_cluster_temp,
  width = 8,
  height = 5,
  dpi = 300
)

# ---- 9. クラスターごとの要約 ----
cluster_summary <- cluster_grid %>%
  group_by(cluster) %>%
  summarise(
    n_grids = n(),
    median_species = median(n_species),
    median_temperature = median(
      bottom_temperature,
      na.rm = TRUE
    ),
    .groups = "drop"
  )

print(cluster_summary)

write.csv(
  cluster_summary,
  "cluster_summary_k15.csv",
  row.names = FALSE
)

cat("\n解析完了\n")
cat("出力:\n")
cat(" - fig_cluster_dendrogram_k15.png\n")
cat(" - fig_cluster_map_5deg_k15.png\n")
cat(" - fig_cluster_bottom_temperature_k15.png\n")
cat(" - cluster_grid_5deg_k15.csv\n")
cat(" - cluster_summary_k15.csv\n")
cat(" - cluster_analysis_5deg_k15.rds\n")

# ---- 10. GeoPackage output (catalogue draft addition) ----
# Full 5-degree grid cells; not clipped to coastline.
polygons <- lapply(seq_len(nrow(cluster_grid)), function(i) {
  x <- cluster_grid$grid_lon[i]; y <- cluster_grid$grid_lat[i]
  sf::st_polygon(list(matrix(c(x,y, x+grid_size,y, x+grid_size,y+grid_size, x,y+grid_size, x,y), ncol=2, byrow=TRUE)))
})
cluster_sf <- sf::st_sf(cluster_grid, geometry=sf::st_sfc(polygons, crs=4326))
cluster_sf$cluster <- as.integer(as.character(cluster_sf$cluster))
sf::st_write(cluster_sf, "cluster_grid_5deg_k15.gpkg", layer="assemblage_clusters", delete_layer=TRUE, quiet=TRUE)
