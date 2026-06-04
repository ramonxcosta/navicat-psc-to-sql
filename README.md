# Navicat PSC to SQL

Converts Navicat `.psc` backups into a normal `.sql` dump, without needing Navicat installed.

## Why

Navicat saves its MySQL backups as `.psc` files. The format is proprietary and the only supported way to restore one is Navicat's own Restore feature. If you no longer have a Navicat license, or you just want a plain SQL file you can read, diff, grep or feed to the `mysql` client, that leaves you stuck. This reads the `.psc` directly and writes out a standard dump with `CREATE TABLE` and `INSERT` statements.

## Requirements

Python 3 (3.6 or newer). Nothing else, it only uses the standard library.

## Usage

The easy way: drop one or more `.psc` files onto `psc2sql.bat`. Each file is converted to a `.sql` of the same name, in the same folder, and a console window stays open so you can see what happened.

From a terminal:

```
python psc2sql.py backup.psc
python psc2sql.py backup.psc dump.sql
python psc2sql.py backup.psc dump.sql --rows-per-insert 500
```

With a single argument the output lands next to the input with a `.sql` extension. `--rows-per-insert` sets how many rows go into each multi-row `INSERT` (default 200); lower it if you run into `max_allowed_packet` errors when importing a big backup.

## Importing the result

Values inside a `.psc` are stored as raw bytes, and one backup can mix tables with different charsets (utf8 and latin1 side by side, for instance). To put those bytes back into MySQL exactly as they were, import with the binary charset:

```
mysql --default-character-set=binary your_db < backup.sql
```

The real charset of each table is already written into its `CREATE TABLE`, so the columns end up declared correctly while the bytes pass through untouched. The dump also turns off `FOREIGN_KEY_CHECKS` at the top and back on at the end, so table order and foreign keys won't block the import.

## What it handles

The schema is taken straight from the `CREATE TABLE` text that Navicat embeds in the backup, so column types, defaults, indexes and the storage engine come through as they were. Row values are emitted as quoted strings and MySQL casts them to the right type on import, numbers and dates included. NULL stays NULL, and an empty string stays an empty string.

This targets the `.psc` format written by Navicat 11 and earlier. The newer `.nb3` format from Navicat 12 onward has a different layout and is not handled here.

## How it works

A `.psc` file is a single zlib stream. Inflate it and you get a small header, a table of contents, and a data section. The table of contents is a linked list: every entry carries the table name, the number of columns, an offset into the data section, and the full `CREATE TABLE` statement as plain text. The data section holds every table's rows one after another. Each cell is a 4-byte little-endian length followed by that many bytes of value; a length of `0xFFFFFFFF` marks a NULL, and a length of zero is an empty string. That is essentially the whole format. `psc2sql.py` walks the table of contents, reads the cells for each table up to where the next table begins, and prints them as `INSERT` statements.

## License

Do whatever you want with it.
