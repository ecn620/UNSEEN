#!/bin/bash
#SBATCH -J cropERA
#SBATCH -p preempt     #check with "sinfo" to submit your jobs to the most available partition
#SBATCH -n 2            #2 cpu cores per job
#SBATCH --mem=2g        #2GB RAM per job
#SBATCH --time=3-00:00:00       #upto 7-00:00:00
#SBATCH --error=cropERA.%j.err #important standard error file
#SBATCH --output=cropERA.%j.out        #important standard output file
#SBATCH --mail-type=END,FAIL,TIME_LIMIT_90 #email optitions
#SBATCH --mail-user=erin.coughlan@tufts.edu


lon1=$1
lon2=$2
lat1=$3
lat2=$4
region=$5

#Here we will input coordinates and extract smaller regions of the file

module load cdo/2.4.1

cdo sellonlatbox,$lon1,$lon2,$lat1,$lat2 /cluster/tufts/coughlanlab/ecough02/ERA5/Temp/dailymax_eraT2m_1980_2022_1degree.nc era5maxtempdaily_${region}.nc
cdo monmax era5maxtempdaily_${region}.nc era5tempmonmax_${region}.nc

#Leah seasonal
#Need to skip the first jan feb because those don't make a season...so we offset by 59 days
#cdo timselmax,120,59 -selmon,11,12,01,02 -del29feb era5maxtempdaily_${region}.nc era5maxdailytempNDJF_Leah_${region}.nc

#cdo sellonlatbox,$lon1,$lon2,$lat1,$lat2 /cluster/tufts/coughlanlab/ecough02/ERA5/Precip/entire_dailyeraTP_1980_2022_1degree.nc era5precipsumdaily_${region}.nc
#cdo monmax -selyear,1981/2022/1 era5precipsumdaily_${region}.nc era5precipmonmax_${region}.nc
#cdo monsum -selyear,1981/2022/1 era5precipsumdaily_${region}.nc era5precipmonsum_${region}.nc

#Repeat for seasonal max precip
#cdo timselmax,120,59 -selmon,11,12,01,02 -del29feb era5precipsumdaily_${region}.nc era5maxdailyprecipNDJF_Leah_${region}.nc



#for i in entire_dailyeraTP dailymax_eraT2m
#yearmax_era5_JJ_Sophia_DOM.nc ERA5_numofcdd7in08_DOM_Sophia.nc4 #dailymax_eraT2m dailysum_eraTP #dailymax_era5_SST #dailymin_era5_SST dailymean_era5_SST  #dailymin_eraT2m dailymax_eraT2m dailysum_eraTP
#do
#For SSTs:
#cdo sellonlatbox,$lon1,$lon2,$lat1,$lat2 ${i}_1980_2022_1degree.nc4 ${i}_${student}_${region}.nc
#For temp etc:
#cdo sellonlatbox,$lon1,$lon2,$lat1,$lat2 ${i}_1980_2022_1degree.nc ${i}_${region}.nc
#For Sophia within region
#cdo fldmean -sellonlatbox,$lon1,$lon2,$lat1,$lat2 ${i} ${i}_${student}_${region}.nc
#done

