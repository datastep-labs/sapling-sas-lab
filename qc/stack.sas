/* Sapling SAS lab | Check %stack | 1.11.0
   Two results one under another, RESULT and ORD, a variable one result lacks

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   20 rows: the 12 of qc_o_rdesc first with RESULT QC_O_RDESC and ORD 1, then the 8 of
   qc_o_rfreq with RESULT QC_O_RFREQ and ORD 2; SEX blank in the rows of qc_o_rdesc; the
   mean of B is 6.25 with its text 6.3.
   Basis
   Hand count of the data lines.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/stack.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/stack.sas
*/
%INCLUDE "_checks.sas";
%qc_open(stack)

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
%stack(qc_o_rdesc qc_o_rfreq, out=t)
%qc_nobs(data=t, expect=20)
%qc_nobs(data=t, where=%STR(result = 'QC_O_RDESC' and ord = 1), expect=12)
%qc_nobs(data=t, where=%STR(result = 'QC_O_RFREQ' and ord = 2), expect=8)
%qc_nobs(data=t, where=%STR(result = 'QC_O_RDESC' and sex = ' '), expect=12)
%qc_num(data=t, where=%STR(trt = 'B' and stat = 'mean'), expect=6.25)
%qc_text(data=t, where=%STR(trt = 'B' and stat = 'mean'), expect='6.3')

%qc_report(stack, 6)
