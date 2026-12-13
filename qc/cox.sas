/* Sapling SAS lab | Check %cox | 1.11.0
   The hazard ratio of the aml data, published values and PROC PHREG and coxph written in
   the test

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Published: HR 2.498 (to 2E-4 relative), Wald p 0.0737 (to 5E-5). The HR, its 95% Wald
   limits and p of the procedure / of coxph, to 1E-6 relative (iterative fits; the direct
   fit with XCONV=1E-12, as converged as the macro and coxph). Text of hr "2.50". 4 rows.
   Basis
   Published values (the survival package documentation of coxph on aml); SAS: PROC
   PHREG; R: survival::coxph.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/cox.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/cox.sas
*/
%INCLUDE "_checks.sas";
%qc_open(cox)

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
%cox(data=qc_s_aml, var=time, by=x, cnsr=cnsr, order=xn, out=o)
PROC PHREG DATA=qc_s_aml;
  CLASS x(REF='Maintained') / PARAM=REF;
  MODEL time * cnsr(1) = x / TIES=EFRON RL XCONV=1E-12;
  ODS OUTPUT ParameterEstimates=pe;
RUN;
DATA _null_;
  SET pe;
  CALL SYMPUTX('e_hr', hazardratio);
  CALL SYMPUTX('e_l', hrlowercl);
  CALL SYMPUTX('e_u', hruppercl);
  CALL SYMPUTX('e_p', probchisq);
RUN;
%qc_nobs(data=o, expect=4)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and versus = 'Maintained' and stat = 'hr'), expect=2.498, tol=2E-4)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'pval'), expect=0.0737, tol=5E-5)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'hr'), expect=&e_hr., tol=1E-6)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'lcl'), expect=&e_l., tol=1E-6)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'ucl'), expect=&e_u., tol=1E-6)
%qc_num(data=o, where=%STR(x = 'Nonmaintained' and stat = 'pval'), expect=&e_p., tol=1E-6)
%qc_text(data=o, where=%STR(x = 'Nonmaintained' and stat = 'hr'), expect='2.50')

%qc_report(cox, 8)
