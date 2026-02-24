tableextension 50000 "Item.REV.PM" extends Item
{
    fields
    {
        field(50004; "HS Code.REV.PM"; Code[8])
        {
            Caption = 'HS Code';
            DataClassification = CustomerContent;
        }
    }
}