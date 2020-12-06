	RECURSIVE SUBROUTINE EVUFNBL(FNAME,K1,X,NV,GSTRX,Y,
     %           IRTN,IERARG,ERRMSG)
C  Beamline Functions
C     'Beta','Alpha','Eta','Etaprime','Nu'
C  IRTN=0  normal
C       1  warning (ERRMSG)
C     101  Wrong number of arguments
C     102  Range of the IERARG-th argument invalid
C     103  Type (float/char) of the IERARG-th argument mismatch
C     200  Others. (ERRMSG)
	USE FLCHTYP
	USE BEAMLN
	USE MATCHMOD
      IMPLICIT NONE
      INTEGER K1,NV,IRTN,IERARG
      TYPE(FLCHTYPE) Y,X(NV)
      CHARACTER*(*) FNAME,GSTRX,ERRMSG
	INCLUDE 'include/transpcm.h'
	INTEGER N1,N2,IDBL1
	REAL(8) APERT1(2)

	IF(NV.GE.4) THEN
	  IRTN=101
	  RETURN
	ENDIF
	IF(X(1)%L.NE.1) THEN
	  IERARG=1
	  IRTN=103
	  RETURN
	ENDIF
	N1=NINT(X(1)%X)
	IF(N1.NE.1.AND.N1.NE.2) THEN
	  IERARG=1
	  IRTN=102
	  RETURN
	ENDIF
	N1=K1+5*(N1-1)
	IF(NV.LE.1) THEN
	  IF(NSTEPTRANS.GE.0) THEN
		  IDBL1=IDBLTRANS
		ELSE
		  GOTO 952
	  ENDIF
	ELSEIF(NV.LE.2) THEN
        IF(NSTEPTRANS.GE.0) THEN
	    IDBL1=IDBLTRANS
		ELSEIF(IDBLMATCH.GT.0) THEN
	    IDBL1=IDBLMATCH
	  ELSE
		  GOTO 953
	  ENDIF
	ELSE
	  IF(X(3)%L.EQ.1) THEN
	    IDBL1=NINT(X(3)%X)
	    IF(IDBL1.LE.0.OR.IDBL1.GT.NBEAMLINE) GOTO 954
	  ELSE
	    CALL STARTBL(GSTRX(X(3)%C(1):X(3)%C(2)),IDBL1,APERT1)
	    IF(IDBL1.LE.0) GOTO 955
	  ENDIF
	ENDIF
	IF(.NOT.BL(IDBL1)%LTWISS) GOTO 956
	IF(NV.GE.2) THEN
	  IF(X(2)%L.EQ.1) THEN
	    N2=MAX(0,MIN(BL(IDBL1)%NEXP,NINT(X(2)%X)))
	  ELSE
	    CALL GETMAGID(GSTRX(X(2)%C(1):X(2)%C(2)),IDBL1,N2)
	    IF(N2.LE.0) GOTO 958
	  ENDIF
	ELSE
	  N2=NSTEPTRANS
	ENDIF
	Y%X=BL(IDBL1)%TWISS(N1,N2)
	IRTN=0
	RETURN

 952  ERRMSG='2nd arg of '//FNAME//' can be omitted '//
     %  'only in TRANSPORT loop'
	GOTO 990
 953  ERRMSG='3rd arg of '//FNAME//' can be omitted '//
     %  'only in TRANSPORT loop or MATCHING'
	GOTO 990
 954  ERRMSG='Wrong beamline ID number for '//FNAME
 955  ERRMSG='Beamline "'//GSTRX(X(3)%C(1):X(3)%C(2))//'" not fonud.'
	GOTO 990
 956  ERRMSG='Optics not ready for beamline "'
     %    //GSTRX(X(3)%C(1):X(3)%C(2))//'".'
	GOTO 990
 958  ERRMSG='Magnet '//GSTRX(X(2)%C(1):X(2)%C(2))//' not found '//
     %  'in the beamline '//GSTRX(X(3)%C(1):X(3)%C(2))//'.'
      GOTO 990
 990  IRTN=200
	RETURN
	END
