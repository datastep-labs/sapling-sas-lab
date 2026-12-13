# Check a Sapling macro

Each program tests one behavior of Sapling SAS 1.11.0. The input, expected result and reason for that expectation are in the file. Start with [%describe](describe.sas) or [%adam_change](adam_change.sas).

1. Open a fresh SAS session for each program. Load Sapling through DataStep Studio or include the [loader](https://github.com/datastep-labs/sapling-sas/blob/main/macros/sapling.sas) from your copy of the library.
2. Run the file from the `qc` folder. Keep [_checks.sas](_checks.sas) beside it. Examples use synthetic or published example data and write to temporary storage.
3. Review `WORK.QC_RESULTS` and the SAS log. Each row has an expected value, the value obtained and a status. Any error or missing `LAB PASS` message needs investigation. End this session before the next exercise.

These are teaching examples. For production, review your approved study rules and compare results with independently derived data. For the versioned installation and operational qualification package, contact [DataStep Labs](mailto:datastep.studio@gmail.com). The [license terms](https://github.com/datastep-labs/sapling-sas/blob/main/LICENSE) for your version apply.

| Definition | Example | QC program |
| --- | --- | --- |
 | [%adam_adsl](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_adsl.sas) | [Example](../macro-examples/adam_adsl.sas) | [Check adam_adsl](adam_adsl.sas) |
 | [%adam_ae](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_ae.sas) | [Example](../macro-examples/adam_ae.sas) | [Check adam_ae](adam_ae.sas) |
 | [%adam_bds](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_bds.sas) | [Example](../macro-examples/adam_bds.sas) | [Check adam_bds](adam_bds.sas) |
 | [%adam_change](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_change.sas) | [Example](../macro-examples/adam_change.sas) | [Check adam_change](adam_change.sas) |
 | [%adam_check](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_check.sas) | [Example](../macro-examples/adam_check.sas) | [Check adam_check](adam_check.sas) |
 | [%adam_compare](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_compare.sas) | [Example](../macro-examples/adam_compare.sas) | [Check adam_compare](adam_compare.sas) |
 | [%adam_date](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_date.sas) | [Example](../macro-examples/adam_date.sas) | [Check adam_date](adam_date.sas) |
 | [%adam_visit](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_visit.sas) | [Example](../macro-examples/adam_visit.sas) | [Check adam_visit](adam_visit.sas) |
 | [%adjust](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adjust.sas) | [Example](../macro-examples/adjust.sas) | [Check adjust](adjust.sas) |
 | [%aeplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/aeplot.sas) | [Example](../macro-examples/aeplot.sas) | [Check aeplot](aeplot.sas) |
 | [%ancova](https://github.com/datastep-labs/sapling-sas/blob/main/macros/ancova.sas) | [Example](../macro-examples/ancova.sas) | [Check ancova](ancova.sas) |
 | [%anova](https://github.com/datastep-labs/sapling-sas/blob/main/macros/anova.sas) | [Example](../macro-examples/anova.sas) | [Check anova](anova.sas) |
 | [%ard](https://github.com/datastep-labs/sapling-sas/blob/main/macros/ard.sas) | [Example](../macro-examples/ard.sas) | [Check ard](ard.sas) |
 | [%barplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/barplot.sas) | [Example](../macro-examples/barplot.sas) | [Check barplot](barplot.sas) |
 | [%baseline](https://github.com/datastep-labs/sapling-sas/blob/main/macros/baseline.sas) | [Example](../macro-examples/baseline.sas) | [Check baseline](baseline.sas) |
 | [%boxplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/boxplot.sas) | [Example](../macro-examples/boxplot.sas) | [Check boxplot](boxplot.sas) |
 | [%chisq](https://github.com/datastep-labs/sapling-sas/blob/main/macros/chisq.sas) | [Example](../macro-examples/chisq.sas) | [Check chisq](chisq.sas) |
 | [%cmh](https://github.com/datastep-labs/sapling-sas/blob/main/macros/cmh.sas) | [Example](../macro-examples/cmh.sas) | [Check cmh](cmh.sas) |
 | [%columns](https://github.com/datastep-labs/sapling-sas/blob/main/macros/columns.sas) | [Example](../macro-examples/columns.sas) | [Check columns](columns.sas) |
 | [%cox](https://github.com/datastep-labs/sapling-sas/blob/main/macros/cox.sas) | [Example](../macro-examples/cox.sas) | [Check cox](cox.sas) |
 | [%csv](https://github.com/datastep-labs/sapling-sas/blob/main/macros/csv.sas) | [Example](../macro-examples/csv.sas) | [Check csv](csv.sas) |
 | [%describe](https://github.com/datastep-labs/sapling-sas/blob/main/macros/describe.sas) | [Example](../macro-examples/describe.sas) | [Check describe](describe.sas) |
 | [%fisher](https://github.com/datastep-labs/sapling-sas/blob/main/macros/fisher.sas) | [Example](../macro-examples/fisher.sas) | [Check fisher](fisher.sas) |
 | [%flag_first](https://github.com/datastep-labs/sapling-sas/blob/main/macros/flag_first.sas) | [Example](../macro-examples/flag_first.sas) | [Check flag_first](flag_first.sas) |
 | [%flag_if_any](https://github.com/datastep-labs/sapling-sas/blob/main/macros/flag_if_any.sas) | [Example](../macro-examples/flag_if_any.sas) | [Check flag_if_any](flag_if_any.sas) |
 | [%forestplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/forestplot.sas) | [Example](../macro-examples/forestplot.sas) | [Check forestplot](forestplot.sas) |
 | [%freq](https://github.com/datastep-labs/sapling-sas/blob/main/macros/freq.sas) | [Example](../macro-examples/freq.sas) | [Check freq](freq.sas) |
 | [%import_xpt](https://github.com/datastep-labs/sapling-sas/blob/main/macros/import_xpt.sas) | [Example](../macro-examples/import_xpt.sas) | [Check import_xpt](import_xpt.sas) |
 | [%interaction_genmod](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_genmod.sas) | [Example](../macro-examples/interaction_genmod.sas) | [Check interaction_genmod](interaction_genmod.sas) |
 | [%interaction_glm](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_glm.sas) | [Example](../macro-examples/interaction_glm.sas) | [Check interaction_glm](interaction_glm.sas) |
 | [%interaction_logistic](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_logistic.sas) | [Example](../macro-examples/interaction_logistic.sas) | [Check interaction_logistic](interaction_logistic.sas) |
 | [%interaction_phreg](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_phreg.sas) | [Example](../macro-examples/interaction_phreg.sas) | [Check interaction_phreg](interaction_phreg.sas) |
 | [%km](https://github.com/datastep-labs/sapling-sas/blob/main/macros/km.sas) | [Example](../macro-examples/km.sas) | [Check km](km.sas) |
 | [%kmplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/kmplot.sas) | [Example](../macro-examples/kmplot.sas) | [Check kmplot](kmplot.sas) |
 | [%layout](https://github.com/datastep-labs/sapling-sas/blob/main/macros/layout.sas) | [Example](../macro-examples/layout.sas) | [Check layout](layout.sas) |
 | [%lineplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/lineplot.sas) | [Example](../macro-examples/lineplot.sas) | [Check lineplot](lineplot.sas) |
 | [%locf](https://github.com/datastep-labs/sapling-sas/blob/main/macros/locf.sas) | [Example](../macro-examples/locf.sas) | [Check locf](locf.sas) |
 | [%logistic](https://github.com/datastep-labs/sapling-sas/blob/main/macros/logistic.sas) | [Example](../macro-examples/logistic.sas) | [Check logistic](logistic.sas) |
 | [%logrank](https://github.com/datastep-labs/sapling-sas/blob/main/macros/logrank.sas) | [Example](../macro-examples/logrank.sas) | [Check logrank](logrank.sas) |
 | [%lsmeans](https://github.com/datastep-labs/sapling-sas/blob/main/macros/lsmeans.sas) | [Example](../macro-examples/lsmeans.sas) | [Check lsmeans](lsmeans.sas) |
 | [%meanplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/meanplot.sas) | [Example](../macro-examples/meanplot.sas) | [Check meanplot](meanplot.sas) |
 | [%merge_subject](https://github.com/datastep-labs/sapling-sas/blob/main/macros/merge_subject.sas) | [Example](../macro-examples/merge_subject.sas) | [Check merge_subject](merge_subject.sas) |
 | [%mmrm](https://github.com/datastep-labs/sapling-sas/blob/main/macros/mmrm.sas) | [Example](../macro-examples/mmrm.sas) | [Check mmrm](mmrm.sas) |
 | [%param_wide](https://github.com/datastep-labs/sapling-sas/blob/main/macros/param_wide.sas) | [Example](../macro-examples/param_wide.sas) | [Check param_wide](param_wide.sas) |
 | [%pick](https://github.com/datastep-labs/sapling-sas/blob/main/macros/pick.sas) | [Example](../macro-examples/pick.sas) | [Check pick](pick.sas) |
 | [%pool](https://github.com/datastep-labs/sapling-sas/blob/main/macros/pool.sas) | [Example](../macro-examples/pool.sas) | [Check pool](pool.sas) |
 | [%print](https://github.com/datastep-labs/sapling-sas/blob/main/macros/print.sas) | [Example](../macro-examples/print.sas) | [Check print](print.sas) |
 | [%profileplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/profileplot.sas) | [Example](../macro-examples/profileplot.sas) | [Check profileplot](profileplot.sas) |
 | [%proportion](https://github.com/datastep-labs/sapling-sas/blob/main/macros/proportion.sas) | [Example](../macro-examples/proportion.sas) | [Check proportion](proportion.sas) |
 | [%rate](https://github.com/datastep-labs/sapling-sas/blob/main/macros/rate.sas) | [Example](../macro-examples/rate.sas) | [Check rate](rate.sas) |
 | [%rateratio](https://github.com/datastep-labs/sapling-sas/blob/main/macros/rateratio.sas) | [Example](../macro-examples/rateratio.sas) | [Check rateratio](rateratio.sas) |
 | [%relchange](https://github.com/datastep-labs/sapling-sas/blob/main/macros/relchange.sas) | [Example](../macro-examples/relchange.sas) | [Check relchange](relchange.sas) |
 | [%risk](https://github.com/datastep-labs/sapling-sas/blob/main/macros/risk.sas) | [Example](../macro-examples/risk.sas) | [Check risk](risk.sas) |
 | [%scatterplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/scatterplot.sas) | [Example](../macro-examples/scatterplot.sas) | [Check scatterplot](scatterplot.sas) |
 | [%sdtm_inventory](https://github.com/datastep-labs/sapling-sas/blob/main/macros/sdtm_inventory.sas) | [Example](../macro-examples/sdtm_inventory.sas) | [Check sdtm_inventory](sdtm_inventory.sas) |
 | [%sdtm_supp](https://github.com/datastep-labs/sapling-sas/blob/main/macros/sdtm_supp.sas) | [Example](../macro-examples/sdtm_supp.sas) | [Check sdtm_supp](sdtm_supp.sas) |
 | [%stack](https://github.com/datastep-labs/sapling-sas/blob/main/macros/stack.sas) | [Example](../macro-examples/stack.sas) | [Check stack](stack.sas) |
 | [%study](https://github.com/datastep-labs/sapling-sas/blob/main/macros/study.sas) | [Example](../macro-examples/study.sas) | [Check study](study.sas) |
 | [%summarize](https://github.com/datastep-labs/sapling-sas/blob/main/macros/summarize.sas) | [Example](../macro-examples/summarize.sas) | [Check summarize](summarize.sas) |
 | [%summarize_groups](https://github.com/datastep-labs/sapling-sas/blob/main/macros/summarize_groups.sas) | [Example](../macro-examples/summarize_groups.sas) | [Check summarize_groups](summarize_groups.sas) |
 | [%table](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table.sas) | [Example](../macro-examples/table.sas) | [Check table](table.sas) |
 | [%table_ae](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_ae.sas) | [Example](../macro-examples/table_ae.sas) | [Check table_ae](table_ae.sas) |
 | [%table_model](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_model.sas) | [Example](../macro-examples/table_model.sas) | [Check table_model](table_model.sas) |
 | [%table_response](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_response.sas) | [Example](../macro-examples/table_response.sas) | [Check table_response](table_response.sas) |
 | [%table_shift](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_shift.sas) | [Example](../macro-examples/table_shift.sas) | [Check table_shift](table_shift.sas) |
 | [%table_summary](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_summary.sas) | [Example](../macro-examples/table_summary.sas) | [Check table_summary](table_summary.sas) |
 | [%table_tte](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_tte.sas) | [Example](../macro-examples/table_tte.sas) | [Check table_tte](table_tte.sas) |
 | [%table_visit](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_visit.sas) | [Example](../macro-examples/table_visit.sas) | [Check table_visit](table_visit.sas) |
 | [%termflags](https://github.com/datastep-labs/sapling-sas/blob/main/macros/termflags.sas) | [Example](../macro-examples/termflags.sas) | [Check termflags](termflags.sas) |
 | [%tte](https://github.com/datastep-labs/sapling-sas/blob/main/macros/tte.sas) | [Example](../macro-examples/tte.sas) | [Check tte](tte.sas) |
 | [%ttest](https://github.com/datastep-labs/sapling-sas/blob/main/macros/ttest.sas) | [Example](../macro-examples/ttest.sas) | [Check ttest](ttest.sas) |
 | [%visits](https://github.com/datastep-labs/sapling-sas/blob/main/macros/visits.sas) | [Example](../macro-examples/visits.sas) | [Check visits](visits.sas) |
 | [%wilcoxon](https://github.com/datastep-labs/sapling-sas/blob/main/macros/wilcoxon.sas) | [Example](../macro-examples/wilcoxon.sas) | [Check wilcoxon](wilcoxon.sas) |
 | [%windows](https://github.com/datastep-labs/sapling-sas/blob/main/macros/windows.sas) | [Example](../macro-examples/windows.sas) | [Check windows](windows.sas) |
 | [%worst](https://github.com/datastep-labs/sapling-sas/blob/main/macros/worst.sas) | [Example](../macro-examples/worst.sas) | [Check worst](worst.sas) |
