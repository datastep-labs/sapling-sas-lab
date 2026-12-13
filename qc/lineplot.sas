/* Sapling SAS lab | Check %lineplot | 1.11.0
   The values given, as error bars and as a band

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Four rows, each with X, Y, LOWER, UPPER of its data line (A 2: -1, -3, 1; B 4: -6,
   -8.5, -3.5); band=yes gives the same numbers; the PNG and (SAS) the RTF.
   Basis
   The data lines themselves (nothing is computed).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/lineplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/lineplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(lineplot)

/* LS means by visit with their limits (values given) */
DATA qc_f_lsm;
  LENGTH trta $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT trta $ avisitn est lcl ucl;
DATALINES4;
A|2|-1|-3|1
A|4|-2|-4.5|0.5
B|2|-4|-6|-2
B|4|-6|-8.5|-3.5
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%lineplot(data=qc_f_lsm, x=avisitn, y=est, by=trta, lower=lcl, upper=ucl, file=&qc_out./files/f_line, out=l)
%qc_nobs(data=l, expect=4)
%qc_num(data=l, where=%STR(trta = 'A' and x = 2), var=y, expect=-1)
%qc_num(data=l, where=%STR(trta = 'A' and x = 2), var=lower, expect=-3)
%qc_num(data=l, where=%STR(trta = 'A' and x = 2), var=upper, expect=1)
%qc_num(data=l, where=%STR(trta = 'B' and x = 4), var=lower, expect=-8.5)
%lineplot(data=qc_f_lsm, x=avisitn, y=est, by=trta, lower=lcl, upper=ucl, band=yes, file=&qc_out./files/f_line_b, out=lb)
%qc_compare(base=l, compare=lb, var=x y lower upper, what=band=yes changes no number)
%qc_file(path=&qc_out./files/f_line.png)
%qc_file(path=&qc_out./files/f_line.rtf)

%qc_report(lineplot, 8)
