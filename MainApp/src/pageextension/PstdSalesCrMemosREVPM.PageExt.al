pageextension 50059 "PstdSalesCrMemos.REV.PM" extends "Posted Sales Credit Memos"
{
    layout
    {
        addafter("No.")
        {
            field("Revmax Fiscalized.REV.PM"; Rec."Revmax Fiscalized.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether a Credit Memo is Fiscalized or not.';
            }
        }
    }
    actions
    {
        addfirst(processing)
        {
            action("FiscalizeTransaction.REV.FIV.REV.PM")
            {
                ApplicationArea = All;
                Caption = 'Fiscalize Transaction';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = TransmitElectronicDoc;
                ToolTip = 'Specifies the action to Fiscalize the Transaction';

                trigger OnAction()
                var
                    FiscalizationUtility: Codeunit "Fiscalization Utility.REV.PM";
                    ConfirmFiscalizeQst: TextConst ENU = 'Are you sure you want to Fiscalize this transaction?';
                begin
                    if Confirm(ConfirmFiscalizeQst, true) then begin
                        if Rec."Applies-to Doc. No." = '' then
                            Rec.TestField("Invoice No.REV.PM");
                        FiscalizationUtility.SendSalesCrMemoTransactionsToRevmax(Rec);
                    end;
                end;
            }
        }
    }
}
