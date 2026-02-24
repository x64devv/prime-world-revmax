tableextension 50052 "Sales Header.REV.PM" extends "Sales Header"
{
    fields
    {
        field(50050; "Invoice No.REV.PM"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Invoice No.';
            TableRelation = "Sales Invoice Header"."No.";
        }
        field(50065; "Ret Reason Code.REV.PM"; Code[50])
        {
            Caption = 'Return Reason Code';
            DataClassification = CustomerContent;
        }
    }
}