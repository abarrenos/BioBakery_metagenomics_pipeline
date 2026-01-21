#!/bin/bash

cd ~/microbiota/3TR_SLE/Metagenomics

DB_DIR="./databases"

kneaddata_database --download human_genome bowtie2 $DB_DIR
