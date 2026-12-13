/* Sapling SAS lab | Check %table_summary | 1.11.0
   Age and sex by group with a Total, the columns, the display and the setup

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Age: Placebo (30 40 50 60) n 4, mean 45, SD sqrt(500/3)=12.91, median 45; Drug A & B
   (20 25 45) n 3, mean 30, SD sqrt(175)=13.23, median 25; Total (7) n 7, mean
   270/7=38.57, SD sqrt((11650-270^2/7)/6)=14.35, median 40. Sex F: Placebo 3 (75.0%),
   Drug A & B 1 (33.3%), Total 4 (57.1%). Columns: 1 Placebo|(N=4), 2 Drug A & B|(N=3), 3
   Total|(N=7) (Placebo first by trtn though D sorts first). Display: Mean (SD) 45.0
   (12.91) / 30.0 (13.23) / 38.6 (14.35); Min, Max 30, 60; F 3 (75.0%). ts_pop and the
   setup ts_print exist.
   Basis
   Hand calculation.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_summary.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table_summary.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table_summary)

/* Subjects: Placebo (TRTN 1) S01 F 30, S02 F 40, S03 M 50, S04 F 60; Drug A & B (TRTN 2) S05 M 20, S06 M 25, S07 F 45; S08 Placebo F 99 not in the safety population */
DATA qc_tb_sl;
  LENGTH usubjid $8 trt $16 saffl $1 sex $1 agegr $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn saffl $ age sex $ agegr $ agegrn;
  LABEL age = "Age (years)";
DATALINES4;
S01|Placebo|1|Y|30|F|Young|1
S02|Placebo|1|Y|40|F|Old|2
S03|Placebo|1|Y|50|M|Old|2
S04|Placebo|1|Y|60|F|Old|2
S05|Drug A & B|2|Y|20|M|Young|1
S06|Drug A & B|2|Y|25|M|Young|1
S07|Drug A & B|2|Y|45|F|Old|2
S08|Placebo|1|N|99|F|Old|2
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%table_summary(data=qc_tb_sl, where=(saffl = 'Y'), vars=age sex#, by=trt, order=trtn, total=yes, name=ts)
%qc_num(data=ts_age_summ, where=%STR(trt = 'Placebo' and stat = 'n'), expect=4)
%qc_num(data=ts_age_summ, where=%STR(trt = 'Placebo' and stat = 'mean'), expect=45)
%qc_num(data=ts_age_summ, where=%STR(trt = 'Placebo' and stat = 'sd'), expect=SQRT(500 / 3))
%qc_num(data=ts_age_summ, where=%STR(trt = 'Placebo' and stat = 'median'), expect=45)
%qc_num(data=ts_age_summ, where=%NRSTR(trt = 'Drug A & B' and stat = 'mean'), expect=30)
%qc_num(data=ts_age_summ, where=%NRSTR(trt = 'Drug A & B' and stat = 'sd'), expect=SQRT(175))
%qc_num(data=ts_age_summ, where=%NRSTR(trt = 'Drug A & B' and stat = 'median'), expect=25)
%qc_num(data=ts_age_summ, where=%STR(trt = 'Total' and stat = 'n'), expect=7)
%qc_num(data=ts_age_summ, where=%STR(trt = 'Total' and stat = 'mean'), expect=270 / 7)
%qc_num(data=ts_age_summ, where=%STR(trt = 'Total' and stat = 'sd'), expect=SQRT((11650 - 270 ** 2 / 7) / 6))
%qc_num(data=ts_age_summ, where=%STR(trt = 'Total' and stat = 'median'), expect=40)
%qc_num(data=ts_sex_summ, where=%STR(trt = 'Placebo' and sex = 'F' and stat = 'n'), expect=3)
%qc_num(data=ts_sex_summ, where=%NRSTR(trt = 'Drug A & B' and sex = 'F' and stat = 'pct'), expect=100 / 3)
%qc_num(data=ts_sex_summ, where=%STR(trt = 'Total' and sex = 'F' and stat = 'pct'), expect=400 / 7)
%qc_text(data=ts_cols, where=%STR(col = 1), var=header, expect='Placebo|(N=4)')
%qc_text(data=ts_cols, where=%STR(col = 2), var=header, expect=%NRSTR('Drug A & B|(N=3)'))
%qc_text(data=ts_cols, where=%STR(col = 3), var=header, expect='Total|(N=7)')
%qc_text(data=ts_display, where=%STR(STRIP(row) = 'Mean (SD)'), var=c1, expect='45.0 (12.91)')
%qc_text(data=ts_display, where=%STR(STRIP(row) = 'Mean (SD)'), var=c2, expect='30.0 (13.23)')
%qc_text(data=ts_display, where=%STR(STRIP(row) = 'Mean (SD)'), var=c3, expect='38.6 (14.35)')
%qc_text(data=ts_display, where=%STR(STRIP(row) = 'Min, Max'), var=c1, expect='30, 60')
%qc_text(data=ts_display, where=%STR(STRIP(row) = 'F'), var=c1, expect='3 (75.0%)')
%qc_text(data=ts_display, where=%STR(STRIP(row) = 'F'), var=c3, expect='4 (57.1%)')
%qc_exist(data=ts_pop, expect=1)
%qc_value(got=%SYMEXIST(ts_print), expect=1, what=the setup ts_print is a macro variable)

%qc_report(table_summary, 25)
