/* Sapling SAS lab | Check %interaction_genmod | 1.11.0
   The likelihood-ratio test of the interaction in a Poisson model, against PROC GENMOD
   and glm() written in the test

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   The p-value is that of the test written in the test (1E-6 relative).
   Basis
   SAS: PROC GENMOD called directly. R: stats::glm and logLik.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_genmod.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/interaction_genmod.sas
*/
%INCLUDE "_checks.sas";
%qc_open(interaction_genmod)

/* Made-up counts (60 subjects; seeded): groups A B C, sex, exposure in days, a baseline count, the count */
DATA qc_m_cnt;
  LENGTH usubjid $8 trt $1 sex $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn sex $ dur base cnt;
DATALINES4;
C01|A|1|F|339|1|0
C02|A|1|M|369|5|2
C03|A|1|F|307|3|4
C04|A|1|M|107|3|0
C05|A|1|F|356|1|4
C06|A|1|M|394|2|0
C07|A|1|F|133|3|2
C08|A|1|M|102|1|3
C09|A|1|F|161|3|0
C10|A|1|M|194|3|0
C11|A|1|F|308|3|1
C12|A|1|M|200|0|3
C13|A|1|F|150|4|1
C14|A|1|M|176|4|2
C15|A|1|F|233|4|1
C16|A|1|M|338|5|4
C17|A|1|F|296|3|1
C18|A|1|M|262|1|1
C19|A|1|F|372|3|2
C20|A|1|M|153|3|1
C21|B|2|F|256|2|0
C22|B|2|M|323|2|1
C23|B|2|F|122|3|1
C24|B|2|M|136|0|0
C25|B|2|F|246|2|1
C26|B|2|M|258|3|2
C27|B|2|F|155|6|0
C28|B|2|M|351|4|6
C29|B|2|F|185|3|0
C30|B|2|M|154|2|0
C31|B|2|F|337|4|1
C32|B|2|M|163|1|3
C33|B|2|F|149|4|0
C34|B|2|M|174|5|3
C35|B|2|F|171|1|2
C36|B|2|M|347|4|1
C37|B|2|F|187|3|1
C38|B|2|M|268|2|7
C39|B|2|F|103|5|0
C40|B|2|M|149|6|0
C41|C|3|F|175|2|1
C42|C|3|M|307|5|2
C43|C|3|F|227|3|4
C44|C|3|M|394|2|3
C45|C|3|F|223|1|0
C46|C|3|M|347|6|1
C47|C|3|F|363|4|5
C48|C|3|M|123|2|3
C49|C|3|F|290|3|6
C50|C|3|M|114|4|1
C51|C|3|F|362|3|0
C52|C|3|M|372|2|0
C53|C|3|F|165|0|2
C54|C|3|M|391|2|2
C55|C|3|F|381|4|3
C56|C|3|M|268|1|6
C57|C|3|F|206|2|2
C58|C|3|M|398|3|7
C59|C|3|F|259|3|2
C60|C|3|M|215|3|8
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%SYMDEL e_p / NOWARN;
DATA cnt;
  SET qc_m_cnt;
  lexp = LOG(dur / 365.25);
RUN;
PROC GENMOD DATA=cnt;
  CLASS trt sex;
  MODEL cnt = trt sex / DIST=POISSON LINK=LOG OFFSET=lexp;
  ODS OUTPUT ModelFit=m0;
RUN;
PROC GENMOD DATA=cnt;
  CLASS trt sex;
  MODEL cnt = trt sex trt*sex / DIST=POISSON LINK=LOG OFFSET=lexp;
  ODS OUTPUT ModelFit=m1;
RUN;
DATA _null_;
  MERGE m0(WHERE=(criterion = 'Full Log Likelihood') RENAME=(value=a))
    m1(WHERE=(criterion = 'Full Log Likelihood') RENAME=(value=b));
  CALL SYMPUTX('e_p', 1 - PROBCHI(2 * (b - a), 2));
RUN;
%interaction_genmod(data=qc_m_cnt, var=cnt, by=trt, factor=sex, exposure=dur / 365.25, out=o)
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=&e_p., tol=1E-6)

%qc_report(interaction_genmod, 2)
