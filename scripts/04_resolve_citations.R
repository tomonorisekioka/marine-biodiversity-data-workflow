# Run from package root; pass the extracted bigdata_demo_output folder as argument.
# Does not download occurrences or alter original data.
args <- commandArgs(trailingOnly=TRUE)
root <- if(length(args)) args[1] else 'bigdata_demo_output'
out <- 'audit/citation_resolution'
dir.create(out, recursive=TRUE, showWarnings=FALSE)
files <- file.path(root, paste0('OBIS_', c('Amphipoda','Isopoda','Tanaidacea'), '_2023_2025_raw.rds'))
stopifnot(all(file.exists(files)))
counts <- lapply(files, function(f) {
  x <- readRDS(f)
  if(!'dataset_id' %in% names(x)) stop('OBIS UUID column absent: ', f)
  ids <- as.character(x$dataset_id)
  data.frame(id=ifelse(is.na(ids)|ids=='', '[MISSING]', ids), stringsAsFactors=FALSE)
})
a <- aggregate(rep(1L,sum(vapply(counts,nrow,integer(1)))), list(id=do.call(rbind,counts)$id),sum)
names(a)[2] <- 'retrieved_records'
m <- read.csv('audit/obis_citation_candidates.csv',check.names=FALSE, colClasses='character')
z <- merge(a,m,by='id',all.x=TRUE,sort=FALSE)
z$occurrence_membership <- ifelse(z$id=='[MISSING]','unresolved','confirmed_in_raw_rds')
z$needs_lookup <- is.na(z$citation)|!nzchar(trimws(z$citation))
write.csv(z,file.path(out,'obis_actual_dataset_register.csv'),row.names=FALSE,na='')
# Optional live metadata for every missing citation, preserving raw JSON for review.
if(requireNamespace('jsonlite',quietly=TRUE)) {
  for(id in z$id[z$needs_lookup & z$id!='[MISSING]']) {
    if(!grepl('^[a-fA-F0-9-]{36}$',id)) next
    tryCatch({
      u <- paste0('https://api.obis.org/v3/dataset?datasetid=',id)
      j <- jsonlite::fromJSON(u,simplifyVector=FALSE)
      jsonlite::write_json(j,file.path(out,paste0('obis_',id,'.json')),auto_unbox=TRUE,pretty=TRUE)
    },error=function(e) message(id,': ',conditionMessage(e)))
    Sys.sleep(0.5)
  }
  tryCatch({
    j <- jsonlite::fromJSON('https://api.gbif.org/v1/occurrence/download/0045170-260806074905277',simplifyVector=FALSE)
    # Save only public citation-related fields, not request/account details.
    jsonlite::write_json(j[intersect(names(j),c('key','doi','created','totalRecords','status'))],file.path(out,'gbif_download_metadata.json'),auto_unbox=TRUE,pretty=TRUE)
  },error=function(e) message('GBIF: ',conditionMessage(e)))
}
