# Change an ADaM rule and verify the result

This lab uses the six public CDISCPILOT01 XPT files. It builds single-period examples of ADSL, ADAE, ADVS and ADLB. Use a fresh SAS session for each derivation. No source observations are needed to open the editor.

[Try the results in your browser](https://datastep-studio.pages.dev/sapling-book/adam/09-rule-workshop/) · [Open the rule editor](https://datastep-studio.pages.dev/sapling-book/workshop/editor.html) · [Look up a field](https://datastep-labs.github.io/sapling-sas/adam/metadata/)

## Start with the rule sheet

1. Open **ADaM rule editor.html** in the standalone starter. In DataStep Studio builds that offer **Sapling → Draft ADaM Program from a Plan**, you can also choose **Open visual rule editor**. DataStep Studio 1.0.0 bundles the older Sapling library. The standalone starter has its own 1.11.0 loader.
2. Select **Adverse events**. The pilot starts at 30 days. Change **Days after last dose** to **7** and review the highlighted `days=7` call. Choose **Changes** to see what the edit affected.
3. Save the rules and SAS separately. **Save rules** preserves decisions for the next edit. **Save SAS** creates a complete `derive.sas`. In the VS Code panel, **Open rules** and **Open SAS** open untitled documents. Save them under new filenames.
4. To resume, use **Open files** and select a `study.adam-plan.json` plus `columns.csv`. Compare your result to `window-7/derive.sas`. The 30-day and 14-day variants are included for comparison.

The built-in example keeps its illustrative description in sync when you edit the day count. Review and update study-specific source references yourself. All generated code remains a draft until reviewed.

## Run the standalone starter

Extract the full starter. Transfer `macros/`, `data/` and `adam-workshop/` to one directory on your test SAS server. Set the actual path and choose one supplied window in a **new** session. The folder containing these directories is the root.

```sas
%LET spl_root = /project/Sapling-ADaM-1.11.0;
%LET pilot_days = 30;
%INCLUDE "&spl_root./adam-workshop/run-pilot.sas";
```

Repeat with 14 and 7 in separate new sessions. The setup creates a temporary SDTM library under WORK and reads the XPT files without writing to their folder. Use a plain server path without SAS macro triggers.

## Run from the public lab

Use DataStep Studio with Sapling 1.11.0 loaded, or load a licensed local copy of the macros. Transfer the lab’s `sdtm/` and `adam-workshop/` folders to your test server. In a new SAS session, set the path and run these steps in order. Change the path to the workshop if you use separate locations.

```sas
%LET workshop = /project/sapling-sas-lab/adam-workshop;
%LET spl_xpt = /project/sapling-sas-lab/sdtm;
%INCLUDE "&workshop./prepare.sas";
```

Check the log for the six-source success message. Load the library if it is not already available. Run the program at `window-30/derive.sas` and check the log for completed structural checks. Then submit the separate comparison.

```sas
%LET qc_days = 30;
%INCLUDE "&workshop./check-events.sas";
```

For the seven-day variant use a fresh session, run `window-7/derive.sas` and supply `qc_days=7`. For a different draft you have saved, run that file explicitly. The launcher always uses one of the three named examples. The event check implements the public pilot choices only.

## Know what should change

[Open the recorded counts](observed/outcomes.json) or [follow the rules from source to output](https://datastep-labs.github.io/sapling-sas/adam/). The counts come from the three SAS runs and use only aggregate results.

| Inclusive days after last dose | Y | N | Unknown | Changed flags vs 30 |
|---:|---:|---:|---:|---:|
| 30 | 1,116 | 49 | 26 | 0 |
| 14 | 1,116 | 49 | 26 | 0 |
| 7 | 1,112 | 53 | 26 | 4 |

There are 1,191 events for every window. These are event counts. Each count can include several records for one subject. The seven-day window changes one onset 13 days after the last dose and three onsets 14 days after it. All other compared values stay the same.

**Four events, three participants, one change in the participant count.** Three people had those four events. Two still had a qualifying event under the shorter rule. The number of distinct participants with at least one qualifying event falls from 217 to 216. The log shows this second calculation separately.

| Table in WORK | What to inspect |
|---|---|
| `AD_SUMMARY` | Every input row is accounted for. The 16,415 vital signs include five records with a missing numeric result, so 16,410 reach ADVS. |
| `AD_RULES` | Find TRTEMFL and trace it to the onset date, first and last dose, window rule and source reference. |
| `AD_QC` | Inspect any structural failure by dataset and original row. Keep this table within the approved study environment. |
| `EVENT_REVIEW` | The matching key is STUDYID, USUBJID, AESEQ. A mismatch shows the variable and both values. |
| `ADSL` | Six subjects have a flagged imputed last exposure end. Review the associated LEXSEQ before using this rule elsewhere. |

## Prove that the comparison can fail

Run the 30-day version. In that same dedicated lab session, rerun **only** the comparison with `qc_days=7`. Expect an intentional error and four rows with `QCISSUE=VALUE` on `TRTEMFL`. In each, `QCPROD=Y` and `QCREF=N`. The files under `observed/` include this deliberately failed check. Retain the finding, correct the rule mismatch and rerun from a fresh session. Never change an expected value merely to remove an error.

## Use the local agent tools

With DataStep Studio’s `datastep` CLI installed, start in this directory.

```sh
datastep adam check window-30/study.adam-plan.json columns.csv
datastep adam impact window-30/study.adam-plan.json columns.csv window-7/study.adam-plan.json
datastep adam trace window-7/study.adam-plan.json columns.csv
datastep adam draft window-7/study.adam-plan.json columns.csv
datastep adam review window-7/study.adam-plan.json columns.csv window-7/ad_summary.csv
```

The commands operate locally. `draft` prints SAS. Other commands here return JSON. A failed check exits with a nonzero status. Write a new file only after checking that the command succeeded. With MCP, `sas_adam_plan` accepts authorized rule and column metadata as text. It has no submission or approval operation.

## Use with a different study

Create a new rule sheet and obtain a fresh column inventory using `%sdtm_inventory`. Confirm the study design, treatment variables, qualifying doses, source dates, parameter codes, units, timing, endpoint-specific rules and analysis populations against the approved plan. Independently define your comparator, exclusions, reference calculations and tolerances. The example uses calendar dates without intra-day treatment ordering. Crossover attribution, worsening, unit conversion, new derived parameters and study-specific imputation require separately specified logic.

[Book chapter](https://datastep-studio.pages.dev/sapling-book/adam/09-rule-workshop/) · [Macro definitions](https://github.com/datastep-labs/sapling-sas/tree/main/macros) · [Teaching checks](https://github.com/datastep-labs/sapling-sas-lab/tree/main/qc)

Production use requires the applicable Sapling license. The separate qualification package and pricing are available from DataStep Labs at [datastep.studio@gmail.com](mailto:datastep.studio@gmail.com).
