# Zoho Sheet CLI — User Help Guide

> An offline spreadsheet CLI that operates on `.xlsx`, `.csv`, and `.tsv` files via a native engine.  
> All commands are entered in an interactive REPL. Cell references use standard Excel-style notation (e.g., `A1`, `B2:D10`). Rows are **1-based integers**; columns are **letters** (`A`, `B`, …, `Z`, `AA`, `AB`, …).

---

## Table of Contents

1. [General Notes](#general-notes)
2. [File Operations](#1-file-operations)
3. [Worksheet Management](#2-worksheet-management)
4. [Cell Operations](#3-cell-operations)
5. [Checkbox Operations](#4-checkbox-operations)
6. [Row Operations](#5-row-operations)
7. [Column Operations](#6-column-operations)
8. [Editing — Copy, Move, Merge, Clear](#7-editing--copy-move-merge-clear)
9. [Find, Replace, Sort & Filter](#8-find-replace-sort--filter)
10. [View & Named Ranges](#9-view--named-ranges)
11. [Table Operations](#10-table-operations)
12. [Pivot Table Operations](#11-pivot-table-operations)
13. [Chart Operations](#12-chart-operations)
14. [Formatting](#13-formatting)
15. [Conditional Formatting](#14-conditional-formatting)
16. [Data Validation](#15-data-validation)
17. [Themes](#16-themes)
18. [Session Commands](#17-session-commands)

---

## General Notes

| Rule | Detail |
|------|--------|
| **Case-insensitive** | `OPEN`, `Open`, and `open` are all equivalent |
| **A workbook must be open** | `cell`, `row`, `col`, `copy`, `move`, `sort`, `filter`, `table`, `pivot`, `chart`, and `format` commands require an open workbook |
| **Boolean values** | Any of `true`/`false`, `1`/`0`, `on`/`off`, `yes`/`no` are accepted wherever a boolean is expected |
| **Range format** | `A1:C5` (start cell colon end cell). A single cell `A1` is treated as `A1:A1` |
| **Maximum input length** | 32,768 characters per argument |
| **Maximum batch size** | 10,000 rows or columns per operation |
| **Supported file types** | `.xlsx`, `.csv`, `.tsv` |

---

## 1. File Operations

Commands for opening, saving, and closing workbooks.

---

### `open <filepath>`

Opens a local spreadsheet file from disk.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `filepath` | string | Yes | Path to a `.xlsx`, `.csv`, or `.tsv` file |

**Example:**
```
open ~/Documents/sales_report.xlsx
open data/products.csv
```

---

### `open --new <docname>`

Creates a new, blank workbook in memory (not yet saved to disk).

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `--new` | flag | Yes | Signals creation of a new workbook instead of opening an existing file |
| `docname` | string | Yes | Name to assign to the new workbook |

**Example:**
```
open --new MyNewSpreadsheet
```

---

### `save`

Saves the current workbook back to the file path it was originally opened from. Has no effect on a new workbook that has never been saved — use `save --as` instead.

**Example:**
```
save
```

---

### `save --as <filepath>`

Saves a copy of the current workbook to a new location, or exports it to a different format. The output format is automatically inferred from the file extension.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `--as` | flag | Yes | Signals a save-as / export operation |
| `filepath` | string | Yes | Destination path, including filename and extension (`.xlsx`, `.csv`, `.tsv`) |

**Example:**
```
save --as ~/exports/report_2024.xlsx
save --as output.csv
```

---

### `close`

Closes the currently open workbook. If there are unsaved changes, the CLI will prompt you to confirm before closing.

**Example:**
```
close
```

---

### `close --force`

Closes the workbook immediately, discarding any unsaved changes without prompting.

| Flag | Description |
|------|-------------|
| `--force` | Skip the unsaved-changes prompt and close immediately |

**Example:**
```
close --force
```

---

## 2. Worksheet Management

Commands for managing sheets within the open workbook.

---

### `worksheet list`

Lists all sheets in the current workbook, showing their names and indices.

**Example:**
```
worksheet list
```

---

### `worksheet switch <name|index>`

Makes a different sheet the active (currently focused) sheet.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name\|index` | string or integer | Yes | The sheet's name, or its 0-based index |

**Example:**
```
worksheet switch Sheet2
worksheet switch 0
```

> **Note:** The index is **0-based** (the first sheet is index `0`).

---

### `worksheet add <name>`

Adds a new, empty sheet to the workbook.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name` | string | Yes | Name for the new sheet |

**Example:**
```
worksheet add Summary
```

---

### `worksheet delete <name|index>`

Permanently deletes a sheet from the workbook.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name\|index` | string or integer | Yes | The name or 0-based index of the sheet to delete |

**Example:**
```
worksheet delete OldData
worksheet delete 2
```

---

### `worksheet rename <oldName> <newName>`

Renames an existing sheet.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `oldName` | string | Yes | Current name of the sheet |
| `newName` | string | Yes | New name for the sheet |

**Example:**
```
worksheet rename Sheet1 SalesData
```

---

### `worksheet reorder <position>`

Moves the currently active sheet to a different position in the tab bar.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `position` | integer | Yes | Target 0-based position in the sheet list |

**Example:**
```
worksheet reorder 0
```

---

### `worksheet duplicate`

Creates a copy of the currently active sheet and appends it to the workbook.

**Example:**
```
worksheet duplicate
```

---

### `worksheet hide [name|index]`

Hides a sheet so it is not visible in the tab bar. Defaults to the active sheet if no argument is given.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name\|index` | string or integer | No | Sheet to hide; defaults to the active sheet |

**Example:**
```
worksheet hide
worksheet hide RawData
worksheet hide 3
```

---

### `worksheet unhide <name|index>`

Makes a previously hidden sheet visible again.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name\|index` | string or integer | Yes | Name or 0-based index of the hidden sheet to reveal |

**Example:**
```
worksheet unhide RawData
```

---

## 3. Cell Operations

Commands for reading and writing individual cells or ranges.

---

### `cell get <ref>`

Retrieves the value, formula, and display text of a single cell.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `ref` | cell reference | Yes | A single cell reference, e.g. `A1`, `C7` |

**Example:**
```
cell get A1
cell get D12
```

---

### `cell get <range> [--page <n>]`

Retrieves all cells in a range. Results are returned in row-major order (left to right, top to bottom), paginated at **25 cells per page**.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | A range like `B2:D50` |
| `--page <n>` | integer | No | Page number to display (default: 1) |

**Example:**
```
cell get B2:D50
cell get B2:D50 --page 2
```

---

### `cell set <ref> <value>`

Sets a cell to a plain text or numeric value. Any existing formula is overwritten.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `ref` | cell reference | Yes | Target cell, e.g. `A1` |
| `value` | string or number | Yes | The value to write |

**Example:**
```
cell set A1 Hello
cell set B3 42
```

---

### `cell set <ref> --formula <expr>`

Writes a formula into a cell.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `ref` | cell reference | Yes | Target cell |
| `--formula <expr>` | string | Yes | Formula expression, including the leading `=` |

**Example:**
```
cell set A1 --formula =SUM(B1:B10)
cell set D5 --formula =AVERAGE(A1:A100)
```

---

### `cell set <ref> --hyperlink <link> [--text <display>] [--type <n>]`

Inserts a hyperlink into a cell.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `ref` | cell reference | Yes | Target cell |
| `--hyperlink <link>` | string | Yes | The URL, email address, cell range, or phone number |
| `--text <display>` | string | No | Display text shown in the cell (defaults to the link itself) |
| `--type <n>` | integer (0–4) | No | Hyperlink type (see table below; default: 0) |

#### Hyperlink Types

| Value | Type | Use for |
|-------|------|---------|
| `0` | WEB_PAGE | Standard `http://` or `https://` URLs |
| `1` | RANGE | A cell or range reference within the workbook |
| `2` | EMAIL | A `mailto:` address |
| `3` | TELEPHONE | A `tel:` phone number |
| `4` | DEFINED_NAME | A named range defined in the workbook |

**Example:**
```
cell set A1 --hyperlink https://zoho.com --text "Visit Zoho"
cell set B2 --hyperlink Sheet2!A1 --type 1
cell set C3 --hyperlink hello@example.com --type 2
```

---

### `cell set <ref> --note <text>`

Attaches a comment/note to a cell.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `ref` | cell reference | Yes | Target cell |
| `--note <text>` | string | Yes | The text content of the note |

**Example:**
```
cell set A1 --note "Review this value with the finance team"
```

---

## 4. Checkbox Operations

Commands for inserting and managing checkbox controls in cells.

---

### `checkbox insert <range>`

Inserts checkbox controls into every cell in the specified range. Checkboxes default to an unchecked state.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The cell or range to insert checkboxes into |

**Example:**
```
checkbox insert A1
checkbox insert B2:B20
```

---

### `checkbox update <range> <true|false>`

Sets the checked or unchecked state of checkboxes in a range.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | Target range containing checkboxes |
| `true\|false` | boolean | Yes | `true` / `1` / `yes` / `on` to check; `false` / `0` / `no` / `off` to uncheck |

**Example:**
```
checkbox update B2:B20 true
checkbox update A1 false
```

---

### `checkbox delete <range>`

Removes checkboxes from the specified range.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | Range from which to remove checkboxes |

**Example:**
```
checkbox delete B2:B20
```

---

## 5. Row Operations

Commands for inserting, deleting, hiding, and resizing rows.

> **Note:** All row numbers are **1-based** (the first row is row `1`).

---

### `row insert <rowNum> [count]`

Inserts one or more blank rows **above** the specified row number, shifting existing rows down.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `rowNum` | integer (1-based) | Yes | Position at which to insert; existing row at this position shifts down |
| `count` | integer | No | Number of rows to insert (default: `1`) |

**Example:**
```
row insert 5
row insert 3 4
```

---

### `row delete <rowNum> [count]`

Deletes one or more rows starting at the specified position.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `rowNum` | integer (1-based) | Yes | First row to delete |
| `count` | integer | No | Number of consecutive rows to delete (default: `1`) |

**Example:**
```
row delete 10
row delete 5 3
```

---

### `row hide <startRow> [endRow]`

Hides one or more rows so they are not visible but still exist in the data.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `startRow` | integer (1-based) | Yes | First row to hide |
| `endRow` | integer (1-based) | No | Last row to hide (if omitted, only `startRow` is hidden) |

**Example:**
```
row hide 5
row hide 3 8
```

---

### `row unhide <startRow> [endRow]`

Makes previously hidden rows visible again.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `startRow` | integer (1-based) | Yes | First hidden row to reveal |
| `endRow` | integer (1-based) | No | Last row to reveal (if omitted, only `startRow` is unhidden) |

**Example:**
```
row unhide 5
row unhide 3 8
```

---

### `row resize <rowNum> <height>`

Sets a row to an exact pixel height.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `rowNum` | integer (1-based) | Yes | Target row |
| `height` | positive number | Yes | Desired height in pixels |

**Example:**
```
row resize 2 30
```

---

### `row resize <rowNum> --auto`

Automatically fits the row height to the tallest content in that row.

| Flag | Description |
|------|-------------|
| `--auto` | Enable auto-fit height |

**Example:**
```
row resize 2 --auto
```

---

## 6. Column Operations

Commands for inserting, deleting, hiding, and resizing columns. Columns are identified by **letter(s)** (`A`, `B`, …, `Z`, `AA`, `AB`, …).

---

### `col insert <colLetter> [count]`

Inserts one or more blank columns **to the left** of the specified column letter, shifting existing columns right.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `colLetter` | column letter | Yes | Position at which to insert; the existing column at this position shifts right |
| `count` | integer | No | Number of columns to insert (default: `1`) |

**Example:**
```
col insert B
col insert C 3
```

---

### `col delete <colLetter> [count]`

Deletes one or more columns starting at the specified letter.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `colLetter` | column letter | Yes | First column to delete |
| `count` | integer | No | Number of consecutive columns to delete (default: `1`) |

**Example:**
```
col delete D
col delete B 2
```

---

### `col hide <startCol> [endCol]`

Hides one or more columns.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `startCol` | column letter | Yes | First column to hide |
| `endCol` | column letter | No | Last column to hide (if omitted, only `startCol` is hidden) |

**Example:**
```
col hide C
col hide B D
```

---

### `col unhide <startCol> [endCol]`

Makes previously hidden columns visible.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `startCol` | column letter | Yes | First hidden column to reveal |
| `endCol` | column letter | No | Last column to reveal (if omitted, only `startCol` is unhidden) |

**Example:**
```
col unhide C
col unhide B D
```

---

### `col resize <colLetter> <width>`

Sets a column to an exact pixel width.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `colLetter` | column letter | Yes | Target column |
| `width` | positive number | Yes | Desired width in pixels |

**Example:**
```
col resize A 120
```

---

### `col resize <colLetter> --auto`

Automatically fits the column width to the widest content in that column.

| Flag | Description |
|------|-------------|
| `--auto` | Enable auto-fit width |

**Example:**
```
col resize C --auto
```

---

## 7. Editing — Copy, Move, Merge, Clear

Commands for bulk manipulation of cell content and structure.

---

### `copy <sourceRange> <destRange> [--values|--format]`

Copies a source range to a destination range. If the destination is larger than the source, the source is **tiled** (repeated) to fill it. With no flag, both content and formatting are copied.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `sourceRange` | range reference | Yes | The range to copy from |
| `destRange` | range reference | Yes | The range to copy into |
| `--values` | flag | No | Copy **values only** (skip formatting) |
| `--format` | flag | No | Copy **formatting only** (skip values) |

**Example:**
```
copy A1:B5 D1:E5
copy A1:A3 C1:C9
copy A1:B5 D1:E5 --values
copy A1:B5 D1:E5 --format
```

---

### `move <sourceRange> <destRange>`

Moves content from a source range to a destination range. The source range is **cleared** after the move.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `sourceRange` | range reference | Yes | The range to move from |
| `destRange` | range reference | Yes | The range to move into |

**Example:**
```
move A1:B5 D1:E5
```

---

### `clipboardcopy <range>`

Copies the cell values in the specified range to the **system clipboard** as tab-separated values (TSV), suitable for pasting into other applications.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The range to copy to clipboard |

**Example:**
```
clipboardcopy A1:C10
```

---

### `merge <range>`

Merges all cells within the given range into a single cell. The top-left cell's content is preserved.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The range to merge |

**Example:**
```
merge A1:D1
```

---

### `merge undo <range>`

Splits (unmerges) previously merged cells in the given range back into individual cells.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The merged area to unmerge |

**Example:**
```
merge undo A1:D1
```

---

### `clear <range>`

Clears all content **and** formatting from the specified range (equivalent to a full wipe).

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The range to clear |

**Example:**
```
clear B2:D20
```

---

### `clear <range> --content`

Clears only the **values and formulas** in a range, preserving existing formatting.

| Flag | Description |
|------|-------------|
| `--content` | Clear only cell content (values/formulas), keep formatting |

**Example:**
```
clear B2:D20 --content
```

---

### `clear <range> --format`

Clears only the **formatting** of a range, preserving values and formulas.

| Flag | Description |
|------|-------------|
| `--format` | Clear only cell formatting, keep content |

**Example:**
```
clear B2:D20 --format
```

---

### `undo`

Reverts the last performed action. Can be called multiple times to step back through the action history.

**Example:**
```
undo
```

---

### `redo`

Re-applies the last action that was undone. Only available immediately after an `undo`.

**Example:**
```
redo
```

---

## 8. Find, Replace, Sort & Filter

Commands for searching, replacing, ordering, and filtering data.

---

### `find <text> [--case] [--exact]`

Searches the active sheet for cells containing the given text and lists all matching cell references.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `text` | string | Yes | The text to search for |
| `--case` | flag | No | Perform a case-sensitive search |
| `--exact` | flag | No | Match only cells where the entire cell value equals `text` (whole-cell match) |

**Example:**
```
find Revenue
find revenue --case
find "Total Revenue" --exact
```

---

### `replace <search> <replacement> [--all] [--case] [--exact]`

Finds text in the active sheet and replaces it. By default, replaces only the **first** occurrence found.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `search` | string | Yes | Text to find |
| `replacement` | string | Yes | Text to replace it with |
| `--all` | flag | No | Replace **every** occurrence, not just the first |
| `--case` | flag | No | Case-sensitive match |
| `--exact` | flag | No | Whole-cell match only |

**Example:**
```
replace foo bar
replace foo bar --all
replace "old label" "new label" --case --exact
```

---

### `sort <range> <colLetter> [--desc] [--header]`

Sorts the rows in the specified range alphabetically or numerically by the values in a given column.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The data range to sort |
| `colLetter` | column letter | Yes | The column within the range to sort by |
| `--desc` | flag | No | Sort in descending order (default is ascending) |
| `--header` | flag | No | Treat the first row as a header row and exclude it from sorting |

**Example:**
```
sort A1:D100 A
sort A1:D100 C --desc --header
```

---

### `filter create <range>`

Creates an auto-filter (dropdown filter controls) on the specified range, allowing you to hide rows by column values interactively.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The range to apply the auto-filter to (should include the header row) |

**Example:**
```
filter create A1:E1
```

---

### `filter remove`

Removes the auto-filter from the active sheet entirely.

**Example:**
```
filter remove
```

---

## 9. View & Named Ranges

Commands for controlling the viewport and defining named ranges.

---

### `freeze <cellRef>`

Freezes rows and columns so they remain visible while scrolling. The cell reference marks the **top-left corner of the scrollable area** — all rows above and all columns to the left of this cell become frozen panes.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `cellRef` | cell reference | Yes | Top-left cell of the unfrozen scrollable area |

**Example:**
```
freeze B2
```
This example freezes row 1 and column A.

---

### `unfreeze`

Removes all frozen panes from the active sheet.

**Example:**
```
unfreeze
```

---

### `name add <name> <expression> [comment]`

Defines a named range or named formula that can be referenced by name elsewhere in the workbook.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name` | string | Yes | The name to assign (must be a valid identifier) |
| `expression` | string | Yes | A range reference (e.g. `A1:C10`) or a formula |
| `comment` | string | No | An optional description of what this named range represents |

**Example:**
```
name add SalesData A1:C100
name add TaxRate 0.18 "Company tax rate"
```

---

### `name delete <name>`

Removes a named range or named formula from the workbook.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name` | string | Yes | The name to delete |

**Example:**
```
name delete SalesData
```

---

### `name list`

Lists all named ranges and named formulas defined in the workbook.

**Example:**
```
name list
```

---

## 10. Table Operations

Commands for creating and managing structured table objects within sheets. Tables can be referenced by their **table ID** or **table name** (case-insensitive) in any `<table>` parameter.

---

### `table list`

Lists all tables in the active sheet, including their IDs, names, and ranges.

**Example:**
```
table list
```

---

### `table create <range> [--headers]`

Creates a new table object on the specified range.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The cell range the table covers |
| `--headers` | flag | No | Treat the first row of the range as column headers |

**Example:**
```
table create A1:D50
table create A1:D50 --headers
```

---

### `table select <range>`

Selects a table by range and returns its details (name, ID, settings).

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | A range that intersects or matches a table |

**Example:**
```
table select A1:D50
```

---

### `table delete <table> [--keep-format]`

Deletes a table object. By default, cell formatting applied by the table style is also removed.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | The table to delete |
| `--keep-format` | flag | No | Preserve cell styling after the table is deleted |

**Example:**
```
table delete SalesTable
table delete 3 --keep-format
```

---

### `table rename <table> <newName>`

Renames an existing table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | The table to rename |
| `newName` | string | Yes | The new name for the table |

**Example:**
```
table rename Table1 SalesData
```

---

### `table options <table> <settingType> <true|false>`

Toggles a specific display or feature option on a table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | Target table |
| `settingType` | integer (0–6) | Yes | The option to toggle (see table below) |
| `true\|false` | boolean | Yes | Enable or disable the option |

#### Table Option Types

| Value | Option | Description |
|-------|--------|-------------|
| `0` | Header Row | Show/hide the header row |
| `1` | Total Row | Show/hide the totals row at the bottom |
| `2` | Banded Rows | Alternate row shading for readability |
| `3` | Banded Columns | Alternate column shading |
| `4` | First Column | Apply special formatting to the first column |
| `5` | Last Column | Apply special formatting to the last column |
| `6` | Filter Button | Show/hide the dropdown filter buttons in the header row |

**Example:**
```
table options SalesData 1 true
table options SalesData 6 false
```

---

### `table source <table> <range>`

Changes the data range that the table covers.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | Target table |
| `range` | range reference | Yes | New data range for the table |

**Example:**
```
table source SalesData A1:D200
```

---

### `table style <table> <pattern> [--keep-format]`

Applies a built-in style pattern to a table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | Target table |
| `pattern` | integer (0–9) | Yes | Style pattern number (see table below) |
| `--keep-format` | flag | No | Preserve any existing manual cell formatting |

#### Table Style Patterns

| Pattern | Style Name |
|---------|------------|
| `0` | Light 1 |
| `1` | Light 2 |
| `2` | Light 3 |
| `3` | Light 4 |
| `4` | Light 5 |
| `5` | Medium 1 |
| `6` | Medium 2 |
| `7` | Medium 3 |
| `8` | Dark 1 |
| `9` | Dark 2 |

**Example:**
```
table style SalesData 5
table style SalesData 2 --keep-format
```

---

### `table defaultstyle <pattern>`

Sets the default style pattern applied to newly created tables.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pattern` | integer (0–9) | Yes | Style pattern number (same as above) |

**Example:**
```
table defaultstyle 4
```

---

### `table insertrow <table> <range> [--above]`

Inserts one or more rows into an existing table. By default, rows are inserted **below** the specified range within the table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | Target table |
| `range` | range reference | Yes | The row or rows within the table to insert relative to |
| `--above` | flag | No | Insert the new rows above the specified range (default is below) |

**Example:**
```
table insertrow SalesData A5:A5
table insertrow SalesData A5:A5 --above
```

---

### `table insertcol <table> <range> [--after]`

Inserts one or more columns into an existing table. By default, columns are inserted **before** the specified range.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | Target table |
| `range` | range reference | Yes | The column or columns within the table to insert relative to |
| `--after` | flag | No | Insert the new columns after the specified range (default is before) |

**Example:**
```
table insertcol SalesData B1:B1
table insertcol SalesData B1:B1 --after
```

---

### `table deleterow <table> <range>`

Removes one or more rows from a table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | Target table |
| `range` | range reference | Yes | The row(s) within the table to delete |

**Example:**
```
table deleterow SalesData A5:A7
```

---

### `table deletecol <table> <range>`

Removes one or more columns from a table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | Target table |
| `range` | range reference | Yes | The column(s) within the table to delete |

**Example:**
```
table deletecol SalesData C1:D1
```

---

### `table manage <table>`

Returns detailed information about a table, including its column names, all options, and the current style.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `table` | ID or name | Yes | The table to inspect |

**Example:**
```
table manage SalesData
```

---

## 11. Pivot Table Operations

Commands for creating and managing pivot tables. Pivot tables can be referenced by their **pivot ID** or **pivot name** (case-insensitive) in any `<pivot>` parameter.

---

### Basic Operations

#### `pivot list`

Lists all pivot tables across all sheets in the workbook, showing their IDs, names, and locations.

```
pivot list
```

---

#### `pivot create <range> [--newsheet | --dest <cell>]`

Creates a new pivot table from the data in the specified range.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The source data range (should include headers) |
| `--newsheet` | flag | No | Place the pivot table on a newly created sheet |
| `--dest <cell>` | cell reference | No | Place the pivot table starting at this cell on the active sheet |
| `--name <n>` | string | No | Name for the new pivot table |

**Example:**
```
pivot create A1:D100 --newsheet
pivot create A1:D100 --dest F1
pivot create A1:D100 --newsheet --name SalesSummary
```

---

#### `pivot delete <pivot>`

Permanently removes a pivot table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | The pivot table to delete |

```
pivot delete SalesPivot
```

---

#### `pivot info <pivot>`

Returns information about a pivot table, including its source range and available header fields.

```
pivot info SalesPivot
```

---

#### `pivot fields <pivot>`

Lists all field indices and their types for a pivot table. Use the indices returned here with `selectfield`, `changefield`, `removefield`, `filter`, `sort`, `group`, `aggregation`, and `showdataas`.

```
pivot fields SalesPivot
```

---

#### `pivot refresh <pivot>`

Re-reads the source data range and updates the pivot table's aggregated values.

```
pivot refresh SalesPivot
```

---

#### `pivot rename <pivot> <newName>`

Renames a pivot table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | The pivot table to rename |
| `newName` | string | Yes | New name |

```
pivot rename SalesPivot Q1Summary
```

---

#### `pivot move <pivot> <destCell> [--sheet <sheetName>]`

Moves a pivot table to a new location.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | The pivot table to move |
| `destCell` | cell reference | Yes | Top-left cell of the new location |
| `--sheet <sheetName>` | string | No | Move to a different sheet by name |

```
pivot move SalesPivot H1
pivot move SalesPivot A1 --sheet Summary
```

---

#### `pivot copy <pivot> <destCell> [--sheet <sheetName>]`

Copies a pivot table to a new location.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | The pivot table to copy |
| `destCell` | cell reference | Yes | Top-left cell of the copy's location |
| `--sheet <sheetName>` | string | No | Copy to a different sheet |

```
pivot copy SalesPivot H1 --sheet Archive
```

---

#### `pivot refreshonload <true|false>`

Enables or disables automatic refresh of **all** pivot tables in the workbook when the file is opened.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `true\|false` | boolean | Yes | `true` to enable refresh on load, `false` to disable |

```
pivot refreshonload true
pivot refreshonload false
```

---

### Field Operations

Pivot fields are identified by their **header index** (0-based column position in the source data) and the **area** they occupy.

#### Pivot Areas

| Value | Aliases | Description |
|-------|---------|-------------|
| `0` | `row`, `r` | Row labels area |
| `1` | `column`, `col`, `c` | Column labels area |
| `2` | `value`, `val`, `v` | Values (aggregation) area |
| `3` | `filter`, `f` | Report filter area |
| `4` | `none`, `n`, `remove` | Remove field from pivot |

---

#### `pivot selectfield <pivot> <headerIdx> <area> [fieldIdx]`

Adds a source header field to a pivot area, or moves it to a specific position within that area.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | Target pivot table |
| `headerIdx` | integer (0-based) | Yes | Index of the source header column to add |
| `area` | area alias | Yes | The pivot area to add the field to |
| `fieldIdx` | integer (0-based) | No | Position within the area to insert at (default: appended at end) |

```
pivot selectfield SalesPivot 0 row
pivot selectfield SalesPivot 2 value
```

---

#### `pivot changefield <pivot> <fieldIdx> <fromArea> <destIdx> <toArea>`

Moves an existing pivot field from one area (or position) to another.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | Target pivot table |
| `fieldIdx` | integer (0-based) | Yes | Index of the field within `fromArea` |
| `fromArea` | area alias | Yes | The area the field is currently in |
| `destIdx` | integer (0-based) | Yes | Target position within `toArea` |
| `toArea` | area alias | Yes | The area to move the field to |

```
pivot changefield SalesPivot 0 row 0 column
```

---

#### `pivot removefield <pivot> <fieldIdx> <area>`

Removes a field from a pivot area entirely.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | Target pivot table |
| `fieldIdx` | integer (0-based) | Yes | Index of the field within its current area |
| `area` | area alias | Yes | Area the field currently belongs to |

```
pivot removefield SalesPivot 1 column
```

---

### Filtering

#### `pivot filter <pivot> <fieldIdx> <area> --condition <operator> <val1> [val2] [--valuefield <idx>]`

Applies a **condition-based** filter to a pivot field. The operator determines whether one or two values are needed.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | Target pivot table |
| `fieldIdx` | integer (0-based) | Yes | Index of the field to filter |
| `area` | area alias | Yes | Area the field is in |
| `--condition <operator>` | string | Yes | Filter operator (see tables below) |
| `val1` | string / number / date | Yes | Primary comparison value |
| `val2` | string / number / date | No | Secondary value (required for `between` / `betweendate`) |
| `--valuefield <idx>` | integer | No | For Top/Bottom and value-based operators, the value field index to compare against |

#### Filter Operators

**Number operators:** `equals`, `notequals`, `greaterthan` (`gt`), `gte`, `lessthan` (`lt`), `lte`, `between`, `top`, `bottom`

**Text operators:** `contains`, `notcontains`, `beginswith`, `endswith`, `matchlabel`, `notmatchlabel`, `equalstring`, `notequalstring`

**Date operators:** `after`, `onorafter`, `before`, `onorbefore`, `betweendate`, `equaldate`, `notequaldate`

> `between` and `betweendate` require both `val1` and `val2`.

```
pivot filter SalesPivot 0 row --condition greaterthan 1000
pivot filter SalesPivot 1 row --condition between 500 2000
pivot filter SalesPivot 2 row --condition contains "Electronics"
```

---

#### `pivot filter <pivot> <fieldIdx> <area> --selection <idx1,idx2,...>`

Applies a **selection-based** filter — shows only the items at the given comma-separated index positions.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `--selection <idx1,idx2,...>` | comma-separated integers | Yes | Indices of items to show (0-based) |

```
pivot filter SalesPivot 0 row --selection 0,2,4
```

---

#### `pivot removefilter <pivot> <fieldIdx> <area>`

Removes any active filter from a pivot field.

```
pivot removefilter SalesPivot 0 row
```

---

#### `pivot filterinfo <cell>`

Returns the active filter details for the pivot field that corresponds to the given cell reference.

```
pivot filterinfo B3
```

---

### Sorting & Grouping

#### `pivot sort <pivot> <fieldIdx> <area> <asc|desc> [sortAggIdx]`

Sorts a pivot field's items in ascending or descending order. Optionally sort by a specific aggregated value field.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | Target pivot table |
| `fieldIdx` | integer (0-based) | Yes | Field to sort |
| `area` | area alias | Yes | Area the field is in |
| `asc\|desc` | string | Yes | Sort direction |
| `sortAggIdx` | integer (0-based) | No | Index of the value field to sort by |

```
pivot sort SalesPivot 0 row asc
pivot sort SalesPivot 0 row desc 1
```

---

#### `pivot removesort <pivot> <fieldIdx> <area>`

Removes the sort from a pivot field (reverts to default order).

```
pivot removesort SalesPivot 0 row
```

---

#### `pivot group <pivot> <fieldIdx> <area> <min> <max> <range> [--mindefault] [--maxdefault]`

Groups numeric values in a pivot field into buckets of a fixed size.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `pivot` | ID or name | Yes | Target pivot table |
| `fieldIdx` | integer (0-based) | Yes | Field to group |
| `area` | area alias | Yes | Area the field is in |
| `min` | number | Yes | Minimum group boundary value |
| `max` | number | Yes | Maximum group boundary value |
| `range` | number | Yes | Size of each group bucket |
| `--mindefault` | flag | No | Use the actual minimum value from the data as the lower bound |
| `--maxdefault` | flag | No | Use the actual maximum value from the data as the upper bound |

```
pivot group SalesPivot 2 value 0 1000 100
pivot group SalesPivot 2 value 0 1000 100 --mindefault --maxdefault
```

---

#### `pivot dategroup <pivot> <fieldIdx> <area> <types> <min> <max> <days> [--mindefault] [--maxdefault]`

Groups date values in a pivot field by one or more date components.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `types` | comma-separated | Yes | Date grouping granularities: any of `year`, `quarter`, `month`, `day`, `hour`, `minute`, `second` |
| `min` | date string | Yes | Start of the grouping range |
| `max` | date string | Yes | End of the grouping range |
| `days` | integer | Yes | Number of days (used for day-based groupings) |
| `--mindefault` | flag | No | Use the earliest date in the data |
| `--maxdefault` | flag | No | Use the latest date in the data |

```
pivot dategroup SalesPivot 3 row year,month 2024-01-01 2024-12-31 0 --mindefault --maxdefault
```

---

#### `pivot removegroup <pivot> <fieldIdx> <area>`

Removes any grouping from a pivot field.

```
pivot removegroup SalesPivot 2 row
```

---

### Properties & Aggregation

#### `pivot properties <pivot> <property> <true|false>`

Enables or disables a pivot table display property.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `property` | string or int | Yes | One of: `subtotal` (0), `rowtotal` (1), `coltotal` (2), `repeat` (3), `hideerrors` (4) |

```
pivot properties SalesPivot rowtotal true
pivot properties SalesPivot subtotal false
```

---

#### `pivot aggregation <pivot> <fieldIdx> <type>`

Changes the aggregation function used for a value field.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `fieldIdx` | integer (0-based) | Yes | Index of the value field to change |
| `type` | string or int (0–12) | Yes | Aggregation type (see below) |

#### Aggregation Types

`sum` (0), `count` (1), `countnums` (2), `distinct` (3), `avg` (4), `min` (5), `max` (6), `median` (7), `product` (8), `stdev` (9), `stdevp` (10), `var` (11), `varp` (12)

```
pivot aggregation SalesPivot 0 avg
pivot aggregation SalesPivot 1 count
```

---

#### `pivot showdataas <pivot> <fieldIdx> <type>`

Changes how a value field's data is displayed (e.g., as a percentage of the row total).

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `type` | string or int (0–3) | Yes | Display mode |

| Value | Mode | Description |
|-------|------|-------------|
| `0` | `nochange` | Raw values (default) |
| `1` | `percent_row` | Percentage of row total |
| `2` | `percent_col` | Percentage of column total |
| `3` | `percent_total` | Percentage of grand total |

```
pivot showdataas SalesPivot 0 percent_col
```

---

#### `pivot changesource <pivot> <range> [--sheet <sheetName>]`

Changes the source data range for a pivot table.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | New source data range |
| `--sheet <sheetName>` | string | No | Sheet where the source range lives (if different from the pivot's sheet) |

```
pivot changesource SalesPivot A1:D200
pivot changesource SalesPivot A1:D200 --sheet RawData
```

---

#### `pivot cellinfo <cell>`

Returns detailed metadata about a specific cell within a pivot table, such as which fields and values it represents.

```
pivot cellinfo C5
```

---

## 12. Chart Operations

Commands for creating and customizing charts. Charts can be referenced by their **chart ID** or **chart title** (case-insensitive) in any `<chart>` parameter.

---

### Basic Operations

#### `chart list [--all]`

Lists charts on the active sheet. With `--all`, lists charts across **all sheets**.

| Flag | Description |
|------|-------------|
| `--all` | List charts from every sheet in the workbook |

```
chart list
chart list --all
```

---

#### `chart insert <range> <type> [--pos x1,y1,x2,y2] [--postype 0|1|2]`

Inserts a new chart based on the data in the specified range. The chart type and its subtype are specified together as a **single combined name** (e.g. `line_spline`, `column_stacked`).

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | Source data range for the chart (e.g. `A1:D10`) |
| `type` | string | Yes | Combined `type_subtype` name — see full list below |
| `--pos x1,y1,x2,y2` | 4 comma-separated integers | No | Pixel coordinates: `startX,startY,endX,endY`. **Default: `0,0,500,300`** |
| `--postype 0\|1\|2` | integer | No | Anchor mode for the position coordinates. **Default: `0`** (absolute pixels) |

#### Chart Types — Combined `type_subtype` Names

Pass one of the names from the **Type Name** column as the `<type>` argument.

| Family | Type Names (pass exactly as shown) |
|--------|-------------------------------------|
| **BAR** | `bar`, `bar_stacked`, `bar_stacked_100`, `bar_grouped` |
| **COLUMN** | `column`, `column_stacked`, `column_stacked_100`, `column_grouped` |
| **LINE** | `line`, `line_spline`, `line_step`, `line_timeline` |
| **PIE** | `pie`, `pie_semi`, `pie_doughnut`, `pie_semi_doughnut`, `pie_parliament`, `doughnut_parliament` |
| **AREA** | `area`, `area_stacked`, `area_stacked_100`, `area_time` |
| **SCATTER** | `scatter`, `scatter_line`, `scatter_line_markers`, `scatter_bubble` |
| **RACE** | `race` |
| **WATERFALL** | `waterfall` |
| **BULLET** | `bullet`, `bullet_vertical` |
| **FUNNEL** | `funnel`, `funnel_weighted` |
| **PARETO** | `pareto` |
| **HISTOGRAM** | `histogram` |
| **STOCK** | `stock`, `stock_ohlc` |
| **RADAR** | `radar`, `radar_spiderweb` |
| **WORDCLOUD** | `wordcloud` |
| **COMBO** | `combo` |
| **BOXPLOT** | `boxplot`, `boxplot_grouped_horizontal`, `boxplot_vertical`, `boxplot_grouped_vertical` |

#### `--postype` — Anchor Modes

Controls how `--pos` coordinates are interpreted relative to the sheet. Default is `0`.

| Value | Anchor Mode | Behaviour |
|-------|-------------|-----------|
| `0` | **Absolute pixels** *(default)* | `x1,y1,x2,y2` are fixed pixel offsets from the sheet's top-left corner. The chart does **not** move if rows or columns are inserted/resized. |
| `1` | **One-cell anchor** | The chart's top-left corner is pinned to the cell it sits over. The chart moves when rows/columns above or to the left are resized or inserted, but its **size stays fixed** in pixels. |
| `2` | **Two-cell anchor** | Both the top-left and bottom-right corners are pinned to their respective cells. The chart **resizes** automatically when those cells move (e.g. row/column insert or resize). |

**Example:**
```
chart insert A1:D10 line
chart insert A1:D10 line_spline --pos 50,50,500,300
chart insert A1:D10 column_stacked --pos 10,10,400,300 --postype 2
chart insert A1:D10 pie_doughnut --pos 0,0,600,400 --postype 1
```

---

#### `chart delete <chart>`

Permanently removes a chart.

```
chart delete SalesChart
```

---

#### `chart move <chart> <sheetName>`

Moves a chart to a different sheet in the workbook.

```
chart move SalesChart Summary
```

---

#### `chart clone <chart>`

Creates a duplicate of a chart on the same sheet.

```
chart clone SalesChart
```

---

#### `chart rename <chart> <newName>`

Renames a chart.

```
chart rename Chart1 SalesOverview
```

---

#### `chart position <chart> <x1,y1,x2,y2> [--postype 0|1|2]`

Updates the position and/or size of a chart.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `x1,y1,x2,y2` | 4 comma-separated integers | Yes | New coordinates `startX,startY,endX,endY` (no spaces) |
| `--postype 0\|1\|2` | integer | No | Anchor mode — same as `chart insert` (default: `0`) |

```
chart position SalesChart 50,50,500,350
chart position SalesChart 10,10,400,300 --postype 2
```

---

#### `chart info <chart>`

Returns details about a chart: its type, position, and title.

```
chart info SalesChart
```

---

#### `chart source <chart> <range>`

Changes the chart's data source range.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `chart` | ID or name | Yes | Target chart |
| `range` | range reference | Yes | New data source range |

```
chart source SalesChart A1:D20
```

---

#### `chart type <chart> <type>`

Changes a chart's type without recreating it. Use the same combined `type_subtype` names as `chart insert`.

> **Note:** Not every type/subtype conversion is valid for every existing chart — some require specific source data shapes (e.g. `line_timeline`, `stock`).

```
chart type SalesChart line_spline
chart type SalesChart bar_stacked
```

---

#### `chart autoexpand <chart> <on|off>`

Toggles whether the chart automatically expands its data range when new rows/columns are added adjacent to its source range.

```
chart autoexpand SalesChart on
```

---

### Chart Info

#### `chart get range <range>`

Returns all charts whose data source overlaps with the given range.

```
chart get range A1:D50
```

---

#### `chart get id <id1,id2,...>`

Returns chart details for one or more charts identified by their comma-separated IDs.

```
chart get id 1,3,5
```

---

#### `chart get name <chartName>`

Returns chart details for a chart identified by its title/name.

```
chart get name SalesChart
```

> **Note:** `chart manage` is a legacy alias for `chart get` and behaves identically.

---

### Chart Recommendations

#### `chart recommend <range>`

Analyzes the data in the range and suggests the most suitable chart types for it.

```
chart recommend A1:D50
```

---

### Customization

#### `chart customize <chart> [options]`

Sets one or more chart-level **data-source** properties. Use `chart style` for visual appearance.

| Flag | Description |
|------|-------------|
| `--range <A1:B10>` | Data range. Repeat the flag for multiple ranges (e.g. `--range A1:B10 --range D1:E10`) |
| `--series-in <rows\|columns>` | Direction each series runs. Default: `columns` |
| `--combine-horizontal <on\|off>` | Join multiple ranges horizontally |
| `--include-hidden <on\|off>` | Include hidden cells. Default: `off` |
| `--first-row-labels <on\|off>` | Treat the first row as series labels |
| `--first-col-labels <on\|off>` | Treat the first column as category labels |

```
chart customize SalesChart --range A1:D10 --series-in columns --first-row-labels on
chart customize SalesChart --range A1:B10 --range D1:E10 --combine-horizontal on
```

---

#### `chart style <chart> <property> <value>`

Sets a visual appearance property on the chart.

| Property | Value | Description |
|----------|-------|-------------|
| `title` | text | Chart title |
| `titlestyle` | `key=value ...` | Title font style. Keys: `font_size`, `is_italic`, `is_bold`, `is_default_color`, `color.red/green/blue` (0–255) |
| `titlealign` | `0\|1\|2` or `left\|center\|right` | Title alignment (0=left, 1=center, 2=right) |
| `subtitle` | text | Chart subtitle |
| `subtitlestyle` | `key=value ...` | Subtitle font style (same keys as `titlestyle`) |
| `bgcolor` | `r,g,b` | Background color (RGB 0–255 each) |
| `border` | `r,g,b` | Border color |
| `font` | font name | Font family (e.g. `Arial`, `Roboto`, `Open Sans`) |
| `transparency` | `0`–`100` | Chart transparency percentage |
| `animation` | `on\|off` | Toggle animation |
| `gradient` | `on\|off` | Toggle gradient fill |
| `tooltip` | `on\|off` | Toggle hover tooltips |
| `spline` | `on\|off` | Smooth line curves |
| `legend` | `0`–`5` or name | Legend position: `0`=none, `1`=top, `2`=bottom, `3`=left, `4`=right, `5`=top-right |
| `legendstyle` | `key=value ...` | Legend font style (same keys as `titlestyle`) |
| `invert` | `on\|off` | Swap category/value axes |
| `3d` | `on\|off` | Toggle 3D view |
| `colorscheme` | name or `r,g,b` | Color palette name (`CHART_COLOR_SCHEME_1`–`4`, `CHART_MONOCHROMATIC_1`–`6`, `office`) or custom RGB base color |

```
chart style SalesChart title "Monthly Revenue"
chart style SalesChart bgcolor 66,133,244
chart style SalesChart legend 2
chart style SalesChart titlestyle font_size=16 is_bold=true
```

---

#### `chart series <chart> <property> <value> [seriesIdx|--all]`

Customizes data series. Omit `seriesIdx` (or use `--all`) to apply to all series.

**Per-series properties** (apply to a specific series by index):

| Property | Value | Description |
|----------|-------|-------------|
| `color` | `r,g,b` | Series fill color |
| `transparency` | `0`–`100` | Series transparency |
| `linestyle` | `0`–`10` | Line dash style |
| `bordercolor` | `r,g,b` | Series border color |
| `marker` | `on\|off` | Show data-point markers |
| `markershape` | `0`–`4` or name | `0`=circle, `1`=square, `2`=diamond, `3`=triangle, `4`=triangle_down |
| `markersize` | integer | Marker pixel size |
| `markerfill` | `r,g,b` | Marker fill color |
| `markerborder` | `r,g,b` | Marker border color |
| `combotype` | `0`–`5` or name | Combo series type: `0`=bar, `1`=column, `2`=line, `3`=spline, `4`=stepline, `5`=area |

**Chart-wide properties** (no series index):

| Property | Value | Description |
|----------|-------|-------------|
| `threshold` | value or `off` | Threshold reference line value |
| `thresholdcolor` | `r,g,b` | Threshold line color |
| `trendline` | `0`–`6` or name | `0`=none, `1`=linear, `2`=power, `3`=exp, `4`=log, `5`=poly, `6`=moving |
| `trendlinepoly` | degree | Polynomial trendline degree |
| `trendlinemovingavg` | period | Moving-average trendline period |
| `trendlinestyle` | `idx` `0`–`10` | Dash style for a specific trendline |
| `trendlinecolor` | `idx` `r,g,b` | Color for a specific trendline |
| `trendlinetransparency` | `idx` `0`–`100` | Transparency for a specific trendline |
| `sort` | `on\|off` | Enable series sorting |
| `sortby` | `name\|value` | Sort criterion |
| `sortorder` | `asc\|desc` | Sort direction |
| `startangle` | degrees | Pie/donut start angle |
| `endangle` | degrees | Pie/donut end angle |
| `sliceangle` | degrees | Pie/donut slice start angle |
| `racecount` | `n` | Race chart: number of top/bottom bars shown |
| `raceduration` | seconds | Race chart: animation duration |
| `racecaption` | `on\|off` | Race chart: show/hide caption |
| `raceseriesorder` | `top\|bottom` | Race chart ordering |
| `raceblank` | `auto\|zero\|last` | Race chart blank-cell handling |
| `racecumulate` | `on\|off` | Race chart cumulative values |
| `racedecimals` | `n` | Race chart decimal precision |
| `boxoutliers` | `on\|off` | Box plot: show outliers |
| `boxinnerpoints` | `on\|off` | Box plot: show inner points |
| `boxmeanliner` | `on\|off` | Box plot: show mean liner |
| `boxmeanmarker` | `on\|off` | Box plot: show mean marker |
| `boxoutliercolor` | `r,g,b` | Box plot: outlier color |
| `boxmeancolor` | `r,g,b` | Box plot: mean color |
| `boxwhiskercolor` | `r,g,b` | Box plot: whisker color |
| `boxmediancolor` | `r,g,b` | Box plot: median color |
| `boxgroupheaders` | `on\|off` | Box plot: grouped/ungrouped headers |

```
chart series SalesChart color 255,0,0 0
chart series SalesChart trendline linear
chart series SalesChart marker on 1
```

---

#### `chart datalabel <chart> <property> <value>`

Customizes data labels shown on the chart.

| Property | Value | Description |
|----------|-------|-------------|
| `component` | `0`–`10` | Which parts to show: `0`=none, `1`=value, `2`=percentage, `3`=category, `4`=series name, `5`=val+%, `6`=val+cat, `7`=cat+%, `8`=series+val, `9`=series+%, `10`=all |
| `position` | `0`–`5` | Label placement: `0`=auto, `1`=center, `2`=inside-end, `3`=outside-end, `4`=best-fit, `5`=above |
| `style` | `key=value ...` | Font styling. Keys: `font_size`, `is_bold`, `is_italic`, `is_default_color`, `color.red/green/blue` (0–255) |
| `total` | `on\|off` | Show total labels (supported chart types only) |
| `totalstyle` | `key=value ...` | Style for total labels (same keys as `style`) |

```
chart datalabel SalesChart component 1
chart datalabel SalesChart position 3
chart datalabel SalesChart style font_size=12 is_bold=true
```

---

#### `chart axis <chart> <property> <value>`

Customizes chart axes.

| Property | Value | Description |
|----------|-------|-------------|
| `htitle` | text | Horizontal (category) axis title |
| `vtitle` | text | Vertical (value) axis title |
| `htitlestyle` | `key=value ...` | Horizontal axis title font style |
| `hlabelstyle` | `key=value ...` | Horizontal axis label font style. Keys: `font_size`, `is_italic`, `is_bold`, `is_default_color`, `color.red/green/blue` |
| `hreverse` | `on\|off` | Reverse horizontal axis direction |
| `vreverse` | `on\|off` | Toggle Y-axis logarithmic scale (base 10 when on) |
| `multipleaxes` | `on\|off` | Enable/disable multiple vertical axes |
| `slant` | `0`–`3` | Axis label slant: `0`=none, `1`=45°, `2`=90°, `3`=auto |
| `stagger` | `0`–`2` | Stagger label rows (0=none) |
| `binning` | integer > 0 | Histogram bin width |
| `vmin` | number | Vertical axis minimum value |
| `vmax` | number | Vertical axis maximum value |
| `vlogbase` | integer | Log scale base for Y-axis (e.g. `2`, `8`, `10`) |
| `vlabelenabled` | `on\|off` | Enable/disable Y-axis labels |

```
chart axis SalesChart htitle "Month"
chart axis SalesChart vtitle "Revenue ($)"
chart axis SalesChart vmin 0
chart axis SalesChart slant 1
```

---

#### `chart gridline <chart> <x|y> <property> <value>`

Customizes gridlines. `x` targets horizontal (category) gridlines; `y` targets vertical (value) gridlines.

| Property | Value | Description |
|----------|-------|-------------|
| `major` | `on\|off` | Show/hide major gridlines |
| `minor` | `on\|off` | Show/hide minor gridlines |
| `majortype` | `0`–`10` | Major gridline dash style |
| `minortype` | `0`–`10` | Minor gridline dash style |
| `majorcolor` | `default` or `r,g,b` | Major gridline color |
| `minorcolor` | `default` or `r,g,b` | Minor gridline color |
| `counttype` | `0\|1` | Gridline count mode: `0`=auto, `1`=custom |
| `count` | integer > 0 | Custom gridline count (when `counttype 1`) |

```
chart gridline SalesChart y major on
chart gridline SalesChart y majorcolor 200,200,200
chart gridline SalesChart x minor off
```

---

## 13. Formatting

Commands for styling cells — text, alignment, colors, borders, and number formats.

---

### Text Formatting

All text formatting commands follow the pattern: `format <property> <range> <value>`

| Command | Value | Description |
|---------|-------|-------------|
| `format bold <range> <true\|false>` | boolean | Bold text |
| `format italic <range> <true\|false>` | boolean | Italic text |
| `format underline <range> <true\|false>` | boolean | Single underline |
| `format doubleunderline <range> <true\|false>` | boolean | Double underline |
| `format strikethrough <range> <true\|false>` | boolean | Strikethrough |
| `format superscript <range> <true\|false>` | boolean | Superscript |
| `format subscript <range> <true\|false>` | boolean | Subscript |
| `format fontsize <range> <size>` | positive integer | Font size in points |

**Example:**
```
format bold A1:C1 true
format fontsize A1 14
format italic B2:B10 true
```

---

### Font Color

#### `format fontcolor <range> <r> <g> <b>`

Sets the font color using RGB values (each value 0–255).

```
format fontcolor A1 255 0 0
```

#### `format fontcolor <range> --auto`

Resets the font color to the automatic (default) color.

```
format fontcolor A1 --auto
```

---

### Alignment & Layout

#### `format halign <range> <type>`

Sets the horizontal alignment of cell content.

| Value | Description |
|-------|-------------|
| `general` | Auto-detect (text left, numbers right) |
| `left` | Align left |
| `center` | Center horizontally |
| `right` | Align right |
| `fill` | Repeat content to fill the cell width |
| `justify` | Justify text (distribute words evenly) |
| `centeracross` | Center across selected cells |
| `distributed` | Distribute content evenly |

```
format halign A1:D1 center
```

---

#### `format valign <range> <type>`

Sets the vertical alignment.

| Value | Description |
|-------|-------------|
| `top` | Align to top of cell |
| `center` | Center vertically |
| `bottom` | Align to bottom of cell |
| `justify` | Justify vertically |
| `distributed` | Distribute evenly top to bottom |

```
format valign A1:D10 center
```

---

#### `format textwrap <range> <mode>`

Controls how text wraps within a cell.

| Value | Description |
|-------|-------------|
| `overflow` | Text spills over into adjacent empty cells |
| `clip` | Text is clipped at the cell boundary |
| `wrap` | Text wraps to a new line within the cell (increases row height) |
| `shrink` | Text is shrunk to fit within the cell |

```
format textwrap A1:C10 wrap
```

---

#### `format rotate <range> <angle>`

Rotates text within a cell. Angle ranges from `-90` (straight down) to `90` (straight up).

```
format rotate A1 45
format rotate B2 -90
```

---

#### `format indent <range> <increase|decrease>`

Adjusts the indentation level of cell content.

| Value | Description |
|-------|-------------|
| `increase` | Add one indent level |
| `decrease` | Remove one indent level |

```
format indent A2:A10 increase
```

---

### Colors & Borders

#### `format fillcolor <range> <r> <g> <b>`

Sets the background/fill color of cells using RGB values (each 0–255).

```
format fillcolor A1:D1 0 120 215
```

#### `format fillcolor <range> --none`

Removes any background fill color (makes the cell transparent).

```
format fillcolor A1:D1 --none
```

---

#### `format border <range> <type> <style> [r g b]`

Sets borders on the specified range. If no color is provided, black is used by default.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | Target range |
| `type` | border type | Yes | Which borders to affect (see below) |
| `style` | border style | Yes | Line style (see below) |
| `r g b` | 3 integers 0–255 | No | Border color in RGB |

#### Border Types

| Type | Borders Affected |
|------|-----------------|
| `all` | All four sides of every cell |
| `outer` | Only the outer perimeter of the entire range |
| `inner` | Only the inner borders between cells in the range |
| `left` | Left edge only |
| `right` | Right edge only |
| `top` | Top edge only |
| `bottom` | Bottom edge only |
| `horizontal` | Horizontal inner borders |
| `vertical` | Vertical inner borders |
| `diagonal` | Diagonal lines within each cell |

#### Border Styles

`none`, `thin`, `medium`, `dashed`, `dotted`, `thick`, `double`, `hair`, `mediumdashed`, `dashdot`, `mediumdashdot`, `dashdotdot`, `mediumdashdotdot`, `slantdashdot`

**Example:**
```
format border A1:D10 outer thin
format border A1:D10 inner dashed 200 200 200
format border A1:D10 all none
```

---

### Number Formatting

#### `format numformat <range> <type> [shortcut|pattern|--flags]`

Applies a number format to the specified range. You can specify a shortcut number, a custom pattern string, or flags to build a format.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | Target range |
| `type` | format type | Yes | One of: `general`, `number`, `currency`, `accounting`, `date`, `time`, `duration`, `percentage`, `scientific`, `fraction`, `text`, `custom` |
| `shortcut` | integer | No | Pre-defined shortcut number for that type |
| `pattern` | string | No | A custom format pattern string |
| `--flags` | various | No | Fine-grained control flags (see below) |

#### Number Format Shortcuts

| Type | Shortcut | Pattern Applied |
|------|----------|-----------------|
| number | `1` | `#,##0` |
| number | `2` | `#,##0.00` |
| number | `3` | `#0` |
| number | `4` | `#0.00` |
| date | `1` | `dddd, d mmmm, yyyy` |
| date | `2` | `d mmmm yyyy` |
| date | `3` | `dd-mmm-yyyy` |
| date | `4` | `dd/mm/yy` |
| time | `1` | `h:mm:ss` |
| time | `2` | `h:mm:ss AM/PM` |
| duration | `1` | `[hh]:mm:ss` |
| duration | `2` | `[hh]:mm` |
| duration | `3` | `[hh]` |
| duration | `4` | `[mm]` |
| duration | `5` | `[ss]` |
| percentage | `1` | `0%` |
| percentage | `2` | `0.00%` |
| scientific | `1` | `0.00E+00` |
| scientific | `2` | `0.0E+00` |
| fraction | `1` | `# ?/?` |
| fraction | `2` | `# ??/??` |

#### Number Format Flags

| Flag | Description |
|------|-------------|
| `--decimals N` | Number of decimal places to display |
| `--noseparator` | Disable the thousands separator |
| `--leading-zeros N` | Pad with N leading zeros |
| `--negative STYLE` | How to display negative numbers: `minus`, `red`, `red-minus`, `parens`, `red-parens` |
| `--currency KEY` | Currency locale code for the symbol (e.g., `en-US`, `en-IN`) |
| `--prefix TEXT` | Text to prepend before the value |
| `--suffix TEXT` | Text to append after the value |
| `--digits N` | Denominator digit count (for fraction type) |
| `--date PATTERN` | Date pattern string (for custom type) |
| `--time PATTERN` | Time pattern string (for custom type) |

#### Supported Currency Codes

| Code | Symbol | Currency |
|------|--------|----------|
| `en-US` | $ | US Dollar |
| `en-GB` | £ | British Pound |
| `en-IN` | ₹ | Indian Rupee |
| `en-CA` | C$ | Canadian Dollar |
| `en-AU` | A$ | Australian Dollar |
| `de-DE` | € | Euro (Germany) |
| `fr-FR` | € | Euro (France) |
| `ja-JP` | ¥ | Japanese Yen |
| `zh-CN` | ¥ | Chinese Yuan |
| `ko-KR` | ₩ | Korean Won |
| `pt-BR` | R$ | Brazilian Real |
| `es-MX` | MX$ | Mexican Peso |
| `ru-RU` | ₽ | Russian Ruble |
| `ar-SA` | ﷼ | Saudi Riyal |
| `en-ZA` | R | South African Rand |

**Example:**
```
format numformat A1:A20 number 2
format numformat B1:B20 currency --currency en-IN --decimals 2
format numformat C1 date 3
format numformat D1 number --noseparator --decimals 0 --negative red
```

---

#### `format numformat --list-custom`

Lists all saved custom number format patterns in the workbook.

```
format numformat --list-custom
```

---

#### `format numformat --list-currency`

Lists all supported currency locale codes and their symbols.

```
format numformat --list-currency
```

---

#### `format decimal <range> <increase|decrease>`

Adds or removes one decimal place from the existing number format on the specified range.

```
format decimal A1:A10 increase
format decimal B1:B10 decrease
```

---

#### `format numpreview <cellRef|range> <type> [pattern]`

**Non-destructive preview.** Shows what a given number format would look like on the specified cell without applying any changes.

```
format numpreview A1 currency
format numpreview A1 date 3
```

---

#### `format numinfo <cellRef>`

Displays the current number format applied to a cell (type, pattern, and flags).

```
format numinfo A1
```

---

#### `format nummanage`

Lists all built-in number format types, their shortcut numbers, and the patterns they produce.

```
format nummanage
```

---

### Default Cell Format

#### `format default <range> [--flags...]`

Sets the default cell formatting for a range — applied to cells that have no other explicit formatting.

| Flag | Description |
|------|-------------|
| `--font-name NAME` | Font name (e.g., `Arial`, `Calibri`, `Times New Roman`) |
| `--font-size N` | Font size in points |
| `--bold true\|false` | Bold |
| `--italic true\|false` | Italic |
| `--underline true\|false` | Underline |
| `--font-color R G B` | Font color (RGB 0–255) |
| `--fill-color R G B` | Background fill color (RGB 0–255) |
| `--halign TYPE` | Horizontal alignment: `left`, `center`, `right`, `justify` |
| `--valign TYPE` | Vertical alignment: `top`, `center`, `bottom` |
| `--wrap true\|false` | Text wrapping |

**Example:**
```
format default A1:Z100 --font-name Calibri --font-size 11 --halign left
format default A1:D1 --bold true --fill-color 0 120 215 --font-color 255 255 255
```

---

## 14. Conditional Formatting

Commands for defining rules that automatically format cells based on their values or formulas. The main command is `cf` (alias: `conditional`).

### Color Notation

Colors can be specified in any of these formats for any flag that accepts a color:

| Format | Example |
|--------|---------|
| Named | `red`, `green`, `blue`, `yellow`, `orange`, `white`, `black`, `gray`, `purple`, `cyan`, `magenta`, `pink`, `brown`, `lime`, `navy`, `teal`, `maroon`, `olive` |
| Hex | `"#0070C0"` or `0070C0` |
| RGB | `0,112,192` |
| Theme | `theme:4` or `theme:4,0.5` (index, optional tint) |

> Theme colors are **not supported** in `cf iconset` — use RGB, hex, or named colors there.

---

### Insert vs Edit

All four rule types (`classic`, `colorscale`, `databar`, `iconset`) share the same insert/edit pattern:

```
# Insert: provide --range
cf classic --range A1:C10 --when ">100" --bold --fill red

# Edit by list index (from cf list):
cf classic 1 --fill blue

# Edit by rule ID:
cf classic --rule-id rule-abc --fill blue
```

Use `cf list` to get the `#index` for editing and deleting.

---

### Rule Creation & Editing

#### `cf classic --range <A1:C5> [--when "expr"] [style flags]`
#### `cf classic <#index|--rule-id id> [flags]`

Creates (or edits) a **classic** conditional formatting rule.

**`--when` condition shortcuts:**

| Expression | Meaning |
|-----------|---------|
| `">100"` `">=100"` `"<100"` `"<=100"` `"=100"` `"!=100"` | Number comparison |
| `"between 10 and 20"` / `"not between 10 and 20"` | Range check |
| `"contains 'text'"` `"not contains 'x'"` `"begins with 'Q'"` `"ends with '.csv'"` | Text match |
| `"is duplicate"` `"is unique"` `"is blank"` `"is not blank"` `"is error"` `"is not error"` | Cell state |
| `"above average"` `"below average"` | Statistical |
| `"top 10"` `"bottom 5"` | Top/bottom N |
| `"today"` `"yesterday"` `"last 7 days"` `"this week"` etc. | Date relative |

**Style shorthand flags:**

| Flag | Effect |
|------|--------|
| `--bold` | Bold font |
| `--italic` | Italic font |
| `--bold-italic` | Bold and italic |
| `--underline [single\|double\|...]` | Underline (default: single) |
| `--strike` | Strikethrough |
| `--font-color <color>` | Font color |
| `--fill <color>` | Fill/background color |
| `--border-bottom <line_style> [color]` | Bottom border (also `--border-top`, `--border-left`, `--border-right`) |
| `--stop-if-true` | Stop evaluating lower-priority rules on match |
| `--dry-run` | Show resolved payload without applying |

**Raw condition flags** (for advanced use):

| Flag | Values |
|------|--------|
| `--condition.criteria_type` | `number(0)`, `percent(1)`, `percentile(2)`, `formula(3)`, `minimum_value/min(4)`, `maximum_value/max(5)`, `number_comparison(6)`, `date(7)`, `text(8)`, `cell_containing(9)`, `average(10)`, `standard_deviation(11)`, `automatic(12)`, `top_bottom_values(13)`, `none(14)` |
| `--condition.sub_criteria_type` | Depends on criteria_type — e.g. `eq(0)`, `neq(1)`, `between(2)`, `gt(4)`, `lt(5)`, `gte(6)`, `lte(7)` for number_comparison |
| `--condition.value` | Threshold value (alias: `.lhs`) |
| `--condition.value2` | Second threshold for `between` (alias: `.rhs`) |

**Raw style flags** (for advanced use):

| Flag | Values |
|------|--------|
| `--style.font.font_style` | `regular(0)`, `italic(1)`, `bold(2)`, `bold_italic(3)`, `automatic(4)` |
| `--style.font.underline_type` | `none(0)`, `single(1)`, `double(2)`, `single_accounting(3)`, `double_accounting(4)` |
| `--style.font.strike_type` | `off(0)`, `on(1)`, `automatic(2)` |
| `--style.font.color` | Color value |
| `--style.fill.color` | Color value |
| `--style.borders[N].border_type` | `left(0)`, `right(1)`, `top(2)`, `bottom(3)` |
| `--style.borders[N].line_style` | `none(0)`, `dash_dot(1)`, `dashed(3)`, `dotted(4)`, `double(5)`, `hairline(6)`, `medium(7)`, `thick(11)`, `thin(12)`, etc. |
| `--style.borders[N].color` | Color value |

> **Known quirk:** `strike_type` is inverted: `off=0`, `on=1`, `automatic=2`.  
> **Known quirk:** `border_line_style` has no value 0 — valid range is 1–14.  
> **Known quirk:** `sub_criteria_type` for `date(7)` has reserved gaps 10–17 (engine skips from `next_month(9)` to `next_7_days(18)`).

```
cf classic --range A1:C10 --when ">100" --bold --fill red
cf classic --range A1:A50 --when "is duplicate" --fill orange
cf classic --range A1:A50 --when "top 10" --fill green
cf classic 1 --fill blue
cf classic --rule-id rule-abc --fill blue
```

---

#### `cf colorscale --range <A1:C5> [--min <color>] [--mid <color>] [--max <color>]`
#### `cf colorscale <#index|--rule-id id> [flags]`

Creates (or edits) a **color scale** rule — applies a gradient of colors across a range based on cell values.

| Flag | Description |
|------|-------------|
| `--min <color>` | Color at the minimum value (criteria_type = min) |
| `--mid <color>` | Color at the midpoint (criteria_type = percentile, value = 50) |
| `--max <color>` | Color at the maximum value (criteria_type = max) |
| `--min.criteria_type`, `--min.value`, `--min.color` | Extended min-stop control |
| `--mid.criteria_type`, `--mid.value`, `--mid.color` | Extended mid-stop control |
| `--max.criteria_type`, `--max.value`, `--max.color` | Extended max-stop control |
| `--auto-text-color` | Auto-adjust text color for readability |
| `--hide-values` | Hide cell values (show color only) |
| `--stop-if-true` | Stop evaluating lower-priority rules on match |
| `--dry-run` | Preview without applying |

Stop `criteria_type` values: `number(0)`, `percent(1)`, `percentile(2)`, `formula(3)`, `min(4)`, `max(5)`, `automatic(12)`

```
cf colorscale --range A1:A20 --min red --max green
cf colorscale --range A1:A20 --min red --mid yellow --max green
cf colorscale 2 --max.color blue
```

---

#### `cf databar --range <A1:C5> [--positive <color>] [--negative <color>] [flags]`
#### `cf databar <#index|--rule-id id> [flags]`

Creates (or edits) a **data bar** rule — fills cells with a proportional bar showing relative value.

| Flag | Values | Description |
|------|--------|-------------|
| `--positive <color>` | color | Positive bar fill color |
| `--negative <color>` | color | Negative bar fill color |
| `--positive-border <color>` | color | Positive bar border color |
| `--negative-border <color>` | color | Negative bar border color |
| `--axis-color <color>` | color | Axis line color |
| `--direction` | `left_to_right(0)`, `right_to_left(1)`, `context(2)` | Bar fill direction |
| `--axis` | `automatic(0)`, `middle(1)`, `none(2)` | Axis position for negative values |
| `--fill-type` | `solid(0)`, `gradient(1)` | Bar fill style |
| `--bar-border` | `none/off(0)`, `with_border/on(1)` | Bar border |
| `--min.criteria_type`, `--min.value` | — | Minimum threshold control |
| `--max.criteria_type`, `--max.value` | — | Maximum threshold control |
| `--hide-values` | — | Hide cell values |
| `--stop-if-true` | — | Stop on match |
| `--dry-run` | — | Preview without applying |

```
cf databar --range B1:B20 --positive "#0070C0" --negative red
cf databar --range B1:B20 --fill-type gradient
cf databar 3 --direction right_to_left
```

---

#### `cf iconset --range <A1:C5> --set <icon_set_type> [flags]`
#### `cf iconset <#index|--rule-id id> [flags]`

Creates (or edits) an **icon set** rule — places icons in cells based on value thresholds.

| Flag | Description |
|------|-------------|
| `--set <type>` | **Required on insert.** Icon set type name or number (0–23) |
| `--reverse-icons` | Reverse the icon order |
| `--default-icon-size` | Use default icon sizes |
| `--hide-values` | Hide cell values (show icons only) |
| `--stop-if-true` | Stop on match |
| `--dry-run` | Preview without applying |

**`--set` values:**

| Value | Name | Value | Name |
|-------|------|-------|------|
| `0` | `two_thumbs` | `12` | `three_smiley` |
| `1` | `two_heart` | `13` | `three_stars` |
| `2` | `two_tick_wrong` | `14` | `four_arrows` |
| `3` | `three_arrows` | `15` | `four_arrows_gray` |
| `4` | `three_arrows_gray` | `16` | `four_black_to_red` |
| `5` | `three_flags` | `17` | `four_traffic_lights` |
| `6` | `three_traffic_lights_1` | `18` | `five_arrows` |
| `7` | `three_traffic_lights_2` | `19` | `five_arrows_gray` |
| `8` | `three_signs` | `20` | `five_quaters` |
| `9` | `three_triangles` | `21` | `five_smiley` |
| `10` | `three_symbols` | `22` | `five_circles` |
| `11` | `three_heart` | `23` | `five_clouds` |

```
cf iconset --range C1:C20 --set three_arrows
cf iconset --range C1:C20 --set 6
cf iconset 4 --set three_traffic_lights_1
```

---

### Rule Management

#### `cf list [--scope workbook|sheet|range] [--sheet <id>] [--range <A1:C5>]`

Lists all conditional formatting rules with a numbered `#index`. Use this index in edit, delete, and move commands. Alias: `cf manage`.

| Flag | Description |
|------|-------------|
| `--scope workbook` | All rules in the workbook |
| `--scope sheet` | Rules in a specific sheet (default scope) |
| `--scope range` | Rules covering a specific range (`--range` required) |

Output columns: `#`, `RANGE`, `TYPE`, `SUMMARY`, `ID`

```
cf list
cf list --scope sheet --sheet Sheet1
cf list --scope range --range A1:D20
```

---

#### `cf delete <#index|rule-id|--target-range A1:C5|--all> [--sheet <id>] [--active-cell <A1>]`

Deletes conditional formatting rule(s).

| Form | Description |
|------|-------------|
| `cf delete 2` | Delete rule `#2` from the last `cf list` |
| `cf delete rule-abc` | Delete by rule ID |
| `cf delete --target-range A1:C10` | Delete all rules touching that range |
| `cf delete --all` | Delete all rules on the sheet |

```
cf delete 2
cf delete rule-abc
cf delete --target-range A1:C10
cf delete --all
```

---

#### `cf move <#index|rule-id> <position flags> [--sheet <id>] [--active-cell <A1>] [--range <A1:C5>]`

Reorders a conditional formatting rule (changes its evaluation priority).

| Position Flag | Description |
|---------------|-------------|
| `--up [n]` | Move up `n` positions (default: 1) |
| `--down [n]` | Move down `n` positions (default: 1) |
| `--top` | Move to highest priority |
| `--bottom` | Move to lowest priority |
| `--after <#index\|rule-id>` | Place immediately after a specific rule |

```
cf move 1 --down
cf move 3 --top
cf move rule-abc --after rule-def
```

---

## 15. Data Validation

Commands for restricting what values can be entered into a range of cells. The main command is `dv` (alias: `data-validation`).

---

### `dv readrange <range>`

**Read-only preview.** Checks what would happen if you applied a data validation rule to a range, without making any changes. Returns one of the actions below.

| Action | Meaning |
|--------|---------|
| `CREATE` | No existing rule — safe to create |
| `EDIT` | Existing rule with identical range — would be replaced |
| `EXTEND_RANGE` | Range partially overlaps an existing rule; engine would expand it |
| `EXTEND_DATA_VALIDATION` | Multiple overlapping existing rules; all would be extended |
| `COLLISION` | Range conflicts with a different rule in a way that requires attention |

```
dv readrange A1:B10
```

---

### `dv create <range> <criteria-type> [sub-criteria] [flags]`

Creates a data validation rule on a range of cells. By default, if the range overlaps an existing rule, the engine resolves the conflict automatically (splits or overwrites affected cells).

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The cells to apply the rule to |
| `criteria-type` | string | Yes | The type of validation (see Criteria Types below) |
| `sub-criteria` | string | No | The condition operator (see Sub-Criteria below) |
| `[flags]` | various | No | Additional configuration flags (see Flags below) |

---

### `dv edit <range> [flags]`

Edits an existing data validation rule that applies to the specified range. Only the flags you supply are updated; all others remain unchanged.

| Flag | Description |
|------|-------------|
| `--criteria <type>` | Change the criteria type (same literals as `dv create`) |
| `--sub-criteria <type>` | Change the sub-criteria/operator (same literals as `dv create`) |
| `--val1 <value>` | Update primary value |
| `--val2 <value>` | Update secondary value |
| `--delimiter <sep>` | Update list delimiter |
| `--show-list <true\|false>` | Update dropdown visibility |
| `--sort-list <true\|false>` | Update list sort |
| `--ignore-blanks <true\|false>` | Update blank handling |
| `--help-title <text>` | Update help popup title |
| `--help-msg <text>` | Update help popup message |
| `--hide-help` | Disable help popup |
| `--error-title <text>` | Update error alert title |
| `--error-msg <text>` | Update error alert message |
| `--error-style stop\|warning\|info` | Update error severity |
| `--no-error-validation` | Disable error alert |
| `--on-collision replace\|abort` | Collision behaviour |

```
dv edit A1:A20 --val1 5 --val2 50 --error-style warning
dv edit B1:B50 --criteria list --val1 "Red\nGreen\nBlue"
```

---

### `dv manage`

Lists all data validation rules in the workbook.

```
dv manage
dv manage --sheet Sheet2
dv manage --range A1:D50
```

| Flag | Description |
|------|-------------|
| `--sheet <name\|id>` | Filter to rules on a specific sheet |
| `--range <A1:C5>` | Filter to rules that apply to a range |

---

### `dv delete <range>`

Clears the data validation rule applied to the specified range. Aliases: `dv remove`, `dv clear`.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `range` | range reference | Yes | The range whose validation rule should be removed |
| `--sheet <name\|id>` | string | No | Target a specific sheet by name or ID |

```
dv delete A1:B10
dv delete A1:B10 --sheet Sheet2
```

---

### Criteria Types

| Alias | Alt. Names | Description |
|-------|-----------|-------------|
| `whole-number` | `integer` | Validates that the input is a whole number |
| `decimal` | `float`, `number` | Validates that the input is a decimal number |
| `list` | — | Input must be one of a list of allowed values |
| `datetime` | `date` | Validates date or date-time values |
| `text-length` | `length` | Validates the length of text input |
| `custom` | `formula` | Uses a custom formula to validate (formula must return TRUE/FALSE) |
| `text` | — | Validates based on text content |
| `cell-range` | `range` | Allowed values are drawn from a cell range |
| `any-value` | `any`, `none` | No restriction — removes any existing validation |

---

### Sub-Criteria (Condition Operators)

Sub-criteria define the comparison condition that the input must satisfy.

| Alias | Description |
|-------|-------------|
| `between` | Value is between `val1` and `val2` (inclusive) |
| `notbetween` | Value is NOT between `val1` and `val2` |
| `equal` (`eq`) | Value equals `val1` |
| `notequal` (`ne`) | Value does not equal `val1` |
| `gt` | Value is greater than `val1` |
| `lt` | Value is less than `val1` |
| `gte` | Value is greater than or equal to `val1` |
| `lte` | Value is less than or equal to `val1` |
| `contains` | Text contains `val1` |
| `notcontains` | Text does not contain `val1` |
| `beginswith` | Text begins with `val1` |
| `endswith` | Text ends with `val1` |
| `before` | Date is before `val1` |
| `onorbefore` | Date is on or before `val1` |
| `after` | Date is after `val1` |
| `onorafter` | Date is on or after `val1` |
| `on` | Date equals `val1` |
| `noton` | Date does not equal `val1` |
| `yesterday` | Date is yesterday |
| `today` | Date is today |
| `tomorrow` | Date is tomorrow |
| `last7days` | Date is within the last 7 days |
| `next7days` | Date is within the next 7 days |
| `lastweek` / `thisweek` / `nextweek` | Week-relative date ranges |
| `lastmonth` / `thismonth` / `nextmonth` | Month-relative date ranges |
| `lastyear` / `thisyear` / `nextyear` | Year-relative date ranges |
| `isvaliddatetime` | Input is any valid date/time |

---

### Flags

| Flag | Description |
|------|-------------|
| `--val1 <value>` | Primary comparison value (lower bound, exact value, or formula) |
| `--val2 <value>` | Secondary comparison value (upper bound, used with `between` / `notbetween`) |
| `--delimiter <sep>` | Delimiter used to separate list values (default: newline `\n`) |
| `--show-list <true\|false>` | Show a dropdown list to the user (default: `true`; only applies to `list` type) |
| `--sort-list <true\|false>` | Sort list values alphabetically (default: `false`) |
| `--ignore-blanks <true\|false>` | Skip validation for blank cells (default: `true`) |
| `--help-title <text>` | Title of the input help popup shown when the cell is selected |
| `--help-msg <text>` | Body text of the input help popup |
| `--hide-help` | Disable the input help popup entirely |
| `--error-title <text>` | Title of the error alert shown when invalid input is entered |
| `--error-msg <text>` | Body text of the error alert |
| `--error-style <style>` | Error alert severity: `stop` (default), `warning`, or `info` (see below) |
| `--no-error-validation` | Disable the error alert entirely (invalid input is silently accepted) |
| `--on-collision <mode>` | Conflict resolution: `replace` (default) or `abort` — see Collision Handling below |
| `--force` | Alias for `--on-collision replace` (the default) |

---

### Error Styles

| Style | Numeric | Behaviour |
|-------|---------|-----------|
| `stop` | `0` | **Hard stop** — the user cannot proceed until a valid value is entered |
| `warning` | `1` | **Warning** — shows a prompt but allows the user to override and enter the invalid value |
| `info` | `2` | **Informational** — shows a message but always proceeds regardless |

---

### Collision Handling (`--on-collision`)

When a new rule's range overlaps an existing rule, the `--on-collision` flag controls what happens:

| Mode | Alias | Behaviour |
|------|-------|-----------|
| `replace` | `--force` | **Default.** Apply the rule anyway; the engine automatically resolves the overlap by splitting or overwriting affected cells. |
| `abort` | — | Run a dry-run preview first and **refuse** to apply the rule if any overlap is detected. Prints the detected action instead. |

---

### Examples

```
# Preview only — no changes made
dv readrange A1:B10

# Whole number between 1 and 100 with a custom error message
dv create A1:A20 whole-number between --val1 1 --val2 100 \
  --error-title "Invalid Input" --error-msg "Please enter a number between 1 and 100"

# Create list validation (dropdown) — refuse if an existing rule would be affected
dv create A1:A20 list --val1 "Yes,No" --delimiter , --on-collision abort

# Dropdown list from newline-separated values
dv create B1:B50 list --val1 "Apple\nBanana\nCherry" --show-list true

# Date must be after 2024-01-01
dv create C1:C10 datetime after --val1 2024-01-01

# Custom formula validation
dv create D1:D10 custom --val1 =AND(D1>0, D1<1000)

# Edit — update just the range bounds and error style
dv edit A1:A20 --val1 5 --val2 50 --error-style warning

# List all rules in the workbook
dv manage

# List rules for Sheet2 only
dv manage --sheet Sheet2
```

---

## 16. Themes

Commands for applying built-in or custom color and font themes to the entire workbook. The main command is `theme`.

---

### `theme list`

Lists all available themes with their names and type IDs.

```
theme list
```

---

### `theme apply <name|number>`

Applies a built-in theme to the current workbook by name or by its numeric ID.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name` | string | Yes (one of) | Theme name (see table below) |
| `number` | integer (1–21) | Yes (one of) | Theme number |

#### Built-in Themes

| ID | Name |
|----|------|
| `1` | `zsheet` |
| `2` | `solid` |
| `3` | `attractive` |
| `4` | `onam` |
| `5` | `flat` |
| `6` | `retro` |
| `7` | `army` |
| `8` | `vivid` |
| `9` | `raksha-bandhan` |
| `10` | `tree` |
| `11` | `spring` |
| `12` | `christmas` |
| `13` | `playful` |
| `14` | `ocean-beach` |
| `15` | `diverging` |
| `16` | `sheer` |
| `17` | `architecture` |
| `18` | `executive` |
| `19` | `essential` |
| `20` | `office` |
| `21` | `legacy` |

```
theme apply vivid
theme apply 7
theme apply office
```

---

### `theme apply custom [color flags] [--font <name>]`

Applies a fully custom theme by specifying individual accent, background, and text colors. At least one color flag is required.

Each color flag takes three integers (RGB, 0–255):

| Flag | Description |
|------|-------------|
| `--bg <R G B>` | Background color |
| `--text <R G B>` | Text color |
| `--light <R G B>` | Light variant color |
| `--dark <R G B>` | Dark variant color |
| `--accent1 <R G B>` | Accent color 1 |
| `--accent2 <R G B>` | Accent color 2 |
| `--accent3 <R G B>` | Accent color 3 |
| `--accent4 <R G B>` | Accent color 4 |
| `--accent5 <R G B>` | Accent color 5 |
| `--accent6 <R G B>` | Accent color 6 |
| `--hyperlink <R G B>` | Hyperlink color |
| `--font <name>` | Font family (e.g. `Tahoma`, `Arial`) |

```
theme apply custom --bg 255 255 255 --text 0 0 0 --accent1 126 87 201 --font Tahoma
theme apply custom --accent1 0 120 215 --accent2 255 140 0
```

---

## 17. Session Commands

Commands for getting help and managing the CLI session.

---

### `help`

Displays a general help overview listing all available command categories.

```
help
```

---

### `help <topic>`

Displays help for a specific command category.

| Topic | Description |
|-------|-------------|
| `file` | File operation commands |
| `worksheet` | Worksheet management commands |
| `cell` | Cell operation commands |
| `checkbox` | Checkbox commands |
| `row` | Row operation commands |
| `editing` | Copy, move, merge, clear commands |
| `find` | Find, replace, sort, and filter commands |
| `view` | Freeze panes and named ranges |
| `table` | Table operation commands |
| `pivot` | Pivot table commands |
| `chart` | Chart commands |
| `format` | Formatting commands |
| `cf` | Conditional formatting commands |
| `dv` | Data validation commands |
| `theme` | Theme commands |

```
help cell
help pivot
help format
```

---

### `help --all`

Displays the complete command reference for all commands.

```
help --all
```

---

### `exit` / `quit`

Exits the CLI. If there are unsaved changes in the open workbook, you will be prompted to save before exiting.

```
exit
quit
```

---

*Zoho Sheet CLI User Help Guide — All commands are case-insensitive. Boolean values accept `true`/`false`, `1`/`0`, `yes`/`no`, or `on`/`off`.*
