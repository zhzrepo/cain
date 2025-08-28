#!/bin/bash

# Function to generate a random positive odd integer
generate_random_odd() {
    echo $(( RANDOM | 1 ))
}

# Function to generate Gaussian random numbers using Box-Muller transform
generate_gaussian() {
    u1=$(awk -v seed="$RANDOM" 'BEGIN{srand(seed); print rand()}')
    u2=$(awk -v seed="$RANDOM" 'BEGIN{srand(seed); print rand()}')
    z0=$(awk -v u1="$u1" -v u2="$u2" 'BEGIN{print sqrt(-2 * log(u1)) * cos(2 * atan2(0, -1) * u2)}')
    echo $z0
}

# Get the number of samples from the arguments
num_samples=$1
# Get the number of macroparticles from the arguments
M=$2

# Calculate n
n=$(echo "$M / $num_samples" | bc -l)

# Parameters for Gaussian distribution
mean=800   # Mean (800 nm)
stddev=$(echo "$mean * 0.02" | bc) # Standard deviation (2% of mean)

# Generate Gaussian distribution data
gaussian_wavelengths=()
for (( i=0; i<num_samples; i++ ))
do
    gauss=$(generate_gaussian)
    wavelength=$(awk -v mean="$mean" -v stddev="$stddev" -v gauss="$gauss" 'BEGIN{print mean + stddev * gauss}')
    gaussian_wavelengths+=($wavelength)
done

# Start timer
start_time=$(date +%s)

# 1/10 of num_samples
progress_interval=$(( num_samples / 10 ))

# Loop over each wavelength value and run CAIN
for (( i=0; i<num_samples; i++ ))
do
    # Current wavelength value
    laserwl=${gaussian_wavelengths[$i]}
    # Generate a random positive odd integer for Rand
    rand=$(generate_random_odd)

    # Write the data to scatter.i file
    cat <<EOL > scatter${SLURM_ARRAY_TASK_ID}.i
HEADER  'Back Scattering X-ray Source';
ALLOCATE MP=200000000;
SET  Rand=${rand}, photon=1, electron=2, positron=3, n=${n},  ! Set n to M/num_samples
  mm=1D-3, micron=1D-6, nm=1D-9, mu0=4*Pi*1D-7,
  an=1.25D9, ee=47D6,  gamma=ee/Emass, beta=Sqrt(1-1/(gamma*gamma)), sigmaE=0.003, necut=5.0,   
  sigz=10D-12*Cvel, !electron pulse length
  nzcut=5.0, 
  sigmax=30.000*micron, sigmay=30.000*micron, nxcut=5.0, nycut=5.0,
  emitx=(1.5D-6)/(beta*gamma), emity=(1.5D-6)/(beta*gamma),
  betax=sigmax*sigmax/emitx, betay=sigmay*sigmay/emity, alphax=0.0, alphay=0.0,
  laserwl=${laserwl}*nm, pulseE=1.5, 
  sigmaxL=10.000*micron, sigmayL=10.000*micron, rlx=4*Pi*sigmaxL*sigmaxL/laserwl, rly=4*Pi*sigmayL*sigmayL/laserwl, 
  sigt=0.1D-12*Cvel, !laser pulse length
  ntcut=5.0, 
  powerd=0.50908D22, lambar=laserwl/(2*Pi), omegal=Hbarc/lambar, 
  xisq=powerd*mu0*Cvel*(lambar/Emass)^2, xi=Sqrt(xisq),
  eta=omegal*ee/Emass^2, lambda=4*eta, 
  angle=180*Deg,dex=00.000*micron,dey=00.000*micron,
  delay=00.000D-12*Cvel, deviation=0*micron,
  dx=00.000*micron,dy =00.000*micron, dcp=0;  ! dcp=CP-to-IP distance
SET MsgLevel=1;
! BEAM  FILE='1';
BEAM  RIGHT, KIND=electron, NP=n, AN=an, E0=ee,
  TXYS=(0,0,0,0),  GCUTT=ntcut,
  BETA=(betax,betay), EMIT=(emitx,emity), SIGT=sigz, SIGE=sigmaE, SPIN=(0,0,0) ;
LASER LEFT, WAVEL=laserwl, POWERD=powerd,
     TXYS=(-dcp+delay,dx,dy,-dcp),
     E3=(Sin(angle), 0, Cos(angle)), E1=(Cos(angle), 0, -Sin(angle)), 
     RAYLEIGH=(rlx,rly), SIGT=sigt, GCUTT = ntcut, STOKES=(0,0,1),
     TDL=(1,1) ;
LASERQED  COMPTON, NPH=0, XIMAX=1.1*xi, LAMBDAMAX=1.1*lambda, PMAX=1 ;      
SET MsgLevel=0;  FLAG OFF ECHO;
SET  it=0;
PRINT CPUTIME;
PUSH  Time=(-(ntcut*sigt+nzcut*sigz)/2-dcp+delay/2,(ntcut*sigt+nzcut*sigz)/2-dcp+delay/2,500);
     IF Mod(it,100)=0;
       PRINT Time;
     ENDIF;
     SET it=it+1;
ENDPUSH;
DRIFT T = 1.0,KIND = photon;
WRITE BEAM,FILE='X_ray${SLURM_ARRAY_TASK_ID}.txt',RIGHT,KIND = photon;
! DRIFT T = 10.0,KIND = photon;
! WRITE BEAM,FILE='rand_315_10.txt',RIGHT,KIND = photon;
STOP;
EOL

    # Run CAIN program and redirect output to a temporary file
    ./cain.exe < scatter${SLURM_ARRAY_TASK_ID}.i > cain_output${SLURM_ARRAY_TASK_ID}.log 2>&1

    # Append X_ray.txt contents (from the second line onward) to X_ray_Gaussian.txt
    tail -n +2 X_ray${SLURM_ARRAY_TASK_ID}.txt >> Total_X_ray_Gaussian_${SLURM_ARRAY_TASK_ID}.txt

    # Print progress every 100 iterations
    if (( (i + 1) % progress_interval == 0 )); then
        echo "Completed $((i + 1)) out of $num_samples runs"
    fi
done

# Calculate and print total runtime
end_time=$(date +%s)
runtime=$((end_time - start_time))
echo "Total runtime: $runtime seconds"

echo "CAIN simulations completed and results appended to Total_X_ray_Gaussian_${SLURM_ARRAY_TASK_ID}.txt"
