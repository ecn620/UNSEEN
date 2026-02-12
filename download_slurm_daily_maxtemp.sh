#!/bin/bash
#SBATCH -J SEAS5tempdailydown
#SBATCH -p preempt	#check with "sinfo" to submit your jobs to the most available partition
#SBATCH -n 2		#2 cpu cores per job
#SBATCH --mem=2g	#2GB RAM per job
#SBATCH --time=3-00:00:00	#upto 7-00:00:00
#SBATCH --error=SEAStempdailydown.%j.err	#important standard error file
#SBATCH --output=SEAStempdailydown.%j.out	#important standard output file
#SBATCH --mail-type=END,FAIL,TIME_LIMIT_90 #emai
#SBATCH --mail-user=erin.coughlan@tufts.edu

#load module 
module load anaconda/2021.05

#This is activating my credentials with copernicus
#you will need to follow these instructions for this to work: https://cds.climate.copernicus.eu/api-how-to
source activate cdsapi

#month=$1	#takes standard input and save it in "month"
##This is the month of initialization of the forecast
#top=$2
#left=$3
#bottom=$4
#right=$5
#locname=$6

python extract_daily_maxtemp_ouaga.py
#python extract_daily_maxtemp_loc.py $month $top $left $bottom $right $locname 
