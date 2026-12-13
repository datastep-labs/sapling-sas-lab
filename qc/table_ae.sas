/* Sapling SAS lab | Check %table_ae | 1.11.0
   Adverse events by class and term in the safety population

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Placebo (N 4): T1 1 (S01, two records) 25%, T2 1 25%, T3 1 25%. Drug A & B (N 3): T1 1
   (S05) 33.3%, T2 0, T3 1 (S06; the T3 of S05 is not emergent) 33.3%. S08 (outside the
   population) is not counted. Columns Placebo|(N=4), Drug A & B|(N=3). Display: the row
   T1 has 1 (25.0%) and 1 (33.3%).
   Basis
   Hand count.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_ae.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table_ae.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table_ae)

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

/* Events: S01 SOC1/T1 twice, S02 SOC1/T2, S03 SOC2/T3, S05 SOC1/T1 and SOC2/T3 (not emergent), S06 SOC2/T3, S08 SOC1/T1 (not in the safety population) */
DATA qc_tb_ae;
  LENGTH usubjid $8 soc $8 term $16 trtemfl $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ soc $ term $ trtemfl $;
DATALINES4;
S01|SOC1|T1|Y
S01|SOC1|T1|Y
S02|SOC1|T2|Y
S03|SOC2|T3|Y
S05|SOC1|T1|Y
S05|SOC2|T3|N
S06|SOC2|T3|Y
S08|SOC1|T1|Y
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%table_ae(data=qc_tb_ae, adsl=qc_tb_sl, pop=(saffl = 'Y'), where=(trtemfl = 'Y'), var=soc term, by=trt, order=trtn, name=ta)
%qc_num(data=ta_ae, where=%STR(trt = 'Placebo' and term = 'T1' and stat = 'n'), expect=1)
%qc_num(data=ta_ae, where=%STR(trt = 'Placebo' and term = 'T1' and stat = 'pct'), expect=25)
%qc_num(data=ta_ae, where=%STR(trt = 'Placebo' and term = 'T3' and stat = 'n'), expect=1)
%qc_num(data=ta_ae, where=%NRSTR(trt = 'Drug A & B' and term = 'T1' and stat = 'pct'), expect=100 / 3)
%qc_num(data=ta_ae, where=%NRSTR(trt = 'Drug A & B' and term = 'T2' and stat = 'n'), expect=0)
%qc_num(data=ta_ae, where=%NRSTR(trt = 'Drug A & B' and term = 'T3' and stat = 'n'), expect=1)
%qc_text(data=ta_cols, where=%STR(col = 1), var=header, expect='Placebo|(N=4)')
%qc_text(data=ta_cols, where=%STR(col = 2), var=header, expect=%NRSTR('Drug A & B|(N=3)'))
%qc_text(data=ta_display, where=%STR(STRIP(row) = 'T1'), var=c1, expect='1 (25.0%)')
%qc_text(data=ta_display, where=%STR(STRIP(row) = 'T1'), var=c2, expect='1 (33.3%)')
%qc_value(got=%SYMEXIST(ta_print), expect=1, what=the setup ta_print is a macro variable)

%qc_report(table_ae, 11)
