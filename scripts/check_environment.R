# Read-only prerequisite and input check; run from project root.
packages <- c("robis", "rgbif", "dplyr", "readr", "sf", "ggplot2", "stringr", "tidyr", "vegan", "maps")
installed <- vapply(packages, requireNamespace, logical(1), quietly=TRUE)
print(data.frame(package=packages, installed=installed, version=vapply(packages, function(x) if(requireNamespace(x, quietly=TRUE)) as.character(packageVersion(x)) else NA_character_, character(1))))
print(file.exists(c("bigdata_demo_output/OBIS_GBIF_Peracarida_2023_2025_marine.gpkg", "QGIS_checked_temp.gpkg")))
if (installed[["rgbif"]] && packageVersion("rgbif") != package_version("3.8.5")) warning("Historical acquisition script targets rgbif 3.8.5")
print(sessionInfo())
