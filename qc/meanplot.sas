/* Sapling SAS lab | Check %meanplot | 1.11.0
   The mean and its SE, SD and t interval by visit, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A visit 0 (10 12 14): mean 12, SD 2, SE 2/sqrt(3); bar 12 -/+ 2/sqrt(3); error=sd 10
   to 14; error=ci 12 -/+ t(0.975, 2) 2/sqrt(3). A visit 4 (9): n 1, LOWER missing. B
   visit 0 (20 22 24 26): mean 23, SD sqrt(20/3), SE sqrt(20/3)/2. B visit 2 (15 18 21):
   mean 18, SE sqrt(3). B visit 4 (5 9): mean 7, SE 2. 6 rows.
   Basis
   Hand calculation; the t quantile by TINV (SAS) and qt (R) written in the test.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/meanplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/meanplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(meanplot)

/* A value by visit: A visit 0 10 12 14, visit 2 11 13, visit 4 9; B visit 0 20 22 24 26, visit 2 15 18 21, visit 4 5 9 */
DATA qc_f_vs;
  LENGTH usubjid $8 trta $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trta $ avisitn aval;
DATALINES4;
A1|A|0|10
A2|A|0|12
A3|A|0|14
A1|A|2|11
A2|A|2|13
A1|A|4|9
B1|B|0|20
B2|B|0|22
B3|B|0|24
B4|B|0|26
B1|B|2|15
B2|B|2|18
B3|B|2|21
B1|B|4|5
B2|B|4|9
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%meanplot(data=qc_f_vs, y=aval, x=avisitn, by=trta, file=&qc_out./files/f_mean, out=m)
%qc_nobs(data=m, expect=6)
%qc_num(data=m, where=%STR(trta = 'A' and x = 0), var=y, expect=12)
%qc_num(data=m, where=%STR(trta = 'A' and x = 0), var=n, expect=3)
%qc_num(data=m, where=%STR(trta = 'A' and x = 0), var=lower, expect=12 - 2 / SQRT(3))
%qc_num(data=m, where=%STR(trta = 'A' and x = 0), var=upper, expect=12 + 2 / SQRT(3))
%qc_num(data=m, where=%STR(trta = 'A' and x = 4), var=lower, expect=.)
%qc_num(data=m, where=%STR(trta = 'B' and x = 0), var=upper, expect=23 + SQRT(20 / 3) / 2)
%qc_num(data=m, where=%STR(trta = 'B' and x = 2), var=lower, expect=18 - SQRT(3))
%qc_num(data=m, where=%STR(trta = 'B' and x = 4), var=upper, expect=9)
%meanplot(data=qc_f_vs, y=aval, x=avisitn, by=trta, error=sd, file=&qc_out./files/f_mean_sd, out=ms)
%qc_num(data=ms, where=%STR(trta = 'A' and x = 0), var=lower, expect=10)
%qc_num(data=ms, where=%STR(trta = 'B' and x = 4), var=upper, expect=7 + SQRT(8))
%meanplot(data=qc_f_vs, y=aval, x=avisitn, by=trta, error=ci, file=&qc_out./files/f_mean_ci, out=mc)
%qc_num(data=mc, where=%STR(trta = 'A' and x = 0), var=lower, expect=12 - TINV(0.975, 2) * 2 / SQRT(3))
%qc_num(data=mc, where=%STR(trta = 'B' and x = 2), var=upper, expect=18 + TINV(0.975, 2) * SQRT(3))
%qc_file(path=&qc_out./files/f_mean.png)
%qc_file(path=&qc_out./files/f_mean.rtf)

%qc_report(meanplot, 15)
