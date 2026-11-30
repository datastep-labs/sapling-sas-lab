/* The example of %layout, as in layout.sas: other examples use its results (%INCLUDE). */
* Makes the display data set: one row per printed line, one column per group, sex by its labels.;
%layout(
     data    = t14_2_1
   , columns = t14_2_1_cols
   , var     = trt01a
   , format  = sex $sexf.
   , file    = &spl_out./tlf/t14_2_1
   , setup   = t14_2_1_print
   , out     = t14_2_1_display
 )
* Makes one page per sex: SEX and HEAD_C1 to HEAD_C4 hold the page and the N of each column on it.;
%layout(
     data    = t14_1_1
   , columns = t14_1_1_cols
   , var     = trt01a
   , page    = sex
   , format  = sex $sexf.
   , file    = &spl_out./tlf/t14_1_1
   , setup   = t14_1_1_print
   , out     = t14_1_1_display
 )
* Puts label= and rows= into the setup: the last column is labelled p value, 30 rows a page.;
%layout(
     data    = t14_2_1
   , columns = t14_2_1_cols
   , var     = trt01a
   , format  = sex $sexf.
   , label   = c99="p-value"
   , rows    = 30
   , file    = &spl_out./tlf/t14_2_1_label
   , setup   = t14_2_1_label_print
   , out     = t14_2_1_label_display
 )
* Prints the display data set again with the call that the setup keeps.;
%print(&t14_2_1_label_print.)
* Counts the severe events of the subjects under 50: there is none, so the result has no row.;
%freq(
     data  = adae
   , denom = adsl
   , where = (aesev = 'SEVERE' AND age < 50)
   , var   = aedecod
   , by    = trt01a
   , out   = t_sev50
 )
* Gives nodata= for a result with no row: the display data set has no row.;
%layout(
     data    = t_sev50
   , columns = t14_2_1_cols
   , var     = trt01a
   , file    = &spl_out./tlf/t_sev50
   , nodata  = No subject under 50 had a severe event
   , setup   = t_sev50_print
   , out     = t_sev50_display
 )
* Prints the setup of the empty table: the page has the text of nodata= in place of the rows.;
%print(&t_sev50_print.)
