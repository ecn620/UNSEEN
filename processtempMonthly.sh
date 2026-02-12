#!/bin/bash
#SBATCH -J SEAStemp
#SBATCH -p preempt  #check with "sinfo" to submit your jobs to the most available partition
#SBATCH -n 2            #2 cpu cores per job
#SBATCH --mem=4g        #2GB RAM per job
#SBATCH --time=02:00:00  #3-00:00:00       #upto 7-00:00:00
#SBATCH --error=SEAStemp.%j.err        #important standard error file
#SBATCH --output=SEAStemp.%j.out       #important standard output file
#SBATCH --mail-type=END,FAIL,TIME_LIMIT_90 #emai
#SBATCH --mail-user=erin.coughlan@tufts.edu

#month=$1        #takes standard input and save it in "month" - this is the initialization month

module load cdo/2.4.1

#TEMPERATURE DATA
for i in 01 02 03 04 05 06 07 08 09 10 11 12
do
for loc in SouthAsia #Nepal #SAF
do
#Make grib file into netcdf
cdo -f nc copy SEAS5_daymaxtemp_${i}_${loc}.grib SEAS5_daymaxtemp_${i}_${loc}.nc4

#The data records from the previous day, so shift by 1 min to appears on previous day
cdo shifttime,-1min SEAS5_daymaxtemp_${i}_${loc}.nc4 SEAS5_daymaxtemp_${i}_${loc}_correct.nc4
rm SEAS5_daymaxtemp_${i}_${loc}.nc4

#For NASA we need monthly max
cdo monmax SEAS5_daymaxtemp_${i}_${loc}_correct.nc4 SEAS5_monmaxtemp_${i}_${loc}.nc4

#Now split up the files by months
for fcstmon in 01 02 03 04 05 06 07 08 09 10 11 12
do
cdo selmon,${fcstmon} SEAS5_monmaxtemp_${i}_${loc}.nc4 SEAS5_monmaxtemp_init${i}_fcst${fcstmon}_${loc}.nc4
done

#Wrap up the original initmon and location loop
done
done





#Here is an example file result SEAS5_daymaxtemp_04_MX_Theresa.grib_correct.nc

#For Mexico:
#for i in 02 03 04 05 06 
#do
#loc=MX
#mon1=6
#mon2=7
#mon3=8
#seasdays=92
#seasabbr=JJA
#student=Theresa
#threshold=305.37
#maxormin=max

#For Egypt:
#for i in 04 05 06 07 08 09 
#do
#mon1=9
#mon2=10
#seasdays=61
#loc=EG
#seasabbr=SO
#student=Theresa
#threshold=283.15  don't have mintemps?
#maxormin=min


#For Sophia: example file SEAS5_daymaxtemp_02_NE_Sophia.grib
#for i in 01 02 03 04 05 06
#do
#for loc in NPM NPND SK NE
#do
#mon1=6
#mon2=7
#seasdays=61
#seasabbr=JJ
#student=Sophia
#threshold=308.15  #300.15 #37degc
#maxormin=max

#For Jackie: need to comment out below so it is calculating mintemps instead of maxtemps
#Example file SEAS5_daymintemp_01_H1_Jackie.grib
#Mintemps in Jan+Feb season
#for i in 08 09 10 11 12 01
#do
#for loc in H1 H2 H3 H4 H5 H6
#do
#mon1=1
#mon2=2
#seasdays=59 #31 plus 28 need to delete 29 feb
#seasabbr=JF
#student=Jackie
#threshold=283.15 #10degc
#maxormin=min

#For Dorothy: single months, only one location
#Example file SEAS5_daymaxtemp_01_IN_Dorothy.grib
#Maxtemps per month for March-June
#Repeat this code for each of the commented out sections
#for i in 12 01 02 03 04 05 06 #11 12 01 02 03 04 05  #10 11 12 01 02 03 04  #09 10 11 12 01 02 03
#do
#mon1=6 #5 #4 #3
#seasdays=30  #31 #30 #31
#seasabbr=Jun

#student=Dorothy
#maxormin=max
#loc=IN

#Now Natalie - freeze-thaw cycles
#Months 10-1 avaiable for three regions example file SEAS5_daymaxtemp_01_NE_Nata.grib
#Both maxtemp and mintemp for each region

#for i in 10 11 12 01
#do
#for loc in NE ON QC
#do
#mon1=1
#mon2=2
#mon3=3
#mon4=4
#seasdays=120 #Need to delete Feb 29 again
#seasabbr=JFMA
#student=Nata
#threshold=273.15 #0degc
#maxormin=max




#Select our months of interest for the season of interest
#cdo selmon,$mon1,$mon2 SEAS5_day${maxormin}temp_${i}_${loc}_${student}.grib_correct.nc SEAS5_${seasabbr}daily${maxormin}temp_${i}_${loc}_${student}.nc  #_interim.nc

#For Jackie and Natalie, need to do this line to get rid of 29 Feb and add "interim" to the end of previous file
#cdo del29feb SEAS5_${seasabbr}daily${maxormin}temp_${i}_${loc}_${student}_interim.nc SEAS5_${seasabbr}daily${maxormin}temp_${i}_${loc}_${student}.nc

#Get the max or min of each season, which has a certain number of consecutive days
#cdo timselmax,$seasdays SEAS5_${seasabbr}daily${maxormin}temp_${i}_${loc}_${student}.nc SEAS5_${seasabbr}${maxormin}temp_${maxormin}_${i}_${loc}_${student}.nc
#cdo timselmin,$seasdays SEAS5_${seasabbr}daily${maxormin}temp_${i}_${loc}_${student}.nc SEAS5_${seasabbr}${maxormin}temp_${maxormin}_${i}_${loc}_${student}.nc

#Calculate days above a threshold
#cdo gtc,$threshold SEAS5_${seasabbr}daily${maxormin}temp_${i}_${loc}_${student}.nc SEAS5_${seasabbr}_daily${maxormin}thresh${threshold}_${i}_${loc}_${student}.nc 
#Or below a threshold
#cdo ltc,$threshold SEAS5_${seasabbr}daily${maxormin}temp_${i}_${loc}_${student}.nc SEAS5_${seasabbr}_daily${maxormin}thresh${threshold}_${i}_${loc}_${student}.nc
#Count how many days in that season
#cdo timselsum,$seasdays SEAS5_${seasabbr}_daily${maxormin}thresh${threshold}_${i}_${loc}_${student}.nc SEAS5_${seasabbr}_nthresh${threshold}_${i}_${loc}_${student}.nc
#rm SEAS5_${seasabbr}_daily${maxormin}thresh${threshold}_${i}_${loc}_${student}.nc

#Special code for Natalie to count freeze-thaw cycles
#cdo add SEAS5_${seasabbr}_dailymaxthresh${threshold}_${i}_${loc}_${student}.nc SEAS5_${seasabbr}_dailyminthresh${threshold}_${i}_${loc}_${student}.nc SEAS5_${seasabbr}_sumdailyfreezethaw_${i}_${loc}_${student}.nc
#cdo gtc,1 SEAS5_${seasabbr}_sumdailyfreezethaw_${i}_${loc}_${student}.nc SEAS5_${seasabbr}_dailyfreezethaw_${i}_${loc}_${student}.nc
#cdo timselsum,$seasdays SEAS5_${seasabbr}_dailyfreezethaw_${i}_${loc}_${student}.nc SEAS5_${seasabbr}_nfreezethaw_${i}_${loc}_${student}.nc

#rm SEAS5_${seasabbr}_sumdailyfreezethaw_${i}_${loc}_${student}.nc
#rm SEAS5_${seasabbr}_dailyfreezethaw_${i}_${loc}_${student}.nc

#done
#done


#Special code to crop Dorothy's results
#The files look like this: SEAS5_Junmaxtemp_max_01_IN_Dorothy.nc
#for i in SEAS5_*maxtemp_max_*_IN_Dorothy.nc
#do
#cdo mul $i /cluster/tufts/nutr0497class/shared/dorothy_mask/realdorothymask.nc ${i}_mask.nc
#done 


