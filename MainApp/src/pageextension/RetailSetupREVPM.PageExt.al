pageextension 50060 "Retail Setup.REV.PM" extends "Retail Setup"
{
    layout
    {
        addafter("W1 for Country  Code")
        {
            field("Reason Code.REV.PM"; Rec."Reason Code.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Infocode for Sales Returns Reason Code';
            }
        }
    }
}
