# datever: normal-domain date conversions equal the oracle

Verification only, no compiler change. Every line of datever.oracle is a fresh capture of the
pinned Harbour binary; the check is byte equality of this compiler's output. Domain: valid dates
in years 4..9998 (leap and century cases), results staying inside 0001..9999; CToD with SET EPOCH
1900/1950/1990/2000/2040 and two-digit years 00..99 boundaries; SET DATE formats AMERICAN-style
round trips; SET CENTURY OFF.

Outside this domain (empty-date arithmetic, results before year 1 or after 9999-12-31) behaviour
differs from the oracle; see the date-edge notes (separate package).
