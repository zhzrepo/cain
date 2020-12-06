	MODULE LASRDATA

	  INTEGER,PARAMETER:: MLSR=10
C  Laser profile data from file
C  NLSRFL :  number of files. At most 2.
C  LSRDT(i,l):  data for i-th file of l-th laser
C               i=1,NLSRFL(l)
C  NDIM   :  Number of independent variable
C  ITYPE  :  Type of variable combination.
C            See TABTYPE
C            NDIM  is the number of characters in
C            in string TABTYPE(ITYPE)
C  NVAL(j) : j=1,NDIM.  Number of abscissa for j-th
C            variable
C  VMM(1,j),VMM(2,j):  the first and last abscissa
C  DVAL(j) : grid interval for j-th variable.
C            DVAL(j)=(VMM(2,j)-VMM(1,j))/NVAL(j)
C  NVDEFINED:  flag if n-vector data stored.
C  PTP     : pointer for power density data
C            aligned as in the array form
C              PTP(NVAL(1),NVAL(2),...)
C  PTPNV   : pointer for n-vector data
C              PTPNV(2 or 3,NVAL(1),NVAL(2),...)
	  INTEGER,PARAMETER:: MAXNDIM=4
C       MAXNDIM is the maximum length of the character string TABTYPE.
C       This is equal to the maximum dimension of the table.
        TYPE LASERDATA
			REAL(8) VALMM(2,MAXNDIM), DVAL(MAXNDIM)
			REAL(8), POINTER :: PTP(:),PTPNV(:,:)
			INTEGER NDIM,ITYPE
			INTEGER NVAL(MAXNDIM)
			LOGICAL NVDEFINED
        END TYPE

	  INTEGER NLSRFL(MLSR)
	  TYPE(LASERDATA) LSRDT(2,MLSR)
	
	  CHARACTER*(MAXNDIM) TABTYPE(5)/'L','XYZ','RZ','LXYZ','LRZ'/
C      L indicates ct-z
	  INTEGER NCTABTYPE(5)/1,3,2,4,3/
	  INTEGER NDIMTRANS(5)/0,2,1,2,1/

	END MODULE LASRDATA
