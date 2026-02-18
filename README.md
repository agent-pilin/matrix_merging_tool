# Count table merge tool

This tool is designed to merge **two or more** count tables in **long** or **large** format. That can be count tables corresponding to partitions of one sample or different samples.

### Input

Input file is the yaml file with input parameters:

* **input_count_tables:** list of count table filenames to merge. **Attention:** the gene names in input count tables must have the same format (f.e. symbol or ensemble) for correct merging.

* **whitelist_files:** list of whitelist names for selecting barcodes in input count tables. You need to specify whitelist file path for **each** input count table, even the whitelists are the same for some or all input count tables. If whitelist is not needed for a given input count table, write **all**, so all barcodes from this count table will be selected;

* **output_count_table:** output merged count table filename;

* **output_log:** filename of output log file;

* **slice_nb:** how many slices will be used when creating and writing merged count table. Increase this parameter if you have problems with RAM when using this tool;

* **input_format:** format of input count tables (**long** or **large**). All input count tables must have the same format. Count table in **long** format contains **three** columns: **gene**, **cell**, **count**. Count table in **large** format corresponds to classic count table format with each line -- one gene, first column **gene** -- gene name, all other columns -- barcode names.

*Example of long count table format:*

| gene | cell | count |
| --- | --- | --- |
| ENSMUSG00000000001 | AAAACGGCAAGT |	1 |
| ENSMUSG00000000001 |	AAACCTTAACGT | 3 |
| ... |	... |	... |
| ENSMUSG00000118636 |	AGCACTAGACTA | 0 |

*Example of large count table format:*

| gene | AAAACGGCAAGT | AAACCTTAACGT | ... | AGCACTAGACTA |
| --- | --- | --- | --- | --- |
| ENSMUSG00000000001 | 1 | 3 | ... | 0 |
| ENSMUSG00000000028 | 0 | 1 | ... | 1 |
| ... | ... | ... | ... | ... |
| ENSMUSG00000118636 | 0 | 0 | ... | 2 |

### Output

1.  **tsv** file with merged count table;

2. **log** file confirming that the merging is successfully finished and all input count tables are taken into account.



### Launch tool

The tool is R script **merge_count_tables.R.** You can modify and launch shell file **launch_script.sh** or write command directly in the terminal. Before launching shell file, make sure that the file is allowed to execution.

The command looks like:

*Rscript [path_to_merge_count_tables.R] [config_file]*

When the tool is correctly run, you will see the message **"Mission completed."** in the terminal and the output log file is created.

Errors of execution may indicate wrong format of input files or non-existing pathways to files.

Libraries used in the tool: **yaml**, **dplyr**, **data.table**, **tidyr**, **tidytext**, **tibble**.


### General information

The folder **test_result** contains test input and output files of **merge count tool.** The corresponding config file is **config_merge_count_tables.yml**. You can use this config file as template for customer using.
