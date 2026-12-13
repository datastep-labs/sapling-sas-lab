/* Sapling SAS lab | Check %table | 1.11.0
   One call against the separate calls

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   tone.lst is the same as tsep.lst line for line; ard/tone.csv the same as ard/tsep.csv;
   t_cols and t_display (the defaults) exist.
   Basis
   The separate calls written in the test (docs/sas.md: %table holds no logic of its
   own).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table)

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

/* A result of a continuous variable typed by hand in the result shape: A n 5 mean 4.0 SD 3.54 ...; B n 4 mean 6.3 SD 1.50 ... */
DATA qc_o_rdesc;
  LENGTH trt $8 groups $40 block $40 stat $16 text $40;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT trt $ groups $ block $ stat $ value text $;
DATALINES4;
A|TRT|Age (years)|n|5|5
A|TRT|Age (years)|mean|4|4.0
A|TRT|Age (years)|sd|3.5355339059|3.54
A|TRT|Age (years)|median|3|3.0
A|TRT|Age (years)|min|1|1
A|TRT|Age (years)|max|10|10
B|TRT|Age (years)|n|4|4
B|TRT|Age (years)|mean|6.25|6.3
B|TRT|Age (years)|sd|1.5|1.50
B|TRT|Age (years)|median|6|6.0
B|TRT|Age (years)|min|5|5
B|TRT|Age (years)|max|8|8
;;;;
RUN;

/* A result of a category typed by hand: A F 3 (75.0%), M 1 (25.0%); B F 1 (7.7%), M 12 (92.3%) */
DATA qc_o_rfreq;
  LENGTH trt $8 sex $1 groups $40 block $40 stat $16 text $40;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT trt $ sex $ groups $ block $ stat $ value text $;
DATALINES4;
A|F|TRT SEX|Sex|n|3|3
A|F|TRT SEX|Sex|pct|75|(75.0%)
A|M|TRT SEX|Sex|n|1|1
A|M|TRT SEX|Sex|pct|25|(25.0%)
B|F|TRT SEX|Sex|n|1|1
B|F|TRT SEX|Sex|pct|7.6923076923|(7.7%)
B|M|TRT SEX|Sex|n|12|12
B|M|TRT SEX|Sex|pct|92.307692308|(92.3%)
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%LET qc_o_old = LS=%SYSFUNC(GETOPTION(LS)) PS=%SYSFUNC(GETOPTION(PS)) %SYSFUNC(GETOPTION(DATE)) %SYSFUNC(GETOPTION(NUMBER)) %SYSFUNC(GETOPTION(CENTER)) VALIDVARNAME=%SYSFUNC(GETOPTION(VALIDVARNAME)) %SYSFUNC(GETOPTION(FMTERR)) MISSING="%SYSFUNC(GETOPTION(MISSING))";
%LET spl_out = &qc_out./files/o_tbl;
%LET spl_program = t_tbl;
OPTIONS NODATE NONUMBER;
%stack(qc_o_rdesc qc_o_rfreq, out=t)
TITLE1 "Table 9 One call";
%columns(data=t, n=qc_o_pop, var=trt, order=trtn, out=sc)
%ard(data=t, columns=sc, file=tsep)
%layout(data=t, columns=sc, var=trt, out=sd)
%print(data=sd, by=row, var=c:, together=grp, label=%STR(row=" "), file=&qc_out./files/o_tbl/tsep)
%table(data=t, n=qc_o_pop, var=trt, order=trtn, file=&qc_out./files/o_tbl/tone)
TITLE;
OPTIONS &qc_o_old. FORMDLIM='';
DATA a;
  INFILE "&qc_out./files/o_tbl/tsep.lst" LRECL=400 TRUNCOVER;
  INPUT line $CHAR400.;
RUN;
DATA b;
  INFILE "&qc_out./files/o_tbl/tone.lst" LRECL=400 TRUNCOVER;
  INPUT line $CHAR400.;
RUN;
%qc_compare(base=a, compare=b, var=line, what=the .lst of table against the separate calls)
DATA a2;
  INFILE "&qc_out./files/o_tbl/ard/tsep.csv" LRECL=400 TRUNCOVER;
  INPUT line $CHAR400.;
RUN;
DATA b2;
  INFILE "&qc_out./files/o_tbl/ard/tone.csv" LRECL=400 TRUNCOVER;
  INPUT line $CHAR400.;
RUN;
%qc_compare(base=a2, compare=b2, var=line, what=the numbers file of table against ard)
%qc_exist(data=t_cols, expect=1)
%qc_exist(data=t_display, expect=1)

%qc_report(table, 4)
