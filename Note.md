# Business Central Development Notes

## Format and integration buffers

Business Central provides several buffers for handling structured data and
integration files. The following list is practical rather than exhaustive:

| Buffer or table | Purpose |
| --- | --- |
| CSV Buffer | Holds delimited text as rows and columns. |
| XML Buffer | Holds parsed XML nodes and their hierarchy. |
| JSON Buffer | Holds parsed JSON tokens, values, and paths. |
| Excel Buffer | Holds worksheet cells for reading or generating Excel workbooks. |
| Name/Value Buffer | Stores name/value pairs, including longer values. |
| Data Exch. | Stores an imported or exported file and its data-exchange definition details. |
| Data Exch. Field | Stores parsed field values for a data-exchange file. |

The Data Exch. tables belong to a configurable import/export framework; its
definition and mapping tables configure that framework rather than serve as
general-purpose buffers. A buffer is session-only scratch storage when used as
a temporary record.

## Codeunit design: public facade and internal implementation

The import service separates its caller-facing entry point from its internal
implementation:

- **Public facade:** [Item Review Import](src/ItemReviewImport.Codeunit.al)
  exposes `ImportItemReviews` and forwards the request to the implementation.
- **Internal implementation:**
  [Item Review Import Impl.](src/ItemReviewImportImpl.Codeunit.al) loads the CSV
  buffer, validates the header and rows, updates eligible items, records
  results, and returns a batch ID.
- **Caller:** The [Item List action](src/ItemReviewImportAction.PageExt.al)
  calls the public facade rather than the implementation directly.

The facade uses `Access = Public`, while the implementation uses
`Access = Internal`. Although the facade is currently a thin pass-through, it
establishes a stable boundary between callers and the import logic.

## TryFunction

The `[TryFunction]` attribute allows a procedure to catch errors when the
caller uses its Boolean result. The result is `true` when the procedure
completes without an error and `false` when an error occurs. The caller can
use `GetLastErrorText()` to inspect the error.

Try functions are useful when a failure can be handled without stopping the
entire operation. For example, an import can record a row-validation error
and continue with the next row.

### Limitations

- If the caller ignores the Boolean result, errors propagate normally.
- Database changes made inside a try function are not automatically rolled
  back when it fails. Avoid database writes inside try functions;
  on-premises servers also prevent them by default.
- A try function cannot declare its own return value.
