// namespace Fivet.Retail.Revmax;

// using Microsoft.Sales.History;

tableextension 50053 "SalesCrMemoHeader.REV.PM" extends "Sales Cr.Memo Header"
{
    fields
    {
        field(50050; "Invoice No.REV.PM"; Code[20])
        {
            Caption = 'Invoice No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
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
        field(50055; "RevmaxQRCode.REV.PM"; Text[2048])
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax QR Code';
            Editable = false;
        }
        field(50056; "Receipt No.REV.PM"; Code[20])
        {
            Caption = 'Revmax Receipt No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50057; "Receipt Global No.REV.PM"; Code[50])
        {
            Caption = 'Receipt Global No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50058; "Fiscal Day.REV.PM"; Code[50])
        {
            Caption = 'Fiscal Day';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50059; "Revmax Device ID.REV.PM"; Code[50])
        {
            Caption = 'Revmax Device ID';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50060; "Date Fiscalized.REV.PM"; Date)
        {
            Caption = 'Date Fiscalized';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50065; "Ret Reason Code.REV.PM"; Code[50])
        {
            Caption = 'Return Reason Code';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}
