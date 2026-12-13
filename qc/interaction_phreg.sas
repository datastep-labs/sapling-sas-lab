/* Sapling SAS lab | Check %interaction_phreg | 1.11.0
   The likelihood-ratio test of treatment by sex, against two fits written in the test

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   p = 1 - CHI2(LR; 1) as the direct fits, to 1E-6 relative (iterative fits). One row.
   Basis
   SAS: PROC PHREG called directly; R: survival::coxph.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_phreg.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/interaction_phreg.sas
*/
%INCLUDE "_checks.sas";
%qc_open(interaction_phreg)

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
%interaction_phreg(data=qc_s_aml, var=time, by=x, factor=sex, cnsr=cnsr, out=o)
PROC PHREG DATA=qc_s_aml;
  CLASS x sex;
  MODEL time * cnsr(1) = x sex / TIES=EFRON;
  ODS OUTPUT FitStatistics=f0;
RUN;
PROC PHREG DATA=qc_s_aml;
  CLASS x sex;
  MODEL time * cnsr(1) = x sex x * sex / TIES=EFRON;
  ODS OUTPUT FitStatistics=f1;
RUN;
DATA _null_;
  MERGE f0(RENAME=(withcovariates=r)) f1(RENAME=(withcovariates=f));
  WHERE criterion = '-2 LOG L';
  CALL SYMPUTX('e_p', 1 - PROBCHI(r - f, 1));
RUN;
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=&e_p., tol=1E-6)

%qc_report(interaction_phreg, 2)
