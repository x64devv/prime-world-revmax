
codeunit 50037 "Fiscalization Events.REV.PM"
{

    var
        FiscalizationUtility: Codeunit "Fiscalization Utility.REV.PM";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post (Yes/No)", 'OnBeforeConfirmSalesPost', '', false, false)] //Check how function behaves on Preview Posting
    local procedure CheckCreditMemoInvoiceNo_Post(var SalesHeader: Record "Sales Header")
    begin
        if SalesHeader."Document Type" = SalesHeader."Document Type"::"Credit Memo" then begin
            if SalesHeader."Applies-to Doc. No." = '' then
                SalesHeader.TestField("Invoice No.REV.PM");
            SalesHeader.TestField("Ret Reason Code.REV.PM");
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post and Send", 'OnBeforePostAndSend', '', false, false)] //Check how function behaves on Preview Posting
    local procedure CheckCreditMemoInvoiceNo_PostSend(var SalesHeader: Record "Sales Header")
    begin
        if SalesHeader."Document Type" = SalesHeader."Document Type"::"Credit Memo" then begin
            if SalesHeader."Applies-to Doc. No." = '' then
                SalesHeader.TestField("Invoice No.REV.PM");
            SalesHeader.TestField("Ret Reason Code.REV.PM");
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"POS Post Utility", 'OnAfterPostTransactionFiscalProcess', '', false, false)]
    local procedure OnAfterPostTransactionFiscalProcess(var TransactionHeader: Record "Transaction Header");
    begin
        if (TransactionHeader."Entry Status" = TransactionHeader."Entry Status"::Voided) or (TransactionHeader."Transaction Type" = TransactionHeader."Transaction Type"::"Tender Decl.") then
            exit;
        FiscalizationUtility.SendPOSTransactionsToRevmax(TransactionHeader, false);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"POS Transaction Events", 'OnBeforePrintZReport', '', false, false)]
    local procedure OnAfterPrintZReport(var POSTransaction: Record "POS Transaction")
    begin
        FiscalizationUtility.GetZReport(POSTransaction."Store No.", true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterFinalizePosting', '', false, false)]
    local procedure OnAfterFinalizePosting(var SalesInvoiceHeader: Record "Sales Invoice Header"; var SalesCrMemoHeader: Record "Sales Cr.Memo Header")
    begin
        if SalesInvoiceHeader."No." <> '' then
            FiscalizationUtility.SendSalesInvoiceTransactionsToRevmax(SalesInvoiceHeader)
        else
            if SalesCrMemoHeader."No." <> '' then
                FiscalizationUtility.SendSalesCrMemoTransactionsToRevmax(SalesCrMemoHeader);
    end;
}