/* Sapling SAS lab | Check %wilcoxon | 1.11.0
   The rank-sum p-value and the Hodges-Lehmann shift of two groups without ties, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Ranks of B: 3 6 7 9 10, W = 35; E = 5 x 11/2 = 27.5; Var = 5 x 5 x 11/12; z = (35 -
   27.5 - 0.5)/sqrt(Var) = 1.462270; p = 2(1 - Phi(z)) = 0.143672. The 25 differences B -
   A: HL = the median (the 13th of them sorted). Moses limits: C = 12.5 - 1.959964 x
   sqrt(25 x 11/12) = 3.12 -> 3: the 3rd and the 23rd differences.
   Basis
   Hand calculation (Hollander and Wolfe, Nonparametric Statistical Methods, sections 4.1
   to 4.3); PROBNORM, pnorm.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/wilcoxon.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/wilcoxon.sas
*/
%INCLUDE "_checks.sas";
%qc_open(wilcoxon)

/* Two groups for the rank-sum test, no ties: A 1.1 2.3 3.5 4.2 6.6; B 2.9 5.1 6.0 7.7 8.4; and tied values (set tie): A 1 2 2 3 4, B 2 3 4 4 5 */
DATA qc_t_wx;
  LENGTH usubjid $8 set $4 grp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ set $ grp $ grpn x;
DATALINES4;
W01|none|A|1|1.1
W02|none|A|1|2.3
W03|none|A|1|3.5
W04|none|A|1|4.2
W05|none|A|1|6.6
W06|none|B|2|2.9
W07|none|B|2|5.1
W08|none|B|2|6.0
W09|none|B|2|7.7
W10|none|B|2|8.4
W11|tie|A|1|1
W12|tie|A|1|2
W13|tie|A|1|2
W14|tie|A|1|3
W15|tie|A|1|4
W16|tie|B|2|2
W17|tie|B|2|3
W18|tie|B|2|4
W19|tie|B|2|4
W20|tie|B|2|5
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%wilcoxon(data=qc_t_wx, where=(set = 'none'), var=x, by=grp, order=grpn, out=o)
DATA d;
  ARRAY a[5] _TEMPORARY_ (1.1 2.3 3.5 4.2 6.6);
  ARRAY b[5] _TEMPORARY_ (2.9 5.1 6.0 7.7 8.4);
  DO i = 1 TO 5;
    DO j = 1 TO 5;
      d = b[i] - a[j];
      OUTPUT;
    END;
  END;
  KEEP d;
RUN;
PROC SORT DATA=d;
  BY d;
RUN;
DATA _null_;
  SET d;
  IF _N_ = 3 THEN CALL SYMPUTX('e_lcl', d);
  IF _N_ = 13 THEN CALL SYMPUTX('e_hl', d);
  IF _N_ = 23 THEN CALL SYMPUTX('e_ucl', d);
RUN;
%qc_num(data=o, where=%STR(stat = 'pval'), expect=2 * (1 - PROBNORM(7 / SQRT(25 * 11 / 12))))
%qc_num(data=o, where=%STR(stat = 'estimate'), expect=&e_hl.)
%qc_num(data=o, where=%STR(stat = 'lcl'), expect=&e_lcl.)
%qc_num(data=o, where=%STR(stat = 'ucl'), expect=&e_ucl.)

%qc_report(wilcoxon, 4)
