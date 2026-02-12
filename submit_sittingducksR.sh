#This will submit a nc file that was created using distgrid to slurm to run the R sitting ducks code
for i in {00000..00011}
do
	echo $i
	sbatch sendsittingducksR.sh $i SouthAsia temp MERRA2
        sbatch sendsittingducksR.sh $i SouthAsia temp era5
	sbatch sendsittingducksR.sh $i SEAsia precip CHIRPS
        sbatch sendsittingducksR.sh $i SAF_big precip CHIRPS


done
