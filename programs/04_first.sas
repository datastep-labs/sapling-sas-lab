/* PROGRAM   04_first.sas
   book      Sapling SAS macros, chapter 4: turn the library on
   purpose   the first calls of the library, on SASHELP.CLASS: no study data
   outputs   the data sets height, age and t_class in WORK */

DATA cls;
  SET sashelp.class;
  usubjid = name;
RUN;

%describe(data=cls, var=height, by=sex, total=yes, label="Height (in)", out=height)
%freq(data=cls, var=age, by=sex, total=yes, label="Age (years)", out=age)
%stack(height age, out=t_class)

PROC PRINT DATA=t_class (OBS=8) NOOBS;
  VAR result block sex stat value text;
RUN;
