tableextension 50001 "Reatil Setup.REV.PM" extends "Retail Setup"
{
    fields
    {
        field(50010; "Reason Code.REV.PM"; Code[50])
        {
            Caption = 'Reason Code';
            DataClassification = CustomerContent;
            TableRelation = Infocode.Code;
        }
    }
}
