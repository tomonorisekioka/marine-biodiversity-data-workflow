# Environmental data reference

Assis, J., et al. (2024). Bio-ORACLE v3.0. Pushing marine data layers to the CMIP6 Earth system models of climate change research. Global Ecology and Biogeography, 33(4), e13813. https://doi.org/10.1111/geb.13813

Reference release: Bio-ORACLE v3.0, available at the workshop on 4 September 2026. The original raster, exact layer and release identifier have not been recovered; v3.0 is a date-based identification, not verification of the historical file.

- https://www.bio-oracle.org/
- https://erddap.bio-oracle.org/erddap/

## Layer selected for the revised lesson

- Dataset: Bio-Oracle OceanTemperature [depthMean] Baseline 2000-2019.
- Variable: `thetao_mean` (degree_C); time coordinate: `2010-01-01T00:00:00Z` (2010s baseline, not a single-year observation).
- Global resolution: 0.05°, EPSG:4326.
- Prepared file: `environment_data/BioORACLE_v3_thetao_mean_depthMean_2010.tif` (44,442,111 bytes); SHA-256: `3263ac67464c72275ce88f2360998dd6e5fe1b6c6d17a9a301967496daf6d41e`.
- Retrieved 2026-12-08 from the user-provided NetCDF. Converted to a north-up Float32 GeoTIFF, NoData=-9999, DEFLATE, no spatial resampling. The new layer is not the recovered workshop raster.

### Retrieve independently / 自分で取得する場合

Start at the [official Bio-ORACLE website](https://www.bio-oracle.org/) and use its graphical download interface. Select Ocean Temperature, benthic depthMean, mean temperature (Tmean/thetao_mean), 2010s baseline, global at 0.05°. Use a numeric data format such as NetCDF.

公式サイト https://www.bio-oracle.org/ のGUIを利用します。海底付近の平均水温（Tmean）、depthMean、2010年代のベースライン、全球0.05°を選択し、実数値を保持するNetCDF等で取得してください。

Technical fallback for the exact time slice: https://erddap.bio-oracle.org/erddap/griddap/thetao_baseline_2000_2019_depthmean.html . Select thetao_mean only, time Start and Stop both 2010-01-01T00:00:00Z, full latitude and longitude, stride 1, and NetCDF (.nc). Open the numeric variable in QGIS or convert to GeoTIFF retaining NoData, units and the original grid. Do not use ERDDAP's .geotif grayscale image for numeric analysis.

### Original data license

The data may be used and redistributed for free but is not intended for legal use, since it may contain inaccuracies. Neither the data Contributor, ERD, NOAA, nor the United States Government, nor any of their employees or contractors, makes any warranty, express or implied, including warranties of merchantability and fitness for a particular purpose, or assumes any legal liability for the accuracy, completeness, or usefulness of this information.
