# Original example recordings

| Prefix | Contents | Used by comparison? |
|---|---|---|
| `O####.CSV` | Decoded OBD values, per-response timing and status | Yes |
| `OR####.CSV` | Raw CAN request/reply frames and timing | Retained for audit |
| `OM####.TXT` | Recording configuration and session status | Retained for audit |

Sessions 0009, 0017 and 0020 are actual motorcycle recordings. Session 0009 is a partial/variable-throttle case reaching 78 km/h; 0017 and 0020 are the primary 40–75 cases. Read [the validation method](../../docs/VALIDATION.md) before interpreting them.

All nine files are byte-preserved. `SHA256.json` records their hashes, checked by the MATLAB software tests. Keep originals unchanged; do not open and resave them with a spreadsheet program that changes delimiters or decimal separators. No prepared/interpolated plotting CSV is used to calculate the validation metrics.
