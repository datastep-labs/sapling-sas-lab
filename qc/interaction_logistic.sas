/* Sapling SAS lab | Check %interaction_logistic | 1.11.0
   The likelihood-ratio test of the interaction, against PROC LOGISTIC and glm() written
   in the test

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   The p-value is that of the test written in the test (1E-6 relative).
   Basis
   SAS: PROC LOGISTIC called directly. R: stats::glm and logLik.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_logistic.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/interaction_logistic.sas
*/
%INCLUDE "_checks.sas";
%qc_open(interaction_logistic)

/* Made-up responders (60 subjects; seeded): groups A B C, sex, age, resp Y/N */
DATA qc_m_bin;
  LENGTH usubjid $8 trt $1 sex $1 resp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn sex $ age resp $;
DATALINES4;
B01|A|1|F|31|N
B02|A|1|M|34|Y
B03|A|1|F|44|N
B04|A|1|M|51|N
B05|A|1|F|50|N
B06|A|1|M|39|N
B07|A|1|F|31|N
B08|A|1|M|43|N
B09|A|1|F|53|N
B10|A|1|M|36|Y
B11|A|1|F|46|N
B12|A|1|M|51|Y
B13|A|1|F|34|N
B14|A|1|M|60|N
B15|A|1|F|51|N
B16|A|1|M|48|N
B17|A|1|F|47|Y
B18|A|1|M|31|N
B19|A|1|F|58|Y
B20|A|1|M|46|N
B21|B|2|F|42|Y
B22|B|2|M|43|N
B23|B|2|F|70|Y
B24|B|2|M|66|Y
B25|B|2|F|38|Y
B26|B|2|M|41|Y
B27|B|2|F|47|Y
B28|B|2|M|36|N
B29|B|2|F|51|Y
B30|B|2|M|54|Y
B31|B|2|F|44|Y
B32|B|2|M|53|Y
B33|B|2|F|39|N
B34|B|2|M|37|N
B35|B|2|F|34|N
B36|B|2|M|43|N
B37|B|2|F|39|N
B38|B|2|M|65|N
B39|B|2|F|42|N
B40|B|2|M|32|N
B41|C|3|F|43|Y
B42|C|3|M|69|Y
B43|C|3|F|36|Y
B44|C|3|M|41|N
B45|C|3|F|39|N
B46|C|3|M|56|N
B47|C|3|F|47|Y
B48|C|3|M|34|N
B49|C|3|F|50|N
B50|C|3|M|68|Y
B51|C|3|F|62|Y
B52|C|3|M|34|N
B53|C|3|F|67|N
B54|C|3|M|55|Y
B55|C|3|F|62|Y
B56|C|3|M|38|N
B57|C|3|F|53|Y
B58|C|3|M|68|Y
B59|C|3|F|33|N
B60|C|3|M|37|N
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%SYMDEL e_p / NOWARN;
PROC LOGISTIC DATA=qc_m_bin;
  CLASS trt sex / PARAM=GLM;
  MODEL resp(EVENT='Y') = trt sex / GCONV=1E-12;
  ODS OUTPUT FitStatistics=f0;
RUN;
PROC LOGISTIC DATA=qc_m_bin;
  CLASS trt sex / PARAM=GLM;
  MODEL resp(EVENT='Y') = trt sex trt*sex / GCONV=1E-12;
  ODS OUTPUT FitStatistics=f1;
RUN;
DATA _null_;
  MERGE f0(WHERE=(criterion = '-2 Log L') RENAME=(interceptandcovariates=a))
    f1(WHERE=(criterion = '-2 Log L') RENAME=(interceptandcovariates=b));
  CALL SYMPUTX('e_p', 1 - PROBCHI(a - b, 2));
RUN;
%interaction_logistic(data=qc_m_bin, var=resp, event="Y", by=trt, factor=sex, out=o)
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=&e_p., tol=1E-6)

%qc_report(interaction_logistic, 2)
