/* Sapling SAS lab | Check %termflags | 1.11.0
   One record per subject and term, FLAG Y or N

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   8 subjects x 3 terms (SOC1/T1, SOC1/T2, SOC2/T3) = 24 records; FLAG Y for S01/T1,
   S01/T2, S02/T1, S03/T3, S05/T2, S05/T3, S06/T3 (7); N for the other 17; S08 (C) has 3
   records, all N.
   Basis
   Hand count.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/termflags.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/termflags.sas
*/
%INCLUDE "_checks.sas";
%qc_open(termflags)

/* Subjects: A S01 F, S02 M, S03 F, S04 F; B S05 M, S06 M, S07 F; C S08 F */
DATA qc_fsl;
  LENGTH usubjid $8 trt $1 sex $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn sex $;
DATALINES4;
S01|A|1|F
S02|A|1|M
S03|A|1|F
S04|A|1|F
S05|B|2|M
S06|B|2|M
S07|B|2|F
S08|C|3|F
;;;;
RUN;

/* Events: S01 SOC1/T1 MILD, SOC1/T1 SEVERE, SOC1/T2 MODERATE; S02 SOC1/T1 MODERATE; S03 SOC2/T3 MILD; S05 SOC1/T2 MILD, SOC2/T3 SEVERE; S06 SOC2/T3 MODERATE */
DATA qc_fae;
  LENGTH usubjid $8 trt $1 soc $8 term $8 sev $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ soc $ term $ sev $ seq;
DATALINES4;
S01|A|SOC1|T1|MILD|1
S01|A|SOC1|T1|SEVERE|2
S01|A|SOC1|T2|MODERATE|3
S02|A|SOC1|T1|MODERATE|1
S03|A|SOC2|T3|MILD|1
S05|B|SOC1|T2|MILD|1
S05|B|SOC2|T3|SEVERE|2
S06|B|SOC2|T3|MODERATE|1
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%termflags(data=qc_fae, denom=qc_fsl, terms=soc term, by=trt, out=t)
%qc_nobs(data=t, expect=24)
%qc_nobs(data=t, where=%STR(flag = 'Y'), expect=7)
%qc_nobs(data=t, where=%STR(usubjid = 'S08' and flag = 'N'), expect=3)
%qc_text(data=t, where=%STR(usubjid = 'S05' and term = 'T1'), var=flag, expect='N')
%qc_text(data=t, where=%STR(usubjid = 'S05' and term = 'T2'), var=flag, expect='Y')
%qc_text(data=t, where=%STR(usubjid = 'S05' and term = 'T2'), var=trt, expect='B')

%qc_report(termflags, 6)
