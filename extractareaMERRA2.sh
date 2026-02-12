#!/bin/bash
#SBATCH -J cropMERRA
#SBATCH -p preempt     #check with "sinfo" to submit your jobs to the most available partition
#SBATCH -n 2            #2 cpu cores per job
#SBATCH --mem=2g        #2GB RAM per job
#SBATCH --time=3-00:00:00       #upto 7-00:00:00
#SBATCH --error=cropMERRA.%j.err #important standard error file
#SBATCH --output=cropMERRA.%j.out        #important standard output file
#SBATCH --mail-type=END,FAIL,TIME_LIMIT_90 #email optitions
#SBATCH --mail-user=erin.coughlan@tufts.edu


lon1=$1
lon2=$2
lat1=$3
lat2=$4
region=$5

#Here we will input coordinates and extract smaller regions of the file

module load cdo/2.4.1

#Crop the region of interest
#cdo sellonlatbox,$lon1,$lon2,$lat1,$lat2 /cluster/tufts/coughlanlab/ecoiugh02/MERRA/tmax/MERRA2_tmax_global_all19802024.nc4 ./MERRA2temp_${region}.nc

#This is mostly irrelevant?
#cdo monmax MERRA2temp_${region}.nc MERRA2tempmonmax_${region}.nc

#Let's regrid the results - conservative remapping for CHIRPS because grid sizes are so different
#See this video: https://www.youtube.com/watch?v=79o6DXr_3zM
#cdo remapcon,SEAS5_dayprecip_06_${region}.nc4 allCHIRPS_${region}.nc allCHIRPS_${region}_1degree.nc
#cdo monmax allCHIRPS_${region}_1degree.nc allCHIRPS_${region}_monmax_1degree.nc
#cdo timmax allCHIRPS_${region}_1degree.nc allCHIRPS_${region}_timmax_1degree.nc

#For MERRA2, let's do bilinear, because the grid is about half the size
#I think we should do the interpolation first, then the monmax
cdo remapbil,SEAS5_monmaxtemp_01_${region}.nc4 MERRA2temp_${region}.nc MERRA2temp_${region}_1degree.nc
cdo monmax MERRA2temp_${region}_1degree.nc MERRA2tempmonmax_${region}_1degree.nc

