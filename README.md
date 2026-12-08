# Exploring marine biodiversity data with OBIS and GBIF

**AI · R · QGIS — interactive beginner lesson / 初心者向けインタラクティブ教材 (v0.23)**

Learn to ask your preferred generative AI for code and instructions, run them yourself and inspect the results. Work through six stages using worldwide Amphipoda, Isopoda and Tanaidacea records from 2023–2025. Reference scripts are optional fallbacks, not the main learning route.

好きな生成AIにコードや操作方法を依頼し、自分で実行・確認する教材です。2023–2025年の端脚目・等脚目・タナイス目の全球出現記録を例に、取得・品質管理・環境情報付加・群集解析を体験します。

## Online workshop / オンライン実習

**[今日からできるビッグデータ利用：AI, R, QGIS で生物地理学](https://tomonorisekioka.github.io/marine-biodiversity-data-workflow/)** — choose any of six experiences. / 興味のある実習から始められます。

The [bilingual Archify lesson](https://tomonorisekioka.github.io/marine-biodiversity-data-workflow/archify.html) remains available as a roadmap and detailed reference. / 日英対応のArchify版は詳しい操作・ロードマップとして引き続き利用できます。 The new workshop is available in [Japanese](https://tomonorisekioka.github.io/marine-biodiversity-data-workflow/) and [English](https://tomonorisekioka.github.io/marine-biodiversity-data-workflow/en.html). / 新しい実習教材も日英対応です。 The optional [practice data ZIP (35.3 MB)](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/practice-data-v0.3/practice_data_v03.zip) is now available. / [練習用データZIP（35.3 MB）](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/practice-data-v0.3/practice_data_v03.zip)を公開しました。

## Download and start / 入手・開始方法

1. Download the lesson ZIP and extract all files. / 教材ZIPをダウンロードし、すべて展開する。
2. Open **START_HERE_EN.html** (English) or **START_HERE.html** (日本語) in the extracted folder with a browser.
3. Select **Start the tutorial / 教材を始める**. The short interactive tour explains the controls. All learning steps are inside Archify.

The language button switches between Japanese and English. The help button reopens the tour. No R/QGIS installation is needed just to view the lesson.

## Practice data (optional) / 練習用データ（任意）

Download [practice_data_v03.zip (35.3 MB)](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/practice-data-v0.3/practice_data_v03.zip). Extract it **inside** the extracted lesson folder, so that `bigdata_demo_output/` is next to `START_HERE.html` and `scripts/`. Choose the corresponding shortcut in the lesson:

- Online experiences 02–03 / Archify stage 03: `OBIS_GBIF_Peracarida_2023_2025_raw_merged.csv` (467,764 records).
- Archify stage 04 (apply remaining species/year checks and deduplication before temperature sampling): `OBIS_GBIF_Peracarida_2023_2025_marine.gpkg` (150,021 records).

No GBIF account or retrieval code is needed for these shortcuts. New retrieval should be performed in a fresh tutorial folder without practice data. The data are for noncommercial practice under mixed original source licenses; see `bigdata_demo_output/DATA_LICENSES.md` after extraction. For stage 03 and stage 04, use the environmental layers described below. Historical counts are not expected exact results for new queries.

[practice_data_v03.zip（35.3 MB）](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/practice-data-v0.3/practice_data_v03.zip) を入手し、ZIPを解凍し、中の `bigdata_demo_output` フォルダを `START_HERE.html` が入っているフォルダに入れます。`bigdata_demo_output/` が `START_HERE.html` と `scripts/` の入っているフォルダの中にあることを確認してください。新GUIの実習02・03では統合CSVを使います。旧Archify版では統合CSVから工程03、海域GeoPackageから工程04へ進めます（種・年の確認と重複除去は別途必要です）。GBIF登録・取得コードの実行は不要です。非商用練習用の混合ライセンスデータです。海域ポリゴンと水温ラスターは下記の環境データを使用します。新規取得は教材フォルダの別コピーで行います。

## Environmental data / 環境・地理データ

Download [lesson_environment_data.zip (47.5 MB)](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/environment-data-v1.0/lesson_environment_data.zip) and unzip it. Move the extracted environment_data folder into the folder containing START_HERE_EN.html. It contains both required environmental layers and source notices under `environment_data/`. / [環境データZIP（47.5 MB）](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/environment-data-v1.0/lesson_environment_data.zip) をダウンロードして解凍し、中の `environment_data` フォルダを `START_HERE.html` が入っているフォルダに入れてください。同名のフォルダがあれば中身をまとめます。必要な環境データ2種類と出典情報が `environment_data/` に配置されます。

Use the Natural Earth Ocean polygon (1:10m, v5.1.1) and Bio-ORACLE v3.0 mean bottom temperature (thetao_mean, depthMean, 2010s baseline, 0.05°) in `environment_data/`. The existing v0.23 archive does not contain these layers. See [setup and source instructions](environment_data/README.md) for the Ocean polygon and independent retrieval.

`START_HERE.html` が入っているフォルダの中の `environment_data/` に海域ポリゴンと底層平均水温を配置して利用します。既存のv0.23配布ZIPには含まれません。海域ポリゴンと自分で取得する場合の手順は[準備・取得方法](environment_data/README.md)を参照してください。GEBCOは使用しません。

## System requirements / 必要な動作環境

A typical 64-bit laptop or desktop is sufficient; no dedicated GPU is required when using a cloud-based AI assistant.
一般的な64-bitのノートPC・デスクトップPCで利用できます。

| Item / 項目 | Requirement or guideline / 要件・目安 |
|---|---|
| OS | Windows 11, macOS 14 or later, or a supported Linux distribution / 対応するLinux |
| RAM / メモリ | 4 GB or more (8 GB recommended) / 4 GB以上（8 GB推奨） |
| Free disk space / 空き容量 | Approximately 5 GB, including software installation / ソフト導入分を含め約5 GB |
| GPU | No dedicated GPU needed for cloud-based AI / クラウドAI利用時は専用GPU不要 |
| Internet / インターネット | Required for data retrieval and cloud-based AI / データ取得・クラウドAI利用時に必要 |

Required software and services / 必要なソフトウェア・サービス:

- [R](https://cran.r-project.org/) — data processing and analysis / データ処理・解析（無料 / free）
- [RStudio Desktop](https://posit.co/download/rstudio-desktop/) — R interface / Rの操作（無料版 / free edition）
- [QGIS](https://qgis.org/download/) — mapping and spatial analysis / 地図表示・空間解析（無料 / free）
- Web browser / Webブラウザ（無料 / free）
- Generative AI assistant of your choice / 任意の生成AI（無料版でも可 / free tiers may be used, subject to usage limits）
- [GBIF account](https://www.gbif.org/) — bulk downloads only; not needed for practice data / 新規大量取得のみ（無料 / free）

The RAM and storage figures are practical estimates for this lesson, not verified minimum specifications. Check the linked software download pages for compatibility with the current releases. HTML viewing alone does not require R, RStudio or QGIS.
メモリ・空き容量は教材利用の目安であり、実機検証済みの最低要件ではありません。各ソフトの対応OSは公式配布ページをご確認ください。HTMLの閲覧だけならR・RStudio・QGISの導入は不要です。

## Files and citations / ファイルと引用

- `scripts/`: reference R code. Acquisition targets rgbif 3.8.5; both download settings are initially FALSE (use only files already saved on your computer). Set `GBIF_LOCAL_INPUT` if using a GBIF ZIP instead of the saved CSV. if using a different release, ask AI to adapt the code to the installed API.
- [Historical OBIS references](docs/obis_references.md), [GBIF citation](docs/gbif_citation.txt), [Bio-ORACLE reference](docs/bio_oracle_reference.md): cite your own retrieval for new data.
- [Reproducibility and provenance](docs/reproducibility.md), [data inventory](docs/data_inventory.md): historical snapshot and known limitations.
- `workflow/`: generated interactive pages and their sources; [third-party notices](workflow/notices/THIRD_PARTY_NOTICES.md).

## License / ライセンス

See [LICENSES.md](LICENSES.md) for the author-approved licensing policy. The lesson and both data archives are deposited on Zenodo: [version 0.30](https://doi.org/10.5281/zenodo.24986741) (2026-12-08); [all versions / latest release](https://doi.org/10.5281/zenodo.24904218). / 教材・練習用データ・環境データをZenodoに公開済みです。

公開時の著者情報および配布データの残存確認事項は[公開チェックリスト](docs/release_checklist.md)を参照してください。
