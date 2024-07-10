HEADER  'Back Scattering X-ray Source';
ALLOCATE MP=200000000;
SET  Rand=20781, photon=1, electron=2, positron=3, n=10000.00000000000000000000,  ! Set n to M/num_samples
  mm=1D-3, micron=1D-6, nm=1D-9, mu0=4*Pi*1D-7,
  an=1.25D9, ee=47D6,  gamma=ee/Emass, beta=Sqrt(1-1/(gamma*gamma)), sigmaE=0.003, necut=5.0,   
  sigz=4.25D-12*Cvel, !electron pulse length
  nzcut=5.0, 
  sigmax=30.000*micron, sigmay=30.000*micron, nxcut=5.0, nycut=5.0,
  emitx=(1.5D-6)/(beta*gamma), emity=(1.5D-6)/(beta*gamma),
  betax=sigmax*sigmax/emitx, betay=sigmay*sigmay/emity, alphax=0.0, alphay=0.0,
  laserwl=800.3727261893682*nm, pulseE=1.5, 
  sigmaxL=20.000*micron, sigmayL=20.000*micron, rlx=4*Pi*sigmaxL*sigmaxL/laserwl, rly=4*Pi*sigmaxL*sigmaxL/laserwl, 
  sigt=0.1D-12*Cvel, !laser pulse length
  ntcut=5.0, 
  powerd=0.12727D22, lambar=laserwl/(2*Pi), omegal=Hbarc/lambar, 
  xisq=powerd*mu0*Cvel*(lambar/Emass)^2, xi=Sqrt(xisq),
  eta=omegal*ee/Emass^2, lambda=4*eta, 
  angle=45*Deg,dex=00.000*micron,dey=00.000*micron,
  delay=00.000D-12*Cvel, deviation=0*micron,
  dx=00.000*micron,dy =00.000*micron, dcp=0;  ! dcp=CP-to-IP distance
SET MsgLevel=1;
! BEAM  FILE='1';
BEAM  RIGHT, KIND=electron, NP=n, AN=an, E0=ee,
  TXYS=(0,0,0,0),  GCUTT=ntcut,
  BETA=(betax,betay), EMIT=(emitx,emity), SIGT=sigz, SIGE=sigmaE, SPIN=(0,0,0) ;
LASER LEFT, WAVEL=laserwl, POWERD=powerd,
     TXYS=(-dcp+delay,dx,dy,-dcp),
     E3=(Sin(angle), 0, Cos(angle)), E1=(Cos(angle),0,-Sin(angle)), 
     RAYLEIGH=(rlx,rly), SIGT=sigt, GCUTT = ntcut, STOKES=(0,0,1),
     TDL=(1,1) ;
LASERQED  COMPTON, NPH=0, XIMAX=1.1*xi, LAMBDAMAX=1.1*lambda ;      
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
WRITE BEAM,FILE='X_ray.txt',RIGHT,KIND = photon;
! DRIFT T = 10.0,KIND = photon;
! WRITE BEAM,FILE='rand_315_10.txt',RIGHT,KIND = photon;
STOP;
