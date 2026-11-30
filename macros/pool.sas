/* PROGRAM   pool.sas
   book      Sapling SAS macros: play with %pool
   purpose   Pools small groups, such as sites, into one group: a new variable that is the group, or
             the pooled value. A group of var= goes into the pooled group when it has fewer than
             min= records in one of the groups of by=, such as a treatment. The macro counts
             records: in a data set with one record per subject, such as adsl, these are the
             subjects. A group that has no record in a group of by= counts 0 there and is pooled.
             The rows of data= keep their order.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/pool/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %pool */
* Copies the subjects with their site and their planned treatment.;
DATA sl;
  SET adsl;
  KEEP usubjid siteid trt01p;
RUN;
* Pools each site with fewer than 3 subjects in a group into the site group 900.;
%pool(
     data   = sl
   , var    = siteid
   , by     = trt01p
   , min    = 3
   , length = $3
   , new    = sitegr1
   , into   = 900
 )

/* Try it: change the call of %pool above and run the program again. Its parameters:

   data          The data set to change in place, one record per subject, such as adsl (required)
   var           The variable of the groups to pool, such as siteid (required)
   by            The variable whose every group must have min= records in a group of var=, such as
                 the treatment (required)
   min           The smallest number of records: a whole number (required)
   length        The length of the new variable, such as $3 (optional)
   new           The name of the new variable: the value of var=, or into= for a small group
                 (required)
   into          The value of the pooled group, without quotes (required)
   debug         yes: keep the work data sets _pool_* (default: no)
*/
