/* Sapling SAS lab | Check %pool | 1.11.0
   Small sites pooled

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Site 01 (A 2, B 2): 01; site 02 (A 1): 900; site 03 (B 0): 900; 10 rows in their
   order.
   Basis
   Hand count.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/pool.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/pool.sas
*/
%INCLUDE "_checks.sas";
%qc_open(pool)

/* Subjects for %pool (min 2 per treatment): site 01 A 2 B 2; site 02 A 1 B 3; site 03 A 2 B 0 */
DATA qc_a_pool;
  LENGTH usubjid $8 siteid $3 trt $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ siteid $ trt $;
DATALINES4;
P01|01|A
P02|01|A
P03|01|B
P04|01|B
P05|02|A
P06|02|B
P07|02|B
P08|02|B
P09|03|A
P10|03|A
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA po;
  SET qc_a_pool;
RUN;
%pool(data=po, var=siteid, by=trt, min=2, length=$3, new=sitegr1, into=900)
%qc_nobs(data=po, expect=10)
%qc_nobs(data=po, where=%STR(siteid = '01' and sitegr1 = '01'), expect=4)
%qc_nobs(data=po, where=%STR(siteid = '02' and sitegr1 = '900'), expect=4)
%qc_nobs(data=po, where=%STR(siteid = '03' and sitegr1 = '900'), expect=2)

%qc_report(pool, 4)
