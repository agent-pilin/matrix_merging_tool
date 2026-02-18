suppressMessages({
  library(yaml)
  library(dplyr)
  library(data.table)
  library(tidyr)
  library(tidytext)
  library(tibble)
})

# parameters <- read_yaml('/home/scipio/eval_tools/merge_count_tables/config_merge_count_tables.yml')

config_file <- commandArgs(trailingOnly = T)
parameters <- read_yaml(config_file)

input_count_tables <- parameters$input_count_tables
whitelist_files <- parameters$whitelist_files
output_count_table <- parameters$output_count_table
output_log <- parameters$output_log
slice_nb <- parameters$slice_nb
input_format <- parameters$input_format

count_table_list <- mapply(function(current_table_name, current_whitelist_name) {
  cat('read ', current_table_name, '\n')
  current_count_table <- fread(current_table_name, data.table = F, sep = '\t', stringsAsFactors = F)
  if (input_format == 'large') {
    current_count_table <- current_count_table %>% pivot_longer(names_to = 'cell', values_to = 'count', -gene)
  }
  if (current_whitelist_name != 'all') {
    current_whitelist <- fread(current_whitelist_name, data.table = F)$V1
    current_count_table <- current_count_table %>% dplyr::filter(cell %in% current_whitelist)
  }
  return(current_count_table)
}, input_count_tables, whitelist_files, SIMPLIFY = F)


count_table_all <- rbindlist(count_table_list)

count_table_all <- count_table_all %>%
  dplyr::filter(count > 0) %>%
  dplyr::group_by(gene, cell) %>%
  dplyr::summarize(count = sum(count)) %>% as.data.frame

count_table_final <- count_table_all %>% cast_sparse(gene, cell, count)

index_list <- split(1:nrow(count_table_final), sort(rep_len(1:slice_nb, nrow(count_table_final))))

file.create(output_count_table)

invisible({
  lapply(1:length(index_list), function(current_slice) {
    cat('write slice ', current_slice, '\n')
    current_df <- count_table_final[index_list[[current_slice]], ] %>% as.matrix %>% as.data.frame
    current_df <- rownames_to_column(current_df, var = 'gene')
    if (current_slice == 1) {
      fwrite(current_df, output_count_table, sep = '\t', append = F)
    } else {
      fwrite(current_df, output_count_table, sep = '\t', append = T, col.names = F)
    }
    return(NULL)
  })
})

writeLines(c('Merged tables:', input_count_tables), output_log)
print('Mission completed.')
