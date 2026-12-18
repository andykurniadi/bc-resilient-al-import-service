# Resilient AL Import Service

A Business Central AL extension that imports item review priorities and dates
from a CSV file. It updates existing items and records the outcome of each
processed row.

Microsoft Learn: [Exercise: Complete a resilient AL import service](https://learn.microsoft.com/en-gb/training/modules/extend-using-application-language/exercise).

## Requirements

- Visual Studio Code with the AL Language extension.
- A Business Central environment compatible with application version
  `29.2.59433.59544` and AL runtime `18.0`, as specified in
  [app.json](app.json).
- Permission to publish the extension and read and update items.

## Setup and usage

1. Open this project in Visual Studio Code and configure the AL launch settings
   for your Business Central sandbox.
2. Run **AL: Download Symbols**, then publish the extension with **F5**.
3. In Business Central, open **Items** and choose **Import item reviews**.
4. Select a CSV file. The action displays the imported, rejected, and failed
   counts, then opens the results for that batch.

The Item List also displays **Item Review Priority** and **Next Review Date**.

## CSV format

Use a comma-delimited UTF-8 file with these columns in order. Header names are
case-insensitive.

```csv
ItemNo,ReviewPriority,NextReviewDate
1900-S,High,2027-11-15
1906-S,Normal,2027-12-01
```

- **ItemNo**: an existing, unblocked item number. The current implementation
  truncates input longer than 20 characters, so verify item numbers carefully.
- **ReviewPriority**: `Low`, `Normal`, or `High`, case-insensitive.
- **NextReviewDate**: use `YYYY-MM-DD`; it must not be before the Business
  Central work date.

The importer reads the first three columns and does not reject extra columns.
[item-reviews-good.csv](sampledata/item-reviews-good.csv) contains the example
above; its items must exist and be unblocked, and its dates must still be valid
for the work date. [item-reviews.csv](sampledata/item-reviews.csv) contains
additional test data, including `BADITEM`.

## Results and error handling

Each import receives a batch ID. Results store the source name, line number,
item number, status, and message. Search for **Item Review Import Results** to
view the history.

- **Imported**: the item was updated.
- **Rejected**: the item number, priority, or date could not be parsed.
- **Failed**: the item was not found, was blocked, or had a date before the
  work date.

An invalid header stops the import. Parsing and target validation use AL
`TryFunction` methods so their errors can be recorded and processing can
continue. Unexpected errors outside those methods, including update or result
insertion errors, can still stop the import.

## Project structure

- [Item Review Import](src/ItemReviewImport.Codeunit.al): public import facade.
- [Item Review Import Impl.](src/ItemReviewImportImpl.Codeunit.al): CSV loading,
  validation, updates, and result recording.
- [Item Review Fields](src/ItemReviewFields.TableExt.al): item fields and date
  validation.
- [Item Review Import Action](src/ItemReviewImportAction.PageExt.al): Item List
  fields and import action.
- [Item Review Import Result](src/ItemReviewImportResult.Table.al) and
  [results page](src/ItemReviewImportResults.Page.al): batch history.
- [Note.md](Note.md): additional notes on AL buffers, design, and
  `TryFunction`.

## License

See the [MIT license](LICENSE).
