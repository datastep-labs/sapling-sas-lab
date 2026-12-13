/* Sapling SAS lab | Check %scatterplot | 1.11.0
   The points and the least squares line of each group, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A: Sxx 5, Sxy 7, Syy 14: slope 1.4, intercept 5 - 1.4 x 2.5 = 1.5, R-square 49/70 =
   0.7, N 4. B: Sxx 8, Sxy 10, Syy 14: slope 1.25, intercept 0, R-square 100/112. 7 rows
   of KIND point; the PNG and (SAS) the RTF.
   Basis
   Hand calculation (least squares).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/scatterplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/scatterplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(scatterplot)

/* Pairs of values: A (1, 3) (2, 5) (3, 4) (4, 8); B (2, 2) (4, 6) (6, 7) */
DATA qc_f_sc;
  LENGTH usubjid $8 trta $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trta $ base aval;
DATALINES4;
C1|A|1|3
C2|A|2|5
C3|A|3|4
C4|A|4|8
C5|B|2|2
C6|B|4|6
C7|B|6|7
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%scatterplot(data=qc_f_sc, x=base, y=aval, by=trta, fit=linear, identity=yes, file=&qc_out./files/f_sc, out=s)
%qc_nobs(data=s, where=%STR(kind = 'point'), expect=7)
%qc_num(data=s, where=%STR(kind = 'fit' and trta = 'A'), var=slope, expect=1.4)
%qc_num(data=s, where=%STR(kind = 'fit' and trta = 'A'), var=intercept, expect=1.5)
%qc_num(data=s, where=%STR(kind = 'fit' and trta = 'A'), var=rsquare, expect=0.7)
%qc_num(data=s, where=%STR(kind = 'fit' and trta = 'A'), var=n, expect=4)
%qc_num(data=s, where=%STR(kind = 'fit' and trta = 'B'), var=slope, expect=1.25)
%qc_num(data=s, where=%STR(kind = 'fit' and trta = 'B'), var=intercept, expect=0)
%qc_num(data=s, where=%STR(kind = 'fit' and trta = 'B'), var=rsquare, expect=100 / 112)
%qc_file(path=&qc_out./files/f_sc.png)
%qc_file(path=&qc_out./files/f_sc.rtf)

%qc_report(scatterplot, 10)
