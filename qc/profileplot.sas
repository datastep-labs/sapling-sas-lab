/* Sapling SAS lab | Check %profileplot | 1.11.0
   The values of each subject and the means of each group

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   15 rows of KIND subject (the data lines: A1 at visit 4 is 9); 6 rows of KIND mean: A
   visit 0 12 (N 3), visit 2 12 (N 2), visit 4 9 (N 1); B visit 0 23 (N 4), visit 2 18,
   visit 4 7. The PNG and (SAS) the RTF. The empty call: out= with no row.
   Basis
   The data lines; the means by hand.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/profileplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/profileplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(profileplot)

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
%profileplot(data=qc_f_vs, x=avisitn, y=aval, by=trta, mean=yes, file=&qc_out./files/f_prof, out=p)
%qc_nobs(data=p, where=%STR(kind = 'subject'), expect=15)
%qc_num(data=p, where=%STR(kind = 'subject' and usubjid = 'A1' and x = 4), var=y, expect=9)
%qc_nobs(data=p, where=%STR(kind = 'mean'), expect=6)
%qc_num(data=p, where=%STR(kind = 'mean' and trta = 'A' and x = 0), var=y, expect=12)
%qc_num(data=p, where=%STR(kind = 'mean' and trta = 'A' and x = 0), var=n, expect=3)
%qc_num(data=p, where=%STR(kind = 'mean' and trta = 'B' and x = 0), var=y, expect=23)
%qc_num(data=p, where=%STR(kind = 'mean' and trta = 'B' and x = 4), var=y, expect=7)
%qc_file(path=&qc_out./files/f_prof.png)
%qc_file(path=&qc_out./files/f_prof.rtf)
%profileplot(data=qc_f_vs, where=(aval < 0), x=avisitn, y=aval, by=trta, file=&qc_out./files/f_prof_e, out=e)
%qc_nobs(data=e, expect=0)

%qc_report(profileplot, 10)
