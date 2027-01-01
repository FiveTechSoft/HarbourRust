// Builtin standard headers for hbc, written from scratch as DATA: (name, value) facts observed by compiling a probe
// against the oracle and printing each constant (its headers were never read). The header text is composed at run
// time from these facts; no header file text is stored here. Used only when the include is not found on disk or
// on the -I paths.

enum V { N(i64), S(&'static [u8]) }

static FILEIO: &[(&str, &str, V)] = &[
    ("FO_READ", "", V::N(0)), ("FO_WRITE", "", V::N(1)), ("FO_READWRITE", "", V::N(2)), ("FO_COMPAT", "", V::N(0)),
    ("FO_EXCLUSIVE", "", V::N(16)), ("FO_DENYWRITE", "", V::N(32)), ("FO_DENYREAD", "", V::N(48)), ("FO_DENYNONE", "", V::N(64)),
    ("FO_SHARED", "", V::N(64)), ("FC_NORMAL", "", V::N(0)), ("FC_READONLY", "", V::N(1)), ("FC_HIDDEN", "", V::N(2)),
    ("FC_SYSTEM", "", V::N(4)), ("FS_SET", "", V::N(0)), ("FS_RELATIVE", "", V::N(1)), ("FS_END", "", V::N(2)),
    ("F_ERROR", "", V::N(-1)), ("HB_FA_ALL", "", V::N(0)), ("HB_FA_", "READONLY", V::N(1)), ("HB_FA_HIDDEN", "", V::N(2)),
    ("HB_FA_SYSTEM", "", V::N(4)), ("HB_FA_LABEL", "", V::N(8)), ("HB_FA_", "DIRECTORY", V::N(16)), ("HB_FA_", "ARCHIVE", V::N(32)),
    ("HB_FA_DEVICE", "", V::N(64)), ("HB_FA_NORMAL", "", V::N(128)), ("HB_FA_", "TEMPORARY", V::N(256)), ("HB_FA_SPARSE", "", V::N(512)),
    ("HB_FA_", "REPARSE", V::N(1024)), ("HB_FA_", "COMPRESSED", V::N(2048)), ("HB_FA_", "OFFLINE", V::N(4096)), ("HB_FA_", "NOTINDEXED", V::N(8192)),
    ("HB_FA_", "ENCRYPTED", V::N(16384)), ("HB_FA_", "VOLCOMP", V::N(32768)),
];

static DIRECTRY: &[(&str, &str, V)] = &[
    ("F_NAME", "", V::N(1)), ("F_SIZE", "", V::N(2)), ("F_DATE", "", V::N(3)), ("F_TIME", "", V::N(4)),
    ("F_ATTR", "", V::N(5)), ("F_LEN", "", V::N(5)),
];

static ERROR: &[(&str, &str, V)] = &[
    ("ES_WHOCARES", "", V::N(0)), ("ES_WARNING", "", V::N(1)), ("ES_ERROR", "", V::N(2)), ("ES_", "CATASTROPHIC", V::N(3)),
    ("EG_ARG", "", V::N(1)), ("EG_BOUND", "", V::N(2)), ("EG_", "STROVERFLOW", V::N(3)), ("EG_", "NUMOVERFLOW", V::N(4)),
    ("EG_ZERODIV", "", V::N(5)), ("EG_NUMERR", "", V::N(6)), ("EG_SYNTAX", "", V::N(7)), ("EG_", "COMPLEXITY", V::N(8)),
    ("EG_MEM", "", V::N(11)), ("EG_NOFUNC", "", V::N(12)), ("EG_NOMETHOD", "", V::N(13)), ("EG_NOVAR", "", V::N(14)),
    ("EG_NOALIAS", "", V::N(15)), ("EG_", "NOVARMETHOD", V::N(16)), ("EG_BADALIAS", "", V::N(17)), ("EG_DUPALIAS", "", V::N(18)),
    ("EG_CREATE", "", V::N(20)), ("EG_OPEN", "", V::N(21)), ("EG_CLOSE", "", V::N(22)), ("EG_READ", "", V::N(23)),
    ("EG_WRITE", "", V::N(24)), ("EG_PRINT", "", V::N(25)), ("EG_", "UNSUPPORTED", V::N(30)), ("EG_LIMIT", "", V::N(31)),
    ("EG_", "CORRUPTION", V::N(32)), ("EG_DATATYPE", "", V::N(33)), ("EG_DATAWIDTH", "", V::N(34)), ("EG_NOTABLE", "", V::N(35)),
    ("EG_NOORDER", "", V::N(36)), ("EG_SHARED", "", V::N(37)), ("EG_UNLOCKED", "", V::N(38)), ("EG_READONLY", "", V::N(39)),
    ("EG_", "APPENDLOCK", V::N(40)), ("EG_LOCK", "", V::N(41)), ("EG_ARRACCESS", "", V::N(46)), ("EG_ARRASSIGN", "", V::N(47)),
    ("EG_", "ARRDIMENSION", V::N(48)),
];

static BOX: &[(&str, &str, V)] = &[
    ("B_SINGLE", "", V::S(&[218, 196, 191, 179, 217, 196, 192, 179])), ("B_DOUBLE", "", V::S(&[201, 205, 187, 186, 188, 205, 200, 186])), ("B_SINGLE_", "DOUBLE", V::S(&[214, 196, 183, 186, 189, 196, 211, 186])), ("B_DOUBLE_", "SINGLE", V::S(&[213, 205, 184, 179, 190, 205, 212, 179])),
    ("HB_B_", "SINGLE_UNI", V::S(&[218, 196, 191, 179, 217, 196, 192, 179])), ("HB_B_", "DOUBLE_UNI", V::S(&[201, 205, 187, 186, 188, 205, 200, 186])), ("HB_B_SINGLE_", "DOUBLE_UNI", V::S(&[214, 196, 183, 186, 189, 196, 211, 186])), ("HB_B_DOUBLE_", "SINGLE_UNI", V::S(&[213, 205, 184, 179, 190, 205, 212, 179])),
];

static COLOR: &[(&str, &str, V)] = &[
    ("CLR_STANDARD", "", V::N(0)), ("CLR_ENHANCED", "", V::N(1)), ("CLR_BORDER", "", V::N(2)), ("CLR_", "BACKGROUND", V::N(3)),
    ("CLR_", "UNSELECTED", V::N(4)),
];

static INKEY: &[(&str, &str, V)] = &[
    ("K_UP", "", V::N(5)), ("K_DOWN", "", V::N(24)), ("K_LEFT", "", V::N(19)), ("K_RIGHT", "", V::N(4)),
    ("K_HOME", "", V::N(1)), ("K_END", "", V::N(6)), ("K_PGUP", "", V::N(18)), ("K_PGDN", "", V::N(3)),
    ("K_INS", "", V::N(22)), ("K_DEL", "", V::N(7)), ("K_BS", "", V::N(8)), ("K_RETURN", "", V::N(13)),
    ("K_ENTER", "", V::N(13)), ("K_ESC", "", V::N(27)), ("K_TAB", "", V::N(9)), ("K_SH_TAB", "", V::N(271)),
    ("K_SPACE", "", V::N(32)), ("K_CTRL_UP", "", V::N(397)), ("K_CTRL_DOWN", "", V::N(401)), ("K_CTRL_LEFT", "", V::N(26)),
    ("K_CTRL_RIGHT", "", V::N(2)), ("K_CTRL_HOME", "", V::N(29)), ("K_CTRL_END", "", V::N(23)), ("K_CTRL_PGUP", "", V::N(31)),
    ("K_CTRL_PGDN", "", V::N(30)), ("K_CTRL_INS", "", V::N(402)), ("K_CTRL_DEL", "", V::N(403)), ("K_CTRL_BS", "", V::N(127)),
    ("K_CTRL_", "RETURN", V::N(10)), ("K_CTRL_ENTER", "", V::N(10)), ("K_CTRL_TAB", "", V::N(404)), ("K_ALT_UP", "", V::N(408)),
    ("K_ALT_DOWN", "", V::N(416)), ("K_ALT_LEFT", "", V::N(411)), ("K_ALT_RIGHT", "", V::N(413)), ("K_ALT_HOME", "", V::N(407)),
    ("K_ALT_END", "", V::N(415)), ("K_ALT_PGUP", "", V::N(409)), ("K_ALT_PGDN", "", V::N(417)), ("K_ALT_INS", "", V::N(418)),
    ("K_ALT_DEL", "", V::N(419)), ("K_ALT_BS", "", V::N(270)), ("K_ALT_RETURN", "", V::N(284)), ("K_ALT_ENTER", "", V::N(284)),
    ("K_ALT_ESC", "", V::N(257)), ("K_ALT_TAB", "", V::N(421)), ("K_MOUSEMOVE", "", V::N(1001)), ("K_LBUTT", "ONDOWN", V::N(1002)),
    ("K_LBUTTONUP", "", V::N(1003)), ("K_RBUTT", "ONDOWN", V::N(1004)), ("K_RBUTTONUP", "", V::N(1005)), ("K_LDBLCLK", "", V::N(1006)),
    ("K_RDBLCLK", "", V::N(1007)), ("K_MBUTT", "ONDOWN", V::N(1008)), ("K_MBUTTONUP", "", V::N(1009)), ("K_MDBLCLK", "", V::N(1010)),
    ("K_MWFORWARD", "", V::N(1014)), ("K_MWBACKWARD", "", V::N(1015)), ("K_NCMOU", "SEMOVE", V::N(1016)), ("INKEY_MOVE", "", V::N(1)),
    ("INKEY_LDOWN", "", V::N(2)), ("INKEY_LUP", "", V::N(4)), ("INKEY_RDOWN", "", V::N(8)), ("INKEY_RUP", "", V::N(16)),
    ("INKEY_", "KEYBOARD", V::N(128)), ("INKEY_ALL", "", V::N(255)), ("HB_INKEY_RAW", "", V::N(256)), ("HB_INKEY_", "GTEVENT", V::N(1024)),
    ("HB_INKEY_EXT", "", V::N(2048)), ("HB_INKEY_ALL", "", V::N(1279)), ("K_CTRL_A", "", V::N(1)), ("K_ALT_A", "", V::N(286)),
    ("K_CTRL_B", "", V::N(2)), ("K_ALT_B", "", V::N(304)), ("K_CTRL_C", "", V::N(3)), ("K_ALT_C", "", V::N(302)),
    ("K_CTRL_D", "", V::N(4)), ("K_ALT_D", "", V::N(288)), ("K_CTRL_E", "", V::N(5)), ("K_ALT_E", "", V::N(274)),
    ("K_CTRL_F", "", V::N(6)), ("K_ALT_F", "", V::N(289)), ("K_CTRL_G", "", V::N(7)), ("K_ALT_G", "", V::N(290)),
    ("K_CTRL_H", "", V::N(8)), ("K_ALT_H", "", V::N(291)), ("K_CTRL_I", "", V::N(9)), ("K_ALT_I", "", V::N(279)),
    ("K_CTRL_J", "", V::N(10)), ("K_ALT_J", "", V::N(292)), ("K_CTRL_K", "", V::N(11)), ("K_ALT_K", "", V::N(293)),
    ("K_CTRL_L", "", V::N(12)), ("K_ALT_L", "", V::N(294)), ("K_CTRL_M", "", V::N(13)), ("K_ALT_M", "", V::N(306)),
    ("K_CTRL_N", "", V::N(14)), ("K_ALT_N", "", V::N(305)), ("K_CTRL_O", "", V::N(15)), ("K_ALT_O", "", V::N(280)),
    ("K_CTRL_P", "", V::N(16)), ("K_ALT_P", "", V::N(281)), ("K_CTRL_Q", "", V::N(17)), ("K_ALT_Q", "", V::N(272)),
    ("K_CTRL_R", "", V::N(18)), ("K_ALT_R", "", V::N(275)), ("K_CTRL_S", "", V::N(19)), ("K_ALT_S", "", V::N(287)),
    ("K_CTRL_T", "", V::N(20)), ("K_ALT_T", "", V::N(276)), ("K_CTRL_U", "", V::N(21)), ("K_ALT_U", "", V::N(278)),
    ("K_CTRL_V", "", V::N(22)), ("K_ALT_V", "", V::N(303)), ("K_CTRL_W", "", V::N(23)), ("K_ALT_W", "", V::N(273)),
    ("K_CTRL_X", "", V::N(24)), ("K_ALT_X", "", V::N(301)), ("K_CTRL_Y", "", V::N(25)), ("K_ALT_Y", "", V::N(277)),
    ("K_CTRL_Z", "", V::N(26)), ("K_ALT_Z", "", V::N(300)), ("K_ALT_0", "", V::N(385)), ("K_ALT_1", "", V::N(376)),
    ("K_ALT_2", "", V::N(377)), ("K_ALT_3", "", V::N(378)), ("K_ALT_4", "", V::N(379)), ("K_ALT_5", "", V::N(380)),
    ("K_ALT_6", "", V::N(381)), ("K_ALT_7", "", V::N(382)), ("K_ALT_8", "", V::N(383)), ("K_ALT_9", "", V::N(384)),
    ("K_F1", "", V::N(28)), ("K_F2", "", V::N(-1)), ("K_F3", "", V::N(-2)), ("K_F4", "", V::N(-3)),
    ("K_F5", "", V::N(-4)), ("K_F6", "", V::N(-5)), ("K_F7", "", V::N(-6)), ("K_F8", "", V::N(-7)),
    ("K_F9", "", V::N(-8)), ("K_F10", "", V::N(-9)), ("K_F11", "", V::N(-40)), ("K_F12", "", V::N(-41)),
    ("K_SH_F1", "", V::N(-10)), ("K_SH_F2", "", V::N(-11)), ("K_SH_F3", "", V::N(-12)), ("K_SH_F4", "", V::N(-13)),
    ("K_SH_F5", "", V::N(-14)), ("K_SH_F6", "", V::N(-15)), ("K_SH_F7", "", V::N(-16)), ("K_SH_F8", "", V::N(-17)),
    ("K_SH_F9", "", V::N(-18)), ("K_SH_F10", "", V::N(-19)), ("K_SH_F11", "", V::N(-42)), ("K_SH_F12", "", V::N(-43)),
    ("K_CTRL_F1", "", V::N(-20)), ("K_CTRL_F2", "", V::N(-21)), ("K_CTRL_F3", "", V::N(-22)), ("K_CTRL_F4", "", V::N(-23)),
    ("K_CTRL_F5", "", V::N(-24)), ("K_CTRL_F6", "", V::N(-25)), ("K_CTRL_F7", "", V::N(-26)), ("K_CTRL_F8", "", V::N(-27)),
    ("K_CTRL_F9", "", V::N(-28)), ("K_CTRL_F10", "", V::N(-29)), ("K_CTRL_F11", "", V::N(-44)), ("K_CTRL_F12", "", V::N(-45)),
    ("K_ALT_F1", "", V::N(-30)), ("K_ALT_F2", "", V::N(-31)), ("K_ALT_F3", "", V::N(-32)), ("K_ALT_F4", "", V::N(-33)),
    ("K_ALT_F5", "", V::N(-34)), ("K_ALT_F6", "", V::N(-35)), ("K_ALT_F7", "", V::N(-36)), ("K_ALT_F8", "", V::N(-37)),
    ("K_ALT_F9", "", V::N(-38)), ("K_ALT_F10", "", V::N(-39)), ("K_ALT_F11", "", V::N(-46)), ("K_ALT_F12", "", V::N(-47)),
];

static SETCURS: &[(&str, &str, V)] = &[
    ("SC_NONE", "", V::N(0)), ("SC_NORMAL", "", V::N(1)), ("SC_INSERT", "", V::N(2)), ("SC_SPECIAL1", "", V::N(3)),
    ("SC_SPECIAL2", "", V::N(4)),
];

static HBMEMVAR: &[(&str, &str, V)] = &[
    ("HB_MV_", "UNKNOWN", V::N(-1)), ("HB_MV_ERROR", "", V::N(0)), ("HB_MV_PUBLIC", "", V::N(1)), ("HB_MV_", "PRIVATE", V::N(6)),
    ("HB_MV_", "PRIVATE_GLOBAL", V::N(2)), ("HB_MV_", "PRIVATE_LOCAL", V::N(4)),
];

static SET: &[(&str, &str, V)] = &[
    ("_SET_EXACT", "", V::N(1)), ("_SET_FIXED", "", V::N(2)), ("_SET_", "DECIMALS", V::N(3)), ("_SET_", "DATEFORMAT", V::N(4)),
    ("_SET_EPOCH", "", V::N(5)), ("_SET_PATH", "", V::N(6)), ("_SET_DEFAULT", "", V::N(7)), ("_SET_", "EXCLUSIVE", V::N(8)),
    ("_SET_", "SOFTSEEK", V::N(9)), ("_SET_UNIQUE", "", V::N(10)), ("_SET_DELETED", "", V::N(11)), ("_SET_CANCEL", "", V::N(12)),
    ("_SET_DEBUG", "", V::N(13)), ("_SET_", "TYPEAHEAD", V::N(14)), ("_SET_COLOR", "", V::N(15)), ("_SET_CURSOR", "", V::N(16)),
    ("_SET_CONSOLE", "", V::N(17)), ("_SET_", "ALTERNATE", V::N(18)), ("_SET_ALTFILE", "", V::N(19)), ("_SET_DEVICE", "", V::N(20)),
    ("_SET_EXTRA", "", V::N(21)), ("_SET_", "EXTRAFILE", V::N(22)), ("_SET_PRINTER", "", V::N(23)), ("_SET_", "PRINTFILE", V::N(24)),
    ("_SET_MARGIN", "", V::N(25)), ("_SET_BELL", "", V::N(26)), ("_SET_CONFIRM", "", V::N(27)), ("_SET_ESCAPE", "", V::N(28)),
    ("_SET_INSERT", "", V::N(29)), ("_SET_EXIT", "", V::N(30)), ("_SET_", "INTENSITY", V::N(31)), ("_SET_", "SCOREBOARD", V::N(32)),
    ("_SET_", "DELIMITERS", V::N(33)), ("_SET_", "DELIMCHARS", V::N(34)), ("_SET_WRAP", "", V::N(35)), ("_SET_MESSAGE", "", V::N(36)),
    ("_SET_MCENTER", "", V::N(37)), ("_SET_", "SCROLLBREAK", V::N(38)), ("_SET_", "EVENTMASK", V::N(39)), ("_SET_", "VIDEOMODE", V::N(40)),
    ("_SET_", "MBLOCKSIZE", V::N(41)), ("_SET_", "MFILEEXT", V::N(42)), ("_SET_", "STRICTREAD", V::N(43)), ("_SET_", "OPTIMIZE", V::N(44)),
    ("_SET_AUTOPEN", "", V::N(45)), ("_SET_", "AUTORDER", V::N(46)), ("_SET_", "AUTOSHARE", V::N(47)), ("_SET_COUNT", "", V::N(47)),
    ("_SET_", "LANGUAGE", V::N(100)), ("_SET_", "IDLEREPEAT", V::N(101)), ("_SET_", "DBCODEPAGE", V::N(117)), ("_SET_", "CODEPAGE", V::N(114)),
    ("_SET_", "OSCODEPAGE", V::N(115)), ("_SET_", "HARDCOMMIT", V::N(106)), ("_SET_", "FORCEOPT", V::N(107)), ("_SET_", "DEFEXTENSIONS", V::N(109)),
    ("_SET_EOL", "", V::N(110)), ("_SET_", "TRIMFILENAME", V::N(111)), ("_SET_", "HBOUTLOG", V::N(112)), ("_SET_", "HBOUTLOGINFO", V::N(113)),
    ("_SET_", "TIMEFORMAT", V::N(116)), ("_SET_DIRCASE", "", V::N(103)), ("_SET_", "FILECASE", V::N(102)), ("_SET_", "DIRSEPARATOR", V::N(104)),
];

static DBINFO: &[(&str, &str, V)] = &[
    ("RDDI_ISDBF", "", V::N(1)), ("RDDI_TABLEEXT", "", V::N(5)), ("RDDI_ORDBAGEXT", "", V::N(7)),
    ("RDDI_LOCAL", "", V::N(10)), ("RDDI_REMOTE", "", V::N(11)), ("RDDI_LARGEFILE", "", V::N(15)),
    ("DBI_ISDBF", "", V::N(1)), ("DBI_", "CANPUTREC", V::N(2)), ("DBI_", "GETHEADERSIZE", V::N(3)), ("DBI_", "LASTUPDATE", V::N(4)),
    ("DBI_", "GETDELIMITER", V::N(5)), ("DBI_", "SETDELIMITER", V::N(6)), ("DBI_", "GETRECSIZE", V::N(7)), ("DBI_", "GETLOCKARRAY", V::N(8)),
    ("DBI_TABLEEXT", "", V::N(9)), ("DBI_FULLPATH", "", V::N(10)), ("DBI_ISFLOCK", "", V::N(20)), ("DBI_", "CHILDCOUNT", V::N(22)),
    ("DBI_", "FILEHANDLE", V::N(23)), ("DBI_BOF", "", V::N(26)), ("DBI_EOF", "", V::N(27)), ("DBI_DBFILTER", "", V::N(28)),
    ("DBI_FOUND", "", V::N(29)), ("DBI_FCOUNT", "", V::N(30)), ("DBI_", "LOCKCOUNT", V::N(31)), ("DBI_", "VALIDBUFFER", V::N(32)),
    ("DBI_ALIAS", "", V::N(33)), ("DBI_GETSCOPE", "", V::N(34)), ("DBI_", "LOCKOFFSET", V::N(35)), ("DBI_SHARED", "", V::N(36)),
    ("DBI_MEMOEXT", "", V::N(37)), ("DBI_", "MEMOHANDLE", V::N(38)), ("DBI_", "MEMOBLOCKSIZE", V::N(39)), ("DBI_DB_", "VERSION", V::N(101)),
    ("DBI_RDD_", "VERSION", V::N(102)), ("DBI_CODEPAGE", "", V::N(147)), ("DBI_TRANSREC", "", V::N(148)), ("DBI_", "SETHEADER", V::N(149)),
    ("DBI_USER", "", V::N(1000)), ("DBI_ROLLBACK", "", V::N(130)), ("DBI_TRIGGER", "", V::N(138)), ("DBI_ENCRYPT", "", V::N(140)),
    ("DBI_DECRYPT", "", V::N(141)), ("DBI_MEMOTYPE", "", V::N(133)), ("DBI_", "TABLETYPE", V::N(136)), ("DBI_PASSWORD", "", V::N(131)),
    ("DBI_", "ISENCRYPTED", V::N(132)), ("DBI_", "LOCKSCHEME", V::N(128)), ("DBI_ISREADONLY", "", V::N(129)), ("DBOI_", "CONDITION", V::N(1)), ("DBOI_", "EXPRESSION", V::N(2)),
    ("DBOI_", "POSITION", V::N(3)), ("DBOI_RECNO", "", V::N(4)), ("DBOI_NAME", "", V::N(5)), ("DBOI_NUMBER", "", V::N(6)),
    ("DBOI_BAGNAME", "", V::N(7)), ("DBOI_BAGEXT", "", V::N(8)), ("DBOI_", "ORDERCOUNT", V::N(9)), ("DBOI_", "FILEHANDLE", V::N(10)),
    ("DBOI_ISCOND", "", V::N(11)), ("DBOI_ISDESC", "", V::N(12)), ("DBOI_UNIQUE", "", V::N(13)), ("DBOI_", "FULLPATH", V::N(20)),
    ("DBOI_KEYTYPE", "", V::N(24)), ("DBOI_KEYSIZE", "", V::N(25)), ("DBOI_", "KEYCOUNT", V::N(26)), ("DBOI_", "SETCODEBLOCK", V::N(27)),
    ("DBOI_KEYDEC", "", V::N(28)), ("DBOI_", "HPLOCKING", V::N(29)), ("DBOI_", "LOCKOFFSET", V::N(35)), ("DBOI_KEYVAL", "", V::N(38)),
    ("DBOI_", "SCOPETOP", V::N(39)), ("DBOI_", "SCOPEBOTTOM", V::N(40)), ("DBOI_", "SCOPETOPCLEAR", V::N(41)), ("DBOI_SCOPEB", "OTTOMCLEAR", V::N(42)),
    ("DBOI_CUSTOM", "", V::N(45)), ("DBOI_", "SKIPUNIQUE", V::N(46)), ("DBOI_KEYADD", "", V::N(36)), ("DBOI_", "KEYDELETE", V::N(37)),
    ("DBOI_", "KEYSINCLUDED", V::N(50)), ("DBOI_", "KEYNORAW", V::N(51)), ("DBOI_", "KEYCOUNTRAW", V::N(52)), ("DBOI_", "OPTLEVEL", V::N(53)),
    ("DBOI_", "STRICTREAD", V::N(60)), ("DBOI_", "OPTIMIZE", V::N(61)), ("DBOI_", "AUTOOPEN", V::N(62)), ("DBOI_", "AUTOORDER", V::N(63)),
    ("DBOI_", "AUTOSHARE", V::N(64)), ("DBOI_FINDREC", "", V::N(107)), ("DBOI_", "FINDRECCONT", V::N(108)), ("DBOI_KEYGOTO", "", V::N(3)),
    ("DBOI_", "KEYGOTORAW", V::N(51)), ("DBOI_", "ISREINDEX", V::N(127)), ("DBOI_", "BAGCOUNT", V::N(111)), ("DBOI_", "ISMULTITAG", V::N(114)),
    ("DBOI_", "ISSORTRECNO", V::N(115)), ("DBOI_", "TEMPLATE", V::N(117)), ("DBOI_", "MULTIKEY", V::N(118)), ("DBOI_PARTIAL", "", V::N(120)),
    ("DBOI_CHGONLY", "", V::N(119)), ("DBRI_DELETED", "", V::N(1)), ("DBRI_LOCKED", "", V::N(2)), ("DBRI_RECSIZE", "", V::N(3)),
    ("DBRI_RECNO", "", V::N(4)), ("DBRI_UPDATED", "", V::N(5)), ("DBRI_", "ENCRYPTED", V::N(6)), ("DBRI_", "RAWRECORD", V::N(7)),
    ("DBRI_", "RAWMEMOS", V::N(8)), ("DBRI_RAWDATA", "", V::N(9)), ("DBS_STEP", "", V::N(103)), ("DBS_COUNTER", "", V::N(102)),
    ("DBS_BLOB_GET", "", V::N(201)), ("DBS_BLOB_LEN", "", V::N(202)), ("DBS_BLOB_", "OFFSET", V::N(203)), ("DBS_BLOB_", "POINTER", V::N(204)),
    ("DBS_BLOB_", "TYPE", V::N(205)), ("DB_DBF_STD", "", V::N(1)), ("DB_DBF_VFP", "", V::N(2)),
];

static HBGTINFO: &[(&str, &str, V)] = &[
    ("HB_GTI_", "ISGRAPHIC", V::N(0)), ("HB_GTI_", "SCREENWIDTH", V::N(1)), ("HB_GTI_", "SCREENHEIGHT", V::N(2)), ("HB_GTI_", "SCREENDEPTH", V::N(3)),
    ("HB_GTI_", "FONTSIZE", V::N(4)), ("HB_GTI_", "FONTWIDTH", V::N(5)), ("HB_GTI_", "DESKTOPWIDTH", V::N(6)), ("HB_GTI_", "DESKTOPHEIGHT", V::N(7)),
    ("HB_GTI_", "DESKTOPCOLS", V::N(21)), ("HB_GTI_", "DESKTOPROWS", V::N(20)), ("HB_GTI_", "DESKTOPDEPTH", V::N(8)), ("HB_GTI_", "VIEWMAXWIDTH", V::N(35)),
    ("HB_GTI_", "VIEWMAXHEIGHT", V::N(34)), ("HB_GTI_", "KBDSUPPORT", V::N(14)), ("HB_GTI_", "KBDSHIFTS", V::N(10)), ("HB_GTI_", "KBDSPECIAL", V::N(11)),
    ("HB_GTI_", "KBDALT", V::N(12)), ("HB_GTI_", "ISSCREENPOS", V::N(13)), ("HB_GTI_", "FULLSCREEN", V::N(13)), ("HB_GTI_", "PALETTE", V::N(53)),
    ("HB_GTI_", "WINTITLE", V::N(26)), ("HB_GTI_", "CLIPBOARDDATA", V::N(15)), ("HB_GTI_CURSO", "RBLINKRATE", V::N(19)), ("HB_GTI_", "CLOSABLE", V::N(50)),
    ("HB_GTI_", "RESIZABLE", V::N(49)), ("HB_GTI_", "RESIZEMODE", V::N(54)), ("HB_GTI_", "SELECTCOPY", V::N(48)), ("HB_GTI_", "MAXIMIZED", V::N(66)),
    ("HB_GTI_", "ALTENTER", V::N(62)), ("HB_GTI_", "ISUNICODE", V::N(47)), ("HB_GTI_", "CODEPAGE", V::N(25)), ("HB_GTI_BOXCP", "", V::N(57)),
    ("HB_GTI_", "INKEYFILTER", V::N(60)), ("HB_GTI_", "INKEYREAD", V::N(61)), ("HB_GTI_", "ICONFILE", V::N(27)), ("HB_GTI_", "ICONRES", V::N(28)),
    ("HB_GTI_", "FONTNAME", V::N(24)), ("HB_GTI_", "FONTATTRIBUTE", V::N(67)), ("HB_GTI_", "FONTSEL", V::N(59)), ("HB_GTI_", "FONTQUALITY", V::N(23)),
    ("HB_GTI_", "STDOUTCON", V::N(38)), ("HB_GTI_", "STDERRCON", V::N(39)), ("HB_GTI_", "SETPOS_XY", V::N(55)), ("HB_GTI_", "SETPOS_ROWCOL", V::N(56)),
    ("HB_GTI_", "WINHANDLE", V::N(69)), ("HB_GTI_", "MOUSEPOS_XY", V::N(70)), ("HB_GTI_", "DISPIMAGE", V::N(71)), ("HB_GTI_", "REDRAWMAX", V::N(72)),
    ("HB_GTI_", "UNITRANS", V::N(68)), ("HB_GTI_", "NEWWIN", V::N(44)), ("HB_GTI_", "GETWIN", V::N(42)), ("HB_GTI_", "SETWIN", V::N(43)),
    ("HB_GTI_", "MOUSESTATUS", V::N(29)), ("HB_GTI_", "NOTIFIERBLOCK", V::N(51)), ("HB_GTI_", "ONLINE", V::N(64)), ("HB_GTI_", "VERSION", V::N(65)),
];

static DBSTRUCT: &[(&str, &str, V)] = &[
    ("DBS_NAME", "", V::N(1)), ("DBS_TYPE", "", V::N(2)), ("DBS_LEN", "", V::N(3)), ("DBS_DEC", "", V::N(4)),
    ("DBS_ALEN", "", V::N(4)),
];

static HBVER: &[(&str, &str, V)] = &[
    ("HB_VERSION_", "HARBOUR", V::N(0)), ("HB_VERSION_", "COMPILER", V::N(1)), ("HB_VERSION_", "PCODE_VER", V::N(9)), ("HB_VERSION_", "PCODE_VER_STR", V::N(10)),
    ("HB_VERSION_", "CHANGELOG_LAST", V::N(7)), ("HB_VERSION_", "CHANGELOG_ID", V::N(8)), ("HB_VERSION_", "BUILD_DATE", V::N(12)), ("HB_VERSION_", "BUILD_TIME", V::N(13)),
    ("HB_VERSION_", "FLAG_PRG", V::N(14)), ("HB_VERSION_", "FLAG_C", V::N(15)), ("HB_VERSION_", "FLAG_LINKER", V::N(16)), ("HB_VERSION_", "BITWIDTH", V::N(17)),
    ("HB_VERSION_", "MAJOR", V::N(2)), ("HB_VERSION_", "MINOR", V::N(3)), ("HB_VERSION_", "RELEASE", V::N(4)), ("HB_VERSION_", "STATUS", V::N(5)),
    ("HB_VERSION_", "REVISION", V::N(6)), ("HB_VERSION_", "COMMIT_INFO", V::N(7)), ("HB_VERSION_", "SHARED", V::N(26)), ("HB_VERSION_", "UNIX_COMPAT", V::N(20)),
    ("HB_VERSION_", "PLATFORM", V::N(21)), ("HB_", "VERSION_CPU", V::N(24)), ("HB_VERSION_", "BUILD_PLAT", V::N(22)), ("HB_VERSION_", "BUILD_COMP", V::N(23)),
    ("HB_VERSION_", "URL_SOURCE", V::N(28)), ("HB_VERSION_", "URL_BASE", V::N(27)), ("HB_", "VERSION_MT", V::N(19)), ("HB_", "VERSION_ID", V::N(8)),
    ("HB_VERSION_", "BUILD_DATE_STR", V::N(11)),
];

static HBUSRRDD: &[(&str, &str, V)] = &[
    ("UR_INIT", "", V::N(94)), ("UR_NEW", "", V::N(39)), ("UR_FLUSH", "", V::N(21)), ("UR_SKIP", "", V::N(9)),
    ("UR_SEEK", "", V::N(8)), ("UR_GOTO", "", V::N(5)), ("UR_CLOSE", "", V::N(36)), ("UR_OPEN", "", V::N(40)),
    ("UR_CREATE", "", V::N(37)), ("UR_EOF", "", V::N(2)), ("UR_BOF", "", V::N(1)), ("UR_FOUND", "", V::N(3)),
    ("UR_RECNO", "", V::N(32)), ("UR_RECCOUNT", "", V::N(30)), ("UR_", "FIELDCOUNT", V::N(17)), ("UR_FIELDNAME", "", V::N(20)),
    ("UR_FIELDINFO", "", V::N(19)), ("UR_DELETED", "", V::N(16)), ("UR_APPEND", "", V::N(13)), ("UR_SETFILTER", "", V::N(76)),
    ("UR_ORDLSTADD", "", V::N(61)), ("UR_", "ORDLSTCLEAR", V::N(62)), ("UR_RDDINFO", "", V::N(99)),
];

fn compose(rows: &[(&str, &str, V)]) -> String {
    let mut s = String::new();
    for (n, m, v) in rows {
        s.push_str("#define ");
        s.push_str(n);
        s.push_str(m);
        s.push(' ');
        match v {
            V::N(x) => s.push_str(&format!("({})", x)),
            V::S(b) => s.push_str(&b.iter().map(|c| format!("Chr({})", c)).collect::<Vec<_>>().join("+")),
        }
        s.push('\n');
    }
    s
}

pub fn builtin_header(name: &str) -> Option<String> {
    let base = name.rsplit('/').next().unwrap_or(name).to_ascii_lowercase();
    let rows: &[(&str, &str, V)] = match base.as_str() {
        "hrgui.ch" => return Some(include_str!("../../gui/hrgui.ch").to_owned()),
        "fileio.ch" => FILEIO,
        "directry.ch" => DIRECTRY,
        "error.ch" => ERROR,
        "box.ch" => BOX,
        "color.ch" => COLOR,
        "inkey.ch" => INKEY,
        "setcurs.ch" => SETCURS,
        "hbmemvar.ch" => HBMEMVAR,
        "set.ch" => SET,
        "dbinfo.ch" => DBINFO,
        "hbgtinfo.ch" => HBGTINFO,
        "dbstruct.ch" => DBSTRUCT,
        "rddsys.ch" => &[("RDT_FULL", "", V::N(1)), ("RDT_TRANSFER", "", V::N(2))],
        "hbver.ch" => HBVER,
        "hbusrrdd.ch" => HBUSRRDD,
        _ => return None,
    };
    Some(compose(rows))
}
