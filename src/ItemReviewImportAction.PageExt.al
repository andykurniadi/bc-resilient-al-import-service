pageextension 70900 "Item Review Import Action" extends "Item List"
{
    layout
    {
        addlast(Control1)
        {
            field("Item Review Priority"; Rec."Item Review Priority")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the priority of the next item review.';
            }
            field("Next Review Date"; Rec."Next Review Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the date of the next item review.';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(ImportItemReviews)
            {
                ApplicationArea = All;
                Caption = 'Import item reviews';
                Image = Import;
                ToolTip = 'Import item review priorities and dates from a CSV file.';

                trigger OnAction()
                var
                    ImportResult: Record "Item Review Import Result";
                    ImportService: Codeunit "Item Review Import";
                    SourceStream: InStream;
                    FileName: Text;
                    BatchId: Guid;
                    ImportedCount: Integer;
                    RejectedCount: Integer;
                    FailedCount: Integer;
                begin
                    if not UploadIntoStream(SelectFileLbl, '', CsvFilterLbl, FileName, SourceStream) then
                        exit;

                    BatchId := ImportService.ImportItemReviews(FileName, SourceStream, ImportedCount, RejectedCount, FailedCount);
                    CurrPage.Update(false);
                    Message(ImportCompleteMsg, ImportedCount, RejectedCount, FailedCount);
                    ImportResult.SetRange("Batch ID", BatchId);
                    Page.Run(Page::"Item Review Import Results", ImportResult);
                end;
            }
        }
    }

    var
        SelectFileLbl: Label 'Select an item review file';
        CsvFilterLbl: Label 'CSV files (*.csv)|*.csv';
        ImportCompleteMsg: Label 'Imported: %1. Rejected: %2. Failed: %3.', Comment = '%1 = imported count, %2 = rejected count, %3 = failed count';
}
