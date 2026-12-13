/* Sapling SAS lab | Check %barplot | 1.11.0
   The percent of the subjects of the population, a subject once in a category

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A (N 4): MILD P1 (twice) and P3 -> 2, 50%; MODERATE P2 -> 1, 25%; no SEVERE bar. B (N
   5): MILD X1 -> 20%; MODERATE X4 -> 20%; SEVERE X1 X2 (X2 twice) -> 2, 40%. DENOM 4 and
   5; 5 bars.
   Basis
   Hand count.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/barplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/barplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(barplot)

/* The population: A P1 to P4, B X1 to X5 */
DATA qc_f_sl;
  LENGTH usubjid $8 trta $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trta $;
DATALINES4;
P1|A
P2|A
P3|A
P4|A
X1|B
X2|B
X3|B
X4|B
X5|B
;;;;
RUN;

/* Adverse events: P1 HEADACHE MILD twice, P2 HEADACHE MODERATE, P3 RASH MILD; X1 HEADACHE MILD, X1 NAUSEA SEVERE, X2 NAUSEA SEVERE twice, X4 RASH MODERATE */
DATA qc_f_ae;
  LENGTH usubjid $8 trta $1 aedecod $20 aesev $10 trtemfl $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trta $ aedecod $ aesev $ trtemfl $;
DATALINES4;
P1|A|HEADACHE|MILD|Y
P1|A|HEADACHE|MILD|Y
P2|A|HEADACHE|MODERATE|Y
P3|A|RASH|MILD|Y
X1|B|HEADACHE|MILD|Y
X1|B|NAUSEA|SEVERE|Y
X2|B|NAUSEA|SEVERE|Y
X2|B|NAUSEA|SEVERE|Y
X4|B|RASH|MODERATE|Y
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%barplot(data=qc_f_ae, denom=qc_f_sl, var=aesev, by=trta, file=&qc_out./files/f_bar, out=b)
%qc_nobs(data=b, expect=5)
%qc_num(data=b, where=%STR(trta = 'A' and x = 'MILD'), var=y, expect=50)
%qc_num(data=b, where=%STR(trta = 'A' and x = 'MILD'), var=n, expect=2)
%qc_num(data=b, where=%STR(trta = 'A' and x = 'MILD'), var=denom, expect=4)
%qc_num(data=b, where=%STR(trta = 'A' and x = 'MODERATE'), var=y, expect=25)
%qc_nobs(data=b, where=%STR(trta = 'A' and x = 'SEVERE'), expect=0)
%qc_num(data=b, where=%STR(trta = 'B' and x = 'SEVERE'), var=y, expect=40)
%qc_num(data=b, where=%STR(trta = 'B' and x = 'SEVERE'), var=denom, expect=5)
%qc_file(path=&qc_out./files/f_bar.png)
%qc_file(path=&qc_out./files/f_bar.rtf)

%qc_report(barplot, 10)
