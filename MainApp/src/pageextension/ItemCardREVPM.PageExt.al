pageextension 50034 "Item Card.REV.PM" extends "Item Card"
{
    layout
    {
        addafter(Type)
        {
            field("HS Code.REV.PM"; Rec."HS Code.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Harmonized System Code for the item.';
            }

        }
    }
}