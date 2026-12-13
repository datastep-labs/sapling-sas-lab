/* Sapling SAS lab | Check %forestplot | 1.11.0
   The rows of the levels and the pair, as the results give them

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Four rows, pair "B vs A": SEX F 0.5 (0.25, 1), SEX M 1.2 (0.6, 2.4), AGEGR1 <65 0.8
   (0.4, 1.6), AGEGR1 >=65 with X missing; the PNG and (SAS) the RTF.
   Basis
   Hand reading of the made-up results.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/forestplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/forestplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(forestplot)

/* Results of B against A in the levels of SEX and AGEGR1 (the result shape); the level >=65 has no estimate */
DATA qc_f_res;
  LENGTH trta $1 versus $1 sex $1 agegr1 $8 groups $40 stat $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT trta $ versus $ sex $ agegr1 $ groups $ stat $ value;
DATALINES4;
B|A|F||TRTA VERSUS SEX|hr|0.5
B|A|F||TRTA VERSUS SEX|lcl|0.25
B|A|F||TRTA VERSUS SEX|ucl|1
B|A|M||TRTA VERSUS SEX|hr|1.2
B|A|M||TRTA VERSUS SEX|lcl|0.6
B|A|M||TRTA VERSUS SEX|ucl|2.4
B|A||<65|TRTA VERSUS AGEGR1|hr|0.8
B|A||<65|TRTA VERSUS AGEGR1|lcl|0.4
B|A||<65|TRTA VERSUS AGEGR1|ucl|1.6
B|A||>=65|TRTA VERSUS AGEGR1|hr|
B|A||>=65|TRTA VERSUS AGEGR1|lcl|
B|A||>=65|TRTA VERSUS AGEGR1|ucl|
B|A||>=65|TRTA VERSUS AGEGR1|pval|0.3
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%forestplot(data=qc_f_res, estimate=hr, within=sex agegr1, by=trta, file=&qc_out./files/f_forest, out=f)
%qc_nobs(data=f, expect=4)
%qc_num(data=f, where=%STR(UPCASE(factor) = 'SEX' and level = 'F'), var=x, expect=0.5)
%qc_num(data=f, where=%STR(UPCASE(factor) = 'SEX' and level = 'F'), var=lower, expect=0.25)
%qc_num(data=f, where=%STR(UPCASE(factor) = 'SEX' and level = 'F'), var=upper, expect=1)
%qc_num(data=f, where=%STR(UPCASE(factor) = 'SEX' and level = 'M'), var=upper, expect=2.4)
%qc_num(data=f, where=%STR(UPCASE(factor) = 'AGEGR1' and level = '<65'), var=x, expect=0.8)
%qc_num(data=f, where=%STR(UPCASE(factor) = 'AGEGR1' and level = '>=65'), var=x, expect=.)
%qc_text(data=f, where=%STR(UPCASE(factor) = 'SEX' and level = 'M'), var=pair, expect='B vs A')
%qc_file(path=&qc_out./files/f_forest.png)
%qc_file(path=&qc_out./files/f_forest.rtf)

%qc_report(forestplot, 10)
