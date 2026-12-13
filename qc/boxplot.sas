/* Sapling SAS lab | Check %boxplot | 1.11.0
   The box statistics, the whiskers and an outlier, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A (1 to 10 and 40, n 11): Q1 the 3rd value 3 (11 x 0.25 = 2.75), median the 6th 6, Q3
   the 9th 9; IQR 6, fences -6 and 18: WLOW 1, WHIGH 10, MAX 40 (an outlier); MEAN 95/11.
   B (3 5 7 9): Q1 (3+5)/2 = 4, median 6, Q3 8, fences -2 and 14: WLOW 3, WHIGH 9; MEAN
   6. The PNG and (SAS) the RTF.
   Basis
   Hand calculation (QNTLDEF=5).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/boxplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/boxplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(boxplot)

/* Values for boxes: A 1 to 10 and 40 (an outlier); B 3 5 7 9; C 0 10 10 10 20 (IQR 0) */
DATA qc_f_box;
  LENGTH usubjid $8 trta $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trta $ aval;
DATALINES4;
B01|A|1
B02|A|2
B03|A|3
B04|A|4
B05|A|5
B06|A|6
B07|A|7
B08|A|8
B09|A|9
B10|A|10
B11|A|40
B12|B|3
B13|B|5
B14|B|7
B15|B|9
B16|C|0
B17|C|10
B18|C|10
B19|C|10
B20|C|20
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%boxplot(data=qc_f_box, where=(trta in ('A' 'B')), y=aval, by=trta, file=&qc_out./files/f_box, out=b)
%qc_nobs(data=b, expect=2)
%qc_num(data=b, where=%STR(trta = 'A'), var=n, expect=11)
%qc_num(data=b, where=%STR(trta = 'A'), var=mean, expect=95 / 11)
%qc_num(data=b, where=%STR(trta = 'A'), var=q1, expect=3)
%qc_num(data=b, where=%STR(trta = 'A'), var=median, expect=6)
%qc_num(data=b, where=%STR(trta = 'A'), var=q3, expect=9)
%qc_num(data=b, where=%STR(trta = 'A'), var=wlow, expect=1)
%qc_num(data=b, where=%STR(trta = 'A'), var=whigh, expect=10)
%qc_num(data=b, where=%STR(trta = 'A'), var=max, expect=40)
%qc_num(data=b, where=%STR(trta = 'B'), var=q1, expect=4)
%qc_num(data=b, where=%STR(trta = 'B'), var=q3, expect=8)
%qc_num(data=b, where=%STR(trta = 'B'), var=whigh, expect=9)
%qc_file(path=&qc_out./files/f_box.png)
%qc_file(path=&qc_out./files/f_box.rtf)

%qc_report(boxplot, 14)
