#!/bin/bash
#This script will call the sbatch file for the month specified, which will run a python script to get the data for the location of interest
#sbatch download_slurm_daily_maxtemp.sh initmon toplat westlon bottomlat eastlon regionname

sbatch download_submit_daily_temp.sh


#Maxtemps in Nepal
#for i in  06 07 08 09 10 11 12 01 05 04 03 02
#do
	#USA
	
	#All South Asia from Pakistan, India, Bangladesh, and Sri Lanka
#	sbatch download_slurm_daily_maxtemp.sh $i 37 60 5 97 SouthAsia
	#Nepal only
	#sbatch download_slurm_daily_maxtemp.sh $i 31 79 26 89 Nepal
#done


#Mintemps in Yazoo County for coldwave analysis, all months
#for i in 01 #07 06 05 04 03 02 08 09 10 11 12
#do
#sbatch download_slurm_daily_mintemp.sh $i 33, -91, 32, -90 Yazoo
#done

#Maxtemps in Southern Africa for Namibia analysis; all months
#for i in 01 07 06 05 04 03 02 08 09 10 11 12
#do
#sbatch download_slurm_daily_maxtemp.sh $i -10 11 -35 50 SAF_big
#done


#Sophia Maxtemps in June-Jul (not Aug and Sep!) for 4 locations
#for i in 01 #07 06 05 04 03 02
#do
#sbatch download_slurm_daily_maxtemp.sh $i 49 -112 45 -104 NPM
#sbatch download_slurm_daily_maxtemp.sh $i 49 -104 46 -97 NPND
#sbatch download_slurm_daily_maxtemp.sh $i 54 -110 49 -101 SK
#sbatch download_slurm_daily_maxtemp.sh $i 45 -76 42 -71 NE
#done

#Theresa Maxtemps in Jun-Aug for Mexico
#for i in 02 03 04 05 06
#do
#sbatch download_slurm_daily_maxtemp.sh $i 20.9 -99.1 17.8 -96.7 MX_Theresa
#done

#Theresa Maxtemps in Sep Oct for Egypt
#for i in 04 05 06 07 08 09
#do
#sbatch download_slurm_daily_maxtemp.sh $i 29.8 29.8 28.9 31.2  EG_Theresa
#done

#Dorothy Maxtemps in Mar Apr May Jun
#for i in 09 10 11 12 01 02 03 04 05 06
#do
#sbatch download_slurm_daily_maxtemp.sh $i 32 63 19 86 IN_Dorothy
#done


#Jackie Mintemps in Jan and Feb for 6 locations
#for i in 01 12 11 10 09 08
#do
#sbatch download_slurm_daily_mintemp.sh $i 16.04 -89.36 14.44 -87.81 H1_Jackie
#sbatch download_slurm_daily_mintemp.sh $i 14.44 -89.36 13.77 -87.81 H2_Jackie
#sbatch download_slurm_daily_mintemp.sh $i 16.04 -87.81 14.44 -86.28 H3_Jackie
#sbatch download_slurm_daily_mintemp.sh $i 14.44 -87.81 12.966 -86.28 H4_Jackie
#sbatch download_slurm_daily_mintemp.sh $i 16.04 -86.28 14.44 -84.74 H5_Jackie
#sbatch download_slurm_daily_mintemp.sh $i 14.44 -86.28 13.77 -84.74 H6_Jackie
#done


#Natalie Mintemps for Jan-Apr for 3 locations
#for i in 01 12 11 10
#do
#sbatch download_slurm_daily_mintemp.sh $i 47 -80 38 -67 NE_Nata
#sbatch download_slurm_daily_mintemp.sh $i 57 -95 42 -75 ON_Nata
#sbatch download_slurm_daily_mintemp.sh $i 62 -79 46 -69 QC_Nata
#done

#Natalie same thing for maxtemps
#for i in 01 12 11 10
#do
#sbatch download_slurm_daily_maxtemp.sh $i 47 -80 38 -67 NE_Nata
#sbatch download_slurm_daily_maxtemp.sh $i 57 -95 42 -75 ON_Nata
#sbatch download_slurm_daily_maxtemp.sh $i 62 -79 46 -69 QC_Nata
#done




