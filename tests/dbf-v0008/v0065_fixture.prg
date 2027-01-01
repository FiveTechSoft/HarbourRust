* Run in Microsoft Visual FoxPro in an empty working directory.
IF FILE("hr65.dbf") OR FILE("hr65.fpt") OR FILE("hr65.cdx") OR USED("HR65")
    MESSAGEBOX("Use an empty directory and close HR65 first.")
    RETURN
ENDIF
CREATE TABLE hr65 FREE (label C(8) NOT NULL, qty I NOT NULL, note M NOT NULL)
INSERT INTO hr65 VALUES ("ALPHA",42,"HELLO")
INSERT INTO hr65 VALUES ("BETA",-7,REPLICATE("X",700))
USE IN hr65
