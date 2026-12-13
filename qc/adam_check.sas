/* Sapling SAS lab | Check %adam_check | 1.11.0
   Check a complete BDS derivation

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   All five findings pass the selected checks.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_check.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adam_check.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adam_check)

/* Single period reference subject data */
DATA qc_demo_sl;
  LENGTH studyid $8 usubjid $8 trt01p $12 trt01a $12;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ trt01p $ trt01a $ trtsdt :YYMMDD10. trtedt :YYMMDD10.;
  FORMAT trtsdt trtedt DATE9.;
DATALINES4;
D|S1|Arm A|Arm B|2024-03-01|2024-03-10
D|S2|Arm B|Arm B|2024-03-01|2024-03-20
D|S3|Arm A|||
;;;;
RUN;

/* Numeric and character findings, two positions and two types of missing day */
DATA qc_demo_vs;
  LENGTH studyid $8 usubjid $8 vstestcd $8 vsstresc $12 vsstresu $8 vspos $12 vsdtc $25;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ vsseq vstestcd $ vsstresn vsstresc $ vsstresu $ vspos $ vsdtc $;
DATALINES4;
D|S1|3|SYSBP|132|132|mmHg|SUPINE|2024-03-07T08:30
D|S1|1|SYSBP|120|120|mmHg|SUPINE|2024-02-29
D|S1|2|SYSBP|118|118|mmHg|STANDING|2024-03-01
D|S2|1|SYSBP|111|111|mmHg|SUPINE|2024-02
D|S3|5|SYSBP|119|119|mmHg|STANDING|2024-03-01
;;;;
RUN;

/* Separate codes for each measurement position */
DATA qc_demo_map;
  LENGTH testcd $8 unit $8 qualval $12 paramcd $8 param $64;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT testcd $ unit $ qualval $ paramcd $ param $;
DATALINES4;
SYSBP|mmHg|SUPINE|SBPSUP|Supine SBP (mmHg)
SYSBP|mmHg|STANDING|SBPSTD|Standing SBP (mmHg)
;;;;
RUN;

/* Unsorted disjoint windows crossing the origin */
DATA qc_demo_win;
  LENGTH avisit $20;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT avisit $ avisitn awlo awhi awtarget;
DATALINES4;
Week 1|1|6|10|8
Start|0|-2|2|1
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%adam_bds(data=qc_demo_vs, from=qc_demo_sl, domain=VS, map=qc_demo_map, qual=vspos, out=b)
%adam_change(data=b, where=(NOT MISSING(ady) AND ady < 0), post=(ady > 0), out=changes)
%adam_visit(data=changes, from=qc_demo_win, where=(NOT MISSING(aval)), tie=later, out=f)
%adam_check(data=f, kind=BDS, changes=yes, visitqc=yes, out=o)
%qc_nobs(data=o, where=%STR(qcstatus='PASS'), expect=5)

%qc_report(adam_check, 1)
