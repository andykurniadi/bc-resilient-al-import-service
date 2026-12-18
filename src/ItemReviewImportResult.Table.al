table 70900 "Item Review Import Result"
{
    Caption = 'Item Review Import Result';
    DataClassification = CustomerContent;
    DrillDownPageId = "Item Review Import Results";

    fields
    {
        field(1; "Batch ID"; Guid)
        {
            Caption = 'Batch ID';
            DataClassification = SystemMetadata;
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            DataClassification = SystemMetadata;
        }
        field(3; "Source Name"; Text[250])
        {
            Caption = 'Source Name';
        }
        field(4; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = Item."No.";
        }
        field(5; Status; Enum "Item Review Import Status")
        {
            Caption = 'Status';
        }
        field(6; Message; Text[250])
        {
            Caption = 'Message';
        }
    }

    keys
    {
        key(PK; "Batch ID", "Line No.")
        {
            Clustered = true;
        }
    }
}
