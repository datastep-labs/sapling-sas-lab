/* Sapling SAS lab | Check %fisher | 1.11.0
   Subjects with a term against subjects without, a subject with two records

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A: 7 of 10 (S01 once), B: 2 of 10: the table 7 3 / 2 8. Two-sided p = the p of PROC
   FREQ EXACT FISHER of that table (SAS, counts with WEIGHT) / stats::fisher.test (R),
   0.069779; text "0.070".
   Basis
   Hand count of the table; SAS: PROC FREQ called directly; R: stats::fisher.test.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/fisher.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/fisher.sas
*/
%INCLUDE "_checks.sas";
%qc_open(fisher)

/* Subjects: A S01-S10, B S11-S20 */
DATA qc_t_fsl;
  LENGTH usubjid $8 trt $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $;
DATALINES4;
S01|A
S02|A
S03|A
S04|A
S05|A
S06|A
S07|A
S08|A
S09|A
S10|A
S11|B
S12|B
S13|B
S14|B
S15|B
S16|B
S17|B
S18|B
S19|B
S20|B
;;;;
RUN;

/* Events: T1 A S01 (twice) to S07, B S11 S12; T2 A S01, B S11 */
DATA qc_t_fev;
  LENGTH usubjid $8 term $4;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ term $;
DATALINES4;
S01|T1
S01|T1
S02|T1
S03|T1
S04|T1
S05|T1
S06|T1
S07|T1
S11|T1
S12|T1
S01|T2
S11|T2
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%fisher(data=qc_t_fev, denom=qc_t_fsl, where=(term = 'T1'), by=trt, out=o)
DATA tab;
  INPUT trt $ flag $ count;
  DATALINES;
A Y 7
A N 3
B Y 2
B N 8
;
RUN;
PROC FREQ DATA=tab;
  WEIGHT count;
  TABLES trt * flag / NOPRINT;
  EXACT FISHER;
  OUTPUT OUT=fe FISHER;
RUN;
DATA _null_;
  SET fe;
  CALL SYMPUTX('e_p', xp2_fish);
RUN;
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=&e_p., tol=1E-10)
%qc_text(data=o, where=%STR(stat = 'pval'), expect='0.070')

%qc_report(fisher, 3)
