/* PROGRAM   study.sas
   book      Sapling SAS macros: play with %study
   purpose   Starts a program: sets the study, the program and the output folder, opens the ADaM
             library, sets the options. Call it once, at the top of each program, before any other
             macro of the library. The ADaM library ADAM is read only. %ard names the numbers file
             after the program when its file= is not given. The macro also clears the TITLE and
             FOOTNOTE statements. The options, and why each is set: - NODATE NONUMBER NOCENTER: no
             date and no page number at the top of a page, and the text starts at the left margin,
             as the outputs are laid out. - LS=160: a line of a listing is 160 characters wide, the
             width of a landscape table. - PS=32767: the longest page SAS has, so that SAS never
             breaks a part of a listing; %print starts each page itself (rows=). - FORMDLIM=' ': a
             new page of the LISTING output is a blank line, not a form feed. - MISSING=' ': a
             missing number prints as a blank, not as a period. - VALIDVARNAME=UPCASE: the names of
             the variables a program makes are in upper case, as in the ADaM data sets. - NOFMTERR:
             a format that is not found does not stop the program: the value prints with the default
             format, and the log has only a NOTE. The risk: a code prints in place of its label (F
             in place of Female); look for the NOTE "Format ... was not found" in the log. To set an
             option back, write an OPTIONS statement after the call of %study: OPTIONS FMTERR stops
             the program again at a format that is not found, OPTIONS CENTER centers the output
             again.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/study/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %study */
* Starts the program of the examples: it sets SPL_STUDY, SPL_PROGRAM and SPL_OUT and opens ADAM.;
%study(
     CDISCPILOT01
   , program = examples
   , adam    = &spl_root./adam
   , out     = &spl_root./out
 )

/* Try it: change the call of %study above and run the program again. Its parameters:

   id            The name of the study: a text without quotes, given first, without a keyword
                 (%study(CDISCPILOT01, ...)) (required)
   program       The name of this program, without quotes (program = t14_2_01). %ard names the
                 numbers file after it when its file= is not given (required)
   adam          The folder of the ADaM data sets: a path without quotes. The macro opens it as the
                 library ADAM, read only. SPL_ROOT is the folder of the library (it holds macros/):
                 give adam= when the study is in a folder of its own. (default: &spl_root./adam)
   out           The output folder: a path without quotes. The macros write into its folders tlf,
                 listings, figures and ard. SPL_ROOT is the folder of the library (it holds
                 macros/): give out= when the study is in a folder of its own. (default:
                 &spl_root./out)
*/
