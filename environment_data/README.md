# Environmental data / 環境・地理データ

These files belong in the `environment_data/` folder inside the folder containing START_HERE.html. They are independent of the optional occurrence practice data. The existing v0.23 archive does not contain these layers; if they are missing, use the instructions below.

`START_HERE.html` が入っているフォルダの中の `environment_data/` に以下のデータを配置します。既存のv0.23配布ZIPには含まれないため、ファイルがない場合は以下の手順で準備してください。

## Prepared environmental archive / 準備済み環境データ

Download [lesson_environment_data.zip (47.5 MB)](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/environment-data-v1.0/lesson_environment_data.zip) and unzip it. Move the extracted `environment_data` folder into the folder containing `START_HERE_EN.html`. If that folder already exists, merge their contents. It contains both the Natural Earth Ocean shapefile and the Bio-ORACLE numeric GeoTIFF with their source notices, already arranged under `environment_data/`. No separate environmental download is needed.

[環境データZIP（47.5 MB）](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/environment-data-v1.0/lesson_environment_data.zip) をダウンロードして解凍し、中の `environment_data` フォルダを `START_HERE.html` が入っているフォルダに入れます。同名のフォルダがあれば中身をまとめます。`environment_data/` 以下に海域ポリゴンと底層平均水温が配置されます。環境データを個別に取得する必要はありません。

## 03 — Natural Earth Ocean

- [Official Ocean download / 公式取得先](https://www.naturalearthdata.com/downloads/10m-physical-vectors/10m-ocean/)
- 1:10m Ocean v5.1.1 (the original workshop polygon version is unknown).
- Extract the shapefile and companion files into `environment_data/ne_10m_ocean/`; open `ne_10m_ocean.shp` in QGIS.
- ZIPを展開し、.shp・.shx・.dbf・.prj等を同じフォルダに置きます。
- Public domain / パブリックドメイン: https://www.naturalearthdata.com/about/terms-of-use/
- The supplied original shapefile has a ring self-intersection near 178.855°E, 71.213°N (GEOS validity check). If QGIS rejects the geometry during spatial extraction, run **Fix geometries** on the Ocean layer, save the result separately, and use the repaired layer. Keep the original unchanged.
- 原本にはGEOSによる妥当性検査でリングの自己交差が検出されました。QGISの空間抽出でエラーになる場合は、海域レイヤに「ジオメトリを修復（Fix geometries）」を適用し、別ファイルとして保存して使用してください。原本は保持します。

## 04 — Bio-ORACLE

- [Official Bio-ORACLE website / 公式サイトのダウンロード画面](https://www.bio-oracle.org/)
- v3.0, Ocean Temperature, benthic depthMean, thetao_mean (Tmean), 2010s baseline, global, 0.05°.
- If the prepared `BioORACLE_Tmean_lesson.zip` is supplied separately, extract it **into** `environment_data/` (not into a new nested folder). The ZIP contains the numeric GeoTIFF and its source/license notice. The resulting path must be `environment_data/BioORACLE_v3_thetao_mean_depthMean_2010.tif`.
- 別配布の `BioORACLE_Tmean_lesson.zip` がある場合は `environment_data/` に直接展開します。GeoTIFFと出典・利用条件のテキストが入っています。二重のフォルダ階層にしないでください。
- 教材用GeoTIFFがある場合はそのままQGISに読み込みます。自分で取得する場合は公式サイトのダウンロード画面で上記の条件を選び、数値を保持するNetCDF等の形式を使用してください。
- See [citation, source, technical ERDDAP fallback and license / 引用・出典・ERDDAPによる再取得方法・利用条件](../docs/bio_oracle_reference.md).

The prepared temperature ZIP does not include the Natural Earth Ocean polygon; obtain it separately as described in stage 03 if it is not bundled with the lesson.
水温ZIPには海域ポリゴンは含まれません。教材に同梱されていなければ工程03の手順で取得してください。

GEBCO is not used in this lesson. / この教材ではGEBCOは使用しません。
