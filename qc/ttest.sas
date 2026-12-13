/* Sapling SAS lab | Check %ttest | 1.11.0
   Student's t of each pair of three groups, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Pairs B vs A, C vs A, C vs B (each later against each earlier). B - A: means 6 and 2.5
   (T05 missing, left out), sp2 = (3 x var(1,2,3,4) + 4 x var(2,4,6,8,10)) / 7 = (5 +
   40)/7, SE = sqrt(sp2 (1/4 + 1/5)) = 1.700840, diff 3.5, 95% limits 3.5 -/+ t(0.975; 7)
   SE = (-0.522, 7.522), p = 2(1 - T(3.5/SE; 7)) = 0.078619. C - B = 16/3 - 6 = -0.6667
   (the group minus the group it is compared with). 3 pairs x 5 statistics = 15 rows.
   Basis
   Hand calculation (pooled two-sample t); TINV, PROBT, qt, pt.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/ttest.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/ttest.sas
*/
%INCLUDE "_checks.sas";
%qc_open(ttest)

/* Three groups for the t-test: A 1 2 3 4 (and one missing), B 2 4 6 8 10, C 5 5 6 */
DATA qc_t_tt;
  LENGTH usubjid $8 grp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ grp $ grpn x;
DATALINES4;
T01|A|1|1
T02|A|1|2
T03|A|1|3
T04|A|1|4
T05|A|1|
T06|B|2|2
T07|B|2|4
T08|B|2|6
T09|B|2|8
T10|B|2|10
T11|C|3|5
T12|C|3|5
T13|C|3|6
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%ttest(data=qc_t_tt, var=x, by=grp, order=grpn, out=o)
DATA _null_;
  sp2 = (3 * VAR(1, 2, 3, 4) + 4 * VAR(2, 4, 6, 8, 10)) / 7;
  se  = SQRT(sp2 * (1 / 4 + 1 / 5));
  CALL SYMPUTX('e_se', se);
  CALL SYMPUTX('e_lcl', 3.5 - TINV(0.975, 7) * se);
  CALL SYMPUTX('e_ucl', 3.5 + TINV(0.975, 7) * se);
  CALL SYMPUTX('e_p', 2 * (1 - PROBT(3.5 / se, 7)));
RUN;
%qc_nobs(data=o, expect=15)
%qc_num(data=o, where=%STR(grp = 'B' and versus = 'A' and stat = 'diff'), expect=3.5)
%qc_num(data=o, where=%STR(grp = 'B' and versus = 'A' and stat = 'diff_se'), expect=&e_se.)
%qc_num(data=o, where=%STR(grp = 'B' and versus = 'A' and stat = 'lcl'), expect=&e_lcl.)
%qc_num(data=o, where=%STR(grp = 'B' and versus = 'A' and stat = 'ucl'), expect=&e_ucl.)
%qc_num(data=o, where=%STR(grp = 'B' and versus = 'A' and stat = 'pval'), expect=&e_p.)
%qc_num(data=o, where=%STR(grp = 'C' and versus = 'B' and stat = 'diff'), expect=16 / 3 - 6)
%qc_text(data=o, where=%STR(grp = 'B' and versus = 'A' and stat = 'diff_se'), expect='1.70')
%qc_text(data=o, where=%STR(grp = 'B' and versus = 'A' and stat = 'pval'), expect='0.079')

%qc_report(ttest, 9)
