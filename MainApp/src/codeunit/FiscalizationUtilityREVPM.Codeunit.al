codeunit 50038 "Fiscalization Utility.REV.PM"
{
    Permissions = tabledata "Sales Invoice Header" = M, tabledata "Sales Cr.Memo Header" = M;
    trigger OnRun()
    begin
        FiscalizeAllPOSTransactions();
        FiscalizeAllSalesInvoices();
    end;

    var
        i: Record "POS Trans. Line";
        Store: Record Store;
        LSCTransactionHeader: Record "Transaction Header";
        LSCTransactionHeader1: Record "Transaction Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        GLSetup: Record "General Ledger Setup";
        VATPostingSetup: Record "VAT Posting Setup";
        POSTerminal: Record "POS Terminal";
        RetailUser: Record "Retail User";
        DocumentTotals: Codeunit "Document Totals";
        EPOSCtrl: Codeunit "EPOS Control Interface";
        POSTR: Codeunit "POS Transaction";
        // Level: Enum "Message Banner Level";
        Client: HttpClient;
        RequestContent: HttpContent;
        contentHeaders: HttpHeaders;
        ResponseMessage: HttpResponseMessage;
        Request: HttpRequestMessage;
        InvoiceComment: Text[50];
        VerifcationCode: Code[20];
        RevmaxDeviceID: Code[50];
        ReceiptNo: Code[20];
        ReceiptGlobalNo: Code[50];
        FiscalDay: Code[50];
        QRCodeGeneratorURL: Text[50];
        QRcode: Text;
        uri: Text[512];
        Ok: Boolean;
        ResponseText: Text;
        QRCodeURL: Text;
        QRText: Text;
        Multiplier: Integer;
        DocumentType: Option "Sales Invoice","Sales Cr Memo","POS Transaction";
        VATAmount: Decimal;
        ErrorErr: TextConst ENU = 'Error initializing connection to Revmax Device';
        ConnectionErrorErr: Label 'Connection to the Revmax Device failed with HttpResponse Code: %1', Comment = '%1 = HttpResponseMessage';
        FiscalDayClosedErr: TextConst ENU = 'Transaction error: Fiscal day is currently closed, run Z Report to open Fiscal Day';

    procedure FiscalizeAllPOSTransactions()
    begin
        RetailUser.Get(UserId);
        LSCTransactionHeader1.SetCurrentKey("Revmax Fiscalized.REV.PM", "Transaction Type", "Entry Status", "Store No.");
        LSCTransactionHeader1.SetRange("Store No.", RetailUser."Store No.");
        LSCTransactionHeader1.SetRange("Revmax Fiscalized.REV.PM", false);
        LSCTransactionHeader1.SetRange("Transaction Type", LSCTransactionHeader1."Transaction Type"::Sales);
        LSCTransactionHeader1.SetRange("Entry Status", LSCTransactionHeader1."Entry Status"::" ");
        if LSCTransactionHeader1.FindSet() then
            repeat
                SendPOSTransactionsToRevmax(LSCTransactionHeader1, true);
            until LSCTransactionHeader1.Next() = 0;
    end;

    procedure FiscalizeAllSalesInvoices()
    begin
        SalesInvoiceHeader.SetCurrentKey("Revmax Fiscalized.REV.PM");
        SalesInvoiceHeader.SetRange("Revmax Fiscalized.REV.PM", false);
        SalesInvoiceHeader.SetFilter("Store No.", '<>%1', '');
        if SalesInvoiceHeader.FindSet() then
            repeat
                SendSalesInvoiceTransactionsToRevmax(SalesInvoiceHeader);
            until SalesInvoiceHeader.Next() = 0;
    end;


    procedure SendSalesInvoiceTransactionsToRevmax(SalesInvoiceHeader: Record "Sales Invoice Header")
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        uselessSalesCrMemoHeader: Record "Sales Cr.Memo Header";
        uselessSalesCrMemoLine: Record "Sales Cr.Memo Line";
        uselessPOSTR: Record "POS Transaction";
        SalesInvoiceJsonText: Text;
        JObject: JsonObject;
        JA_Items: JsonArray;
        JA_Currencies: JsonArray;
        AmountIncludingVAT: Decimal;
        Amount: Decimal;
    begin
        Store.Get(SalesInvoiceHeader."Store No."); //Make sure all Sales Invoices have a Store No. before Invoice Posting
        if not Store."Revmax Enabled.REV.PM" then
            exit;

        GLSetup.Get();
        if SalesInvoiceHeader."Currency Code" <> '' then
            JObject.Add('currency', SalesInvoiceHeader."Currency Code")
        else
            JObject.Add('currency', GLSetup."LCY Code");
        JObject.Add('branchName', SalesInvoiceHeader."Store No.");
        JObject.Add('invoiceNumber', SalesInvoiceHeader."No.");

        GetCustomerDetails(JObject, SalesInvoiceHeader."Sell-to Customer No.");

        SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
        SalesInvoiceLine.FindFirst();
        JObject.Add('invoiceAmount', GetInvoiceAmount(SalesInvoiceHeader));
        Evaluate(AmountIncludingVAT, GetInvoiceAmount(SalesInvoiceHeader));
        Evaluate(Amount, GetAmount(SalesInvoiceHeader));
        JObject.Add('invoiceTaxAmount', Format(AmountIncludingVAT - Amount));
        JObject.Add('istatus', '01');
        JObject.Add('cashier', SalesInvoiceHeader."User ID");

        Clear(InvoiceComment);
        InvoiceComment := ' ';
        JObject.Add('invoiceComment', InvoiceComment);

        CreateItemsXML(JA_Items, SalesInvoiceHeader, SalesInvoiceLine, uselessSalesCrMemoHeader, uselessSalesCrMemoLine, DocumentType::"Sales Invoice");
        JObject.Add('itemsXml', JA_Items);

        CreateCurrenciesXML(JA_Currencies, SalesInvoiceHeader, uselessSalesCrMemoHeader, DocumentType::"Sales Invoice");
        JObject.Add('currenciesXml', JA_Currencies);

        JObject.WriteTo(SalesInvoiceJsonText);
        GetDebugText(Store."No.", SalesInvoiceJsonText);

        Clear(VerifcationCode);
        Clear(QRCodeURL);
        Clear(QRCodeGeneratorURL);
        Clear(uri);
        uri := Store."TransactM.REV.PM";
        Ok := POSTTransactionsToRevmax(uri, SalesInvoiceJsonText, VerifcationCode, QRText, ResponseText, false);
        GetDebugText(Store."No.", ResponseText);
        QRCodeGeneratorURL := 'http://api.qrserver.com/v1/create-qr-code/?data=';
        QRCodeURL := QRCodeGeneratorURL + QRText;

        if Ok then
            WriteTransactionRevmaxSignature(ResponseText, SalesInvoiceHeader, uselessSalesCrMemoHeader, DocumentType::"Sales Invoice", VerifcationCode, QRCodeURL);
    end;

    procedure SendSalesCrMemoTransactionsToRevmax(SalesCrMemoHeader: Record "Sales Cr.Memo Header")
    var
        uselessSalesInvoiceLine: Record "Sales Invoice Line";
        uselessSalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        SalesCrMemoJsonText: Text;
        JObject: JsonObject;
        JA_Items: JsonArray;
        JA_Currencies: JsonArray;
        AmountIncludingVAT: Decimal;
        Amount: Decimal;
    begin
        Store.Get(SalesCrMemoHeader."Store No."); //Make sure all Sales Invoices have a Store No. before Invoice Posting
        if not Store."Revmax Enabled.REV.PM" then
            exit;

        GLSetup.Get();
        if SalesCrMemoHeader."Currency Code" <> '' then
            JObject.Add('currency', SalesCrMemoHeader."Currency Code")
        else
            JObject.Add('currency', GLSetup."LCY Code");
        JObject.Add('branchName', SalesCrMemoHeader."Store No.");
        JObject.Add('invoiceNumber', SalesCrMemoHeader."No.");

        GetCustomerDetails(JObject, SalesCrMemoHeader."Sell-to Customer No.");

        SalesCrMemoLine.SetRange("Document No.", SalesCrMemoHeader."No.");
        SalesCrMemoLine.FindFirst();
        JObject.Add('invoiceAmount', GetCrMemoInvoiceAmount(SalesCrMemoHeader));
        Evaluate(AmountIncludingVAT, GetCrMemoInvoiceAmount(SalesCrMemoHeader));
        Evaluate(Amount, GetCrMemoAmount(SalesCrMemoHeader));
        JObject.Add('invoiceTaxAmount', Format(AmountIncludingVAT - Amount));
        JObject.Add('istatus', '02');
        JObject.Add('cashier', SalesCrMemoHeader."User ID");
        if SalesCrMemoHeader."Applies-to Doc. No." <> '' then
            JObject.Add('invoiceComment', SalesCrMemoHeader."Applies-to Doc. No.")
        else
            JObject.Add('invoiceComment', SalesCrMemoHeader."Invoice No.REV.PM");

        CreateItemsXML(JA_Items, uselessSalesInvoiceHeader, uselessSalesInvoiceLine, SalesCrMemoHeader, SalesCrMemoLine, DocumentType::"Sales Cr Memo");
        JObject.Add('itemsXml', JA_Items);

        CreateCurrenciesXML(JA_Currencies, uselessSalesInvoiceHeader, SalesCrMemoHeader, DocumentType::"Sales Invoice");
        JObject.Add('currenciesXml', JA_Currencies);

        JObject.WriteTo(SalesCrMemoJsonText);
        GetDebugText(Store."No.", SalesCrMemoJsonText);

        Clear(VerifcationCode);
        Clear(QRCodeURL);
        Clear(QRCodeGeneratorURL);
        Clear(uri);
        uri := Store."TransactM.REV.PM";
        Ok := POSTTransactionsToRevmax(uri, SalesCrMemoJsonText, VerifcationCode, QRText, ResponseText, false);
        GetDebugText(Store."No.", ResponseText);
        QRCodeGeneratorURL := 'http://api.qrserver.com/v1/create-qr-code/?data=';
        QRCodeURL := QRCodeGeneratorURL + QRText;

        if Ok then
            WriteTransactionRevmaxSignature(ResponseText, uselessSalesInvoiceHeader, SalesCrMemoHeader, DocumentType::"Sales Cr Memo", VerifcationCode, QRCodeURL);
    end;

    procedure SendPOSTransactionsToRevmax(TransactionHeader: Record "Transaction Header"; IsFromTransactionRegister: Boolean)
    var
        Staff: Record Staff;
        OldTransHeader: Record "Transaction Header";
        uselessSalesInvoiceLine: Record "Sales Invoice Line";
        uselessSalesInvoiceHeader: Record "Sales Invoice Header";
        uselessSalesCrMemoLine: Record "Sales Cr.Memo Line";
        uselessSalesCrMemoHeader: Record "Sales Cr.Memo Header";
        TransPaymentEntry: Record "Trans. Payment Entry";
        CurrencyExchangeRate: Record "Currency Exchange Rate";
        JObject: JsonObject;
        JA_Items: JsonArray;
        JA_Currencies: JsonArray;
        POSTransactionJsonText: Text;
        IsFromPOS: Boolean;
    begin
        if (TransactionHeader."Transaction Type" <> TransactionHeader."Transaction Type"::Sales) and (TransactionHeader."Entry Status" <> TransactionHeader."Entry Status"::" ") then
            exit;

        if TransactionHeader."Customer Order ID" <> '' then
            if TransactionHeader.Payment <> 0 then
                exit;

        Store.Get(TransactionHeader."Store No.");
        if not Store."Revmax Enabled.REV.PM" then
            exit;

        if TransactionHeader."Income/Exp. Amount" <> 0 then
            exit;

        GLSetup.Get();
        if TransactionHeader."Customer Order ID" <> '' then begin
            OldTransHeader.SetRange("Customer Order ID", TransactionHeader."Customer Order ID");
            OldTransHeader.SetFilter(Payment, '<>%1', 0);
            if OldTransHeader.FindFirst() then;
        end
        else
            OldTransHeader := TransactionHeader;
        TransPaymentEntry.SetRange("Transaction No.", OldTransHeader."Transaction No.");
        TransPaymentEntry.SetRange("Receipt No.", OldTransHeader."Receipt No.");
        // TransPaymentEntry.SetLoadFields("Currency Code", "Amount in Currency");
        if TransPaymentEntry.FindFirst() then
            if TransPaymentEntry."Currency Code" <> '' then
                JObject.Add('currency', TransPaymentEntry."Currency Code")//fix here to get transpayment entry
            else
                JObject.Add('currency', GLSetup."LCY Code");
        POSTerminal.Get(TransactionHeader."POS Terminal No.");
        JObject.Add('branchName', POSTerminal."No.");
        JObject.Add('invoiceNumber', TransactionHeader."Receipt No.");

        GetCustomerDetails(JObject, TransactionHeader."Customer No.", TransactionHeader);
        JObject.Add('invoiceAmount', GetPOSTransactionTotalAmount(TransactionHeader));
        JObject.Add('invoiceTaxAmount', GetPOSTransactionVATAmount(TransactionHeader));

        if not TransactionHeader."Sale Is Return Sale" then
            JObject.Add('istatus', '01')
        else
            JObject.Add('istatus', '02');

        if Staff.Get(TransactionHeader."Staff ID") then
            JObject.Add('cashier', Staff."First Name" + ' ' + Staff."Last Name");

        Clear(InvoiceComment);
        InvoiceComment := ' ';
        if not TransactionHeader."Sale Is Return Sale" then
            JObject.Add('invoiceComment', InvoiceComment)
        else
            JObject.Add('invoiceComment', TransactionHeader."Retrieved from Receipt No.");

        LSCTransactionHeader := TransactionHeader;
        CreateItemsXML(JA_Items, uselessSalesInvoiceHeader, uselessSalesInvoiceLine, uselessSalesCrMemoHeader, uselessSalesCrMemoLine, DocumentType::"POS Transaction");
        JObject.Add('itemsXml', JA_Items);

        CreateCurrenciesXML(JA_Currencies, uselessSalesInvoiceHeader, uselessSalesCrMemoHeader, DocumentType::"POS Transaction");
        JObject.Add('currenciesXml', JA_Currencies);

        JObject.WriteTo(POSTransactionJsonText);
        GetDebugText(Store."No.", POSTransactionJsonText);

        Clear(VerifcationCode);
        uri := Store."TransactM.REV.PM";
        if IsFromTransactionRegister then
            IsFromPOS := false
        else
            IsFromPOS := true;
        Ok := POSTTransactionsToRevmax(uri, POSTransactionJsonText, VerifcationCode, QRText, ResponseText, IsFromPOS);
        GetDebugText(Store."No.", ResponseText);
        QRCodeGeneratorURL := 'http://api.qrserver.com/v1/create-qr-code/?data=';
        QRCodeURL := QRCodeGeneratorURL + QRText;
        // QRCodeURL := QRText;
        // BarcodeFontProvider2D := Enum::"Barcode Font Provider 2D"::IDAutomation2D;
        // BarcodeSymbology2D := Enum::"Barcode Symbology 2D"::"QR-Code";
        // QRCodeURL := CopyStr(BarcodeFontProvider2D.EncodeFont(QR, BarcodeSymbology2D), 1, MaxStrLen(QRCodeURL));


        if Ok then
            WriteTransactionRevmaxSignature(ResponseText, uselessSalesInvoiceHeader, uselessSalesCrMemoHeader, DocumentType::"POS Transaction", VerifcationCode, QRCodeURL);
    end;

    local procedure GetInvoiceAmount(SalesInvoiceHeader: Record "Sales Invoice Header") InvoiceAmount: Text;
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        i: Decimal;
        DiscountAmount: Decimal;
        UnitPriceExclVAT: Decimal;
        UnitPriceInclVAT: Decimal;
    begin
        Clear(InvoiceAmount);
        SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
        if SalesInvoiceLine.FindSet() then
            repeat
                DocumentTotals.CalculatePostedSalesInvoiceTotals(SalesInvoiceHeader, VATAmount, SalesInvoiceLine);
                DiscountAmount := (SalesInvoiceLine."Line Discount %" / 100) * SalesInvoiceLine."Unit Price";
                UnitPriceExclVAT := (SalesInvoiceLine."Unit Price") - DiscountAmount;
                if SalesInvoiceHeader."Prices Including VAT" then
                    UnitPriceInclVAT := UnitPriceExclVAT
                else
                    UnitPriceInclVAT := UnitPriceExclVAT + (UnitPriceExclVAT * (SalesInvoiceLine."VAT %" / 100));
                i += Round(UnitPriceInclVAT, 0.01, '=') * SalesInvoiceLine.Quantity;
            until SalesInvoiceLine.Next() = 0;
        InvoiceAmount := Format(i, 0, '<Precision,2:2><Standard Format,0>');
    end;

    local procedure GetCrMemoInvoiceAmount(SalesCrMemoHeader: Record "Sales Cr.Memo Header") InvoiceAmount: Text;
    var
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        i: Decimal;
        DiscountAmount: Decimal;
        UnitPriceExclVAT: Decimal;
        UnitPriceInclVAT: Decimal;
    begin
        Clear(InvoiceAmount);
        SalesCrMemoLine.SetRange("Document No.", SalesCrMemoHeader."No.");
        if SalesCrMemoLine.FindSet() then
            repeat
                DocumentTotals.CalculatePostedSalesCreditMemoTotals(SalesCrMemoHeader, VATAmount, SalesCrMemoLine);
                DiscountAmount := (SalesCrMemoLine."Line Discount %" / 100) * SalesCrMemoLine."Unit Price";
                UnitPriceExclVAT := (SalesCrMemoLine."Unit Price") - DiscountAmount;
                if SalesCrMemoHeader."Prices Including VAT" then
                    UnitPriceInclVAT := UnitPriceExclVAT
                else
                    UnitPriceInclVAT := UnitPriceExclVAT + (UnitPriceExclVAT * (SalesCrMemoLine."VAT %" / 100));
                i += Round(UnitPriceInclVAT, 0.01, '=') * SalesCrMemoLine.Quantity;
            until SalesCrMemoLine.Next() = 0;
        i := i * -1;
        InvoiceAmount := Format(i, 0, '<Precision,2:2><Standard Format,0>');
    end;

    local procedure GetAmount(SalesInvoiceHeader: Record "Sales Invoice Header") Amount: Text;
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        i: Decimal;
    begin
        Clear(Amount);
        DocumentTotals.CalculatePostedSalesInvoiceTotals(SalesInvoiceHeader, VATAmount, SalesInvoiceLine);
        SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
        if SalesInvoiceLine.FindSet() then
            repeat
                i += SalesInvoiceLine.Amount;
            until SalesInvoiceLine.Next() = 0;
        Amount := Format(i, 0, '<Precision,2:2><Standard Format,0>');
    end;

    local procedure GetCrMemoAmount(SalesCrMemoHeader: Record "Sales Cr.Memo Header") Amount: Text;
    var
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        i: Decimal;
    begin
        Clear(Amount);
        DocumentTotals.CalculatePostedSalesCreditMemoTotals(SalesCrMemoHeader, VATAmount, SalesCrMemoLine);
        SalesCrMemoLine.SetRange("Document No.", SalesCrMemoHeader."No.");
        if SalesCrMemoLine.FindSet() then
            repeat
                i += SalesCrMemoLine.Amount;
            until SalesCrMemoLine.Next() = 0;
        i := i * -1;
        Amount := Format(i, 0, '<Precision,2:2><Standard Format,0>');
    end;

    local procedure GetPOSTransactionTotalAmount(TransHeader: Record "Transaction Header") Amount: Text;
    var
        TransSalesEntry: Record "Trans. Sales Entry";
        i: Decimal;
        UnitPriceExclVAT: Decimal;
        UnitPriceInclVAT: Decimal;
        VATAmount: Decimal;
    // DiscountAmount: Decimal;
    begin
        TransSalesEntry.SetCurrentKey("Transaction No.", "Receipt No.", "Store No.", "POS Terminal No.");
        TransSalesEntry.SetRange("Transaction No.", TransHeader."Transaction No.");
        TransSalesEntry.SetRange("Receipt No.", TransHeader."Receipt No.");
        TransSalesEntry.SetRange("Store No.", TransHeader."Store No.");
        TransSalesEntry.SetRange("POS Terminal No.", TransHeader."POS Terminal No.");
        if TransSalesEntry.FindSet() then
            repeat
                // DiscountAmount := (TransSalesEntry."Discount %" / 100) * TransSalesEntry."Price";
                if not TransHeader."Sale Is Return Sale" then
                    UnitPriceExclVAT := TransSalesEntry."Price" //- DiscountAmount
                else
                    UnitPriceExclVAT := TransSalesEntry."Price"; //+ DiscountAmount;
                UnitPriceInclVAT := UnitPriceExclVAT * GetExchangeRate(TransHeader);
                i += Abs(Round(UnitPriceInclVAT, 0.01, '=') * TransSalesEntry.Quantity);
            until TransSalesEntry.Next() = 0;
        if TransHeader."Sale Is Return Sale" then
            i := i * -1;
        Amount := Format(i, 0, '<Precision,2:2><Standard Format,0>');
    end;

    local procedure GetPOSTransactionVATAmount(TransHeader: Record "Transaction Header") Amount: Text;
    var
        TransSalesEntry: Record "Trans. Sales Entry";
        i: Decimal;
        VATAmount: Decimal;
    begin
        TransSalesEntry.SetCurrentKey("Transaction No.", "Receipt No.", "Store No.", "POS Terminal No.");
        TransSalesEntry.SetRange("Transaction No.", TransHeader."Transaction No.");
        TransSalesEntry.SetRange("Receipt No.", TransHeader."Receipt No.");
        TransSalesEntry.SetRange("Store No.", TransHeader."Store No.");
        TransSalesEntry.SetRange("POS Terminal No.", TransHeader."POS Terminal No.");
        if TransSalesEntry.FindSet() then
            repeat
                if TransSalesEntry."VAT Amount" <> 0 then
                    VATAmount := Abs(15.5 / 100 * TransSalesEntry."Net Amount") //* TransSalesEntry.Quantity)
                else
                    Clear(VATAmount);
                i += VATAmount * GetExchangeRate(TransHeader);
            until TransSalesEntry.Next() = 0;
        Amount := Format(i, 0, '<Precision,2:2><Standard Format,0>');
    end;

    local procedure GetCustomerDetails(var JObject: JsonObject; CustomerNo: Code[20])
    var
        TH: Record "Transaction Header";
    begin
        GetCustomerDetails(JObject, CustomerNo, TH);
    end;

    local procedure GetCustomerDetails(var JObject: JsonObject; CustomerNo: Code[20]; TransactionHeader: Record "Transaction Header")
    var
        Customer: Record Customer;
        CustomerName: Text[250];
    begin
        if Customer.Get(CustomerNo) then;
        if TransactionHeader."Receipt No." = '' then begin
            JObject.Add('customerName', Customer.Name);
            JObject.Add('customerVatNumber', Customer."VAT Registration No.");
            JObject.Add('customerAddress', Customer.Address);
            if Customer."Phone No." <> '' then
                JObject.Add('customerTelephone', Customer."Phone No.")
            else
                JObject.Add('customerTelephone', Customer."Mobile Phone No.");
            JObject.Add('customerEmail', Customer."E-Mail");
            JObject.Add('customerBPN', Customer."BPN.REV.PM");
        end else //begin
            if TransactionHeader."Walk-In Cust Name.PM.BS" = '' then begin
                // if (Customer."VAT Registration No." = '') or (Customer.Address = '') or (Customer."BPN.REV.PM" = '') or ((Customer."Phone No." = '') and (Customer."Mobile Phone No." = '')) then begin //put it back
                //     CustomerName := '';
                //     JObject.Add('customerName', CustomerName);
                // end
                // else
                CustomerName := Customer.Name;


                // if CustomerName = '' then begin
                //     JObject.Add('customerVatNumber', '');
                //     JObject.Add('customerAddress', '');
                //     JObject.Add('customerTelephone', '');
                //     JObject.Add('customerBPN', '');
                // end
                // else
                // begin
                JObject.Add('customerName', CustomerName);
                JObject.Add('customerVatNumber', Customer."VAT Registration No.");
                JObject.Add('customerAddress', Customer.Address);
                if Customer."Phone No." <> '' then
                    JObject.Add('customerTelephone', Customer."Phone No.")
                else
                    JObject.Add('customerTelephone', Customer."Mobile Phone No.");
                JObject.Add('customerEmail', Customer."E-Mail");
                JObject.Add('customerBPN', Customer."BPN.REV.PM");
                // end;
            end else
                if TransactionHeader."Walk-In Cust Name.PM.BS" <> '' then begin
                    JObject.Add('customerName', TransactionHeader."Walk-In Cust Name.PM.BS");
                    JObject.Add('customerVatNumber', TransactionHeader."Walk-In Cust VAT.PM.BS");
                    JObject.Add('customerAddress', TransactionHeader."Walk-In Cust Address.PM.BS");
                    JObject.Add('customerTelephone', TransactionHeader."Walk-In Cust Phone.PM.BS");
                    JObject.Add('customerEmail', Customer."E-Mail");
                    JObject.Add('customerBPN', TransactionHeader."Walk-In Cust TIN.PM.BS");
                end;
    end;

    // end;

    local procedure CreateItemsXML(var JA_Items: JsonArray; SalesInvoiceHeader: Record "Sales Invoice Header"; SalesInvoiceLine: Record "Sales Invoice Line"; SalesCRMemoHeader: Record "Sales Cr.Memo Header";
                                    SalesCRMemoLine: Record "Sales Cr.Memo Line"; DocType: Option "Sales Invoice","Sales Cr Memo","POS Transaction")
    var
        Item: Record Item;
        GL: Record "G/L Account";
        LSCTransSalesEntry: Record "Trans. Sales Entry";
        JO_Items: JsonObject;
        Counter: Integer;
        UnitPriceInclVAT: Decimal;
        // DiscountAmount: Decimal;
        UnitPriceExclVAT: Decimal;
    begin
        Clear(Multiplier);
        Clear(Counter);
        Multiplier := -1;
        case DocType of
            DocType::"Sales Invoice":
                begin
                    SalesInvoiceLine.Reset();
                    SalesInvoiceLine.SetFilter(Type, '%1|%2', SalesInvoiceLine.Type::Item, SalesInvoiceLine.Type::"G/L Account");
                    SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
                    if SalesInvoiceLine.FindSet() then
                        repeat
                            Clear(JO_Items);
                            Item.Reset();
                            Counter += 1;
                            JO_Items.Add('hh', Format(Counter));
                            case SalesInvoiceLine.Type of
                                SalesInvoiceLine.Type::Item:
                                    // begin
                                    // JO_Items.Add('itemcode', CopyStr(SalesInvoiceLine."No.", 1, 8));
                                    if Item.Get(SalesInvoiceLine."No.") then begin
                                        JO_Items.Add('itemcode', CopyStr(SalesInvoiceLine."No.", 1, 8));
                                        JO_Items.Add('itemnamE1', Item.Description);
                                        if Item."Description 2" <> '' then
                                            JO_Items.Add('itemnamE2', Item."Description 2")
                                        else
                                            JO_Items.Add('itemnamE2', 'null');
                                    end;
                                // end;
                                SalesInvoiceLine.Type::"G/L Account":
                                    // begin
                                    // JO_Items.Add('itemcode', CopyStr(SalesInvoiceLine."No.", 1, 8));
                                    if GL.Get(SalesInvoiceLine."No.") then begin
                                        JO_Items.Add('itemcode', CopyStr(SalesInvoiceLine."No.", 1, 8));
                                        JO_Items.Add('itemname1', GL.Name);
                                        JO_Items.Add('itemname2', 'null');
                                    end;
                            // end;
                            end;
                            DocumentTotals.CalculatePostedSalesInvoiceTotals(SalesInvoiceHeader, VATAmount, SalesInvoiceLine);
                            UnitPriceExclVAT := (SalesInvoiceLine."Unit Price");
                            if SalesInvoiceHeader."Prices Including VAT" then
                                UnitPriceInclVAT := UnitPriceExclVAT
                            else
                                UnitPriceInclVAT := UnitPriceExclVAT + (UnitPriceExclVAT * (15.5 / 100));


                            JO_Items.Add('qty', Format(SalesInvoiceLine.Quantity));
                            JO_Items.Add('amt', Format((Round(UnitPriceInclVAT, 0.01, '=') * SalesInvoiceLine.Quantity), 0, '<Precision,2:2><Standard Format,0>'));
                            JO_Items.Add('tax', Format(SalesInvoiceLine."Amount Including VAT" - SalesInvoiceLine.Amount));
                            VATPostingSetup.Get(Item."VAT Bus. Posting Gr. (Price)", Item."VAT Prod. Posting Group");
                            JO_Items.Add('taxr', Format(VATPostingSetup."VAT %" / 100));
                            if SalesInvoiceHeader."Prices Including VAT" then
                                JO_Items.Add('price', Format((SalesInvoiceLine."Unit Price" - ((SalesInvoiceLine."Line Discount %" / 100) * SalesInvoiceLine."Unit Price")), 0, '<Precision,2:2><Standard Format,0>'))
                            else
                                JO_Items.Add('price', Format(UnitPriceInclVAT, 0, '<Precision,2:2><Standard Format,0>'));

                            JA_Items.Add(JO_Items);
                        until SalesInvoiceLine.Next() = 0;
                end;
            DocType::"Sales Cr Memo":
                begin
                    SalesCRMemoLine.Reset();
                    SalesCRMemoLine.SetRange("Document No.", SalesCRMemoHeader."No.");
                    SalesCRMemoLine.SetFilter(Type, '<>%1', SalesCRMemoLine.Type::" ");
                    if SalesCRMemoLine.FindSet() then
                        repeat
                            Clear(JO_Items);
                            Item.Reset();
                            Counter += 1;
                            JO_Items.Add('hh', Format(Counter));
                            case SalesCRMemoLine.Type of
                                SalesCRMemoLine.Type::Item:
                                    // begin
                                    // JO_Items.Add('itemcode', CopyStr(SalesCRMemoLine."No.", 1, 8));
                                    if Item.Get(SalesCRMemoLine."No.") then begin
                                        JO_Items.Add('itemcode', SalesCRMemoLine."No.");
                                        JO_Items.Add('itemnamE1', Item.Description);
                                        if Item."Description 2" <> '' then
                                            JO_Items.Add('itemnamE2', Item."Description 2")
                                        else
                                            JO_Items.Add('itemnamE2', 'null');
                                    end;
                                // end;
                                SalesCRMemoLine.Type::"G/L Account":
                                    // begin
                                    //     JO_Items.Add('itemcode', CopyStr(SalesCRMemoLine."No.", 1, 8));
                                    if GL.Get(SalesCRMemoLine."No.") then begin
                                        JO_Items.Add('itemcode', SalesCRMemoLine."No.");
                                        JO_Items.Add('itemnamE1', GL.Name);
                                        JO_Items.Add('itemnamE2', 'null');
                                    end;
                            // end;
                            end;
                            VATPostingSetup.Get(Item."VAT Bus. Posting Gr. (Price)", Item."VAT Prod. Posting Group");

                            DocumentTotals.CalculatePostedSalesCreditMemoTotals(SalesCRMemoHeader, VATAmount, SalesCRMemoLine);
                            UnitPriceExclVAT := (SalesCRMemoLine."Unit Price");
                            UnitPriceInclVAT := UnitPriceExclVAT + (UnitPriceExclVAT * (VATPostingSetup."VAT %" / 100));

                            JO_Items.Add('qty', Format(SalesCRMemoLine.Quantity));
                            JO_Items.Add('amt', Format(((Round(UnitPriceInclVAT, 0.01, '=') * SalesCRMemoLine.Quantity) * Multiplier), 0, '<Precision,2:2><Standard Format,0>'));
                            JO_Items.Add('tax', Format((SalesCRMemoLine."Amount Including VAT" - SalesCRMemoLine.Amount) * Multiplier));
                            JO_Items.Add('taxr', Format(VATPostingSetup."VAT %" / 100));
                            if SalesCRMemoHeader."Prices Including VAT" then
                                JO_Items.Add('price', Format((SalesCRMemoLine."Unit Price" * Multiplier), 0, '<Precision,2:2><Standard Format,0>'))
                            else
                                JO_Items.Add('price', Format((((SalesCRMemoLine."Unit Price") + (SalesCRMemoLine."Unit Price" * (SalesCRMemoLine."VAT %" / 100))) * Multiplier), 0, '<Precision,2:2><Standard Format,0>'));
                            JA_Items.Add(JO_Items);
                        until SalesCRMemoLine.Next() = 0;
                end;
            DocType::"POS Transaction":
                begin
                    LSCTransSalesEntry.SetCurrentKey("Transaction No.", "Receipt No.", "Store No.", "POS Terminal No.");
                    LSCTransSalesEntry.SetRange("Transaction No.", LSCTransactionHeader."Transaction No.");
                    LSCTransSalesEntry.SetRange("Receipt No.", LSCTransactionHeader."Receipt No.");
                    LSCTransSalesEntry.SetRange("Store No.", LSCTransactionHeader."Store No.");
                    LSCTransSalesEntry.SetRange("POS Terminal No.", LSCTransactionHeader."POS Terminal No.");
                    if LSCTransSalesEntry.FindSet() then
                        repeat
                            Clear(JO_Items);
                            Item.Reset();
                            Counter += 1;
                            JO_Items.Add('hh', Format(Counter));
                            // JO_Items.Add('itemcode', CopyStr(LSCTransSalesEntry."Item No.", 1, 8));
                            if Item.Get(LSCTransSalesEntry."Item No.") then begin
                                JO_Items.Add('itemcode', LSCTransSalesEntry."Item No.");
                                JO_Items.Add('itemnamE1', Item.Description);
                                if Item."Description 2" <> '' then
                                    JO_Items.Add('itemnamE2', Item."Description 2")
                                else
                                    JO_Items.Add('itemnamE2', 'null');
                            end;
                            UnitPriceExclVAT := (LSCTransSalesEntry."Price");
                            UnitPriceInclVAT := UnitPriceExclVAT;

                            JO_Items.Add('qty', Format(Abs(LSCTransSalesEntry.Quantity)));
                            if not LSCTransactionHeader."Sale Is Return Sale" then
                                JO_Items.Add('price', Format(UnitPriceInclVAT * GetExchangeRate(LSCTransactionHeader), 0, '<Precision,2:2><Standard Format,0>'))
                            else
                                JO_Items.Add('price', Format(((LSCTransSalesEntry.Price) * Multiplier) * GetExchangeRate(LSCTransactionHeader), 0, '<Precision,2:2><Standard Format,0>'));
                            if not LSCTransactionHeader."Sale Is Return Sale" then
                                JO_Items.Add('amt', Format((((UnitPriceInclVAT * LSCTransSalesEntry.Quantity) * Multiplier) * GetExchangeRate(LSCTransactionHeader)), 0, '<Precision,2:2><Standard Format,0>'))
                            else
                                JO_Items.Add('amt', Format(((((LSCTransSalesEntry.Price) * LSCTransSalesEntry.Quantity) * Multiplier) * GetExchangeRate(LSCTransactionHeader)), 0, '<Precision,2:2><Standard Format,0>'));
                            JO_Items.Add('tax', Format((LSCTransSalesEntry."VAT Amount" * Multiplier) * GetExchangeRate(LSCTransactionHeader)));
                            VATPostingSetup.Get(Item."VAT Bus. Posting Gr. (Price)", Item."VAT Prod. Posting Group");
                            JO_Items.Add('taxr', Format(VATPostingSetup."VAT %" / 100));
                            JA_Items.Add(JO_Items);
                        until LSCTransSalesEntry.Next() = 0;
                end;
        end;
    end;

    local procedure GetExchangeRate(TransH: Record "Transaction Header") ExchangeRate: Decimal
    var
        CurrencyExchangeRate: Record "Currency Exchange Rate";
        TransPayEntry: Record "Trans. Payment Entry";
    begin
        TransPayEntry.SetRange("Receipt No.", TransH."Receipt No.");
        TransPayEntry.SetRange("Change Line", false);
        TransPayEntry.SetFilter("Currency Code", '<>%1', '');
        if TransPayEntry.FindFirst() then begin
            CurrencyExchangeRate.SetFilter("Currency Code", TransPayEntry."Currency Code");
            if CurrencyExchangeRate.FindLast() then
                ExchangeRate := CurrencyExchangeRate."Exchange Rate Amount";
        end else
            ExchangeRate := 1;
    end;

    local procedure CreateCurrenciesXML(var JA_Currencies: JsonArray; SalesInvoiceHeader: Record "Sales Invoice Header"; SalesCRMemoHeader: Record "Sales Cr.Memo Header";
                                        DocType: Option "Sales Invoice","Sales Cr Memo","POS Transaction")
    var
        LSCTransPaymentEntry: Record "Trans. Payment Entry";
        LSCTenderTypeSetup: Record "Tender Type Setup";
        OldTransHeader: Record "Transaction Header";
        JO_Currencies: JsonObject;
        AmountInCurrency: Decimal;
    begin
        Clear(AmountInCurrency);
        GLSetup.Get();
        case DocType of
            DocType::"Sales Invoice":
                begin
                    if SalesInvoiceHeader."Currency Code" = '' then
                        JO_Currencies.Add('name', GLSetup."LCY Code")
                    else
                        JO_Currencies.Add('name', SalesInvoiceHeader."Currency Code");
                    JO_Currencies.Add('amount', Format(GetInvoiceAmount(SalesInvoiceHeader)));
                    JO_Currencies.Add('rate', '1');
                    JA_Currencies.Add(JO_Currencies);
                end;
            DocType::"Sales Cr Memo":
                begin
                    if SalesCRMemoHeader."Currency Code" = '' then
                        JO_Currencies.Add('name', GLSetup."LCY Code")
                    else
                        JO_Currencies.Add('name', SalesCRMemoHeader."Currency Code");
                    JO_Currencies.Add('amount', Format(GetCrMemoInvoiceAmount(SalesCRMemoHeader)));
                    JO_Currencies.Add('rate', '1');
                    JA_Currencies.Add(JO_Currencies);
                end;
            DocType::"POS Transaction":
                begin
                    Clear(JO_Currencies);
                    if LSCTransactionHeader."Customer Order ID" <> '' then begin
                        OldTransHeader.SetRange("Customer Order ID", LSCTransactionHeader."Customer Order ID");
                        OldTransHeader.SetRange("Store No.", LSCTransactionHeader."Store No.");
                        OldTransHeader.SetFilter(Payment, '<>%1', 0);
                    end
                    else begin
                        OldTransHeader.SetRange("Transaction No.", LSCTransactionHeader."Transaction No.");
                        OldTransHeader.SetRange("Receipt No.", LSCTransactionHeader."Receipt No.");
                        OldTransHeader.SetRange("Store No.", LSCTransactionHeader."Store No.");
                        OldTransHeader.SetRange("POS Terminal No.", LSCTransactionHeader."POS Terminal No.");
                    end;

                    if OldTransHeader.FindFirst() then begin
                        LSCTransPaymentEntry.SetCurrentKey("Transaction No.", "Receipt No.", "POS Terminal No.", "Store No.");
                        LSCTransPaymentEntry.SetRange("Transaction No.", OldTransHeader."Transaction No.");
                        LSCTransPaymentEntry.SetRange("Receipt No.", OldTransHeader."Receipt No.");
                        LSCTransPaymentEntry.SetRange("Store No.", OldTransHeader."Store No.");
                        LSCTransPaymentEntry.SetRange("POS Terminal No.", OldTransHeader."POS Terminal No.");
                        LSCTransPaymentEntry.SetRange("Change Line", false);
                        if LSCTransPaymentEntry.FindSet() then
                            repeat
                                AmountInCurrency += LSCTransPaymentEntry."Amount in Currency";
                            until LSCTransPaymentEntry.Next() = 0;

                        LSCTransPaymentEntry.Reset();
                        LSCTransPaymentEntry.SetCurrentKey("Transaction No.", "Receipt No.", "POS Terminal No.", "Store No.");
                        LSCTransPaymentEntry.SetRange("Transaction No.", OldTransHeader."Transaction No.");
                        LSCTransPaymentEntry.SetRange("Receipt No.", OldTransHeader."Receipt No.");
                        LSCTransPaymentEntry.SetRange("Store No.", OldTransHeader."Store No.");
                        LSCTransPaymentEntry.SetRange("POS Terminal No.", OldTransHeader."POS Terminal No.");
                        LSCTransPaymentEntry.SetRange("Change Line", false);
                        if LSCTransPaymentEntry.FindFirst() then begin
                            Clear(JO_Currencies);
                            LSCTenderTypeSetup.Get(LSCTransPaymentEntry."Tender Type");
                            JO_Currencies.Add('name', LSCTenderTypeSetup.Description);
                            JO_Currencies.Add('amount', GetPOSTransactionTotalAmount(OldTransHeader));
                            JO_Currencies.Add('rate', GetExchangeRate(OldTransHeader));
                            JA_Currencies.Add(JO_Currencies);
                        end;
                    end;
                end

        end;
    end;

    local procedure POSTTransactionsToRevmax(uri_: Text[512]; payload: Text; var VerificationCode: Code[20]; var QRcodeURL_: Text; var ResponseText_: Text; IsPOSTransaction: Boolean): Boolean
    var
        JO: JsonObject;
        JO_Data: JsonObject;
        JT_VCode: JsonToken;
        JT_QR: JsonToken;
        JT_ZReport: JsonToken;
        JT: JsonToken;
        JT_Data: JsonToken;
        JT_Receipt: JsonToken;
        JO_Receipt: JsonObject;
        OutputZReportMessage: Text;
        RequestOutput: Text;
        ReceiptData: Text;
        Data: Text;
    begin
        RequestContent.WriteFrom(payload);
        RequestContent.GetHeaders(contentHeaders);
        contentHeaders.Clear();
        contentHeaders.Add('Content-Type', 'application/json');

        if not Client.Post(uri_, RequestContent, ResponseMessage) then begin
            Message(ConnectionErrorErr + '' + '%1', Format(ResponseMessage.HttpStatusCode));
            exit;
        end;

        if ResponseMessage.IsSuccessStatusCode then begin
            ResponseMessage.Content.ReadAs(ResponseText_);

            GetDebugText(POSTR.GetStoreNo(), ResponseText_);

            Clear(RequestContent);
            RequestContent := ResponseMessage.Content;
            RequestContent.ReadAs(RequestOutput);
            JO.ReadFrom(RequestOutput);
            if JO.Get('VerificationCode', JT_VCode) then
                if JT_VCode.IsValue then
                    VerificationCode := CopyStr(JT_VCode.AsValue().AsCode(), 1, MaxStrLen(VerificationCode));

            if JO.Get('QRcode', JT_QR) then
                if JT_QR.IsValue then
                    QRcodeURL_ := CopyStr(JT_QR.AsValue().AsText(), 1, MaxStrLen(QRcodeURL_));

            if JO.Get('Message', JT_ZReport) then
                if JT_ZReport.IsValue then
                    OutputZReportMessage := JT_ZReport.AsValue().AsText();
            if OutputZReportMessage = FiscalDayClosedErr then begin
                if IsPOSTransaction then
                    // EPOSCtrl.PosMessageBanner(FiscalDayClosedErr, Level::Warning, 10000);
                    EPOSCtrl.PosMessage(FiscalDayClosedErr)
                else
                    Message(FiscalDayClosedErr);
                exit(false);
            end;

            Clear(JT);
            if JO.Get('DeviceID', JT) then
                if JT.IsValue then
                    RevmaxDeviceID := CopyStr(JT.AsValue().AsCode(), 1, MaxStrLen(RevmaxDeviceID));

            Clear(JT);
            if JO.Get('Data', JT_Data) then
                if JT_Data.IsObject then begin
                    JT_Data.WriteTo(Data);
                    JO_Data.ReadFrom(Data);
                    if JO_Data.Get('receipt', JT_Receipt) then
                        if JT_Receipt.IsObject then begin
                            JT_Receipt.WriteTo(ReceiptData);
                            JO_Receipt.ReadFrom(ReceiptData);
                            if JO_Receipt.Get('receiptCounter', JT) then
                                if JT.IsValue then
                                    ReceiptNo := CopyStr(JT.AsValue().AsCode(), 1, MaxStrLen(ReceiptNo));
                            if JO_Receipt.Get('receiptGlobalNo', JT) then
                                if JT.IsValue then
                                    ReceiptGlobalNo := CopyStr(JT.AsValue().AsCode(), 1, MaxStrLen(ReceiptNo));
                        end;
                end;

            Clear(JT);
            if JO.Get('FiscalDay', JT) then
                if JT.IsValue then
                    FiscalDay := CopyStr(JT.AsValue().AsCode(), 1, MaxStrLen(ReceiptNo));

            exit(true);
        end;
        Error(ConnectionErrorErr, Format(ResponseMessage.ReasonPhrase))
    end;

    procedure GetRevmaxDeviceSerial(StoreNo: Code[10]) ResponseText: Text //procedure equates to GetCardDetails in the RevMaxAPI Doumentation
    var
        Store: Record Store;
        Content: HttpContent;
        JT_RevmaxDeviceSerial: JsonToken;
        JT_Data: JsonToken;
        JT_Serial: JsonToken;
        JO_Data: JsonObject;
        JO_RevmaxDeviceSerial: JsonObject;
        uri: Text[512];
        Result: Text;
        Serial: Text;
        RevmaxDeviceDetails: Text;
    begin
        if not Store.Get(StoreNo) then  //Check if all Invoices have a Store No otherwise error occurs
            exit;
        if not Store."Revmax Enabled.REV.PM" then
            exit;
        uri := Store."GetCardDetails.REV.PM";
        Client.Clear();
        Client.Get(uri, ResponseMessage);
        if ResponseMessage.IsSuccessStatusCode then begin
            Content := ResponseMessage.Content;
            Content.ReadAs(Result);
            ResponseMessage.Content.ReadAs(RevmaxDeviceDetails);

            GetDebugText(Store."No.", RevmaxDeviceDetails);

            JO_RevmaxDeviceSerial.ReadFrom(Result);
            if JO_RevmaxDeviceSerial.Get('Data', JT_Data) then
                if JT_Data.IsObject then begin
                    JT_Data.WriteTo(Serial);
                    JO_Data.ReadFrom(Serial);
                    if JO_Data.Get('SERIALNUMBER', JT_RevmaxDeviceSerial) then
                        ResponseText := JT_RevmaxDeviceSerial.AsValue().AsCode();
                end;

        end else
            Error(ErrorErr);
    end;


    local procedure WriteTransactionRevmaxSignature(ResponseText: Text; var SalesInvoiceHeader: Record "Sales Invoice Header"; var SalesCrMemoHeader: Record "Sales Cr.Memo Header";
                                                     DocType: Option "Sales Invoice","Sales Cr Memo","POS Transaction"; VerificationCode: Code[20]; QRURL: Text)
    var
        Serial: Text;
        InS: InStream;
        OuS: OutStream;
        LocalResponse: HttpResponseMessage;
    begin
        Client.Clear();
        case DocType of
            DocType::"Sales Invoice":
                if Client.Get(QRURL, LocalResponse) then
                    if LocalResponse.IsSuccessStatusCode then begin
                        LocalResponse.Content.ReadAs(InS);
                        SalesInvoiceHeader."Revmax Siganure.REV.PM".CreateOutStream(OuS);
                        CopyStream(OuS, InS);
                        Serial := GetRevmaxDeviceSerial(SalesInvoiceHeader."Store No.");
                        SalesInvoiceHeader."Revmax Device Serial.REV.PM" := Serial;
                        SalesInvoiceHeader."RevmaxVerificationCode.REV.PM" := VerificationCode;
                        SalesInvoiceHeader."Revmax Device ID.REV.PM" := RevmaxDeviceID;
                        SalesInvoiceHeader."Receipt No.REV.PM" := ReceiptNo;
                        SalesInvoiceHeader."Receipt Global No..REV.PM" := ReceiptGlobalNo;
                        SalesInvoiceHeader."Fiscal Day.REV.PM" := FiscalDay;
                        SalesInvoiceHeader."Date Fiscalized.REV.PM" := WorkDate();
                        SalesInvoiceHeader."Revmax Fiscalized.REV.PM" := true;
                        SalesInvoiceHeader.Modify();
                    end;
            DocType::"Sales Cr Memo":
                if Client.Get(QRURL, LocalResponse) then
                    if LocalResponse.IsSuccessStatusCode then begin
                        LocalResponse.Content.ReadAs(InS);
                        SalesCrMemoHeader."Revmax Siganure.REV.PM".CreateOutStream(OuS);
                        CopyStream(OuS, InS);

                        Serial := GetRevmaxDeviceSerial(SalesCrMemoHeader."Store No.");
                        SalesCrMemoHeader."Revmax Device Serial.REV.PM" := Serial;
                        SalesCrMemoHeader."RevmaxVerificationCode.REV.PM" := VerificationCode;
                        SalesCrMemoHeader."Revmax Device ID.REV.PM" := RevmaxDeviceID;
                        SalesCrMemoHeader."Receipt No.REV.PM" := ReceiptNo;
                        SalesCrMemoHeader."Receipt Global No.REV.PM" := ReceiptGlobalNo;
                        SalesCrMemoHeader."Fiscal Day.REV.PM" := FiscalDay;
                        SalesCrMemoHeader."Date Fiscalized.REV.PM" := WorkDate();
                        SalesCrMemoHeader."Revmax Fiscalized.REV.PM" := true;
                        SalesCrMemoHeader.Modify();
                    end;
            DocType::"POS Transaction":
                if Client.Get(QRURL, LocalResponse) then
                    if LocalResponse.IsSuccessStatusCode then begin
                        LocalResponse.Content.ReadAs(InS);
                        LSCTransactionHeader."Revmax Siganure.REV.PM".CreateOutStream(OuS);
                        CopyStream(OuS, InS);

                        Serial := GetRevmaxDeviceSerial(LSCTransactionHeader."Store No.");
                        LSCTransactionHeader."Revmax Device Serial.REV.PM" := Serial;
                        LSCTransactionHeader."RevmaxVerificationCode.REV.PM" := VerificationCode;
                        LSCTransactionHeader."Revmax Device ID.REV.PM" := RevmaxDeviceID;
                        LSCTransactionHeader."Receipt No.REV.PM" := ReceiptNo;
                        LSCTransactionHeader."Receipt Global No..REV.PM" := ReceiptGlobalNo;
                        LSCTransactionHeader."Fiscal Day.REV.PM" := FiscalDay;
                        LSCTransactionHeader."Revmax Fiscalized.REV.PM" := true;
                        LSCTransactionHeader."Date Fiscalized.REV.PM" := WorkDate();
                        LSCTransactionHeader.Modify(false);
                    end;
        end;
    end;

    procedure GetZReport(StoreNo: Code[20]; FromPOS: Boolean)
    var
        Content: HttpContent;
        JO: JsonObject;
        JT: JsonToken;
        FiscalDayMessage: Text;
        FiscalDayOpenedMsg: TextConst ENU = ' Success:  FiscalDayOpened';
        FiscaDayClosedMsg: TextConst ENU = ' Success:  FiscalDayClosed';
        DayStatus: Text;
        OutputOpenedMsg: Text;
        OutputClosedMsg: Text;
        uri_l: Text;
        i: text;
    begin
        Store.Get(StoreNo);
        if not Store."Revmax Enabled.REV.PM" then
            exit;
        if FromPOS then
            POSTerminal.Get(POSTR.GetPOSTerminalNo());

        uri_l := Store."ZReport.REV.PM";
        Client.Clear();
        Client.Get(uri_l, ResponseMessage);

        Content := ResponseMessage.Content;
        Content.ReadAs(FiscalDayMessage);
        JO.ReadFrom(FiscalDayMessage);
        JO.Get('Message', JT);
        if FromPOS then
            if JT.IsValue then begin
                OutputOpenedMsg := JT.AsValue().AsText();
                if OutputOpenedMsg = FiscalDayOpenedMsg then begin
                    POSTerminal."Fiscal Day Open.REV.PM" := true;
                    POSTerminal.Modify(false);
                end else begin
                    OutputClosedMsg := JT.AsValue().AsText();
                    if OutputClosedMsg = FiscaDayClosedMsg then begin
                        POSTerminal."Fiscal Day Open.REV.PM" := false;
                        POSTerminal.Modify(false);
                    end;
                end;
            end;

        if JT.IsValue then begin
            DayStatus := jt.AsValue().AsText();
            Message(DayStatus);
        end;


        if Store."Debug Mode.REV.PM" then begin
            ResponseMessage.Content.ReadAs(i);
            Message(i);
        end;
    end;

    procedure UnFiscalizedTransactionsExist(POSTerminalNo: Code[10]): Boolean
    var
        TransHead: Record "Transaction Header";
        PendingTransactionsMsg: Label '%1 Transactions have not been sent to Revmax for Fiscalization.\Do you want to send these now?', Comment = '%1 = UnSent Transactions';
        TransHeaderCount: integer;
    begin
        Store.Get(POSTR.GetStoreNo());
        if not Store."Revmax Enabled.REV.PM" then
            exit;

        Clear(TransHeaderCount);
        TransHead.SetCurrentKey("Revmax Fiscalized.REV.PM", "Transaction Type", "Entry Status");
        TransHead.SetRange("Revmax Fiscalized.REV.PM", false);
        TransHead.SetRange("Transaction Type", TransHead."Transaction Type"::Sales);
        TransHead.SetRange("Entry Status", TransHead."Entry Status"::" ");
        TransHead.SetRange("POS Terminal No.", POSTerminalNo);
        TransHead.SetFilter("Net Amount", '<>%1', 0);
        if TransHead.FindSet() then
            repeat
                TransHeaderCount += 1;
            until TransHead.Next() = 0;
        if TransHeaderCount <> 0 then
            if Confirm(StrSubstNo(PendingTransactionsMsg, TransHeaderCount), true) then
                exit(true);
        exit(false);
    end;

    local procedure GetDebugText(StoreNo: Text; Response: Text)
    var
        LocalStore: Record Store;
    begin
        if LocalStore.Get(StoreNo) then
            if LocalStore."Debug Mode.REV.PM" then
                Message(Response);
    end;

    local procedure POSMessage(pTxt: Text): Boolean
    var
        PosGui: Codeunit "POS GUI";
    begin
        exit(PosGui.PosMessage(CopyStr(pTxt, 1, 250)));
    end;

    local procedure ErrorBeep(Txt: Text)
    var
        PosOposUtility: Codeunit "POS OPOS Utility";
        PosGui: Codeunit "POS GUI";
    begin
        PosOposUtility.Beeper();
        PosOposUtility.Beeper();

        if Txt <> '' then
            PosGui.PosMessage(COPYSTR(Txt, 1, 250));
    end;
}