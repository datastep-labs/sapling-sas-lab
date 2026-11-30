/* The example of %termflags, as in termflags.sas: other examples use its results (%INCLUDE). */
* Flags each subject for each term that reaches 5 percent: FLAG is Y with the term, N without.;
%termflags(
     data      = adae
   , denom     = adsl
   , where     = (trtemfl = 'Y')
   , terms     = aebodsys aedecod
   , by        = trt01a
   , threshold = 5
   , out       = ae_flags
 )
