codeunit 70901 "Item Review Import"
{
    Access = Public;

    procedure ImportItemReviews(SourceName: Text; SourceStream: InStream; var ImportedCount: Integer; var RejectedCount: Integer; var FailedCount: Integer): Guid
    var
        ImportImpl: Codeunit "Item Review Import Impl.";
    begin
        exit(ImportImpl.ImportRows(SourceName, SourceStream, ImportedCount, RejectedCount, FailedCount));
    end;
}
