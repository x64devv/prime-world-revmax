// namespace Fivet.Security.User;

// using System.Security.User;
pageextension 50056 "User Setup.REV.PM" extends "User Setup"
{
    layout
    {
        addafter("Register Time")
        {
            field("Can Configure Revmax.REV.PM"; Rec."Can Configure Revmax.REV.PM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether a user can configure Revmax or not.';
            }
        }
    }
}
