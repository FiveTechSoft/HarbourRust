# HarbourRust V0068 - Integration proposal

Contributed by Benjamin Casarrubias, with AI-assisted development.

## Contributions

- Extended native DBF, NTX and CDX support.
- Work areas, metadata, indexes, filters and relations.
- DBT/FPT memo support and codepage handling.
- CSV/SDF import and export, transfer, SORT and TOTAL.
- Declarative native GUI and HarbourBuilder classes.
- COM, ADO, ODBC and native file operations.
- Experimental Android and hybrid login support.

## Windows validation

- Rust unit tests: 164 passed, 0 failed.
- PE compilation and diagnostics: 1997 passed.
- Known PE mismatches: reduced from 35 to 15.
- Unexpected PE failures: 0.
- DBF V0066-V0068 local regression: passed.
- INDEX ON UPPER: compiled and executed successfully.

PE validation does not execute every compiled program.

## Integration

Based on upstream commit 6a99582c.
Recent upstream optimizations and tests were preserved.
HarbourBuilder MIT copyright and license are retained.

## Pending independent validation

- Full Linux and macOS regression.
- Full native manifest execution.
- Live external Harbour and Visual FoxPro interoperability.
- Independent GUI, COM and Android validation.
- Generated Linux object consistency review.

This branch is submitted for review, not as a fully
validated replacement for upstream main.

Greetings to Antonio and his team of agents in black!
Benjamin and Solecito.
