pageextension 50050 "Store Card.REV.PM" extends "Store Card"
{
    layout
    {
        addafter(HierarchyDate)
        {
            group("RevmaxIntegration.REV.PM")
            {
                Caption = 'Revmax Integration';

                field("Revmax Enabled.REV.PM"; Rec."Revmax Enabled.REV.PM")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies whether the Revmax Fiscalization is enabled or not.';
                }
                field("Debug Mode.REV.PM"; Rec."Debug Mode.REV.PM")
                {
                    ApplicationArea = All;
                    Editable = EditableVar;
                    ToolTip = 'Specifies whether the Revmax Fiscalization process is in debug mode or not.';
                }
                field("Configuration Mode.REV.PM"; Rec."Configuration Mode.REV.PM")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies whether the Revmax Details is in Configuration Mode or not.';
                }
                field("TransactM.REV.PM"; Rec."TransactM.REV.PM")
                {
                    ApplicationArea = All;
                    Editable = EditableVar;
                    ToolTip = 'Specifies the URL to be used for sending transactions to the Revmax API.';
                }
                field("ZReport.REV.PM"; Rec."ZReport.REV.PM")
                {
                    ApplicationArea = All;
                    Editable = EditableVar;
                    ToolTip = 'Specifies the URL to be used for sending ZReport to the Revmax API.';
                }
                field("GetCardDetails.REV.PM"; Rec."GetCardDetails.REV.PM")
                {
                    ApplicationArea = All;
                    Editable = EditableVar;
                    ToolTip = 'Specifies the URL for getting the Revmax Device Details.';
                }
            }
        }
    }
    actions
    {
        addafter(Map)
        {
            group("RevmaxFunctions.REV.PM")
            {
                Caption = 'Revmax Functions';

                action("GetCardDetai.REV.PM")
                {
                    ApplicationArea = All;
                    Caption = 'Get Card Details';
                    Image = GetBinContent;
                    ToolTip = 'Specifies the action to get the Revmax Device/Card details.';

                    trigger OnAction()
                    begin
                        Message(FiscalizationUtility.GetRevmaxDeviceSerial(Rec."No."));
                    end;
                }
                action("TestRevmaxConnection.REV.PM")
                {
                    Caption = 'Test Revmax Connection';
                    ApplicationArea = All;
                    Image = TestReport;
                    ToolTip = 'Specifies the action to test connection to the Revmax Device';

                    trigger OnAction()
                    var
                        ConSuccessMsg: TextConst ENU = 'Connection to the Revmax Device has been successful';
                        ConFailureMsg: TextConst ENU = 'Connection to the Revmax Device failed';
                    begin
                        if FiscalizationUtility.GetRevmaxDeviceSerial(Rec."No.") <> '' then
                            Message(ConSuccessMsg)
                        else
                            Message(ConFailureMsg);
                    end;
                }
                action("EnableDisableRevmax.REV.PM")
                {
                    ApplicationArea = All;
                    Caption = 'Enable|Disable Revmax';
                    Enabled = EditableVar;
                    Image = Tools;
                    ToolTip = 'Specifies the action to Enable|Disable Revmax';
                    trigger OnAction()
                    var
                        ConfrimRevmaxEnableDisableMsg: Label 'Are you sure you want to %1 Revmax?\This will %2 the Fiscalization of all transactions %3.', Comment = '%1 = Enable/Disbale %2 = Enable/Disable %3 = Config Mode';
                    begin
                        if not Rec."Revmax Enabled.REV.PM" then begin
                            if Confirm(ConfrimRevmaxEnableDisableMsg, true, 'enable', 'enable', 'and disable the Configuration Mode') then begin
                                Rec."Revmax Enabled.REV.PM" := true;
                                Rec."Configuration Mode.REV.PM" := false;
                            end;
                        end else
                            if Rec."Revmax Enabled.REV.PM" then
                                if Confirm(ConfrimRevmaxEnableDisableMsg, true, 'disable', 'disable', '') then
                                    Rec."Revmax Enabled.REV.PM" := false;
                    end;
                }
                action("RunZReport.REV.PM")
                {
                    ApplicationArea = All;
                    Caption = 'Run Z Report';
                    Image = GetBinContent;
                    ToolTip = 'Specifies the action to Open|Close a fiscal day.';

                    trigger OnAction()
                    var
                        ConfirmOpenCloseFiscaldayQst: Label 'Are you sure you want to Open/Close a Fiscal Day', Comment = '%1 = Enable/Disable';
                    begin
                        if Confirm(ConfirmOpenCloseFiscaldayQst, true) then
                            FiscalizationUtility.GetZReport(Rec."No.", false);
                    end;
                }
                action("RevmaxConfigurationMode.REV.PM")
                {
                    Caption = 'Enable|Disable Revmax Configuration Mode';
                    ApplicationArea = All;
                    Image = Setup;
                    ToolTip = 'Specifies the action to enable or disable Revmax Configuration Mode.';

                    trigger OnAction()
                    var
                        ConfirmRevmaxConfigEnableMsg: TextConst ENU = 'Are you sure you sure you want to enable Revmax Configuration Mode?\This will disable Revmax and stop fiscalization of all transactions.';
                        ConfirmRevmaxConfigDisableMsg: TextConst ENU = 'Are you sure you want to disable the Revmax Config Mode?';
                        NotSetupErr: Label 'You are not setup please contanct your Administrator!';
                    begin
                        UserSetup.Get(UserId);
                        if not UserSetup."Can Configure Revmax.REV.PM" then
                            Error(NotSetupErr);

                        if Rec."Configuration Mode.REV.PM" then begin
                            if Confirm(ConfirmRevmaxConfigDisableMsg, true) then
                                Rec."Configuration Mode.REV.PM" := false;
                        end else
                            if not Rec."Configuration Mode.REV.PM" then
                                if Confirm(ConfirmRevmaxConfigEnableMsg, true) then begin
                                    Rec."Configuration Mode.REV.PM" := true;
                                    Rec."Revmax Enabled.REV.PM" := false;
                                    Rec."Debug Mode.REV.PM" := false;
                                end;
                    end;
                }
            }
        }
    }
    var
        UserSetup: Record "User Setup";
        FiscalizationUtility: Codeunit "Fiscalization Utility.REV.PM";
        EditableVar: Boolean;

    trigger OnAfterGetCurrRecord()
    begin
        EditableVar := Editable_func();
    end;

    local procedure Editable_func(): Boolean
    begin
        if Rec."Configuration Mode.REV.PM" then
            exit(true);
        exit(false);
    end;
}