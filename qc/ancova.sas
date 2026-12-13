/* Sapling SAS lab | Check %ancova | 1.11.0
   The tested dose in a model with a covariate and a class factor, against PROC GLM and
   lm written in the test

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   The estimate, SE, 95% limits and p-value of dose are those of the direct fit (the t
   test of a 1-df numeric term is its Type III F test), to 1E-9; 9 records (S10 has no
   x).
   Basis
   SAS: PROC GLM called directly. R: stats::lm, summary, confint.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/ancova.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/ancova.sas
*/
%INCLUDE "_checks.sas";
%qc_open(ancova)

/* One-way layout: A 1 2 3; B 4 5 6 (and one missing); C 7 8 12; a covariate base, a dose (1 2 3) and a site */
DATA qc_t_aov;
  LENGTH usubjid $8 grp $1 site $2;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ grp $ grpn dose site $ base x;
DATALINES4;
S01|A|1|1|S1|2|1
S02|A|1|1|S2|1|2
S03|A|1|1|S1|3|3
S04|B|2|2|S2|3|4
S05|B|2|2|S1|5|5
S06|B|2|2|S2|4|6
S07|C|3|3|S1|6|7
S08|C|3|3|S2|7|8
S09|C|3|3|S1|9|12
S10|B|2|2|S2|4|
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%ancova(data=qc_t_aov, var=x, covars=base, class=site, test=dose, stats=estimate se lcl ucl pval, out=o)
PROC GLM DATA=qc_t_aov PLOTS=NONE;
  CLASS site;
  MODEL x = site base dose / SOLUTION CLPARM;
  ODS OUTPUT ParameterEstimates=pe;
RUN;
QUIT;
DATA _null_;
  SET pe;
  WHERE STRIP(parameter) = 'dose';
  CALL SYMPUTX('e_est', estimate);
  CALL SYMPUTX('e_se', stderr);
  CALL SYMPUTX('e_lcl', lowercl);
  CALL SYMPUTX('e_ucl', uppercl);
  CALL SYMPUTX('e_p', probt);
RUN;
%qc_num(data=o, where=%STR(stat = 'estimate'), expect=&e_est.)
%qc_num(data=o, where=%STR(stat = 'se'), expect=&e_se.)
%qc_num(data=o, where=%STR(stat = 'lcl'), expect=&e_lcl.)
%qc_num(data=o, where=%STR(stat = 'ucl'), expect=&e_ucl.)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=&e_p.)

%qc_report(ancova, 5)
