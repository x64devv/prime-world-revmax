tableextension 50050 "Store.REV.PM" extends Store
{
    fields
    {
        field(50050; "TransactM.REV.PM"; Text[60])
        {
            DataClassification = CustomerContent;
            Caption = 'TransactM URL';
        }
        field(50051; "ZReport.REV.PM"; Text[60])
        {
            DataClassification = CustomerContent;
            Caption = 'ZReport URL';
        }
        field(50052; "GetCardDetails.REV.PM"; Text[60])
        {
            DataClassification = CustomerContent;
            Caption = 'Card Details URL';
        }
        field(50053; "Debug Mode.REV.PM"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Debug Mode';
        }
        field(50054; "Revmax Enabled.REV.PM"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Revmax Enabled';
        }
        field(50055; "Configuration Mode.REV.PM"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Configuration Mode';
        }
    }
}