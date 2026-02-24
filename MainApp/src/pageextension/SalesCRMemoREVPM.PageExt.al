pageextension 50052 "Sales CRMemo.REV.PM" extends "Sales Credit Memo"
{
    layout
    {
        addafter("Applies-to Doc. No.")
        {
            field("Invoice No.REV.PM"; Rec."Invoice No.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Invoice No. for which the Credit Memo is being created.';
                Importance = Promoted;
                ShowMandatory = true;
            }
            field("Ret Reason Code.REV.PM"; Rec."Ret Reason Code.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Reason Code why an Item was returned to the Store.';
                Importance = Promoted;
                ShowMandatory = true;
            }
        }
    }
}
