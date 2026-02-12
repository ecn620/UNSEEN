To replicate the gridbox-level UNSEEN analysis, you can follow the following steps that reference a number of scripts
Scripts are either for command-line use in a HPC cluster (using python and CDO) or for R version 4.5.0

# Step 1 prepared the data:
 Download the data using the following files:
 download_submit_daily_precip.sh OR download_submit_daily_temp.sh
 They will call download_slurm_daily_precip.sh or download_slurm_daily_maxtemp.sh
 Which in turn calls extract_daily_maxtemp_loc.py
 The contents of which are from here: https://cds.climate.copernicus.eu/datasets/seasonal-original-single-levels?tab=download
 Once it is downloaded, preprocess by taking monthly maxes
 Using these scripts: processtempMonthly.sh processprecipMonthly.sh
 To make the obs datasets match, use extractareaCHIRPS.sh extractareaERA5.sh extractareaMERRA2.sh
 Finally, split the data into chunks using distgrid in cdo
 distgridpieces.sh

# Step 2 analyzed the data:
 We do the UNSEEN analysis for each gridbox for each of the distgrid chunks in parallel
 Use this script to send the job in parallel: submit_sittingducksR.sh
 Which calls the R script distgridanalysisR450v2.R
 Then it will save the results in two rds files
 And in this script we can open and plot the rds results

# Step 3 visualizes the data:
 The script seasbygridbox_distgrid.R opens the rds results and plots them
 This contains main figure plots, PAGASA analysis, and other diagnostic plots at the bottom
