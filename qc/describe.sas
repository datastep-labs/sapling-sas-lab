/* Sapling SAS lab | Check %describe | 1.11.0
   The six statistics of three groups, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A (1 2 3 4 10): n 5, mean 4, SD sqrt(50/4)=3.5355339, median 3, min 1, max 10. B (5 5
   7 8; one missing): n 4, mean 6.25, SD sqrt(6.75/3)=1.5, median (5+7)/2=6, min 5, max
   8. C (42): n 1, mean 42, SD missing, median 42. D (only missing): no row. The record
   without a group (S13): in no group. 3 groups x 6 statistics = 18 rows.
   Basis
   Hand calculation (textbook formulas).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/describe.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/describe.sas
*/
%INCLUDE "_checks.sas";
%qc_open(describe)

/* Continuous values by group: A 1 2 3 4 10; B 5 5 7 . 8; C 42; D only missing; one record without a group */
DATA qc_cont;
  LENGTH usubjid $8 grp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ grp $ grpn x;
  LABEL x = "Value (units)";
DATALINES4;
S01|A|1|1
S02|A|1|2
S03|A|1|3
S04|A|1|4
S05|A|1|10
S06|B|2|5
S07|B|2|5
S08|B|2|7
S09|B|2|
S10|B|2|8
S11|C|3|42
S12|D|4|
S13||9|100
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%describe(data=qc_cont, var=x, by=grp, out=o)
%qc_nobs(data=o, expect=18)
%qc_num(data=o, where=%STR(grp = 'A' and stat = 'n'), expect=5)
%qc_num(data=o, where=%STR(grp = 'A' and stat = 'mean'), expect=4)
%qc_num(data=o, where=%STR(grp = 'A' and stat = 'sd'), expect=SQRT(50 / 4))
%qc_num(data=o, where=%STR(grp = 'A' and stat = 'median'), expect=3)
%qc_num(data=o, where=%STR(grp = 'A' and stat = 'min'), expect=1)
%qc_num(data=o, where=%STR(grp = 'A' and stat = 'max'), expect=10)
%qc_num(data=o, where=%STR(grp = 'B' and stat = 'n'), expect=4)
%qc_num(data=o, where=%STR(grp = 'B' and stat = 'mean'), expect=6.25)
%qc_num(data=o, where=%STR(grp = 'B' and stat = 'sd'), expect=1.5)
%qc_num(data=o, where=%STR(grp = 'B' and stat = 'median'), expect=6)
%qc_num(data=o, where=%STR(grp = 'B' and stat = 'min'), expect=5)
%qc_num(data=o, where=%STR(grp = 'B' and stat = 'max'), expect=8)
%qc_num(data=o, where=%STR(grp = 'C' and stat = 'n'), expect=1)
%qc_num(data=o, where=%STR(grp = 'C' and stat = 'mean'), expect=42)
%qc_num(data=o, where=%STR(grp = 'C' and stat = 'sd'), expect=.)
%qc_nobs(data=o, where=%STR(grp in ('D', ' ')), expect=0)

%qc_report(describe, 17)
