pageextension 50053 "PostedSalesCrMemo.REV.PM" extends "Posted Sales Credit Memo"
{
    layout
    {

        modify("Revmax Fiscalised")
        {
            Visible = false;
        }
        modify("Fiscal No.")
        {
            Visible = false;
        }
        modify("Revmax Device Serial")
        {
            Visible = false;
        }
        addafter("External Document No.")
        {
            field("Invoice No.REV.PM"; Rec."Invoice No.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Invoice No field.';
            }
            field("Ret Reason Code.REV.PM"; Rec."Ret Reason Code.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Reason why an Item was Returned.';
            }
        }
        addafter("No. Printed")
        {
            field("Revmax Fiscalized.REV.PM"; Rec."Revmax Fiscalized.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether the Invoice is Fiscalized or not.';
            }
            field("Revmax Siganure.REV.PM"; Rec."Revmax Siganure.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Revmax Signature for the document.';
            }
            field("Revmax Device Serial.REV.PM"; Rec."Revmax Device Serial.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Serial for the Revmax Device used to fiscalize this document.';
            }
            field("RevmaxVerificationCode.REV.PM"; Rec."RevmaxVerificationCode.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Revmax Verification Code field.';
            }
            field("Receipt No.REV.PM"; Rec."Receipt No.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies thevalue of the Receipt No field.';
            }
            field("Receipt Global No.REV.PM"; Rec."Receipt Global No.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Global Receipt No field.';
            }
            field("Fiscal Day.REV.PM"; Rec."Fiscal Day.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Fiscal Day field.';
            }
            field("Revmax Device ID.REV.PM"; Rec."Revmax Device ID.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Revmax Device ID field.';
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
        modify("RevMax Fiscalisation")
        {
            Enabled = false;
            Visible = false;
        }
    }
}
