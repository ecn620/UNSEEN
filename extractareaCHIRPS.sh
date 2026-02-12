#!/bin/bash
#SBATCH -J cropCHIRPS
#SBATCH -p preempt     #check with "sinfo" to submit your jobs to the most available partition
#SBATCH -n 2            #2 cpu cores per job
#SBATCH --mem=2g        #2GB RAM per job
#SBATCH --time=3-00:00:00       #upto 7-00:00:00
#SBATCH --error=cropCHIRPS.%j.err #important standard error file
#SBATCH --output=cropCHIRPS.%j.out        #important standard output file
#SBATCH --mail-type=END,FAIL,TIME_LIMIT_90 #email optitions
#SBATCH --mail-user=erin.coughlan@tufts.edu


lon1=$1
lon2=$2
lat1=$3
lat2=$4
region=$5

#Here we will input coordinates and extract smaller regions of the file

module load cdo/2.4.1

#Original call
#for i in /cluster/tufts/coughlanlab/imasuk01/data/chirps/*
###New call that is trying to just get 2024
###for i in precip_2024.nc
#do
#echo $i
#cdo sellonlatbox,$lon1,$lon2,$lat1,$lat2 $i ${i}_CHIRPSyear_${region}.nc
#done

#That made a copy in the other folder, but if I want it in this folder I have to move it
#mv /cluster/tufts/coughlanlab/imasuk01/data/chirps/*_CHIRPSyear_* .

cdo mergetime *_CHIRPSyear_${region}.nc allCHIRPS_${region}.nc
cdo monmax allCHIRPS_${region}.nc allCHIRPS_${region}_monmax.nc
cdo timmax allCHIRPS_${region}.nc allCHIRPS_${region}_timmax.nc

#Let's regrid the results - conservative remapping because grid sizes are so different
#See this video: https://www.youtube.com/watch?v=79o6DXr_3zM
cdo remapcon,SEAS5_dayprecip_06_${region}.nc4 allCHIRPS_${region}.nc allCHIRPS_${region}_1degree.nc
cdo monmax allCHIRPS_${region}_1degree.nc allCHIRPS_${region}_monmax_1degree.nc
#cdo timmax allCHIRPS_${region}_2024_1degree.nc allCHIRPS_${region}_2024_timmax_1degree.nc

#Check bilinear results to compare
#cdo remapbil,SEAS5_monmaxprecip_init01_fcst01_SEAsia.nc4 allCHIRPS_${region}.nc allCHIRPS_${region}_1degreebil.nc
#cdo timmax allCHIRPS_${region}_1degreebil.nc allCHIRPS_${region}_timmax_1degreebil.nc

