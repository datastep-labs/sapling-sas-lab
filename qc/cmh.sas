/* Sapling SAS lab | Check %cmh | 1.11.0
   The Mantel-Haenszel test of two 2 x 2 tables by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   S1: a (A, Y) = 6, n1 = n2 = 10, m1 = 9, m2 = 11, N = 20: E = 4.5, V = 10 x 10 x 9 x 11
   / (20^2 x 19) = 9900/7600. S2: a = 5, m1 = 7, m2 = 13: E = 3.5, V = 9100/7600. Q =
   (1.5 + 1.5)^2 / (19000/7600) = 3.6 on 1 df; p = 0.057780 (for 2 x 2 tables the general
   association equals the MH statistic).
   Basis
   Hand calculation (Mantel and Haenszel 1959); PROBCHI, pchisq.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/cmh.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/cmh.sas
*/
%INCLUDE "_checks.sas";
%qc_open(cmh)

/* Responders in two sites: S1 A 6 Y 4 N, B 3 Y 7 N; S2 A 5 Y 5 N, B 2 Y 8 N; a score 1 2 3 for the row mean test */
DATA qc_t_cmh;
  LENGTH usubjid $8 site $2 trt $1 resp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ site $ trt $ resp $ score;
DATALINES4;
C01|S1|A|Y|3
C02|S1|A|Y|3
C03|S1|A|Y|2
C04|S1|A|Y|3
C05|S1|A|Y|2
C06|S1|A|Y|3
C07|S1|A|N|1
C08|S1|A|N|2
C09|S1|A|N|1
C10|S1|A|N|2
C11|S1|B|Y|2
C12|S1|B|Y|3
C13|S1|B|Y|2
C14|S1|B|N|1
C15|S1|B|N|1
C16|S1|B|N|2
C17|S1|B|N|1
C18|S1|B|N|1
C19|S1|B|N|2
C20|S1|B|N|1
C21|S2|A|Y|3
C22|S2|A|Y|3
C23|S2|A|Y|2
C24|S2|A|Y|3
C25|S2|A|Y|3
C26|S2|A|N|1
C27|S2|A|N|2
C28|S2|A|N|1
C29|S2|A|N|2
C30|S2|A|N|2
C31|S2|B|Y|2
C32|S2|B|Y|3
C33|S2|B|N|1
C34|S2|B|N|1
C35|S2|B|N|2
C36|S2|B|N|1
C37|S2|B|N|1
C38|S2|B|N|1
C39|S2|B|N|2
C40|S2|B|N|1
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%cmh(data=qc_t_cmh, var=resp, by=trt, strata=site, out=o)
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=1 - PROBCHI(3.6, 1))

%qc_report(cmh, 2)
