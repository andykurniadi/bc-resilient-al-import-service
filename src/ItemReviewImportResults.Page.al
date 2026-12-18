page 70900 "Item Review Import Results"
{
    Caption = 'Item Review Import Results';
    PageType = List;
    SourceTable = "Item Review Import Result";
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Results)
            {
                field("Batch ID"; Rec."Batch ID")
                {
                    ToolTip = 'Specifies the batch that contains this row.';
                }
                field("Line No."; Rec."Line No.")
                {
                    ToolTip = 'Specifies the row number in the source file.';
                }
                field("Source Name"; Rec."Source Name")
                {
                    ToolTip = 'Specifies the name of the source file.';
                }
                field("Item No."; Rec."Item No.")
                {
                    ToolTip = 'Specifies the item number provided in the source row.';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies the outcome of processing the row.';
                }
                field(Message; Rec.Message)
                {
                    ToolTip = 'Specifies details about the outcome.';
                }
            }
        }
    }
}
