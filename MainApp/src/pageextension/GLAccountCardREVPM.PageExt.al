pageextension 50035 "G/L Account Card.REV.PM" extends "G/L Account Card"
{
    layout
    {
        addafter(Totaling)
        {
            field("HS Code.REV.PM"; Rec."HS Code.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Harmonized System Code for the item.';
            }
        }
    }
}