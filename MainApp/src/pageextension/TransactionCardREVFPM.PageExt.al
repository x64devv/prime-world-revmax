pageextension 50054 "Transaction Card.REV.FPM" extends "Transaction Card"
{
    layout
    {

        addafter(Comment)
        {
            group("RevmaxFiscalization.REV.PM")
            {
                Caption = 'Revmax Fiscalization';

                field("Revmax Siganure.REV.PM"; Rec."Revmax Siganure.REV.PM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Revmax Signature field.';
                }
                field("Revmax Device Serial.REV.PM"; Rec."Revmax Device Serial.REV.PM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Revmax Device Serial No.';
                }
                field("RevmaxVerificationCode.REV.PM"; Rec."RevmaxVerificationCode.REV.PM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Revmax Verification Code.';
                }
                field("Revmax QRCode URL.REV.PM"; Rec."Revmax QRCode URL.REV.PM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Revmax QR-Code URL field.';
                    Visible = false;
                }
                field("Receipt No.REV.PM"; Rec."Receipt No.REV.PM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Revmax Receipt No. field. This is a number used by Revmax to uniquely identify receipts in their database for transactions for that particular day.';
                }
                field("Receipt Global No..REV.PM"; Rec."Receipt Global No..REV.PM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Receipt Global No. field. This is a number used by Revmax to identify receipts in their database since day of revmax registration.';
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
                field("Date Fiscalized.REV.PM"; Rec."Date Fiscalized.REV.PM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifes the Date which theTransaction was Fiscalized.';
                }
            }
        }
        movebefore("RevmaxFiscalization.REV.PM"; "Sale Is Return Sale")
    }
    actions
    {
        addafter("F&unctions")
        {
            group("R&vmaxFunctions.REV.FIV.REV.PM")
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
                        ConfirmFiscalizeQst: TextConst ENU = 'Are you sure you want to Fiscalize this transaction?';
                    begin
                        if Confirm(ConfirmFiscalizeQst, true) then
                            FiscalizationUtility.SendPOSTransactionsToRevmax(Rec, true);
                    end;
                }
                action("Printreceipt.REV.FIV.REV.PM")
                {
                    ApplicationArea = All;
                    Caption = 'Print Receipt';
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;
                    Image = Print;
                    ToolTip = 'Specifies the action to Print an A4 Receipt';

                    trigger OnAction()
                    begin
                        Rec.SetRecFilter();
                        Report.Run(Report::"A4 Receipt.REV.PM", false, false, Rec);
                    end;
                }
            }
        }
        modify("&Print")
        {
            Visible = false;
            Enabled = false;
        }
    }
    var
        FiscalizationUtility: Codeunit "Fiscalization Utility.REV.PM";
}
