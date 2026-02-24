// namespace Fivet.Retail.Revmax;

// using Microsoft.Sales.History;

tableextension 50051 "Sales Invoice Header.REV.PM" extends "Sales Invoice Header"
{
    fields
    {
        field(50051; "Revmax Siganure.REV.PM"; Blob)
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Signature';
            Subtype = Bitmap;
        }
        field(50052; "Revmax Device Serial.REV.PM"; Text[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Device Serial';
            Editable = false;
        }
        field(50053; "Revmax Fiscalized.REV.PM"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Fiscalized';
            Editable = false;
        }
        field(50054; "RevmaxVerificationCode.REV.PM"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Verification Code';
            Editable = false;
        }
        field(50055; "Receipt No.REV.PM"; Code[20])
        {
            Caption = 'Revmax Receipt No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50056; "Receipt Global No..REV.PM"; Code[50])
        {
            Caption = 'Receipt Global No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50057; "Fiscal Day.REV.PM"; Code[50])
        {
            Caption = 'Fiscal Day';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50058; "Revmax Device ID.REV.PM"; Code[50])
        {
            Caption = 'Revmax Device ID';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50059; "Date Fiscalized.REV.PM"; Date)
        {
            Caption = 'Date Fiscalized';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

}