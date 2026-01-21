require(devtools)
devtools::install_github("jrotzetter/metaphlanToPhyloseq", build_vignettes = TRUE)
require(metaphlanToPhyloseq)
library(dplyr)
library(ggplot2)
require(phyloseq)

setwd("~/microbiota/3TR_SLE/Metagenomics")

metaphlan_dir <- "2_metaphlan_out"
phyloseq_dir <- "5_phyloseq"


####################################################################

dir.create(phyloseq_dir, recursive = T)

single_profile <- list.files(metaphlan_dir, "profiles.txt", full.names = T)

phylo_s <- metaphlan_to_phyloseq(
  mtphlan_profile = single_profile,
  metadata = NULL,
  taxa_lvl = "Species",
  sample_column = NULL,
  use_taxa_names = TRUE,
  merged_profiles = TRUE
)

phylo_g <- metaphlan_to_phyloseq(
  mtphlan_profile = single_profile,
  metadata = NULL,
  taxa_lvl = "Genus",
  sample_column = NULL,
  use_taxa_names = TRUE,
  merged_profiles = TRUE
)

# plot the relative abundances (you can use ggplot2 themes to improve the chart)
plot_bar(phylo_g, fill = "Genus") + 
  theme_minimal() +
  theme(legend.position="right",
        axis.text.x = element_text(angle = 45, hjust = 1),
        legend.text = element_text(size = 8))


# plot two diversity indices as dots for each individual and customize legend and axis-x
plot_richness(phylo_g, measures=c("Simpson", "Shannon"), ) +
  theme_minimal() +
  theme(legend.position="right", axis.text.x = element_text(size = 4, angle = 90, hjust = 1))




