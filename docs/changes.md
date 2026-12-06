# Draft changes and unresolved items
- Original v7 script and four R files copied unchanged to originals/.
- 01: correct obsolete year comments and match the supplied GBIF ZIP filename. Network and authentication dependencies retained.
- 02: extract Part E from updated_speciesQC and add standalone library/path declarations. No change to the underlying QC decisions.
- 03: add coordinate range and literal NA checks, declare maps dependency, add EPSG:4326 full-cell polygon GeoPackage export. Output layer is replaced on rerun.
- Archify: expand explanations and add file references. Some viewer messages fall back to English.
- Original data archive not bundled. Need exact Bio-ORACLE raster metadata, temperature-enriched input, final figures, licensing review, citation review and authorship confirmation.

## v0.6
- Added a separate 109-dataset release reference draft and readable reference list; preserved archived citation columns.
- Added VLIZ IPT-derived citation, version and provenance.
- Described Bio-ORACLE by workshop date rather than guessing release.
- No public deposit performed.

## v0.7
- Added Bio-ORACLE v3.0 reference and DOI consistently across current documentation and interactive workflow. Historical raster remains unverified.

## v0.8
- Added a direct-click instructional drawer to all six nodes, with inputs, steps, checkpoints, original prompts and embedded scripts. Preserved native Archify HTML separately.

## v0.9
- Added detailed expandable beginner guides to all six nodes, with step-by-step actions, success checks, troubleshooting and session-only progress.
- Existing R scripts and native Archify diagram unchanged. Japanese guides only.

## v0.10
Added root START_HERE.html and initial in-app orientation with direct navigation to lesson 01, diagram view and persistent help access. No changes to analysis scripts or lesson content.

## v0.11
全29項目にAI依頼例と実行導線を追加。概要・初期案内・配布入口をAI主導に統一。同梱コードは参考例。解析コード自体は変更なし。

## v0.12
初期長文を廃止し、実画面の強調表示・3ステップ操作チュートリアルに変更。参考コード・取得済みデータで進む代替経路を明示。元データ未同梱。

## v0.13
工程概要を「この工程でやること」に改名。AI依頼例と参考コードを詳細ガイドの外に移動し、初回チュートリアルも直接そこを案内するよう変更。

## v0.14
全29項目の確認ポイントをメイン手順内に直接表示。詳細ガイドを参照する指示と不要な環境置換の注記を削除。解析コードは変更なし。

## v0.15
自由集会当時の原文プロンプトと原典資料を製品外の別アーカイブへ分離。現行のAI依頼例・参考コード・確認ポイントは維持。

## v0.16
- Create an R Script only at the first coding step; reuse it for processing and run short checks in the Console.


## v0.17
- Added beginner-facing system requirements and official software download links to README, catalogue metadata and the collapsible START_HERE section. RAM and disk estimates are not tested minimum specifications. No changes to the interactive workflow or scripts.

## v0.18
- Added English localization for all six stages and 29 interactive steps, including AI prompts, checkpoints, troubleshooting, tour and native diagram.
- Added Japanese/English language switch, preserving stage, drawer, tour and checked items across navigation. Added an English entry page. Reference R scripts remain unchanged.

## v0.19
- Moved ZIP extraction and HTML opening instructions to the README and catalogue download guidance. Removed redundant instructions from both HTML entry pages. Kept the start button, requirements and interactive tour unchanged.

## v0.20
- Removed duplicate Markdown tutorials; simplified entry pages and README.
- Made the 29 main actions specific to their tasks, moved completion checks into the main steps, and placed optional details next to each action.
- Added stage/overall check counts and a lesson-end summary, clarified conditional data skipping, linked actual reference files.
- Aligned AI prompts with inter-stage filenames, fields and package requirements. No analysis settings changed.
- Reference acquisition script: network/credential checks only on GBIF download, explicit local GBIF input, stop on missing input rather than creating a partial merge.
