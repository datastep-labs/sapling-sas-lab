/* PROGRAM   sdtm_inventory.sas
   book      Sapling SAS macros: play with %sdtm_inventory
   purpose   Lists the physical columns of selected SDTM members with their types, lengths, labels
             and formats. Use this inventory to check mappings before deriving analysis data. No
             subject values are read.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/sdtm_inventory/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %sdtm_inventory */
DATA ex_dm;
  LENGTH studyid usubjid $12;
  studyid = 'DEMO';
  usubjid = '01';
RUN;
* Inspect the available columns before mapping a domain.;
%sdtm_inventory(
      lib     = work
    , domains = ex_dm
    , out     = ex_catalog
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_catalog (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %sdtm_inventory above and run the program again. Its parameters:

   lib           Assigned library to inspect, for example sdtm (required)
   domains       Space separated list of member names (required)
   out           Output data set for the inventory (required)
   debug         yes: keep the work data sets _sdtm_inventory_* (default: no)
*/
