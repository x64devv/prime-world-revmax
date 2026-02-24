report 50053 "A4 Receipt.REV.PM"
{
    ApplicationArea = All;
    Caption = 'A4 Receipt';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './src/report/layout/A4Receipt.rdl';

    dataset
    {
        dataitem("Transaction Header"; "Transaction Header")
        {
            DataItemTableView = SORTING("Store No.", "POS Terminal No.", "Transaction No.");
            RequestFilterFields = "Store No.", "POS Terminal No.", "Transaction No.";

            column(ReportName; ReportName)
            {
            }
            column(CompanyInfo; CompanyInfo.Picture)
            {
            }
            column(FORMAT_TODAY_0_4_; Format(Today, 0, 4))
            {
            }
            column(COMPANYNAME; CompanyName)
            {
            }
            column(Transaction_Header__Receipt_No__; "Receipt No.")
            {
                IncludeCaption = true;
            }
            column(Transaction_Header__Transaction_No__; "Transaction No.")
            {
                IncludeCaption = true;
            }
            column(Transaction_Header__Date; Date)
            {
                IncludeCaption = true;
            }
            column(Transaction_Header__Time; Time)
            {
            }
            column(Transaction_Header__POS_Terminal_No__; "POS Terminal No.")
            {
                IncludeCaption = true;
            }
            column(Transaction_Header__Staff_ID_; "Staff ID")
            {
                IncludeCaption = true;
            }
            column(Transaction_Header__CustomerName; CustomerName)
            {
            }
            column(Transaction_Header__CustomerRec__No__; CustomerRec."No.")
            {
            }
            column(Transaction_Header__Entry_Status_; "Entry Status")
            {
                IncludeCaption = true;
            }
            column(Transaction_Header__Transaction_Type_; "Transaction Type")
            {
                IncludeCaption = true;
            }
            column(Transaction_Header__Store_No_; "Store No.")
            {
            }
            column(Revmax_Device_Serial; "Revmax Device Serial")
            {
            }
            column(Fiscal_No_; "Fiscal No.")
            {
            }
            column(CustAddr1; CustAddr[1])
            {
            }
            column(CustAddr2; CustAddr[2])
            {
            }
            column(CustAddr3; CustAddr[3])
            {
            }
            column(CustAddr4; CustAddr[4])
            {
            }
            column(CustAddr5; CustAddr[5])
            {
            }
            column(CustAddr6; CustAddr[6])
            {
            }
            column(CustAddr7; CustAddr[7])
            {
            }
            column(POSTerminalReceiptTextArr1; POSTerminalReceiptTextArr[1]) { }
            column(POSTerminalReceiptTextArr2; POSTerminalReceiptTextArr[2]) { }
            column(POSTerminalReceiptTextArr3; POSTerminalReceiptTextArr[3]) { }
            column(POSTerminalReceiptTextArr4; POSTerminalReceiptTextArr[4]) { }
            column(POSTerminalReceiptTextArr6; POSTerminalReceiptTextArr[6]) { }
            column(POSTerminalReceiptTextArr7; POSTerminalReceiptTextArr[7]) { }
            column(POSTerminalReceiptTextArr8; POSTerminalReceiptTextArr[8]) { }
            column(POSTerminalReceiptTextArr9; POSTerminalReceiptTextArr[9]) { }
            column(POSTerminalReceiptTextArr10; POSTerminalReceiptTextArr[10]) { }
            column(POSTerminalReceiptTextArr11; POSTerminalReceiptTextArr[11]) { }
            column(Revmax_Siganure_REV_PM; "Revmax Siganure.REV.PM")
            {
            }
            column(RevmaxVerificationCode_REV_PM; "RevmaxVerificationCode.REV.PM")
            {
            }
            column(Receipt_No_REV_PM; "Receipt No.REV.PM")
            {
            }
            column(Receipt_Global_No__REV_PM; "Receipt Global No..REV.PM")
            {
            }
            column(Fiscal_Day_REV_PM; "Fiscal Day.REV.PM")
            {
            }
            column(Revmax_Device_ID_REV_PM; "Revmax Device ID.REV.PM")
            {
            }
            column(Revmax_Device_Serial_REV_PM; "Revmax Device Serial.REV.PM")
            {
            }
            column(StoreName; StoreName)
            {
            }
            column(CurrencyCode; CurrencyCode)
            {
            }
            column(ReturnReasonCode; ReturnReasonCode)
            {
            }
            column(Retrieved_from_Receipt_No_; "Retrieved from Receipt No.")
            {
            }
            dataitem("Trans. Sales Entry"; "Trans. Sales Entry")
            {
                DataItemLink = "Store No." = FIELD("Store No."), "POS Terminal No." = FIELD("POS Terminal No."), "Transaction No." = FIELD("Transaction No.");
                DataItemTableView = SORTING("Store No.", "POS Terminal No.", "Transaction No.", "Line No.");
                column(Trans__Sales_Entry___Store_No_; "Store No.")
                {
                }
                column(Trans__Sales_Entry___POS_Terminal_No_; "POS Terminal No.")
                {
                }
                column(Trans__Sales_Entry___Transaction_No_; "Transaction No.")
                {
                }
                column(Trans__Sales_Entry___Line_No_; "Line No.")
                {
                }
                column(Trans__Sales_Entry___Item_No__; "Item No.")
                {
                }
                column(Trans__Sales_Entry___ItemName; ItemName)
                {
                }
                column(Trans__Sales_Entry___Variant_Code_; "Variant Code")
                {
                }
                column(Trans__Sales_Entry___Price_; Price)
                {
                }
                column(Trans__Sales_Entry___Quantity____1; Quantity * -1)
                {
                }
                column(Trans__Sales_Entry___Discount_Amount_; "Discount Amount")
                {
                }
                column(Trans__Sales_Entry___Net_Amount_____1; "Net Amount" * -1)
                {
                }
                column(Trans__Sales_Entry___VAT_Amount_____1; "VAT Amount" * -1)
                {
                }
                column(Trans__Sales_Entry___Net_Amount; "Net Amount" * -1)
                {
                }
                column(Trans__Sales_Entry_Unit_Price; Format(UnitPriceExclVAT, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, "Transaction Header"."Trans. Currency")))
                {
                }
                column(Trans__Sales_Entry___VAT_Amount; "VAT Amount")
                {
                }
                column(Trans__Sales_Entry___ItemTotal____1; Format(ItemTotal * -1, 0, AutoFormat.ResolveAutoFormat("Auto Format"::AmountFormat, "Transaction Header"."Trans. Currency")))
                {
                }
                column(Trans__Sales_Entry___TotDiscText; TotDiscText)
                {
                }
                column(Transaction_Header___Total_Discount_; "Transaction Header"."Total Discount")
                {
                }
                column(AmountTendered; AmountTendered)
                {
                }
                dataitem("Trans. Discount Entry"; "Trans. Discount Entry")
                {
                    DataItemLink = "Store No." = FIELD("Store No."), "POS Terminal No." = FIELD("POS Terminal No."), "Transaction No." = FIELD("Transaction No."), "Line No." = FIELD("Line No.");
                    DataItemTableView = SORTING("Store No.", "POS Terminal No.", "Transaction No.", "Line No.", "Offer Type", "Offer No.") ORDER(Ascending);
                    column(Trans__Discount_Entry___Store_No_; "Store No.")
                    {
                    }
                    column(Trans__Discount_Entry___POS_Terminal_No_; "POS Terminal No.")
                    {
                    }
                    column(Trans__Discount_Entry___Transaction_No_; "Transaction No.")
                    {
                    }
                    column(Trans__Discount_Entry___Line_No_; "Line No.")
                    {
                    }
                    column(Trans__Discount_Entry___Offer_Type; "Offer Type")
                    {
                    }
                    column(Trans__Discount_Entry___Offer_No_; "Offer No.")
                    {
                    }
                    column(Trans__Discount_Entry___Sequence_Code_; "Sequence Code")
                    {
                    }
                    column(Trans__Discount_Entry___Sequence_Function_; "Sequence Function")
                    {
                    }
                    column(Trans__Discount_Entry___DiscountDescription; DiscountDescription)
                    {
                    }
                    column(Trans__Discount_Entry___Discount_Amount_; "Discount Amount")
                    {
                    }

                    trigger OnAfterGetRecord()
                    begin
                        DiscountDescription := Format("Offer Type");
                        if "Offer Type" = "Offer Type"::Coupon then begin
                            if CouponHeader.Get("Offer No.") then
                                DiscountDescription := CouponHeader.Description;
                        end
                        else
                            if PeriodicDiscount.Get("Offer No.") then
                                DiscountDescription := PeriodicDiscount.Description
                            else
                                if "Offer Type" = "Offer Type"::Total then
                                    DiscountDescription := Text001;
                    end;

                    trigger OnPreDataItem()
                    begin
                        if ShowDiscountInfo <> ShowDiscountInfo::"Detail information for each line" then
                            CurrReport.Break;
                    end;
                }

                trigger OnAfterGetRecord()
                var
                    TransPaymentEntry: Record "Trans. Payment Entry";
                begin
                    if Item.Get("Item No.") then
                        ItemName := Item.Description
                    else
                        ItemName := "Item No.";

                    // ItemTotal := "Net Amount" + "VAT Amount";

                    Clear(TotDiscText);
                    "Transaction Header"."Total Discount" := 0;

                    HasTransSalesEntryValues := true;

                    TransPaymentEntry.SetRange("Transaction No.", "Transaction No.");
                    TransPaymentEntry.SetRange("Receipt No.", "Receipt No.");
                    if TransPaymentEntry.FindFirst() then begin
                        Price := CurrencyExchRate.ExchangeAmtFCYToFCY("Trans. Date", '', TransPaymentEntry."Currency Code", Price);
                        "Net Amount" := CurrencyExchRate.ExchangeAmtFCYToFCY("Trans. Date", '', TransPaymentEntry."Currency Code", "Net Amount");
                        "VAT Amount" := CurrencyExchRate.ExchangeAmtFCYToFCY("Trans. Date", '', TransPaymentEntry."Currency Code", "VAT Amount");
                        // ItemTotal := CurrencyExchRate.ExchangeAmtFCYToFCY("Trans. Date", '', TransPaymentEntry."Currency Code", "VAT Amount");
                        // TransPaymentEntry."Amount Tendered" := CurrencyExchRate.ExchangeAmtFCYToFCY("Trans. Date", '',
                        //                         TransPaymentEntry."Currency Code", TransPaymentEntry."Amount Tendered")
                    end;

                    ItemTotal := "Net Amount" + "VAT Amount";

                    Clear(UnitPriceExclVAT);
                    // if "VAT Amount" <> 0 then
                    UnitPriceExclVAT := Price - ("VAT Amount" / Quantity);
                end;

                trigger OnPostDataItem()
                begin
                    // ItemTotal := "Net Amount" + "VAT Amount";
                    Clear(TotDiscText);
                    "Transaction Header"."Total Discount" := 0;
                end;

                trigger OnPreDataItem()
                begin
                    Clear(HasTransSalesEntryValues);
                end;
            }
            dataitem(TransSalesEntryTotal; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(TransSalesEntryTotal_Number; Number)
                {
                }

                trigger OnPreDataItem()
                begin
                    if not HasTransSalesEntryValues then
                        CurrReport.Skip;
                end;
            }
            dataitem(DiscountSummary; "Integer")
            {
                DataItemTableView = SORTING(Number);
                column(DiscountSummary__Number; Number)
                {
                }
                column(DiscountSummary__Text002; Text002)
                {
                }
                column(DiscountSummary__PeriodicDiscountTEMP_Description; PeriodicDiscountTEMP.Description)
                {
                }
                column(DiscountSummary__PeriodicDiscountTEMP__Discount_Amount_Value_; PeriodicDiscountTEMP."Discount Amount Value")
                {
                }
                column(DiscountSummary__NoOfPeriodicDiscountTEMP; NoOfPeriodicDiscountTEMP)
                {
                }
                column(DiscountSummary__Text001; Text001)
                {
                }
                column(DiscountSummary__TotalSummaryDisc; TotalSummaryDisc)
                {
                }

                trigger OnAfterGetRecord()
                begin
                    if Number = 1 then
                        PeriodicDiscountTEMP.FindFirst
                    else
                        PeriodicDiscountTEMP.Next;
                    TotalSummaryDisc := TotalSummaryDisc + PeriodicDiscountTEMP."Discount Amount Value";
                end;

                trigger OnPreDataItem()
                begin
                    SetRange(Number, 1, NoOfPeriodicDiscountTEMP);
                    TotalSummaryDisc := 0;
                    PeriodicDiscountTEMP.Reset;
                end;
            }
            dataitem(TransIncomeExpensentry_Header; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(TransIncomeExpensentry_Header__Number; Number)
                {
                }
            }
            dataitem("Trans. Income/Expense Entry"; "Trans. Income/Expense Entry")
            {
                DataItemLink = "Store No." = FIELD("Store No."), "POS Terminal No." = FIELD("POS Terminal No."), "Transaction No." = FIELD("Transaction No.");
                DataItemTableView = SORTING("Store No.", "POS Terminal No.", "Transaction No.", "Line No.");
                column(Trans__Income_Expense___Entry_Store_No_; "Store No.")
                {
                }
                column(Trans__Income_Expense___Entry_POS_Terminal_No_; "POS Terminal No.")
                {
                }
                column(Trans__Income_Expense___Entry_Transaction_No_; "Transaction No.")
                {
                }
                column(Trans__Income_Expense___Entry_Line_No_; "Line No.")
                {
                }
                column(Trans__Income_Expense___No__; "No.")
                {
                }
                column(Trans__Income_Expense___IncExpAccName; IncExpAccName)
                {
                }
                column(Trans__Income_Expense___Amount; -Amount)
                {
                }

                trigger OnAfterGetRecord()
                var
                    IncExpAcc: Record "Income/Expense Account";
                begin
                    Clear(IncExpAccName);
                    if IncExpAcc.Get("Trans. Income/Expense Entry"."Store No.", "Trans. Income/Expense Entry"."No.") then
                        IncExpAccName := IncExpAcc.Description;
                end;
            }
            dataitem(TransIncomeExpensentry_Footer; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(TransIncomeExpensentry_Footer__Number; Number)
                {
                }
            }
            dataitem(TransPaymentEntryHeader; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(TransPaymentEntryHeader__Number; Number)
                {
                }
            }
            dataitem("<Trans. Payment Entry>"; "Trans. Payment Entry")
            {
                DataItemLink = "Store No." = FIELD("Store No."), "POS Terminal No." = FIELD("POS Terminal No."), "Transaction No." = FIELD("Transaction No.");
                DataItemLinkReference = "Transaction Header";
                DataItemTableView = SORTING("Store No.", "POS Terminal No.", "Transaction No.", "Line No.");
                column(Trans__Payment_Entry___Store_No_; "Store No.")
                {
                }
                column(Trans__Payment_Entry___POS_Terminal_No_; "POS Terminal No.")
                {
                }
                column(Trans__Payment_Entry___Transaction_No_; "Transaction No.")
                {
                }
                column(Trans__Payment_Entry___Line_No_; "Line No.")
                {
                }
                column(Trans__Payment_Entry___TenderType; TenderType)
                {
                }
                column(Trans__Payment_Entry___PayDescription; PayDescription)
                {
                }
                column(Trans__Payment_Entry___Currency_Code_; "Currency Code")
                {
                    IncludeCaption = true;
                }
                column(Trans__Payment_Entry___Amount_in_Currency_; "Amount in Currency")
                {
                    IncludeCaption = true;
                }
                column(Trans__Payment_Entry___Exchange_Rate_; "Exchange Rate")
                {
                    IncludeCaption = true;
                }
                column(Trans__Payment_Entry___Amount_Tendered_; "Amount Tendered")
                {
                    IncludeCaption = true;
                }

                trigger OnAfterGetRecord()
                begin
                    if TenderTypeRec.Get("Store No.", "Tender Type") then begin
                        TenderType := TenderTypeRec.Description;
                        if "Change Line" then
                            PayDescription := TenderTypeRec."Change Line on Receipt"
                        else
                            PayDescription := '';
                    end else
                        TenderType := Format("Tender Type");

                    if (PayDescription = '') and
                       (TenderTypeCardSetup.Get("Store No.", "Tender Type", "Card No."))
                    then
                        PayDescription := TenderTypeCardSetup.Description;

                    HasTransPaymentEntryValues := true;

                    "Amount Tendered" := CurrencyExchRate.ExchangeAmtFCYToFCY("Trans. Date", '', "Currency Code", "Amount Tendered");
                end;

                trigger OnPreDataItem()
                begin
                    HasTransPaymentEntryValues := false;
                end;
            }
            dataitem(TransPaymentEntryFooter; "Integer")
            {
                DataItemTableView = SORTING(Number) WHERE(Number = CONST(1));
                column(TransPaymentEntryFooter__Number; Number)
                {
                }

                trigger OnPreDataItem()
                begin
                    if not HasTransPaymentEntryValues then
                        CurrReport.Skip;
                end;
            }

            trigger OnAfterGetRecord()
            var
                TransDiscountEntry: Record "Trans. Discount Entry";
                POSTerminalReceipt: Record "POS Terminal Receipt Text";
                OfferCode: Code[50];
            begin
                i := 0;

                if CustomerRec.Get("Customer No.") then begin
                    CustomerName := CustomerRec.Name;
                    GetCustomerDetails(CustomerRec);
                end;

                if ShowDiscountInfo = ShowDiscountInfo::"Summary information below Sub-total" then begin
                    PeriodicDiscountTEMP.Reset;
                    PeriodicDiscountTEMP.DeleteAll;
                    NoOfPeriodicDiscountTEMP := 0;
                    if ShowDiscountInfo = ShowDiscountInfo::"Summary information below Sub-total" then begin
                        TransDiscountEntry.Reset;
                        TransDiscountEntry.SetRange("Store No.", "Store No.");
                        TransDiscountEntry.SetRange("POS Terminal No.", "POS Terminal No.");
                        TransDiscountEntry.SetRange("Transaction No.", "Transaction No.");
                        if TransDiscountEntry.FindSet then
                            repeat
                                if TransDiscountEntry."Offer No." = '' then
                                    OfferCode := CopyStr(Format(TransDiscountEntry."Offer Type"), 1, MaxStrLen(PeriodicDiscountTEMP."No."))
                                else
                                    OfferCode := TransDiscountEntry."Offer No.";
                                if PeriodicDiscountTEMP.Get(OfferCode) then begin
                                    PeriodicDiscountTEMP."Discount Amount Value" := PeriodicDiscountTEMP."Discount Amount Value" +
                                      TransDiscountEntry."Discount Amount";
                                    PeriodicDiscountTEMP.Modify;
                                end
                                else begin
                                    Clear(PeriodicDiscountTEMP);
                                    PeriodicDiscountTEMP."No." := OfferCode;
                                    PeriodicDiscountTEMP.Description := Format(TransDiscountEntry."Offer Type");
                                    if TransDiscountEntry."Offer Type" = TransDiscountEntry."Offer Type"::Coupon then begin
                                        if CouponHeader.Get(TransDiscountEntry."Offer No.") then
                                            PeriodicDiscount.Description := CopyStr(CouponHeader.Description, 1, MaxStrLen(PeriodicDiscount.Description));
                                    end
                                    else
                                        if PeriodicDiscount.Get(TransDiscountEntry."Offer No.") then
                                            PeriodicDiscountTEMP.Description := PeriodicDiscount.Description;
                                    PeriodicDiscountTEMP."Discount Amount Value" := TransDiscountEntry."Discount Amount";
                                    PeriodicDiscountTEMP.Insert;
                                    NoOfPeriodicDiscountTEMP := NoOfPeriodicDiscountTEMP + 1;
                                end;
                            until TransDiscountEntry.Next = 0;
                    end;
                end;

                POSTerminalReceipt.SetRange(Relation, POSTerminalReceipt.Relation::Store);
                POSTerminalReceipt.SetRange(POSTerminalReceipt.Type, POSTerminalReceipt.Type::Top);
                POSTerminalReceipt.SetRange(Number, "Store No.");
                if POSTerminalReceipt.Find('-') then
                    repeat
                        i += 1;
                        POSTerminalReceiptTextArr[i] := POSTerminalReceipt."Receipt Text";
                    until POSTerminalReceipt.Next() = 0;

                // CustomerRec.Reset();
                //Clear(CustAddr);
                CustomerRec.SetRange("No.", "Customer No.");
                // if CustomerRec.FindFirst() then begin
                //     CustAddr[1] := CustomerRec.Address;
                //     CustAddr[2] := CustomerRec."Address 2";
                //     CustAddr[4] := CustomerRec."Country/Region Code";
                //     CustAddr[3] := CustomerRec.City;
                //     CustAddr[5] := 'VAT No.:' + CustomerRec."VAT Registration No.";
                //     CompressArray(CustAddr);
                // end;

                if ("Transaction Type" = "Transaction Type"::Sales) and ("Sale Is Return Sale" = false) then
                    ReportName := 'Fiscal Tax Invoice';

                if ("Transaction Type" = "Transaction Type"::Sales) and ("Sale Is Return Sale" = true) then
                    ReportName := 'Sales Credit Note';

                if "Transaction Type" = "Transaction Type"::Payment then
                    ReportName := 'Customer Deposit';

                if Store.Get("Transaction Header"."Store No.") then
                    StoreName := Store.Name;

                TransPaymentEntry.Reset();
                TransPaymentEntry.SetRange("Receipt No.", "Receipt No.");
                TransPaymentEntry.SetRange("Change Line", false);
                if TransPaymentEntry.FindFirst() then
                    if TransPaymentEntry."Currency Code" <> '' then
                        CurrencyCode := TransPaymentEntry."Currency Code"
                    else begin
                        GLSetup.Get();
                        CurrencyCode := GLSetup."LCY Code";
                    end;

                if "Sale Is Return Sale" then begin
                    RetailSetup.Get();
                    TransInfoCodeEntry.SetRange("Store No.", "Store No.");
                    TransInfoCodeEntry.SetRange("Transaction No.", "Transaction No.");
                    TransInfoCodeEntry.SetRange("POS Terminal No.", "POS Terminal No.");
                    TransInfoCodeEntry.SetRange("Staff ID", "Staff ID");
                    TransInfoCodeEntry.SetRange(Infocode, RetailSetup."Reason Code.REV.PM");
                    if TransInfoCodeEntry.FindFirst() then
                        ReturnReasonCode := TransInfoCodeEntry.Information;
                end;
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                field(ShowDiscountInfo; ShowDiscountInfo)
                {
                    ApplicationArea = All;
                    Caption = 'Show Discount Information';
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
        l_Page = 'Page';
        l_Total = 'Total';
        Customer = 'Customer';
        Account = 'Account';
        ItemNo = 'Item No.';
        ItemDescription = 'Item Description';
        VariantCode = 'Variant Code';
        Price = 'Price';
        Qty = 'Qty.';
        Discount = 'Discount';
        NetAmount = 'Net Amount';
        VAT = 'VAT No: ';
        Payment = 'Payments';
        Description = 'Description';
        TotalPayment = 'Total Payment';
        AccountDescription = 'Account Description';
        TenderType = 'Tender Type';
        ReturnReasonDescriptiom = 'Return Reason Code';
        RetrievedFromReceiptNo = 'Retrieved From Receipt No.';
        TermsAndConditions = 'Terms & Conditions Apply. See in-store for details.';
        // RevmaxSerialNo = 'Revmax Serial No: ';
        FiscalNo = 'Fiscal No: ';

        RevmaxSerialNo = 'Revmax Serial No: ';
        VerificationCode = 'Verification Code:';
        ReceiptVerificationText = 'You can verify this receipt manually at: https://fdmsapi.zimra.co.zw';
        ReceiptNo = 'Receipt No:';
        RevmaxDeviceSerialNo = '| Device Serial No.:';
        FiscalDayNo = 'Fiscal Day No:';
        FiscalDeviceID = '| Fiscal Device ID:';
    }
    trigger OnInitReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;

    local procedure GetCustomerDetails(var CustomerDetails: Record Customer)
    begin
        Clear(CustAddr);
        CustAddr[1] := CustomerDetails.Address;
        CustAddr[2] := CustomerDetails."Address 2";
        CustAddr[3] := CustomerDetails."Country/Region Code";
        CustAddr[4] := CustomerDetails.City;
        CustAddr[5] := 'VAT No.:' + CustomerDetails."VAT Registration No.";
        CustAddr[6] := 'TIN:' + CustomerDetails."BPN.REV.PM";
        CustAddr[7] := CustomerDetails."E-Mail";
        CompressArray(CustAddr);
    end;

    var
        RetailSetup: Record "Retail Setup";
        TransInfoCodeEntry: Record "Trans. Infocode Entry";
        GLSetup: Record "General Ledger Setup";
        Store: Record Store;
        TransPaymentEntry: Record "Trans. Payment Entry";
        ReportName: Text;
        POSTerminalReceiptTextArr: array[11] of Text[50];
        // FormatAddress: Codeunit "Format Address";
        CustAddr: array[8] of Text[100];
        CompanyInfo: Record "Company Information";
        CustomerRec: Record Customer;
        Item: Record Item;
        TenderTypeRec: Record "Tender Type";
        TenderTypeCardSetup: Record "Tender Type Card Setup";
        CurrencyExchRate: Record "Currency Exchange Rate";
        CustomerName: Text[100];
        CustomerTIN: Code[30];
        Address: Text[100];
        Address2: Text[50];
        Country: Code[30];
        City: Text[50];
        VATNo: Text[100];
        CustomerEmail: Text[50];
        ItemNo: Code[20];
        ItemName: Text[50];
        TenderType: Text[30];
        PayDescription: Text[30];
        ItemTotal: Decimal;
        AmountTendered: Decimal;
        IncExpAccName: Text[50];
        Text001: Label 'Total Discount';
        TotDiscText: Text[50];
        ShowDiscountInfo: Option "Summary information below Sub-total","Detail information for each line","No printing";
        PeriodicDiscountTEMP: Record "Periodic Discount" temporary;
        DiscountDescription: Text[100];
        PeriodicDiscount: Record "Periodic Discount";
        CouponHeader: Record "Coupon Header";
        NoOfPeriodicDiscountTEMP: Integer;
        i: Integer;
        Text002: Label 'Discount Summary:';
        TotalSummaryDisc: Decimal;
        HasTransPaymentEntryValues: Boolean;
        HasTransSalesEntryValues: Boolean;
        StoreName: Text[50];
        CurrencyCode: Code[10];
        ReturnReasonCode: Text[100];
        UnitPriceExclVAT: Decimal;
        AutoFormat: Codeunit "Auto Format";
}

