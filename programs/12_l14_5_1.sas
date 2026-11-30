/* PROGRAM   12_l14_5_1.sas
   book      Sapling SAS macros, chapter 12: listings
   purpose   Listing 14.5.1 Severe Treatment-Emergent Adverse Events: one line per event
   inputs    ADaM: ADAE (08_adae.sas)
   outputs   out/listings/l14_5_1.rtf, .lst and .csv
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=l14_5_1)

/* The records of the listing, in the order of the listing: the program sorts, %print prints */
DATA l14_5_1;
  SET adam.adae;
  WHERE saffl = 'Y' AND trtemfl = 'Y' AND aesev = 'SEVERE';
  KEEP trt01a trt01an usubjid aeseq aebodsys aedecod astdt astdy aeser aerel;
RUN;

PROC SORT DATA=l14_5_1; BY trt01an usubjid astdt aeseq; RUN;

/* Every record as CSV, then the listing as RTF and as text */
%csv(data=l14_5_1, var=trt01a usubjid aedecod astdt astdy aeser aerel, file=l14_5_1)

TITLE1 "Listing 14.5.1 Severe Treatment-Emergent Adverse Events";
TITLE2 "Population: Safety population";
FOOTNOTE1 J=l "Program: 12_l14_5_1.sas   Output: L14_5_1";
%print(
    data  = l14_5_1
  , by    = trt01a usubjid
  , var   = aebodsys aedecod astdt astdy aeser aerel
  , label = trt01a="Treatment" usubjid="Subject" aebodsys="System organ class" aedecod="Preferred term"
            astdt="Start date" astdy="Day" aeser="Serious" aerel="Related"
  , file  = &spl_out./listings/l14_5_1
)
TITLE;
FOOTNOTE;
