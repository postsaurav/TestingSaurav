table 50100 "EDC Web Import"
{
    Caption = 'EDC Web Import';
    DataClassification = CustomerContent;
    
    fields
    {
        field(1; Id; Integer)
        {
            Caption = 'Id';
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
        }
    }
    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
    }
}
