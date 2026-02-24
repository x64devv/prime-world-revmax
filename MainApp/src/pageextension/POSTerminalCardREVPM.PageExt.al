pageextension 50058 "POSTerminalCard.REV.PM" extends "POS Terminal Card"
{
    layout
    {
        addafter("Show Item Html")
        {
            field("Fiscal Day Open.REV.PM"; Rec."Fiscal Day Open.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether the Fiscal Day is Open or Closed';
            }
            field("ZReport.REV.PM"; Rec."ZReport.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Z Report URL field.';
            }
        }
    }
}
