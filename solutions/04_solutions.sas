/* PROGRAM   04_solutions.sas
   book      Sapling SAS macros, chapter 4: the solutions of the exercises
   data      SASHELP.CLASS */

/* Exercise 1: the weight by sex, with the quartiles */
DATA cls;
  SET sashelp.class;
  usubjid = name;
RUN;

%describe(
    data  = cls
  , var   = weight
  , by    = sex
  , stats = n="XX" mean="XX.X" sd="XX.XX" q1="XX.X" median="XX.X" q3="XX.X"
  , label = "Weight (lb)"
  , out   = weight
)
PROC PRINT DATA=weight NOOBS;
  VAR sex stat value text;
RUN;

/* Exercise 2: a wrong name on purpose. The macro stops with one ERROR line and its fix. */
%describe(data=cls, var=wieght, by=sex, out=weight2)

/* Exercise 3: the group Total under another name */
%freq(data=cls, var=age, by=sex, total="Both sexes", out=ages)
PROC PRINT DATA=ages NOOBS;
  WHERE sex = 'Both sexes' AND stat = 'n';
  VAR sex age value text;
RUN;
