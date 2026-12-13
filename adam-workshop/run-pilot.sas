/* Sapling ADaM lab | Use a fresh SAS 9.4 session for every run.
   Before including this file, set SPL_ROOT to the unzipped starter folder
   and PILOT_DAYS to 30, 14 or 7. The public lab can set SPL_XPT to its sdtm
   folder. SPL_ROOT must contain macros/ and adam-workshop/. */
%MACRO sp_example();
  %LOCAL qc_days;
  %IF NOT %SYMEXIST(spl_root) OR NOT %SYMEXIST(pilot_days) %THEN %DO;
    %PUT ERROR: [pilot] Set spl_root and pilot_days first. See START-HERE.md.;
    %RETURN;
  %END;
  %IF &pilot_days. NE 30 AND &pilot_days. NE 14 AND &pilot_days. NE 7 %THEN %DO;
    %PUT ERROR: [pilot] Set pilot_days to 30, 14 or 7.;
    %RETURN;
  %END;
  %IF NOT %SYMEXIST(spl_xpt) %THEN %LET spl_xpt = &spl_root./data;
  %INCLUDE "&spl_root./adam-workshop/prepare.sas";
  %IF &pilot_ready. NE 1 %THEN %RETURN;
  %INCLUDE "&spl_root./macros/sapling.sas";
  %IF &syscc. > 4 %THEN %RETURN;
  %INCLUDE "&spl_root./adam-workshop/window-&pilot_days./derive.sas";
  %IF &syscc. > 4 %THEN %RETURN;
  %LET qc_days = &pilot_days.;
  %INCLUDE "&spl_root./adam-workshop/check-events.sas";
%MEND sp_example;
%sp_example()
