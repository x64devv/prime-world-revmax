tableextension 50057 "POS Terminal.REV.PM" extends "POS Terminal"
{
    fields
    {
        field(50050; "Fiscal Day Open.REV.PM"; Boolean)
        {
            Caption = 'Fiscal Day Open';
            DataClassification = CustomerContent;
        }
        field(50051; "ZReport.REV.PM"; Text[60])
        {
            DataClassification = CustomerContent;
            Caption = 'ZReport URL';
        }
    }
}
