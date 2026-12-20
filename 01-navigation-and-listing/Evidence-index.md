# Evidence Index — Module 01 (Navigation and Listing)

Catalog of terminal captures documenting Module 01 of the NDG Linux Unhatched lab. All screenshots were recorded in an isolated local Ubuntu VirtualBox VM (`leo-garcia@kernel`).

| ID | File | Command(s) captured | Validation purpose | Redactions |
| :--- | :--- | :--- | :--- | :--- |
| `01` | `screenshots/01-case-sensitivity-and-paths.png` | `LS`, `pwd`, `cd /`, `cd /home/leo-garcia`, `cd Documents/School/Art`, `cd ../..`, `cd ~` | Confirms case sensitivity, absolute vs. relative path traversal, and shortcut behavior | None required (isolated local lab VM) |
| `02` | `screenshots/02-long-listing-var-log.png` | `ls -lSr /var/log \| head -n 30` | Confirms long listing metadata fields (`-`, `l`, `d`, ACL `+`), ownership, and ascending file-size sorting using combined flags | None required (isolated local lab VM) |
