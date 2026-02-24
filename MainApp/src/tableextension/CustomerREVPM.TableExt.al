tableextension 50034 "Customer.REV.PM" extends Customer
{
    fields
    {
        field(50000; "BPN.REV.PM"; Code[20])
        {
            Caption = 'TIN';
            DataClassification = CustomerContent;
        }
    }
}