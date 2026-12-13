/* Sapling SAS lab | Check %relchange | 1.11.0
   The change relative to half the normal range

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   9 records. S1 _ALT: lbseq 2 (50-20)/15 = 2.0 H; lbseq 3 (47.5-50)/15 = -0.1667 -> -0.2
   N; lbseq 4 (unscheduled, no AVISITN) missing, blank; lbseq 5 (30-10)/15 = 1.333 -> 1.3
   H (the record before is the unscheduled one). S1 _AST: lbseq 7 (15-30)/10 = -1.5 L;
   lbseq 8 (no lower limit) missing. The first record of a group missing. A1LO, A1HI,
   BASE and CHG missing on every new record; data= not changed (9 records, PARAMCD ALT).
   Basis
   Hand calculation.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/relchange.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/relchange.sas
*/
%INCLUDE "_checks.sas";
%qc_open(relchange)

/* Laboratory records for %relchange: S1 ALT 20 50 47.5 10 (unscheduled) 30, limits 10-40; S1 AST 30 15 16 (no lower limit), limits 10-30; S2 ALT one record */
DATA qc_a_rc;
  LENGTH usubjid $8 paramcd $8 anrind $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ paramcd $ visitnum adt :YYMMDD10. lbseq avisitn lbstresn a1lo a1hi anrind $ base chg;
  FORMAT adt DATE9.;
DATALINES4;
S1|ALT|1|2025-01-01|1|1|20|10|40|NORMAL|20|0
S1|ALT|2|2025-01-15|2|2|50|10|40|HIGH|20|30
S1|ALT|3|2025-02-01|3|3|47.5|10|40|HIGH|20|27.5
S1|ALT|3.1|2025-02-10|4||10|10|40|NORMAL||
S1|ALT|4|2025-03-01|5|4|30|10|40|NORMAL|20|10
S1|AST|1|2025-01-01|6|1|30|10|30|NORMAL||
S1|AST|2|2025-01-15|7|2|15|10|30|NORMAL||
S1|AST|3|2025-02-01|8|3|16||30|NORMAL||
S2|ALT|1|2025-01-01|1|1|25|10|40|NORMAL||
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%relchange(data=qc_a_rc, value=lbstresn, out=rc)
%qc_nobs(data=rc, expect=9)
%qc_num(data=rc, where=%STR(paramcd = '_ALT' and lbseq = 2), var=aval, expect=2)
%qc_text(data=rc, where=%STR(paramcd = '_ALT' and lbseq = 2), var=anrind, expect='H')
%qc_num(data=rc, where=%STR(paramcd = '_ALT' and lbseq = 3), var=aval, expect=-0.2)
%qc_text(data=rc, where=%STR(paramcd = '_ALT' and lbseq = 3), var=anrind, expect='N')
%qc_num(data=rc, where=%STR(paramcd = '_ALT' and lbseq = 4), var=aval, expect=.)
%qc_num(data=rc, where=%STR(paramcd = '_ALT' and lbseq = 5), var=aval, expect=1.3)
%qc_num(data=rc, where=%STR(paramcd = '_AST' and lbseq = 7), var=aval, expect=-1.5)
%qc_text(data=rc, where=%STR(paramcd = '_AST' and lbseq = 7), var=anrind, expect='L')
%qc_num(data=rc, where=%STR(paramcd = '_AST' and lbseq = 8), var=aval, expect=.)
%qc_num(data=rc, where=%STR(usubjid = 'S2'), var=aval, expect=.)
%qc_nobs(data=rc, where=%STR(NMISS(a1lo, a1hi, base, chg) = 4), expect=9)
%qc_nobs(data=qc_a_rc, where=%STR(paramcd = 'ALT'), expect=6)

%qc_report(relchange, 13)
