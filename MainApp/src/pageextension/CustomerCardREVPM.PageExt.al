pageextension 50061 "Customer Card.REV.PM" extends "Customer Card"
{
    layout
    {
        addafter(GLN)
        {
            field("BPN.REV.PM"; Rec."BPN.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the TIN field.';
            }
        }

    }
}
