// namespace Fivet.Retail.Revmax;

// using Microsoft.Sales.History;
pageextension 50057 "Posted Sales Invoices.REV.PM" extends "Posted Sales Invoices"
{
    layout
    {
        addafter("No.")
        {
            field("Revmax Fiscalized.REV.PM"; Rec."Revmax Fiscalized.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether the Invoice is Fiscalized or not.';
            }
        }
    }
    actions
    {
        addbefore(Statistics)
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
                    FiscalizationUtility: Codeunit "Fiscalization Utility.REV.PM";
                    ConfirmFiscalizeQst: TextConst ENU = 'Are you sure you want to Fiscalize this transaction?';
                begin
                    if Confirm(ConfirmFiscalizeQst, true) then
                        FiscalizationUtility.SendSalesInvoiceTransactionsToRevmax(Rec);
                end;
            }
        }
    }
}
