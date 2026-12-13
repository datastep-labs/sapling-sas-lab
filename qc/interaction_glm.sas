/* Sapling SAS lab | Check %interaction_glm | 1.11.0
   The F test of the interaction, against PROC GLM and anova() written in the test

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   The p-value is that of the test written in the test (1E-9); one row.
   Basis
   SAS: PROC GLM called directly. R: stats::lm and anova.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_glm.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/interaction_glm.sas
*/
%INCLUDE "_checks.sas";
%qc_open(interaction_glm)

/* One record per subject: P (y 1 3 5 7, one missing), L (4 6 8), H (8 10 12 14 16); covariate x, site S1/S2, subgroup sg X/Y; arm holds a blank, a hyphen and parentheses */
DATA qc_m_lin;
  LENGTH usubjid $8 trt $1 arm $20 site $2 sg $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn arm $ y x site $ sg $;
DATALINES4;
P1|P|1|Placebo|1|2|S1|X
P2|P|1|Placebo|3|1|S2|Y
P3|P|1|Placebo|5|4|S1|X
P4|P|1|Placebo|7|3|S2|Y
P5|P|1|Placebo||3|S1|X
L1|L|2|Low-dose|4|1|S1|X
L2|L|2|Low-dose|6|3|S2|Y
L3|L|2|Low-dose|8|2|S1|X
H1|H|3|High dose (10 mg)|8|5|S1|X
H2|H|3|High dose (10 mg)|10|2|S2|Y
H3|H|3|High dose (10 mg)|12|4|S1|X
H4|H|3|High dose (10 mg)|14|1|S2|Y
H5|H|3|High dose (10 mg)|16|3|S1|X
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%SYMDEL e_p / NOWARN;
PROC GLM DATA=qc_m_lin PLOTS=NONE;
  CLASS trt sg;
  MODEL y = trt sg trt*sg / SS3;
  ODS OUTPUT ModelANOVA=a;
RUN;
QUIT;
DATA _null_;
  SET a;
  IF hypothesistype = 3 AND UPCASE(source) = 'TRT*SG' THEN CALL SYMPUTX('e_p', probf);
RUN;
%interaction_glm(data=qc_m_lin, var=y, by=trt, factor=sg, out=o)
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=&e_p.)

%qc_report(interaction_glm, 2)
