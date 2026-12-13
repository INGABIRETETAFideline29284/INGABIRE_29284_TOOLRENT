/*
=========================================================
Student Name : INGABIRE Teta Fideline
Student ID   : 29284
Group        : Group B
Project Name : ToolRent: Equipment tool rental & travel gear
=========================================================
*/
SHOW CON_NAME;

SELECT name, open_mode
FROM   v$pdbs
WHERE  name = 'TUE_29284_FIDELINE_TOOLRENT_DB';

CREATE PLUGGABLE DATABASE tue_29284_fideline_toolrent_db
    ADMIN USER fideline_admin IDENTIFIED BY fideline
    ROLES = (DBA)
    FILE_NAME_CONVERT = (
        'C:\APP\TETAF\PRODUCT\21C\ORADATA\XE\PDBSEED\',
        'C:\APP\TETAF\PRODUCT\21C\ORADATA\XE\tue_29284_fideline_toolrent_db\'
    );

ALTER PLUGGABLE DATABASE tue_29284_fideline_toolrent_db OPEN;

ALTER PLUGGABLE DATABASE tue_29284_fideline_toolrent_db SAVE STATE;

-- Proof: the PDB exists, is READ WRITE and its state is saved.
SELECT name, open_mode
FROM   v$pdbs
WHERE  name = 'TUE_29284_FIDELINE_TOOLRENT_DB';

SELECT con_name, state
FROM   dba_pdb_saved_states
WHERE  con_name = 'TUE_29284_FIDELINE_TOOLRENT_DB';
