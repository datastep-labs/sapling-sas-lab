/* Sapling SAS lab | Check %kmplot | 1.11.0
   The curve, the number at risk at given ticks and the median, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A (6 at risk): event at 3 -> 5/6 = 83.33%; censored at 5; two events at 7 of 4 at risk
   -> 5/6 x 2/4 = 41.67%; censored at 9; event at 11 of 1 -> 0. Curve rows A: 0 3 5 7 9
   11 (6). B (5): censored at 2; event at 4 of 4 -> 75%; at 8 one event and one censoring
   of 3 -> 75% x 2/3 = 50% (CENSORED 1); event at 10 of 1 -> 0. Curve rows B: 0 2 4 8 10
   (5). At risk (time >= tick): A 6 5 2 0, B 5 4 3 0. Median A 7 (first time <= 50%); B
   the curve is 50% exactly from 8 to 10: the middle, 9. The PNG and (SAS) the RTF are
   written.
   Basis
   Hand calculation (the product-limit estimator; the median definition of PROC LIFETEST
   and of survival::quantile.survfit for a flat part at 50%).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/kmplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/kmplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(kmplot)

/* Times to an event (CNSR 1 = censored): A 3 E, 5 C, 7 E, 7 E, 9 C, 11 E; B 2 C, 4 E, 8 E, 8 C, 10 E */
DATA qc_f_tte;
  LENGTH usubjid $8 trta $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trta $ aval cnsr;
  LABEL aval = "Days";
DATALINES4;
F01|A|3|0
F02|A|5|1
F03|A|7|0
F04|A|7|0
F05|A|9|1
F06|A|11|0
F07|B|2|1
F08|B|4|0
F09|B|8|0
F10|B|8|1
F11|B|10|0
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%kmplot(data=qc_f_tte, time=aval, cnsr=cnsr, by=trta, times=0 4 8 12, median=yes, file=&qc_out./files/f_km, out=k)
%qc_nobs(data=k, where=%STR(kind = 'curve'), expect=11)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'curve' and x = 3), var=y, expect=500 / 6)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'curve' and x = 5), var=censored, expect=1)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'curve' and x = 7), var=y, expect=500 / 12)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'curve' and x = 11), var=y, expect=0)
%qc_num(data=k, where=%STR(trta = 'B' and kind = 'curve' and x = 2), var=y, expect=100)
%qc_num(data=k, where=%STR(trta = 'B' and kind = 'curve' and x = 4), var=y, expect=75)
%qc_num(data=k, where=%STR(trta = 'B' and kind = 'curve' and x = 8), var=y, expect=50)
%qc_num(data=k, where=%STR(trta = 'B' and kind = 'curve' and x = 8), var=censored, expect=1)
%qc_nobs(data=k, where=%STR(kind = 'atrisk'), expect=8)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'atrisk' and x = 0), var=n, expect=6)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'atrisk' and x = 4), var=n, expect=5)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'atrisk' and x = 8), var=n, expect=2)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'atrisk' and x = 12), var=n, expect=0)
%qc_num(data=k, where=%STR(trta = 'B' and kind = 'atrisk' and x = 4), var=n, expect=4)
%qc_num(data=k, where=%STR(trta = 'B' and kind = 'atrisk' and x = 8), var=n, expect=3)
%qc_num(data=k, where=%STR(trta = 'A' and kind = 'median'), var=x, expect=7)
%qc_num(data=k, where=%STR(trta = 'B' and kind = 'median'), var=x, expect=9)
%qc_file(path=&qc_out./files/f_km.png)
%qc_file(path=&qc_out./files/f_km.rtf)

%qc_report(kmplot, 20)
