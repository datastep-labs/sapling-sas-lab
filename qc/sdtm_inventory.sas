/* Sapling SAS lab | Check %sdtm_inventory | 1.11.0
   List all requested source fields

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   The two inputs contribute five and three columns.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/sdtm_inventory.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/sdtm_inventory.sas
*/
%INCLUDE "_checks.sas";
%qc_open(sdtm_inventory)

/* Complete, partial and missing local dates, leap year and absent anchor */
DATA qc_demo_dt;
  LENGTH dtc $35;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT id dtc $ ref :YYMMDD10.;
  FORMAT ref DATE9.;
DATALINES4;
1|2024-02-29|2024-03-01
2|2024-03-01T22:30:01.5-07:00|2024-03-01
3|2024-02|2024-03-01
4|2024|2024-03-01
5||2024-03-01
6|2024-03-02|
;;;;
RUN;

/* Four events around exposure, one incomplete onset and one unexposed subject */
DATA qc_demo_ae;
  LENGTH studyid $8 usubjid $8 aestdtc $25 aeendtc $25;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ aeseq aestdtc $ aeendtc $;
DATALINES4;
D|S1|1|2024-02-29|2024-03-02
D|S1|2|2024-03-01|2024-03-01
D|S1|3|2024-03-17|
D|S1|4|2024-03-18|
D|S2|5|2024-03|
D|S3|6|2024-03-15|
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%sdtm_inventory(lib=work, domains=qc_demo_ae qc_demo_dt, out=o)
%qc_nobs(data=o, expect=8)
%qc_nobs(data=o, where=%STR(domain='QC_DEMO_DT'), expect=3)

%qc_report(sdtm_inventory, 2)
