# Environmental data / 環境・地理データ

These files belong in the `environment_data/` directory at the lesson root (next to START_HERE.html). They are independent of the optional occurrence practice data. The existing v0.23 archive does not contain these layers; if they are missing, use the instructions below.

教材ルート（START_HERE.htmlと同じ階層）の `environment_data/` に以下のデータを配置します。既存のv0.23配布ZIPには含まれないため、未配置の場合は以下の手順で準備してください。

## 03 — Natural Earth Ocean

- [Official Ocean download / 公式取得先](https://www.naturalearthdata.com/downloads/10m-physical-vectors/10m-ocean/)
- 1:10m Ocean v5.1.1 (the original workshop polygon version is unknown).
- Extract the shapefile and companion files into `environment_data/ne_10m_ocean/`; open `ne_10m_ocean.shp` in QGIS.
- ZIPを展開し、.shp・.shx・.dbf・.prj等を同じフォルダに置きます。
- Public domain / パブリックドメイン: https://www.naturalearthdata.com/about/terms-of-use/

## 04 — Bio-ORACLE

- [Official Bio-ORACLE website / 公式GUI](https://www.bio-oracle.org/)
- v3.0, Ocean Temperature, benthic depthMean, thetao_mean (Tmean), 2010s baseline, global, 0.05°.
- Place the prepared numeric GeoTIFF as `environment_data/BioORACLE_v3_thetao_mean_depthMean_2010.tif`.
- 教材用GeoTIFFがある場合はそのままQGISに読み込みます。自分で取得する場合は公式GUIで上記の条件を選び、数値を保持するNetCDF等の形式を使用してください。
- See [citation, source, technical ERDDAP fallback and license / 引用・出典・ERDDAPによる再取得方法・利用条件](../docs/bio_oracle_reference.md).

GEBCO is not used in this lesson. / この教材ではGEBCOは使用しません。
