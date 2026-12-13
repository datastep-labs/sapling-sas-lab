/* Sapling SAS lab | Check %param_wide | 1.11.0
   Two parameters side by side, a group without one of them

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   2 records: S1 visit 1 WEIGHT_AVAL 70, HEIGHT_AVAL 175; S2 visit 1 55 and 160; S1 visit
   2 (no HEIGHT): no record.
   Basis
   Hand reading.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/param_wide.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/param_wide.sas
*/
%INCLUDE "_checks.sas";
%qc_open(param_wide)

/* Records for %param_wide: S1 visit 1 WEIGHT 70 HEIGHT 175; S1 visit 2 WEIGHT 71 only; S2 visit 1 HEIGHT 160 WEIGHT 55 */
DATA qc_a_pw;
  LENGTH usubjid $8 paramcd $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ avisitn paramcd $ aval;
DATALINES4;
S1|1|WEIGHT|70
S1|1|HEIGHT|175
S1|2|WEIGHT|71
S2|1|HEIGHT|160
S2|1|WEIGHT|55
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%param_wide(data=qc_a_pw, params=WEIGHT HEIGHT, vars=aval, by=usubjid avisitn, out=w)
%qc_nobs(data=w, expect=2)
%qc_num(data=w, where=%STR(usubjid = 'S1' and avisitn = 1), var=weight_aval, expect=70)
%qc_num(data=w, where=%STR(usubjid = 'S1' and avisitn = 1), var=height_aval, expect=175)
%qc_num(data=w, where=%STR(usubjid = 'S2'), var=weight_aval, expect=55)
%qc_nobs(data=w, where=%STR(avisitn = 2), expect=0)

%qc_report(param_wide, 5)
