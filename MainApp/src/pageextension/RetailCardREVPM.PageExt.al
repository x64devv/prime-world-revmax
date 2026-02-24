pageextension 50036 "Retail Card.REV.PM" extends "Retail Item Card"
{
    layout
    {
        addafter("Retail Product Code")
        {
            field("HS Code.REV.PM"; Rec."HS Code.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Harmonized System Code for the item.';
            }

        }
    }
}