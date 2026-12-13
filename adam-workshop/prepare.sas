/* Sapling 1.11.0 | Prepare the public pilot in temporary storage.
   Set SPL_XPT to the folder containing the six tutorial XPT files.
   Use only a new SAS 9.4 session with empty WORK and no SDTM or USER libref.
   Original XPT files are opened read-only. This program never writes to that folder. */
%MACRO pilot_sources();
  %GLOBAL pilot_ready;
  %LOCAL h rc invalid dir i member;
  %LET pilot_ready = 0;
  %LET invalid = 0;
  %LET h = %SYSFUNC(OPEN(sashelp.vmember(WHERE=(libname='WORK' AND memtype IN ('DATA','VIEW')))));
  %IF NOT &h. %THEN %LET invalid = 1;
  %ELSE %DO;
    %IF %SYSFUNC(FETCH(&h.)) = 0 %THEN %LET invalid = 1;
    %LET rc = %SYSFUNC(CLOSE(&h.));
  %END;
  %IF %LENGTH(%SYSFUNC(GETOPTION(USER))) %THEN %DO;
    %IF %UPCASE(%SYSFUNC(GETOPTION(USER))) NE WORK %THEN %LET invalid = 1;
  %END;
  %IF &invalid. OR %SYSFUNC(LIBREF(USER)) = 0 OR %SYSFUNC(LIBREF(SDTM)) = 0
      OR %SYSFUNC(LIBREF(_spxpt)) = 0 OR &syscc. > 4 %THEN %DO;
    %PUT ERROR: [pilot] Start a new SAS session. An existing library or table is in use.;
    %RETURN;
  %END;
  %IF NOT %SYMEXIST(spl_xpt) %THEN %DO;
    %PUT ERROR: [pilot] Set spl_xpt to the folder containing the public pilot files.;
    %RETURN;
  %END;
  %DO i=1 %TO 6;
    %LET member=%SCAN(dm ex ds ae vs lb, &i.);
    %IF NOT %SYSFUNC(FILEEXIST(&spl_xpt./&member..xpt)) %THEN %DO;
      %PUT ERROR: [pilot] Missing &member..xpt. Check the source folder.;
      %RETURN;
    %END;
  %END;
  %LET dir=%SYSFUNC(DCREATE(sapling_pilot, %SYSFUNC(PATHNAME(WORK))));
  %IF NOT %LENGTH(%SUPERQ(dir)) %THEN %DO;
    %PUT ERROR: [pilot] Could not reserve a new folder under WORK.;
    %RETURN;
  %END;
  LIBNAME sdtm "&dir.";
  %IF &syslibrc. NE 0 %THEN %RETURN;
  %DO i=1 %TO 6;
    %LET member=%SCAN(dm ex ds ae vs lb, &i.);
    LIBNAME _spxpt XPORT "&spl_xpt./&member..xpt" ACCESS=READONLY;
    %IF &syslibrc. NE 0 %THEN %RETURN;
    DATA sdtm.&member.;
      SET _spxpt.&member.;
    RUN;
    LIBNAME _spxpt CLEAR;
    %IF &syscc. > 4 OR NOT %SYSFUNC(EXIST(sdtm.&member.)) %THEN %RETURN;
  %END;
  LIBNAME sdtm CLEAR;
  LIBNAME sdtm "&dir." ACCESS=READONLY;
  %IF &syslibrc. NE 0 %THEN %RETURN;
  %LET pilot_ready = 1;
  %PUT NOTE: [pilot] Six source datasets are ready in a temporary read-only library.;
%MEND pilot_sources;
%pilot_sources()
