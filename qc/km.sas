/* Sapling SAS lab | Check %km | 1.11.0
   The Kaplan-Meier medians of the aml data, published values and the limits of PROC
   LIFETEST and survfit written in the test

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Maintained n 11, events 7, median 31 (published); Nonmaintained n 12, events 11,
   median 23 (published). The limits are those of the procedure (SAS) / of
   survival::survfit (R) (published by survfit: Maintained (18, 48), Nonmaintained (8,
   33)). Text of the median "31.0".
   Basis
   Published values (Miller 1981; the survival package); SAS: PROC LIFETEST called
   directly; R: survival::survfit.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/km.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/km.sas
*/
%INCLUDE "_checks.sas";
%qc_open(km)

/* The aml data (Miller 1981): time in weeks, cnsr 1 = censored; sex and site made up (site S1: the first six subjects of each group) */
DATA qc_s_aml;
  LENGTH usubjid $8 x $16 sex $1 site $2;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ x $ xn time cnsr sex $ site $;
DATALINES4;
A01|Maintained|1|9|0|M|S1
A02|Maintained|1|13|0|F|S1
A03|Maintained|1|13|1|M|S1
A04|Maintained|1|18|0|F|S1
A05|Maintained|1|23|0|M|S1
A06|Maintained|1|28|1|F|S1
A07|Maintained|1|31|0|M|S2
A08|Maintained|1|34|0|F|S2
A09|Maintained|1|45|1|M|S2
A10|Maintained|1|48|0|F|S2
A11|Maintained|1|161|1|M|S2
A12|Nonmaintained|2|5|0|F|S1
A13|Nonmaintained|2|5|0|M|S1
A14|Nonmaintained|2|8|0|F|S1
A15|Nonmaintained|2|8|0|M|S1
A16|Nonmaintained|2|12|0|F|S1
A17|Nonmaintained|2|16|1|M|S1
A18|Nonmaintained|2|23|0|F|S2
A19|Nonmaintained|2|27|0|M|S2
A20|Nonmaintained|2|30|0|F|S2
A21|Nonmaintained|2|33|0|M|S2
A22|Nonmaintained|2|43|0|F|S2
A23|Nonmaintained|2|45|0|M|S2
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%km(data=qc_s_aml, var=time, by=x, cnsr=cnsr, out=o)
PROC LIFETEST DATA=qc_s_aml CONFTYPE=LINEAR PLOTS=NONE;
  TIME time * cnsr(1);
  STRATA x;
  ODS OUTPUT Quartiles=q;
RUN;
DATA _null_;
  SET q;
  WHERE percent = 50;
  IF x = 'Maintained' THEN DO;
    CALL SYMPUTX('e_ml', lowerlimit);
    CALL SYMPUTX('e_mu', upperlimit);
  END;
  ELSE DO;
    CALL SYMPUTX('e_nl', lowerlimit);
    CALL SYMPUTX('e_nu', upperlimit);
  END;
RUN;
%qc_num(data=o, where=%STR(x = 'Maintained' and stat = 'n'), expect=11)
%qc_num(data=o, where=%STR(x = 'Maintained' and stat = 'events'), expect=7)
%qc_num(data=o, where=%STR(x = 'Maintained' and stat = 'median'), expect=31)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'n'), expect=12)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'events'), expect=11)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'median'), expect=23)
%qc_num(data=o, where=%STR(x = 'Maintained' and stat = 'lcl'), expect=&e_ml.)
%qc_num(data=o, where=%STR(x = 'Maintained' and stat = 'ucl'), expect=&e_mu.)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'lcl'), expect=&e_nl.)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'ucl'), expect=&e_nu.)
%qc_text(data=o, where=%STR(x = 'Maintained' and stat = 'median'), expect='31.0')

%qc_report(km, 11)
