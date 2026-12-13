# Start here: the Sapling SAS macros, in your browser

> **You see this page as plain text?** Press **Ctrl+Shift+V** (on a Mac **Cmd+Shift+V**) to read it formatted, with
> links you can click.

This is the lab for the free book [Sapling SAS macros](https://datastep-studio.pages.dev/sapling-book/). Everything is ready in
this window: **DataStep Studio**, the **Sapling macros**, the **programs of the book** and the **study data**. You
install nothing, and you copy no data by hand.

> **What you need:** a free [SAS OnDemand for Academics](https://welcome.oda.sas.com) account. Signing up takes a few
> minutes. Keep your user ID (or the e-mail address you sign in with) and your password at hand.

---

## Stop 0: connect to SAS OnDemand (2 minutes)

The first time you open the codespace, the window reloads once by itself after a few seconds, when DataStep Studio
is installed. If VS Code asks **Do you trust the authors of the files in this folder?**, choose **Trust Folder &
Continue**.

Then connect:

1. Press **F1**, type `connection profile`, and choose **DataStep Studio: Add New Connection Profile**.
2. Choose **SAS OnDemand for Academics**, then your **home region**. It is in the web address of SAS Studio: an
   address that starts with `https://odamid-euw1.oda.sas.com` means Europe 1 (`euw1`).
3. Type your SAS OnDemand **user ID** or the **e-mail address** you sign in with, and choose **Connect Now**.
4. Type your password. It is kept for this codespace, so you type it once.

**What you should see:** after a few seconds, the **Libraries** view on the right lists the libraries of your SAS
session (WORK, SASHELP and others).

Not sure about a step? Press **F1** and choose **DataStep Studio: Check Setup**: it says what is ready and what is
missing. Are the SAS programs plain black text? Press **F1**, type `reload window`, and choose **Developer: Reload
Window** once.

## Stop 1: the first call of a macro (2 minutes)

Open [programs/04_first.sas](programs/04_first.sas) and press **F4**.

**What you should see:** the SAS Log ends without an ERROR, and **SAS Output** shows the statistics of the height of
the students in SASHELP.CLASS, by sex: for the girls `n` is 9 and the mean is 60.6.

You did not `%INCLUDE` anything. In this lab the Sapling macros are in every new SAS session (the setting
`datastepStudio.saplingMacros.load` is `always` in this folder), and SAS finds each macro when a program calls it.

## Stop 2: the study data, without copying (2 minutes)

Open [programs/05_setup.sas](programs/05_setup.sas) and press **F4**.

**What you should see:** the log reads the SDTM transport files into SAS data sets, for example
`NOTE: The data set _SPLOUT.DM has 306 observations and 26 variables.`

The data are in this folder ([sdtm/](sdtm/) and [reference/](reference/)), and SAS runs on SAS OnDemand. When you run
a program, DataStep Studio copies the folder to your SAS OnDemand home (**project sync**) and SAS starts in the
program's folder. So the first line of each program, `%LET spl_root = ..;`, is this folder on the server. The tables,
listings and figures SAS writes come back into the folder `out/` here.

## Stop 3: your first ADaM data set (3 minutes)

Open [programs/06_adsl.sas](programs/06_adsl.sas) and press **F4**.

**What you should see:** `NOTE: The data set ADAM.ADSL has 306 observations and 27 variables.` Open the
**Libraries** view on the right, open **ADAM**, and double-click **ADSL**: the data set opens in the data viewer.
Press **?** there to see every key.

## Stop 4: play with any macro (as long as you like)

[Read the definition of `%describe`](https://github.com/datastep-labs/sapling-sas/blob/main/macros/describe.sas#L146) in the **sapling-sas** library.
The files here in **sapling-sas-lab** show you how to call the macros.

**Production use requires a paid Sapling license.** For pricing, contact DataStep Labs at [datastep.studio@gmail.com](mailto:datastep.studio@gmail.com).
If your version grants free use during [Early Access](https://github.com/datastep-labs/sapling-sas/blob/main/LICENSE), that exception lasts until your entitlement ends.

Open the folder [macro-examples/](macro-examples/): one program per macro, 75 in all, listed with what each macro does in
[macro-examples/README.md](macro-examples/README.md). Open one, for example [macro-examples/describe.sas](macro-examples/describe.sas), and press
**F4**.

**What you should see:** the log ends without an ERROR, and **SAS Output** shows the first rows of the result. At the
end of the program, every parameter of the macro is listed with its default: change one in the call, press **F4**
again, and see what changes. Each program runs alone, on the example data of the macros; the first one you run reads
that data (a few seconds).

---

## Go on with the book

The programs are named by chapter: `06_adsl.sas` belongs to chapter 6, and in a chapter the file order is the run
order. Read a chapter in the [book](https://datastep-studio.pages.dev/sapling-book/), type its program yourself or open it here,
and run it. The solutions of the exercises are in [solutions/](solutions/), one program per chapter. Each program
assigns the libraries it needs. A chapter uses the data sets of the chapters before it, and they stay in your SAS
OnDemand home: run the chapters in order once, then start any chapter in a new SAS session. Every program ran in
DataStep Studio on SAS OnDemand before the book was published, so you should get the same numbers.

## Good to know

* **Everything in this lab works in the free edition of DataStep Studio.** Where a Professional feature (the macro
  debugger, `%pry`, the DATA step debugger) saves time on a Sapling program, the book shows it in a box of its own.
* **Your work is kept.** A codespace stops by itself after a while without use. Your files stay; open it again from
  [github.com/codespaces](https://github.com/codespaces). The data sets SAS makes stay in your SAS OnDemand home.
* **It is free for you.** Each free GitHub account includes a monthly amount of codespace time (at the time of
  writing 120 core hours, about 60 hours on this 2-core machine). Without a payment method on your GitHub account,
  you are never charged: the codespace stops when the free time is used up.
* **Your changes are saved by themselves.** To get a program back as it was, open the **Source Control** view on the
  left, right-click the file, and choose **Discard Changes**.
* **In the browser, a few keys belong to the browser** (for example **Ctrl+W** closes the tab). On a Mac keyboard,
  the F keys may need **fn** (for example **fn+F4**).
* **The license of the macros.** The Sapling macros are source-available, not open source: their license is on the
  [sapling-sas site](https://datastep-labs.github.io/sapling-sas/).

## Check a result

Start a fresh SAS session, load Sapling and run [qc/describe.sas](qc/describe.sas). Compare the expected values with the observed values in WORK.QC_RESULTS. The [QC index](qc/) links each check to its example and definition. For the SDTM workflow, start with [adam_adsl.sas](macro-examples/adam_adsl.sas) and [its QC exercise](qc/adam_adsl.sas).

## Change one ADaM rule

Try [the interactive event workshop](https://datastep-studio.pages.dev/sapling-book/adam/09-rule-workshop/). No SAS connection is needed to explore its recorded runs. Then use [adam-workshop/](adam-workshop/) in a new session to reproduce the results and test the independent check. Keep these teaching decisions separate from the original chapter programs.
