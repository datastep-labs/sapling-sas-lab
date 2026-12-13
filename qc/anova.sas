/* Sapling SAS lab | Check %anova | 1.11.0
   The F test of a one-way layout, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Means A 2, B 5, C 9 (S10 missing, left out), grand mean 48/9. SSB = 3 x ((2-48/9)^2 +
   (5-48/9)^2 + (9-48/9)^2) = 74, SSW = 2 + 2 + 14 = 18; F = (74/2)/(18/6) = 37/3 on 2
   and 6 df; p = 1 - F(37/3; 2, 6) = 0.0074895; text "0.007". One row.
   Basis
   Hand calculation (textbook one-way ANOVA); the F distribution function of SAS (PROBF)
   and R (pf).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/anova.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/anova.sas
*/
%INCLUDE "_checks.sas";
%qc_open(anova)

/* One-way layout: A 1 2 3; B 4 5 6 (and one missing); C 7 8 12; a covariate base, a dose (1 2 3) and a site */
DATA qc_t_aov;
  LENGTH usubjid $8 grp $1 site $2;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ grp $ grpn dose site $ base x;
DATALINES4;
S01|A|1|1|S1|2|1
S02|A|1|1|S2|1|2
S03|A|1|1|S1|3|3
S04|B|2|2|S2|3|4
S05|B|2|2|S1|5|5
S06|B|2|2|S2|4|6
S07|C|3|3|S1|6|7
S08|C|3|3|S2|7|8
S09|C|3|3|S1|9|12
S10|B|2|2|S2|4|
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%anova(data=qc_t_aov, var=x, by=grp, out=o)
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=1 - PROBF(37 / 3, 2, 6))
%qc_text(data=o, where=%STR(stat = 'pval'), expect='0.007')

%qc_report(anova, 3)
