/* The example of %columns, as in columns.sas: other examples use its results (%INCLUDE). */
* Makes the four columns with their N from adsl, the Total last, in the order of TRT01AN.;
%columns(
     data  = t14_2_1
   , n     = adsl
   , var   = trt01a
   , order = trt01an
   , total = yes
   , out   = t14_2_1_cols
 )
* Gives page=sex: one row per column and sex, the N of each column on the page of its sex.;
%columns(
     data  = t14_1_1
   , n     = adsl
   , var   = trt01a
   , order = trt01an
   , page  = sex
   , total = yes
   , out   = t14_1_1_cols
 )
* Leaves out n=: the columns have no N and come in the order of their values, the Total last.;
%columns(
     data  = t14_2_1
   , var   = trt01a
   , total = yes
   , out   = t14_2_1_cols_no_n
 )
