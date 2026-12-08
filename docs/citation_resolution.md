# Citation resolution (draft)

`audit/obis_citation_candidates.csv` deduplicates the archived query metadata by OBIS UUID. It is a candidate list, not proof of use. Run `Rscript scripts/04_resolve_citations.R /path/to/bigdata_demo_output` from the package root to count UUIDs in the original RDS files and match the archived citations. Inspect missing IDs and citations before publication. The R script has not been run in this environment. Metadata retrieved now is not necessarily identical to the original snapshot.

GBIF download key: 0045170-260806074905277. Citation supplied by the author: GBIF.org (30 August 2026) GBIF Occurrence Download https://doi.org/10.15468/dl.8w3t5h; independently verified on 2026-12-08 using https://www.gbif.org/occurrence/download/0045170-260806074905277 or https://api.gbif.org/v1/occurrence/download/0045170-260806074905277 . Cite the original download DOI, not a guessed DOI. The provided SIMPLE_CSV archive contains only the occurrence table. No new download is needed to retrieve metadata.

References for metadata resolution:
- https://obis.org/data/access/
- https://github.com/iobis/obis-open-data (licenses.tsv)
- https://techdocs.gbif.org/en/data-use/api-downloads
- https://www.gbif.org/citation-guidelines

## RDS audit
The three original OBIS RDS files were inspected directly as gzip-compressed R XDR serializations. Three consecutive character vectors of the expected row count were identified, matching the adjacent column names id, dataset_id, node_id. The middle vector was counted for each taxon. All 109 distinct dataset IDs match the archived metadata exactly (40,658 rows). 90 citations are populated; 19 remain missing. See audit/obis_actual_datasets.csv. This targeted extraction is not a general RDS reader.

GBIF citation supplied by the author: GBIF.org (30 August 2026) GBIF Occurrence Download https://doi.org/10.15468/dl.8w3t5h

## v0.6 reference draft
All 109 datasets now have a usable reference draft in audit/obis_release_citations.csv. Original citation fields are unchanged. 90 are archived provider citations; 19 are constructed title/URL references, including a richer VLIZ reference based on the supplied IPT printout. Missing provider citations remain flagged, not represented as official citations. DOI resolver access failed during this revision. GBIF DOI is author-supplied; Natural England identifier is archived. Previously discussed DOI candidates for PNMIR and UNIS are not incorporated without re-verification.

## v0.3 publication update (2026-12-08)
GBIF's official API and DataCite confirm the download DOI, 427,106 records, 462 datasets and date. All 462 dataset IDs and counts match the practice CSV, and all have dataset DOIs; 126 lack provider citation strings in the official export. The published practice archive contains the official export, attribution crosswalk, reviewed OBIS citations, and remaining limitations. Earlier draft notes above describe historical verification status. [Published archive](https://github.com/tomonorisekioka/marine-biodiversity-data-workflow/releases/download/practice-data-v0.3/practice_data_v03.zip).
