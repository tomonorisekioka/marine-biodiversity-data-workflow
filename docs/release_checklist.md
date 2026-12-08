# Publication checklist — v0.23

- [x] Bilingual interactive lesson and optional practice-data navigation
- [x] Separate practice archive, preserved provenance, citation and original rights registers, checksums
- [x] Author-approved licensing policy (CC BY 4.0 lesson; MIT independent code; original source terms for third-party data and software)
- [ ] Confirm publication creators, ORCID/affiliation if applicable, acknowledgements and copyright holders
- [ ] For the optional practice archive, resolve outstanding provider notices and confirm rights/privacy for public redistribution; GBIF DOI is author-supplied, resolver unavailable. See DATA_LICENSES.md and OBIS_license_review.csv. The lesson may be published independently without this archive.
- [ ] Upload the lesson and, when cleared, the optional data as separate assets (GitHub Releases / Zenodo); add actual download links to the Catalogue record.

- [x] Revised lesson uses a prepared numeric Bio-ORACLE GeoTIFF (verified 7200 × 3600, 0.05°, EPSG:4326, Float32, NoData=-9999; SHA-256 recorded in `bio_oracle_reference.md`). The Japanese and English stage 03/04 guides and embedded lesson data agree.
- [x] Prepared `lesson_environment_data.zip` (47,503,568 bytes; SHA-256 `fe44807f715617ff07136052aae1fae1dbcabe4f41d0e30c5a872bdfcb8ff0d7`) with both required layers and source notices. ZIP integrity, paths, CRS, raster checksum, and Natural Earth Ocean v5.1.1 verified. The original Ocean geometry has a ring self-intersection; the setup guide documents the QGIS repair workaround.
- [x] Published [the combined environmental ZIP](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/environment-data-v1.0/lesson_environment_data.zip) under the environment-data-v1.0 release; GitHub reports the expected size and SHA-256 digest.
- [x] Independent Python/GDAL/GEOS/SciPy validation (2026-12-08) using the actual practice archive and published environmental layers: 467,764 raw records; 150,021 marine records after in-memory geometry repair and intersection (same count as supplied historical marine GeoPackage); 68,378 species-level records with year; 43,050 after aggregation; 30,242 numeric temperature values and 12,808 NoData; 177 retained 5° cells, 1,829 species in the community matrix, 15 Jaccard/UPGMA clusters, and 2 cells with no temperature. Valid 177-feature GeoPackage was written and read back. Both historical marine-input and new marine-filter paths gave the same summary. Original Ocean shapefile was not modified. R script blob hashes match the archived v0.23 scripts. Independent validation does not establish exact R clustering labels or QGIS GUI behavior.
- [ ] Run stages 03–06 in actual QGIS/R (including GUI operation, R scripts and all figure outputs) before marking the release fully tested.

The exact historical temperature raster and historical final output figures have not been recovered. The newly prepared raster is a replacement for the revised lesson. The environmental archive is published; the lesson and optional practice-data release assets remain pending.
