/* PROGRAM   05_setup.sas
   book      Sapling SAS macros, chapter 5: the study folder and the data
   purpose   the folders of the study on the SAS server; the SDTM and the reference ADaM
             transport files as SAS data sets
   inputs    &spl_root./sdtm/*.xpt and &spl_root./reference/*.xpt (project sync copies the lab to the SAS server)
   outputs   the folder adam; the SAS data sets of sdtm and reference
   data      the public CDISC pilot study CDISCPILOT01 (pharmaversesdtm, pharmaverseadam): no
             result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

/* the folder of the ADaM data sets: a LIBNAME makes its folder when DLCREATEDIR is on (the
   macros make the output folders out/tlf, out/ard ... themselves) */
OPTIONS DLCREATEDIR;
LIBNAME adam "&spl_root./adam";
OPTIONS NODLCREATEDIR;

/* the transport files as SAS data sets, in the same folders */
%import_xpt(dir=&spl_root./sdtm, members=dm ex ds ae vs lb, out=&spl_root./sdtm)
%import_xpt(dir=&spl_root./reference, members=adsl adae advs adlb, out=&spl_root./reference)

LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;

PROC CONTENTS DATA=sdtm._ALL_ NODS;
RUN;

PROC FREQ DATA=sdtm.dm;
  TABLES arm actarm;
RUN;
