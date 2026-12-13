# Sapling SAS macros: the lab

Learn the Sapling SAS macros for clinical trials in your browser, with the programs of the free book
[Sapling SAS macros](https://datastep-studio.pages.dev/sapling-book/) and **DataStep Studio**: ADSL, ADVS and ADAE, the tables of
a clinical study report, listings, figures, statistics and QC, on the public CDISC pilot study.

## Try a metadata change

[Watch the two-minute walkthrough](https://datastep-studio.pages.dev/sapling-book/workshop/) · [Download the free teaching bundle](https://datastep-studio.pages.dev/sapling-book/workshop/#downloads) · [Open the browser editor](https://datastep-studio.pages.dev/sapling-book/workshop/editor.html)

These exercises use Sapling SAS **1.11.0**. If your SAS log shows 1.10.0, use the [standalone starter](https://datastep-studio.pages.dev/sapling-book/workshop/#downloads) in a fresh session. It includes the matching SAS library and the public pilot data.

[Build four analysis datasets](adam-workshop/) from the SDTM files. Change a single event interval, inspect the generated SAS and use a separate program to find four differences. [Explore the three results in the book](https://datastep-studio.pages.dev/sapling-book/adam/09-rule-workshop/) or [open the field dictionary](https://datastep-labs.github.io/sapling-sas/adam/metadata/).

[Look up an analysis variable](https://datastep-labs.github.io/sapling-sas/adam/variables/) or [download the printable field guide](https://datastep-studio.pages.dev/sapling-book/workshop/Sapling-ADaM-Field-Guide.pdf) with its review worksheet.

## Definitions, examples and quality checks

- **Read the definition** in [sapling-sas](https://github.com/datastep-labs/sapling-sas/tree/main). [Browse all macro definitions](https://github.com/datastep-labs/sapling-sas/tree/main/macros). For example, [`%MACRO describe`](https://github.com/datastep-labs/sapling-sas/blob/main/macros/describe.sas#L146) defines the calculation.
- **Run the example** in [macro-examples/](macro-examples/). [`macro-examples/describe.sas`](macro-examples/describe.sas) calls `%describe` on sample data.
- **Check the answer** with [qc/describe.sas](qc/describe.sas). The [QC folder](qc/) has a separate exercise for every macro. Each exercise needs a fresh SAS session.

[Find all 75 definitions, examples and QC programs in the book](https://datastep-studio.pages.dev/sapling-book/appendix/macros/).

**Production use requires a paid Sapling license.** For pricing, contact DataStep Labs at [datastep.studio@gmail.com](mailto:datastep.studio@gmail.com).
If your version grants free use during [Early Access](https://github.com/datastep-labs/sapling-sas/blob/main/LICENSE), that exception lasts until your entitlement ends.

## Open the lab

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/datastep-labs/sapling-sas-lab?quickstart=1)

Or open this link: <https://codespaces.new/datastep-labs/sapling-sas-lab?quickstart=1>

1. Click the button or the link and sign in to GitHub (a free account is enough).
2. Wait a minute or two. VS Code opens in your browser with DataStep Studio, the book's programs and the lab
   [START-HERE.md](START-HERE.md).
3. Connect to your free [SAS OnDemand for Academics](https://welcome.oda.sas.com) account and follow the book.

You install nothing on your computer. Each free GitHub account includes a monthly amount of codespace time, and
without a payment method you are never charged.

## What is in here

| Folder or file | What |
|---|---|
| [START-HERE.md](START-HERE.md) | Connect to SAS OnDemand and run the first program |
| [programs/](programs/) | The program of each chapter, named by chapter (`06_adsl.sas` is chapter 6); in a chapter, the file order is the run order |
| [solutions/](solutions/) | The solutions of the exercises, one program per chapter |
| [macro-examples/](macro-examples/) | One program per macro, to play with: run it, change a parameter, run it again. Each runs alone, on the example data of the macros |
| [adam-workshop/](adam-workshop/) | Edit decisions and compare ADSL, ADAE, ADVS and ADLB runs |
| [qc/](qc/) | Check an expected answer and inspect the results in WORK.QC_RESULTS |
| [sdtm/](sdtm/), [reference/](reference/) | The study data as SAS transport files: the SDTM, and the reference ADaM data sets for the QC chapter |
| `.devcontainer/` | The setup of the codespace: Python, Java, SASPy and DataStep Studio |

This folder is the study folder. Chapter programs start with `%LET spl_root = ..;`: DataStep Studio copies the folder
to your SAS OnDemand home when you run a program (project sync), and SAS starts in the program's folder, so `..` is
this folder on the server. The tables, listings and figures SAS writes come back into `out/`. You copy no data by
hand.

The examples and QC programs target Sapling macros 1.11.0. The book’s original chapter runs used version 1.10.0.

## The data

The data are the subjects of the CDISC pilot study, from the R packages
[pharmaversesdtm](https://cran.r-project.org/package=pharmaversesdtm) and
[pharmaverseadam](https://cran.r-project.org/package=pharmaverseadam) (Apache License 2.0). They are public test data,
not the data of a real study. The chapters use `sdtm/` and `reference/`; the programs of `macro-examples/` use the example
data of the macros in `macro-examples/data/`, the same subjects as the reference on the
[sapling-sas site](https://datastep-labs.github.io/sapling-sas/).

## On your own computer

Install [VS Code](https://code.visualstudio.com/) and the extension **DataStep Studio for SAS** from the Extensions
view, then clone or download this repository and open its folder. Chapter 3 of the book explains each step.
