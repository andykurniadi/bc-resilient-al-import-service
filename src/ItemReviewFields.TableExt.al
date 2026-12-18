tableextension 70900 "Item Review Fields" extends Item
{
    fields
    {
        field(70900; "Item Review Priority"; Enum "Item Review Priority")
        {
            Caption = 'Item Review Priority';
            DataClassification = CustomerContent;
        }
        field(70901; "Next Review Date"; Date)
        {
            Caption = 'Next Review Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if ("Next Review Date" <> 0D) and ("Next Review Date" < WorkDate()) then
                    Error(DateBeforeWorkDateErr, WorkDate());
            end;
        }
    }

    var
        DateBeforeWorkDateErr: Label 'The next review date must be on or after the work date, %1.', Comment = '%1 = work date';
}
