# ============================================================
# 今日からできるビッグデータ利用：
# ChatGPT, R, QGISで生物地理学
#
# 自由集会デモ用 R スクリプト
# rgbif CRAN stable version 3.8.5 準拠
#
# 対象例:
#   Amphipoda, Isopoda, Tanaidacea
# 期間:
#   2023-01-01 ～ 2025-12-31
#
# NOTE
# - GBIF は大量取得なので occ_download() 系を使用
# - rgbif 3.8.5 は GBIF Backbone Taxonomy の numeric taxonKey を使用
# - 開発版 3.9.0 の COL XR / checklistKey 前提のコードは使わない
# - 発表中は巨大ダウンロードを実行しない
# ============================================================


# ------------------------------------------------------------
# 0. パッケージ
# ------------------------------------------------------------

# 初回のみ
# install.packages(c("robis", "rgbif", "dplyr", "readr"))

library(robis)
library(rgbif)
library(dplyr)
library(readr)


# ------------------------------------------------------------
# 1. バージョン確認
# ------------------------------------------------------------

cat("robis version :", as.character(packageVersion("robis")), "\n")
cat("rgbif version :", as.character(packageVersion("rgbif")), "\n")

# このデモは CRAN stable 3.8.5 を前提に作成
if (packageVersion("rgbif") != package_version("3.8.5")) {
  warning(
    "This script was checked for rgbif 3.8.5. ",
    "Your installed version is ",
    as.character(packageVersion("rgbif")),
    "."
  )
}


# ------------------------------------------------------------
# 2. GBIF credentials are read from ~/.Renviron only when downloading.
# GBIF_USER, GBIF_PWD and GBIF_EMAIL must be configured locally.
# Never put credentials in shared scripts or AI prompts.
# ------------------------------------------------------------

# ------------------------------------------------------------
# 3. デモ設定
# ------------------------------------------------------------

TAXA <- c(
  "Amphipoda",
  "Isopoda",
  "Tanaidacea"
)

START_DATE <- as.Date("2023-01-01")
END_DATE   <- as.Date("2025-12-31")

START_YEAR <- 2023
END_YEAR   <- 2025

OUT_DIR <- "bigdata_demo_output"
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

# 発表中に巨大ダウンロードを誤って始めないため FALSE。
# 事前取得するときだけ TRUE に変更する。
RUN_OBIS_DOWNLOAD <- FALSE
RUN_GBIF_DOWNLOAD <- FALSE

# Practice data already contain a merged CSV and marine GeoPackage.
# Do not overwrite these files: use stages 03/04, or run retrieval in a fresh copy.
if (file.exists(file.path(OUT_DIR, "DATA_LICENSES.md"))) {
  stop("Practice data detected. Use stage 03 or 04; for new retrieval, use a fresh tutorial folder without practice data.")
}

# When using already downloaded records, set the explicit local input below.
# The default is the CSV produced by the download stage. To use the original
# SIMPLE_CSV ZIP instead, set GBIF_LOCAL_INPUT to its actual path.
GBIF_LOCAL_INPUT <- file.path(OUT_DIR, "GBIF_Peracarida_2023_2025.csv")

if (RUN_GBIF_DOWNLOAD) {
  GBIF_USER <- Sys.getenv("GBIF_USER")
  GBIF_PWD <- Sys.getenv("GBIF_PWD")
  GBIF_EMAIL <- Sys.getenv("GBIF_EMAIL")
  if (!all(nzchar(c(GBIF_USER, GBIF_PWD, GBIF_EMAIL)))) {
    stop("Set GBIF_USER, GBIF_PWD and GBIF_EMAIL in ~/.Renviron and restart R.")
  }
}



# ============================================================
# PART A: OBIS
# ============================================================


# ------------------------------------------------------------
# 4. OBIS: 複数分類群をまとめて取得
# ------------------------------------------------------------
#
# robis::occurrence() では scientificname, startdate, enddate,
# startdepth, enddepth, geometry などを条件指定できる。
#
# ここでは同じ処理を3分類群へ繰り返す。
# OBISでは absence = NULL がデフォルトなので absence records は除外。
# ------------------------------------------------------------

if (RUN_OBIS_DOWNLOAD) {

  for (taxon in TAXA) {

    message("OBIS download: ", taxon)

    obis_i <- robis::occurrence(
      scientificname = taxon,
      startdate = START_DATE,
      enddate = END_DATE,
      verbose = TRUE
    ) |>
      dplyr::filter(
        !is.na(decimalLongitude),
        !is.na(decimalLatitude)
      ) |>
      dplyr::mutate(
        query_taxon = taxon,
        source = "OBIS"
      )

    # 全列・列型を保持した完全版
    saveRDS(
      obis_i,
      file.path(
        OUT_DIR,
        paste0("OBIS_", taxon, "_2023_2025_raw.rds")
      )
    )

    # QGISで確認しやすい主要列だけをCSV出力
    qgis_fields <- c(
      "id",
      "dataset_id",
      "license",
      "recordedBy",
      "identifiedBy",
      "occurrenceID",
      "scientificName",
      "species",
      "genus",
      "family",
      "order",
      "decimalLongitude",
      "decimalLatitude",
      "year",
      "eventDate",
      "depth",
      "minimumDepthInMeters",
      "maximumDepthInMeters",
      "datasetName",
      "datasetID",
      "bibliographicCitation",
      "references",
      "query_taxon",
      "source"
    )

    obis_qgis <- obis_i |>
      dplyr::select(dplyr::any_of(qgis_fields))

    obis_csv <- file.path(
      OUT_DIR,
      paste0("OBIS_", taxon, "_2023_2025_QGIS.csv")
    )

    readr::write_csv(obis_qgis, obis_csv)

    message(
      "  saved: ", obis_csv,
      "  (", format(nrow(obis_i), big.mark = ","), " records)"
    )

    rm(obis_i, obis_qgis)
    gc()
  }


  # ----------------------------------------------------------
  # 5. OBIS: 利用したデータセット一覧を保存
  # ----------------------------------------------------------
  #
  # Citation / provenance 確認用。
  # occurrence と同じ分類群・年代条件で dataset() を呼ぶ。
  # ----------------------------------------------------------

  obis_dataset_list <- lapply(TAXA, function(taxon) {

    robis::dataset(
      scientificname = taxon,
      startdate = START_DATE,
      enddate = END_DATE
    ) |>
      dplyr::mutate(query_taxon = taxon)

  }) |>
    dplyr::bind_rows()

  # 完全版
  saveRDS(
    obis_dataset_list,
    file.path(OUT_DIR, "OBIS_dataset_list_2023_2025_raw.rds")
  )

  # CSVはlist列を除いて保存
  atomic_cols <- vapply(
    obis_dataset_list,
    function(x) !is.list(x),
    logical(1)
  )

  readr::write_csv(
    obis_dataset_list[, atomic_cols, drop = FALSE],
    file.path(OUT_DIR, "OBIS_dataset_list_2023_2025.csv")
  )
}


# ============================================================
# PART B: GBIF
# ============================================================


# ------------------------------------------------------------
# 6. GBIF: 分類群名を GBIF Backbone の taxonKey に照合
# ------------------------------------------------------------
#
# rgbif 3.8.5 はデフォルトで GBIF Backbone Taxonomy を使用。
# name_backbone() から numeric usageKey (= taxonKey) を得る。
#
# 3分類群なので、単純な lapply で十分かつ分かりやすい。
# ------------------------------------------------------------

if (RUN_GBIF_DOWNLOAD) {
gbif_taxa <- lapply(TAXA, function(taxon) {

  rgbif::name_backbone(
    name = taxon,
    rank = "ORDER",
    kingdom = "Animalia"
  )

}) |>
  dplyr::bind_rows()


# 照合結果のうち、発表で見たい列だけ表示
show_cols <- intersect(
  c(
    "verbatim_name",
    "scientificName",
    "rank",
    "status",
    "matchType",
    "confidence",
    "usageKey"
  ),
  names(gbif_taxa)
)

cat("\n--- GBIF taxonomy matching ---\n")
print(gbif_taxa[, show_cols, drop = FALSE])


# usageKey が取れていることを確認
if (!"usageKey" %in% names(gbif_taxa)) {
  stop("GBIF name matching result does not contain usageKey.")
}

if (nrow(gbif_taxa) != length(TAXA)) {
  stop("Unexpected number of GBIF taxonomic matches.")
}

if (any(is.na(gbif_taxa$usageKey))) {
  stop("At least one GBIF taxonKey could not be resolved.")
}

# rgbif 3.8.5 / GBIF Backbone では numeric key
taxon_keys <- as.numeric(gbif_taxa$usageKey)

cat("\nGBIF taxon keys:\n")
print(
  data.frame(
    query_taxon = TAXA,
    taxonKey = taxon_keys
  )
)


# ------------------------------------------------------------
# 7. GBIF: 大量ダウンロード条件を作る
# ------------------------------------------------------------
#
# 今回の条件:
# - Amphipoda / Isopoda / Tanaidacea
# - 緯度経度あり
# - PRESENT
# - 2023～2025年
# - FOSSIL_SPECIMEN を除外
#
# hasGeospatialIssue = FALSE はあえて入れない。
# QGISで実際に怪しい地点を確認する流れを見せるため。
#
# pred_and() で1つの predicate object にまとめておくと、
# prep と実ダウンロードで同じ条件を再利用できる。
# ------------------------------------------------------------

gbif_predicate <- rgbif::pred_and(
  rgbif::pred_in("taxonKey", taxon_keys),
  rgbif::pred("hasCoordinate", TRUE),
  rgbif::pred("occurrenceStatus", "PRESENT"),
  rgbif::pred_gte("year", START_YEAR),
  rgbif::pred_lte("year", END_YEAR),
  rgbif::pred_not(
    rgbif::pred("basisOfRecord", "FOSSIL_SPECIMEN")
  )
)


# 発表用：検索条件を人間に読みやすい形で表示
gbif_conditions <- data.frame(
  condition = c(
    "Taxa",
    "Coordinates",
    "Occurrence status",
    "Year",
    "Excluded basis of record"
  ),
  value = c(
    paste(TAXA, collapse = ", "),
    "present",
    "PRESENT",
    paste0(START_YEAR, "-", END_YEAR),
    "FOSSIL_SPECIMEN"
  )
)

cat("\n--- GBIF download conditions ---\n")
print(gbif_conditions, row.names = FALSE)


# ------------------------------------------------------------
# 8. GBIF: リクエストを準備（実ダウンロードはしない）
# ------------------------------------------------------------
#
# occ_download_prep() はリクエストを組み立てるだけ。
# ただし rgbif 3.8.5 でも GBIF 認証情報は必要。
#
# 重要:
# print(gbif_request) は username / email を表示するため、
# 発表画面では直接 print しない。
# ------------------------------------------------------------

gbif_request <- rgbif::occ_download_prep(
  gbif_predicate,
  format = "SIMPLE_CSV",
  user = GBIF_USER,
  pwd = GBIF_PWD,
  email = GBIF_EMAIL
)

cat(
  "\nGBIF request prepared successfully: ",
  inherits(gbif_request, "occ_download_prep"),
  "\n",
  sep = ""
)


# ------------------------------------------------------------
# 9. GBIF: 実際の大量ダウンロード
# ------------------------------------------------------------
#
# 発表中は RUN_GBIF_DOWNLOAD = FALSE のままにする。
#
# 「この occ_download() を実行するとGBIF側で処理が始まります。
#   時間がかかるので、今日はあらかじめ取得したものを使います」
# と説明して3分クッキングへ。
# ------------------------------------------------------------

if (RUN_GBIF_DOWNLOAD) {

  gbif_job <- rgbif::occ_download(
    gbif_predicate,
    format = "SIMPLE_CSV",
    user = GBIF_USER,
    pwd = GBIF_PWD,
    email = GBIF_EMAIL
  )

  # ダウンロードkey、DOI、citation等が表示される
  # Do not print the request object (it may contain account information).

  # GBIF側の処理完了を待つ
  rgbif::occ_download_wait(gbif_job)

  # zipをローカルへ保存
  gbif_zip <- rgbif::occ_download_get(
    gbif_job,
    path = OUT_DIR,
    overwrite = TRUE
  )

  # Rへ読み込む
  gbif_dat <- rgbif::occ_download_import(gbif_zip)

  cat(
    "\nGBIF records: ",
    format(nrow(gbif_dat), big.mark = ","),
    "\n",
    sep = ""
  )

  # 元zipはそのまま保持。
  # QGISで使うならCSVとして書き出してもよい。
  readr::write_csv(
    gbif_dat,
    file.path(OUT_DIR, "GBIF_Peracarida_2023_2025.csv")
  )

  # GBIF Download DOI / citation
  # rgbif 3.8.5 では gbif_citation() に occ_download オブジェクトを
  # 直接渡すのではなく、occ_download_get() の返り値を渡す。
  cat("\n--- GBIF citation ---\n")
  print(rgbif::gbif_citation(gbif_zip))

  # 別法：download key から metadata を取得して citation を出すこともできる
  # gbif_meta <- rgbif::occ_download_meta(gbif_job$key)
  # print(rgbif::gbif_citation(gbif_meta))
}



}

# ============================================================
# PART C: OBIS + GBIF をR上で統合
# ============================================================
#
# 方針:
# - OBIS 3分類群をまず1つにまとめる
# - GBIF と共通して使う列をそろえる
# - source を残して OBIS / GBIF を識別できるようにする
# - この段階では重複除去しない
#   （OBIS と GBIF の間に同一 occurrence が含まれる可能性があるため、
#    occurrenceID や dataset 情報を残して後のQCで判定する）
# ============================================================


# ------------------------------------------------------------
# 10. OBIS 3分類群を統合
# ------------------------------------------------------------

OBIS_FILES <- file.path(
  OUT_DIR,
  paste0(
    "OBIS_",
    TAXA,
    "_2023_2025_QGIS.csv"
  )
)

missing_obis <- OBIS_FILES[!file.exists(OBIS_FILES)]

if (length(missing_obis) > 0) {
  stop("Missing OBIS inputs. Download them or check OUT_DIR:\n",
       paste(missing_obis, collapse = "\n"))
}

obis_files_found <- OBIS_FILES[file.exists(OBIS_FILES)]

if (length(obis_files_found) > 0) {

  obis_merged <- lapply(
    obis_files_found,
    readr::read_csv,
    show_col_types = FALSE
  ) |>
    dplyr::bind_rows() |>
    dplyr::mutate(source = "OBIS")

  cat(
    "\nOBIS merged records: ",
    format(nrow(obis_merged), big.mark = ","),
    "\n",
    sep = ""
  )

} else {
  obis_merged <- NULL
}


# ------------------------------------------------------------
# 11. Load an explicit local GBIF file when not downloading.
# No network request or credentials are needed for this branch.
# ------------------------------------------------------------
if (!RUN_GBIF_DOWNLOAD) {
  if (!file.exists(GBIF_LOCAL_INPUT)) {
    stop("GBIF input not found: ", GBIF_LOCAL_INPUT,
         "\nSet GBIF_LOCAL_INPUT or enable RUN_GBIF_DOWNLOAD after checking the query.")
  }
  if (grepl("[.]zip$", GBIF_LOCAL_INPUT, ignore.case = TRUE)) {
    gbif_dat <- rgbif::occ_download_import(GBIF_LOCAL_INPUT)
  } else {
    gbif_dat <- readr::read_csv(GBIF_LOCAL_INPUT, show_col_types = FALSE)
  }
}

if (is.null(obis_merged) || is.null(gbif_dat) || nrow(obis_merged) == 0 || nrow(gbif_dat) == 0) {
  stop("Both OBIS and GBIF inputs must contain records before merging.")
}

if (!is.null(gbif_dat)) {

  gbif_dat <- gbif_dat |>
    dplyr::mutate(source = "GBIF")

  cat(
    "GBIF records: ",
    format(nrow(gbif_dat), big.mark = ","),
    "\n",
    sep = ""
  )
}


# ------------------------------------------------------------
# 12. OBIS / GBIF の列をそろえる
# ------------------------------------------------------------
#
# QGIS表示と後のQCで使いやすい列を残す。
# any_of() を使うので、片方のDBに存在しない列があってもエラーにならない。
#
# datasetID / occurrenceID / catalogNumber 等は
# 後で重複を確認するため残しておく。
# ------------------------------------------------------------

COMMON_FIELDS <- c(
  "source",
  "id",
  "dataset_id",
  "gbifID",
  "datasetKey",
  "publishingOrgKey",
  "rightsHolder",
  "license",
  "occurrenceID",
  "catalogNumber",
  "scientificName",
  "acceptedScientificName",
  "species",
  "genus",
  "family",
  "order",
  "decimalLongitude",
  "decimalLatitude",
  "coordinateUncertaintyInMeters",
  "year",
  "month",
  "day",
  "eventDate",
  "depth",
  "minimumDepthInMeters",
  "maximumDepthInMeters",
  "basisOfRecord",
  "datasetName",
  "datasetID",
  "institutionCode",
  "collectionCode",
  "recordedBy",
  "identifiedBy",
  "bibliographicCitation",
  "references",
  "query_taxon"
)

# Keep identifiers and rights/attribution fields as text in both sources.
provenance_fields <- c("id", "dataset_id", "gbifID", "datasetKey", "publishingOrgKey",
                       "rightsHolder", "license", "occurrenceID", "datasetID",
                       "recordedBy", "identifiedBy", "bibliographicCitation", "references")
if (!is.null(obis_merged)) {
  obis_merged <- dplyr::mutate(obis_merged, dplyr::across(dplyr::any_of(provenance_fields), as.character))
  obis_for_merge <- obis_merged |>
    dplyr::select(dplyr::any_of(COMMON_FIELDS))
} else {
  obis_for_merge <- NULL
}

if (!is.null(gbif_dat)) {
  gbif_dat <- dplyr::mutate(gbif_dat, dplyr::across(dplyr::any_of(provenance_fields), as.character))
  gbif_for_merge <- gbif_dat |>
    dplyr::select(dplyr::any_of(COMMON_FIELDS))
} else {
  gbif_for_merge <- NULL
}


# ------------------------------------------------------------
# 13. OBIS + GBIF を統合
# ------------------------------------------------------------

merge_list <- Filter(
  Negate(is.null),
  list(obis_for_merge, gbif_for_merge)
)

if (length(merge_list) > 0) {

  dat_raw <- dplyr::bind_rows(merge_list)

  cat("\n========================================\n")
  cat("OBIS + GBIF merged dataset\n")
  cat("========================================\n")

  cat(
    "Total records: ",
    format(nrow(dat_raw), big.mark = ","),
    "\n",
    sep = ""
  )

  if ("source" %in% names(dat_raw)) {
    cat("\nRecords by source:\n")
    print(table(dat_raw$source, useNA = "ifany"))
  }

  if ("order" %in% names(dat_raw)) {
    cat("\nRecords by order:\n")
    print(table(dat_raw$order, useNA = "ifany"))
  }

  if ("year" %in% names(dat_raw)) {
    cat("\nYear range:\n")
    print(range(dat_raw$year, na.rm = TRUE))
  }

  if (
    all(c("decimalLongitude", "decimalLatitude") %in% names(dat_raw))
  ) {
    cat("\nLongitude range:\n")
    print(range(dat_raw$decimalLongitude, na.rm = TRUE))

    cat("\nLatitude range:\n")
    print(range(dat_raw$decimalLatitude, na.rm = TRUE))
  }


  # ----------------------------------------------------------
  # 14. 統合版を保存
  # ----------------------------------------------------------
  #
  # これは「クリーニング前」のraw merge。
  # 重複除去や異常値除去はまだしない。
  # ----------------------------------------------------------

  MERGED_RAW_RDS <- file.path(
    OUT_DIR,
    "OBIS_GBIF_Peracarida_2023_2025_raw_merged.rds"
  )

  MERGED_RAW_CSV <- file.path(
    OUT_DIR,
    "OBIS_GBIF_Peracarida_2023_2025_raw_merged.csv"
  )

  saveRDS(dat_raw, MERGED_RAW_RDS)
  readr::write_csv(dat_raw, MERGED_RAW_CSV)

  cat(
    "\nMerged CSV saved to:\n  ",
    MERGED_RAW_CSV,
    "\n",
    sep = ""
  )

} else {

  dat_raw <- NULL

  warning(
    "Neither OBIS nor GBIF data were available for merging."
  )
}


# ============================================================
# PART D: QGISへ
# ============================================================
#
# ここでR上の処理はいったん終了。
#
# 発表では:
# 「OBISとGBIFのデータをR上で統合すると、今回は約47万件になりました。
#   では、このデータをQGISで地図にして確認します。」
#
# QGISで読み込むファイル:
#   bigdata_demo_output/
#   OBIS_GBIF_Peracarida_2023_2025_raw_merged.csv
#
# X = decimalLongitude
# Y = decimalLatitude
# CRS = EPSG:4326 (WGS 84)
# ============================================================
#
# QGIS
# 1. CSVを「区切りテキストレイヤ」として読み込む
# 2. X = decimalLongitude
# 3. Y = decimalLatitude
# 4. CRS = EPSG:4326 (WGS 84)
# 5. 全球分布を確認
# 6. データの偏り・陸上点・飛び地などを見る
# 7. GEBCO等の raster と重ねる
# 8. 必要なら地理・環境情報を各出現点へ付加
#
# その後:
#
# R
#   duplicate / 欠損 / taxonomy / 外れ値等を処理
#       ↕
# QGIS
#   空間的に怪しいレコードを再確認
#
# 最終的にRへ戻して統計解析へ。
#
#
# 全体フロー
#
# OBIS / GBIF
#      ↓
# ChatGPT でコード生成
#      ↓
# R で大量取得・内容確認
#      ↓
# QGIS で分布確認・環境情報付加
#      ↕
# R でクリーニング
#      ↓
# R で統計解析
#
# ============================================================
