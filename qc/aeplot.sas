/* Sapling SAS lab | Check %aeplot | 1.11.0
   The percent of the subjects of each term and group

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A (N 4): HEADACHE P1 P2 -> 50% (N 2), NAUSEA 0% (N 0), RASH 25%. B (N 5): HEADACHE
   20%, NAUSEA X1 X2 -> 40% (N 2), RASH 20%. 6 rows of KIND percent; the PNG and (SAS)
   the RTF.
   Basis
   Hand count.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/aeplot.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/aeplot.sas
*/
%INCLUDE "_checks.sas";
%qc_open(aeplot)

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
%aeplot(data=qc_f_ae, denom=qc_f_sl, where=(trtemfl = 'Y'), term=aedecod, by=trta, reference="A", file=&qc_out./files/f_ae, out=a)
%qc_nobs(data=a, where=%STR(kind = 'percent'), expect=6)
%qc_num(data=a, where=%STR(kind = 'percent' and trta = 'A' and aedecod = 'HEADACHE'), var=x, expect=50)
%qc_num(data=a, where=%STR(kind = 'percent' and trta = 'A' and aedecod = 'HEADACHE'), var=n, expect=2)
%qc_num(data=a, where=%STR(kind = 'percent' and trta = 'A' and aedecod = 'NAUSEA'), var=x, expect=0)
%qc_num(data=a, where=%STR(kind = 'percent' and trta = 'A' and aedecod = 'RASH'), var=x, expect=25)
%qc_num(data=a, where=%STR(kind = 'percent' and trta = 'B' and aedecod = 'NAUSEA'), var=x, expect=40)
%qc_num(data=a, where=%STR(kind = 'percent' and trta = 'B' and aedecod = 'HEADACHE'), var=x, expect=20)
%qc_file(path=&qc_out./files/f_ae.png)
%qc_file(path=&qc_out./files/f_ae.rtf)

%qc_report(aeplot, 9)
