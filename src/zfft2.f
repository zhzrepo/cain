        SUBROUTINE ZFFT2(CA,MA,M,N,ISGN1,ISGN2)
C  2-dimensional FFT based on FFT routine
C       CALL ZFFT(CA,N,MDIM,ISGN)
C
C       CA      INPUT/OUTPUT MATRIX
C       N       LENGTH OF CA,CB
C       M       LENGTH OF THE FIRST INDEX OF CA AND CB
C
C  CB(I,J) = SUM CA(K,L)*EXP(sgn1*i*2*pi*(I-1)*(K-1)/M)
C                       *EXP(sgn2*i*2*pi*(J-1)*(L-1)/N)
C           over 1<=K<=M, 1<=L<=N, for 1<=I<=M, 1<=J<=N.
C      sign1(2)=1 if ISGN1>=0,  else -1.
C
        IMPLICIT NONE
        INTEGER MA,M,N,ISGN1,ISGN2
        COMPLEX*16 CA(MA,N)

C 
        CALL ZFFTA(CA,MA,M,N,ISGN1)
        CALL ZFFTB(CA,MA,M,N,ISGN2)
        RETURN
        END
