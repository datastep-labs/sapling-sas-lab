/* Sapling SAS lab | Check %layout | 1.11.0
   A table of a continuous block, a frequency block and a p-value of all groups

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Rows "Age (years)", "Sex", "Sex: chi-square test". n: C1 4, C2 5; Mean (SD): "6.3
   (1.50)", "4.0 (3.54)"; Median "6.0", "3.0"; Min, Max "5, 8", "1, 10". The row " F"
   (two blanks): C1 " 1 (7.7%)", C2 " 3 (75.0%)"; " M": "12 (92.3%)", " 1 (25.0%)" (the
   counts right aligned to the widest, 12). p-value: C99 "0.012". The headers: C1
   "B|(N=13)", C2 "A|(N=4)", C99 "All groups".
   Basis
   The texts typed in the data lines put into the templates of the line table by hand.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/layout.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/layout.sas
*/
%INCLUDE "_checks.sas";
%qc_open(layout)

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

/* A p-value of all groups typed by hand: 0.0123, printed 0.012 */
DATA qc_o_rpval;
  LENGTH trt $8 groups $40 block $40 stat $16 text $40;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT trt $ groups $ block $ stat $ value text $;
DATALINES4;
||Sex: chi-square test|pval|0.0123|0.012
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%stack(qc_o_rdesc qc_o_rfreq qc_o_rpval, out=t)
%columns(data=t, n=qc_o_pop, var=trt, order=trtn, out=c)
%layout(data=t, columns=c, var=trt, out=d)
%qc_nobs(data=d, where=%STR(row = 'Age (years)'), expect=1)
%qc_nobs(data=d, where=%STR(row = 'Sex'), expect=1)
%qc_nobs(data=d, where=%STR(row = 'Sex: chi-square test'), expect=1)
%qc_text(data=d, where=%STR(STRIP(row) = 'n'), var=c1, expect='4')
%qc_text(data=d, where=%STR(STRIP(row) = 'n'), var=c2, expect='5')
%qc_text(data=d, where=%STR(STRIP(row) = 'Mean (SD)'), var=c1, expect='6.3 (1.50)')
%qc_text(data=d, where=%STR(STRIP(row) = 'Mean (SD)'), var=c2, expect='4.0 (3.54)')
%qc_text(data=d, where=%STR(STRIP(row) = 'Median'), var=c1, expect='6.0')
%qc_text(data=d, where=%STR(STRIP(row) = 'Min, Max'), var=c1, expect='5, 8')
%qc_text(data=d, where=%STR(STRIP(row) = 'Min, Max'), var=c2, expect='1, 10')
%qc_nobs(data=d, where=row = '  F' and c1 = ' 1 (7.7%)' and c2 = ' 3 (75.0%)', expect=1)
%qc_nobs(data=d, where=row = '  M' and c1 = '12 (92.3%)' and c2 = ' 1 (25.0%)', expect=1)
%qc_text(data=d, where=%STR(STRIP(row) = 'p-value'), var=c99, expect='0.012')
DATA _null_;
  SET d(OBS=1);
  CALL SYMPUTX('qc_o_l1', VLABEL(c1));
  CALL SYMPUTX('qc_o_l2', VLABEL(c2));
  CALL SYMPUTX('qc_o_l99', VLABEL(c99));
RUN;
%qc_value(got=%SUPERQ(qc_o_l1), expect=B|(N=13), what=the header of C1)
%qc_value(got=%SUPERQ(qc_o_l2), expect=A|(N=4), what=the header of C2)
%qc_value(got=%SUPERQ(qc_o_l99), expect=All groups, what=the header of C99)

%qc_report(layout, 16)
