// namespace Fivet.Retail.Revmax;

pageextension 50055 "Transaction Register.REV.PM" extends "Transaction Register"
{
    layout
    {
        addafter("Receipt No.")
        {
            field("Revmax Fiscalized.REV.PM"; Rec."Revmax Fiscalized.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether the transaction has been fiscalized or not.';
            }
        }
    }
    actions
    {
        addafter("F&unctions")
        {
            group("R&vmaxFunctions.REV.PM")
            {
                action("FiscalizeTransaction.REV.PM")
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
                        ConfirmFiscalizeQst: TextConst ENU = 'Are you sure you want to Fiscalize this transaction?';
                    begin
                        if Confirm(ConfirmFiscalizeQst, true) then
                            FiscalizationUtility.SendPOSTransactionsToRevmax(Rec, true);
                    end;
                }
                action("FiscalizeAllTransactions.REV.PM")
                {
                    ApplicationArea = All;
                    Caption = 'Fiscalize All Transactions';
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;
                    Image = TransmitElectronicDoc;
                    ToolTip = 'Specifies the action to Fiscalize all the Transactions';

                    trigger OnAction()
                    var
                        ConfirmFiscalizeQst: TextConst ENU = 'Are you sure you want to Fiscalize all transactions?';
                    begin
                        if Confirm(ConfirmFiscalizeQst, true) then
                            FiscalizationUtility.FiscalizeAllPOSTransactions();
                    end;
                }
            }
        }
    }
    var
        FiscalizationUtility: Codeunit "Fiscalization Utility.REV.PM";
}
