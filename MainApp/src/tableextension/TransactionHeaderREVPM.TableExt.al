// namespace Fivet.Retail.Revmax;

tableextension 50054 "Transaction Header.REV.PM" extends "Transaction Header"
{
    fields
    {
        field(50050; "Revmax Siganure.REV.PM"; Blob)
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Signature';
            Subtype = Bitmap;
        }
        field(50051; "Revmax Device Serial.REV.PM"; Text[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Device Serial';
        }
        field(50052; "Revmax Fiscalized.REV.PM"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Fiscalized';
        }
        field(50053; "RevmaxVerificationCode.REV.PM"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Verification Code';
        }
        field(50054; "RevmaxQRCode.REV.PM"; Text[2048])
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax QR Code';
        }
        field(50055; "Receipt No.REV.PM"; Code[20])
        {
            Caption = 'Revmax Receipt No.';
            DataClassification = CustomerContent;
        }
        field(50056; "Receipt Global No..REV.PM"; Code[50])
        {
            Caption = 'Receipt Global No.';
            DataClassification = CustomerContent;
        }
        field(50057; "Fiscal Day.REV.PM"; Code[50])
        {
            Caption = 'Fiscal Day';
            DataClassification = CustomerContent;
        }
        field(50058; "Revmax Device ID.REV.PM"; Code[50])
        {
            Caption = 'Revmax Device ID';
            DataClassification = CustomerContent;
        }
        field(50059; "Date Fiscalized.REV.PM"; Date)
        {
            Caption = 'Date Fiscalized';
            DataClassification = CustomerContent;
        }
        field(50060; "Revmax QRCode URL.REV.PM"; Text[250])
        {
            Caption = 'Revmax QR-Code URL';
            DataClassification = CustomerContent;
        }
    }
}
