codeunit 70900 "Item Review Import Impl."
{
    Access = Internal;

    procedure ImportRows(SourceName: Text; SourceStream: InStream; var ImportedCount: Integer; var RejectedCount: Integer; var FailedCount: Integer): Guid
    var
        TempCSVBuffer: Record "CSV Buffer" temporary;
        BatchId: Guid;
        LineNo: Integer;
    begin
        ImportedCount := 0;
        RejectedCount := 0;
        FailedCount := 0;
        BatchId := CreateGuid();

        TempCSVBuffer.LoadDataFromStream(SourceStream, ',');
        ValidateHeader(TempCSVBuffer);

        for LineNo := 2 to TempCSVBuffer.GetNumberOfLines() do
            ImportRow(
                BatchId,
                SourceName,
                LineNo,
                TempCSVBuffer.GetValue(LineNo, 1),
                TempCSVBuffer.GetValue(LineNo, 2),
                TempCSVBuffer.GetValue(LineNo, 3),
                ImportedCount,
                RejectedCount,
                FailedCount);

        exit(BatchId);
    end;

    local procedure ValidateHeader(var TempCSVBuffer: Record "CSV Buffer" temporary)
    var
        HeaderError: ErrorInfo;
    begin
        if (TempCSVBuffer.GetNumberOfLines() > 0) and
           (UpperCase(TempCSVBuffer.GetValue(1, 1)) = 'ITEMNO') and
           (UpperCase(TempCSVBuffer.GetValue(1, 2)) = 'REVIEWPRIORITY') and
           (UpperCase(TempCSVBuffer.GetValue(1, 3)) = 'NEXTREVIEWDATE')
        then
            exit;

        HeaderError.Title(InvalidHeaderTitleLbl);
        HeaderError.Message(InvalidHeaderMessageLbl);
        HeaderError.DetailedMessage(InvalidHeaderDetailLbl);
        Error(HeaderError);
    end;

    local procedure ImportRow(BatchId: Guid; SourceName: Text; LineNo: Integer; ItemNoText: Text; PriorityText: Text; ReviewDateText: Text; var ImportedCount: Integer; var RejectedCount: Integer; var FailedCount: Integer)
    var
        ItemNo: Code[20];
        ReviewPriority: Enum "Item Review Priority";
        ReviewDate: Date;
    begin
        ClearLastError();
        if not TryParseRow(LineNo, ItemNoText, PriorityText, ReviewDateText, ItemNo, ReviewPriority, ReviewDate) then begin
            RejectedCount += 1;
            InsertResult(BatchId, SourceName, LineNo, ItemNo, "Item Review Import Status"::Rejected, GetLastErrorText());
            exit;
        end;

        ClearLastError();
        if not TryValidateTarget(ItemNo, ReviewDate) then begin
            FailedCount += 1;
            InsertResult(BatchId, SourceName, LineNo, ItemNo, "Item Review Import Status"::Failed, GetLastErrorText());
            exit;
        end;

        ApplyItemUpdate(ItemNo, ReviewPriority, ReviewDate);
        ImportedCount += 1;
        InsertResult(BatchId, SourceName, LineNo, ItemNo, "Item Review Import Status"::Imported, ImportedMessageLbl);
    end;

    [TryFunction]
    local procedure TryParseRow(LineNo: Integer; ItemNoText: Text; PriorityText: Text; ReviewDateText: Text; var ItemNo: Code[20]; var ReviewPriority: Enum "Item Review Priority"; var ReviewDate: Date)
    begin
        ItemNo := CopyStr(ItemNoText.Trim(), 1, MaxStrLen(ItemNo));
        if ItemNo = '' then
            Error(MissingItemNoErr, LineNo);

        case UpperCase(PriorityText.Trim()) of
            'LOW':
                ReviewPriority := ReviewPriority::Low;
            'NORMAL':
                ReviewPriority := ReviewPriority::Normal;
            'HIGH':
                ReviewPriority := ReviewPriority::High;
            else
                Error(InvalidPriorityErr, LineNo, PriorityText);
        end;

        if not Evaluate(ReviewDate, ReviewDateText.Trim(), 9) then
            Error(InvalidDateErr, LineNo, ReviewDateText);
    end;

    [TryFunction]
    local procedure TryValidateTarget(ItemNo: Code[20]; ReviewDate: Date)
    var
        Item: Record Item;
    begin
        Item.Get(ItemNo);
        Item.TestField(Blocked, false);
        if ReviewDate < WorkDate() then
            Error(PastDateErr, ItemNo, ReviewDate, WorkDate());
    end;

    local procedure ApplyItemUpdate(ItemNo: Code[20]; ReviewPriority: Enum "Item Review Priority"; ReviewDate: Date)
    var
        Item: Record Item;
    begin
        Item.Get(ItemNo);
        Item.Validate("Item Review Priority", ReviewPriority);
        Item.Validate("Next Review Date", ReviewDate);
        Item.Modify(true);
    end;

    local procedure InsertResult(BatchId: Guid; SourceName: Text; LineNo: Integer; ItemNo: Code[20]; ImportStatus: Enum "Item Review Import Status"; ResultMessage: Text)
    var
        ImportResult: Record "Item Review Import Result";
    begin
        ImportResult.Init();
        ImportResult."Batch ID" := BatchId;
        ImportResult."Line No." := LineNo;
        ImportResult."Source Name" := CopyStr(SourceName, 1, MaxStrLen(ImportResult."Source Name"));
        ImportResult."Item No." := ItemNo;
        ImportResult.Status := ImportStatus;
        ImportResult.Message := CopyStr(ResultMessage, 1, MaxStrLen(ImportResult.Message));
        ImportResult.Insert();
    end;

    var
        InvalidHeaderTitleLbl: Label 'The import file has an invalid header.';
        InvalidHeaderMessageLbl: Label 'The file must contain the ItemNo, ReviewPriority, and NextReviewDate columns in that order.';
        InvalidHeaderDetailLbl: Label 'Use a comma-delimited UTF-8 file. The header names are case-insensitive.';
        MissingItemNoErr: Label 'Line %1 doesn''t contain an item number.';
        InvalidPriorityErr: Label 'Line %1 contains the unsupported review priority %2.';
        InvalidDateErr: Label 'Line %1 contains the invalid review date %2. Use YYYY-MM-DD format.';
        PastDateErr: Label 'Item %1 has review date %2, which is before the work date, %3.';
        ImportedMessageLbl: Label 'The item review fields were updated.';
}