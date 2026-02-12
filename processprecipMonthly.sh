#!/bin/bash
#SBATCH -J SEASPrecip
#SBATCH -p preempt  #check with "sinfo" to submit your jobs to the most available partition
#SBATCH -n 2            #2 cpu cores per job
#SBATCH --mem=4g        #2GB RAM per job
#SBATCH --time=02:00:00  #3-00:00:00       #upto 7-00:00:00
#SBATCH --error=Preseas.%j.err        #important standard error file
#SBATCH --output=Preseas.%j.out       #important standard output file
#SBATCH --mail-type=END,FAIL,TIME_LIMIT_90 #emai
#SBATCH --mail-user=erin.coughlan@tufts.edu

#month=$1        #takes standard input and save it in "month" - this is the initialization month

module load cdo/2.4.1

#For INNOCENT DATA
#First concatenate the data Innocent already has so it's in the format we expect
#for i in 01 02 03 04 05 06 07 08 09 10 11 12
#do
#cdo cat /cluster/tufts/coughlanlab/imasuk01/data/SEAS5/new_data/precip_*_${i}_na.grb SEAS5_dayprecip_${i}_USA.grib
#done

for i in 01 02 03 04 05 06 07 08 09 10 11 12
do
for loc in SEAsia SAF_big #USA
do
#Make grib file into netcdf
cdo -f nc copy SEAS5_dayprecip_${i}_${loc}.grib SEAS5_dayprecip_${i}_${loc}.nc4

#The variable is precip accumulated since the start of the forecast period, which is strange
#So, we need to create a file of the day before, which we can use to then take the real file and subtract the day before
#So we should add a 0 timestep at the beginning and clip the file by 1
lengthdata=$(cdo ntime SEAS5_dayprecip_${i}_${loc}.nc4)
echo $lengthdata
shortlength="$(($lengthdata-1))"
echo $shortlength

#Now subtract the second dataset from the first one, so we're subtracting the day before each dy
cdo sub -seltimestep,2/$lengthdata/1 SEAS5_dayprecip_${i}_${loc}.nc4 -seltimestep,1/$shortlength/1 SEAS5_dayprecip_${i}_${loc}.nc4 SEAS5_singledayprecip_${i}_${loc}.nc4
#But the problem is that every time we have a new ens member, the number will be negative, so we need to set those back to 0
cdo setrtoc,-1000000,0,0 SEAS5_singledayprecip_${i}_${loc}.nc4 SEAS5_singledayprecipnoneg_${i}_${loc}.nc4
#This also means we have a small error in lead one of each file, but that is ok because we will remove lead one later anyway

#Take the monthly maximums
cdo monmax SEAS5_singledayprecipnoneg_${i}_${loc}.nc4 SEAS5_monmaxprecip_${i}_${loc}.nc4

#And for drought, take the monthly totals
cdo monsum SEAS5_singledayprecipnoneg_${i}_${loc}.nc4 SEAS5_monsumprecip_${i}_${loc}.nc4

#Now split up the files by months
for fcstmon in 01 02 03 04 05 06 07 08 09 10 11 12
do
cdo selmon,${fcstmon} SEAS5_monmaxprecip_${i}_${loc}.nc4 SEAS5_monmaxprecip_init${i}_fcst${fcstmon}_${loc}.nc4
cdo selmon,${fcstmon} SEAS5_monsumprecip_${i}_${loc}.nc4 SEAS5_monsumprecip_init${i}_fcst${fcstmon}_${loc}.nc4
done


done
done





#Here is some analysis for a specific season of interest:
#I might want to repeat this for SAF for purposes of studying drought


#So, we need to take the timestep of Jun 1 0h and subtract the timestep of May 1 at 0h to find the cum precip in between those dates
#Select all the first of the months
#cdo selday,01 SEAS5_dayprecip_${i}_${loc}.nc SEAS5_dayprecip_${i}_${loc}_allday1.nc



#Now, we want to take the June 1 accumulation and subtract March 1 accumulation
#If the month is March, then we have a problem - no March 1 accumulation, because started forecast then
#So in the case of March, June 1 accumulation represents the full MAM season; that's all we need
#if [ ${i} -eq 12 ]
#then
        #Simply assign Jan 1 accumulation as Dec sum for forecast starting Dec 1
#       cdo selmon,01 SEAS5_dayprecip_${i}_${loc}_allday1.nc SEAS5_dayprecip_${i}_${loc}_dec.nc
#else
        #For forecast not starting Dec 1, get Jan 1 accumulation
#       cdo selmon,01 SEAS5_dayprecip_${i}_${loc}_allday1.nc SEAS5_dayprecip_${i}_${loc}_allday1_jan.nc
        #Get Dec 1 accumulation
#       cdo selmon,12 SEAS5_dayprecip_${i}_${loc}_allday1.nc SEAS5_dayprecip_${i}_${loc}_allday1_dec_interim.nc
        #And subtract them to get the true monthly accumulation
#       cdo sub SEAS5_dayprecip_${i}_${loc}_allday1_jan.nc SEAS5_dayprecip_${i}_${loc}_allday1_dec_interim.nc SEAS5_dayprecip_${i}_${loc}_dec.nc
#       rm SEAS5_dayprecip_${i}_${loc}_allday1_jan.nc
#       rm SEAS5_dayprecip_${i}_${loc}_allday1_dec_interim.nc
#fi
#done
#done
