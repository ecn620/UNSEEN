module load cdo/2.4.1

#Split the data into chunks
for i in SEAS5_monmaxtemp_init*_SouthAsia.nc4
#for i in SEAS5_monmaxprecip_init*_SEAsia.nc4 SEAS5_monmaxprecip_init*_SAF_big.nc4
do
	cdo distgrid,4,3 $i $i
done

#Also obs
#cdo distgrid,4,3 era5tempmonmax_SouthAsia.nc era5tempmonmax_SouthAsia.nc
#cdo distgrid,4,3 allCHIRPS_SEAsia_monmax_1degree.nc CHIRPSprecipmonmax_SEAsia.nc
#cdo distgrid,4,3 allCHIRPS_SAF_big_monmax_1degree.nc CHIRPSprecipmonmax_SAF_big.nc
#cdo distgrid,4,3 MERRA2tempmonmax_SouthAsia_1degree.nc MERRA2tempmonmax_SouthAsia.nc


#can I split the USA data into small pieces
#for i in SEAS5_monmaxprecip_init*_USA.nc4
#do
#cdo distgrid,6,2 $i $i
#done

#Also obs
#cdo distgrid,6,2 allCHIRPS_USA_monmax_1degree.nc allCHIRPS_USA_monmax_1degree.nc
#cdo distgrid,6,2 era5precipmonmax_USA.nc era5precipmonmax_USA.nc

