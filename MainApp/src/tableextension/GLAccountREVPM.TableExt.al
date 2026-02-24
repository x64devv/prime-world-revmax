tableextension 50002 "G?L Account.REV.PM" extends "G/L Account"
{
    fields
    {
        field(50000; "HS Code.REV.PM"; Code[8])
        {
            Caption = 'HS Code';
            DataClassification = CustomerContent;
        }
    }
}