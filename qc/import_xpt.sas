/* Sapling SAS lab | Check %import_xpt | 1.11.0
   Two transport files read back value for value

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Every record and value the same as the source (SAS: no difference of value; R: the
   same usubjid, dates and numbers, the blank text NA, the .rds written).
   Basis
   The source data written by the test (LIBNAME XPORT of SAS, haven::write_xpt of R): the
   round trip.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/import_xpt.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/import_xpt.sas
*/
%INCLUDE "_checks.sas";
%qc_open(import_xpt)

/* The population: A P01-P04 (TRTN 2), B P05-P17 (TRTN 1), P18 without a group */
DATA qc_o_pop;
  LENGTH usubjid $8 trt $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn;
DATALINES4;
P01|A|2
P02|A|2
P03|A|2
P04|A|2
P05|B|1
P06|B|1
P07|B|1
P08|B|1
P09|B|1
P10|B|1
P11|B|1
P12|B|1
P13|B|1
P14|B|1
P15|B|1
P16|B|1
P17|B|1
P18||
;;;;
RUN;

/* Records of a listing: a repeated subject, a comma, quotes, a blank text and a missing number, a text of 69 characters, dates */
DATA qc_o_lis;
  LENGTH usubjid $8 aeterm $80;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ aeterm $ astdt :YYMMDD10. aeseq;
  FORMAT astdt DATE9.;
  LABEL aeterm = "Reported term" astdt = "Start date";
DATALINES4;
S-001|HEADACHE|2025-01-03|1
S-001|Pain, chest|2025-01-09|2
S-002|He said "no"|2025-02-11|1
S-003||2025-03-01|
S-004|General disorders and administration site conditions of a long kind|2025-04-02|3
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA _null_;
  rc = DCREATE('xpt', "&qc_out./files");
  rc = DCREATE('xout', "&qc_out./files");
RUN;
LIBNAME vtx XPORT "&qc_out./files/xpt/vtxa.xpt";
DATA vtx.vtxa;
  SET qc_o_lis;
RUN;
LIBNAME vtx XPORT "&qc_out./files/xpt/vtxb.xpt";
DATA vtx.vtxb;
  SET qc_o_pop;
RUN;
LIBNAME vtx CLEAR;
%import_xpt(dir=&qc_out./files/xpt, members=vtxa vtxb, out=&qc_out./files/xout)
LIBNAME vto "&qc_out./files/xout";
%qc_compare(base=qc_o_lis, compare=vto.vtxa, tol=0, what=vtxa read back)
%qc_compare(base=qc_o_pop, compare=vto.vtxb, tol=0, what=vtxb read back)
%qc_file(path=&qc_out./files/xout/vtxa.sas7bdat, expect=1)
LIBNAME vto CLEAR;

%qc_report(import_xpt, 3)
