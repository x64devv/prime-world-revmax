// codeunit 50052 "Revmax Print Utility.REV.FIV"
// {
//     trigger OnRun()
//     begin

//     end;

//     var
//         TransPaymentLineCurrency: Record "LSC Trans. Payment Entry";
//         POSPrintUtility: Codeunit "LSC POS Print Utility";
//         POSTR: Codeunit "LSC POS Transaction";
//     // FisPOSCommand: Codeunit "Fiscal POS Commands";
//     // GenPosFunc: Record "POS Functionality Profile";
//     // RetailSetup: Record "Retail Setup";
//     // ActivePrinter: Record "POS Printer";
//     // Value: array[10] of Text[80];
//     // NodeName: array[32] of Text[50];
//     // LineLen: Integer;
//     // InvLineLen: Integer;
//     // SalesReceiptText: Label 'Sales Receipt';
//     // MixedReceiptText: Label 'Sale/Refund Receipt';
//     // Text020: Label 'Slip';
//     // Text048: Label 'Date';
//     // Text051: Label 'Staff';
//     // Text052: Label 'Trans';
//     // Text079: Label 'Terminal';
//     // Text367: Label 'ID';
//     // Text500: Label 'Table';
//     // RecommendationText: Label 'You might also like:   ';

//     // [EventSubscriber(ObjectType::Codeunit, Codeunit::"POS Print Utility", 'OnBeforePrintSlips', '', false, false)]
//     // local procedure Test(var Transaction: Record "Transaction Header"; var PrintBuffer: Record "POS Print Buffer"; var MsgTxt: Text[50]; var PrintBufferIndex: Integer; var LinesPrinted: Integer; var ReturnValue: Boolean; var IsHandled: Boolean)
//     // begin
//     //     IsHandled := true;
//     //     Message('Test Success');
//     // end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"LSC POS Print Utility", 'OnBeforePrintSalesSlip', '', false, false)]
//     local procedure MyProcedure(var Transaction: Record "LSC Transaction Header"; var PrintBuffer: Record "LSC POS Print Buffer"; var PrintBufferIndex: Integer; var LinesPrinted: Integer; var IsHandled: Boolean; var ReturnValue: Boolean)
//     var
//         POSTerminal: Record "LSC POS Terminal";
//         TransactionHeader: Record "LSC Transaction Header";
//         TransPaymentLine: Record "LSC Trans. Payment Entry";
//         bcWidth: Integer;
//         bcHeight: Integer;
//         Selection: Integer;
//         bc: Text;
//         FiscalON: Boolean;
//         OnlyFiscal: Boolean;
//         bSecondPrintActive: Boolean;
//     begin
//         if Transaction."Income/Exp. Amount" <> 0 then
//             exit;

//         IsHandled := true;

//         Selection := Dialog.StrMenu('Till Slip Receipt, A4 Receipt', 1);
//         case Selection of
//             2:
//                 begin
//                     TransactionHeader.Reset();
//                     TransactionHeader.SetCurrentKey("Receipt No.", Date);
//                     TransactionHeader.SetRange("Receipt No.", Transaction."Receipt No.");
//                     TransactionHeader.SetRange("Store No.", Transaction."Store No.");
//                     TransactionHeader.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//                     TransactionHeader.SetRange("Transaction No.", Transaction."Transaction No.");
//                     if TransactionHeader.Findfirst() then begin
//                         TransactionHeader.SetRecFilter();
//                         REPORT.Run(REPORT::"A4 Receipt.REV.FIV", false, true, TransactionHeader);
//                     end;
//                 end;
//             1:
//                 begin
//                     if Transaction."Transaction No." = 0 then
//                         ReturnValue := true;
//                     POSPrintUtility.WindowInitialize();
//                     if GenPosFunc."Sales Slip Report ID" <> 0 then begin
//                         Transaction.SetRange("Store No.", Transaction."Store No.");
//                         Transaction.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//                         Transaction.SetRange("Transaction No.", Transaction."Transaction No.");
//                         REPORT.Run(GenPosFunc."Sales Slip Report ID", false, true, Transaction);
//                     end else begin

//                         POSTerminal.Get(Transaction."POS Terminal No.");

//                         if Transaction.GetPrintedCounter(1) > 0 then begin
//                             if not POSPrintUtility.OpenReceiptPrinter(2, 'SALES', 'COPY', Transaction."Transaction No.", Transaction."Receipt No.") then
//                                 ReturnValue := false;
//                         end
//                         else
//                             if not POSPrintUtility.OpenReceiptPrinter(2, 'SALES', '', Transaction."Transaction No.", Transaction."Receipt No.") then
//                                 ReturnValue := false;

//                         if FiscalON then begin
//                             if not POSPrintUtility.FiscalPrint(Transaction, PrintBuffer.FiscalLineType::Sale) then
//                                 ReturnValue := false;

//                             if OnlyFiscal then
//                                 if POSPrintUtility.ClosePrinter(2) then begin
//                                     bSecondPrintActive := false;
//                                     Transaction.IncPrintedCounter(1);
//                                     Commit;
//                                     ReturnValue := false;
//                                 end
//                                 else
//                                     ReturnValue := false;

//                         end;

//                         POSPrintUtility.PrintLogo(2);
//                         POSPrintUtility.PrintHeader(Transaction, false, 2);

//                         RetailSetup.Get();
//                         if (GenPosFunc."Print Tax Invoice on Receipt") and (RetailSetup."W1 for Country  Code" = RetailSetup."W1 for Country  Code"::AE) then
//                             PrintTaxHeader(Transaction, 2);
//                         if (RetailSetup."W1 for Country  Code" = RetailSetup."W1 for Country  Code"::ZA) then
//                             PrintTaxHeader(Transaction, 2);

//                         PrintSubHeader(Transaction, 2, Transaction.Date, Transaction.Time);
//                         PrintSalesInfo(Transaction, 2);
//                         if Transaction."Member Card No." <> '' then
//                             POSPrintUtility.PrintLoyalty(Transaction, 2);

//                         PrintRecommendation(Transaction);

//                         POSPrintUtility.PrintFooter(Transaction, 2);
//                         if Transaction."Post as Shipment" then
//                             POSPrintUtility.PrintSignature('');

//                         PrintRevMaxSignatureOnAfterPrintSalesSlip(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted);

//                         if POSTerminal."Receipt Barcode" and not Transaction."Sale Is Return Sale" then begin
//                             GetReceiptBarcodeWidthAndHeight(POSTerminal, bcWidth, bcHeight);
//                             if POSTerminal."Receipt Barcode ID" > 0 then begin
//                                 bc := 'T' + Format(POSTerminal."Receipt Barcode ID", 4, '<Integer,4><Filler Character,0>') +
//                                   Format(Transaction."Transaction No.", 9, '<Integer,9><Filler Character,0>');
//                                 POSPrintUtility.PrintBarcode(2, bc, bcWidth, bcHeight, Format(POSTerminal."Print Receipt BC Type"), 2);
//                             end
//                             else
//                                 POSPrintUtility.PrintBarcode(2, 'T' + Transaction."Receipt No.", bcWidth, bcHeight, Format(POSTerminal."Print Receipt BC Type"), 2);

//                             PrintSpoOrderBarcode(Transaction, 2, true);
//                         end;
//                         if not POSPrintUtility.ClosePrinter(2) then
//                             ReturnValue := true;
//                     end;
//                 end;
//         end;
//         bSecondPrintActive := false;
//         Transaction.IncPrintedCounter(1);
//         Commit();

//         ReturnValue := true;
//     end;

//     procedure PrintSpoOrderBarcode(var Transaction: Record "LSC Transaction Header"; Tray: Integer; Slip: Boolean): Boolean
//     var
//         POSTerminal: Record "LSC POS Terminal";
//         TransOrderHeader: Record "LSC Transaction Order Header";
//         OrderBarcode: Code[20];
//         bcWidth: Integer;
//         bcHeight: Integer;
//         IsHandled: Boolean;
//         lText001: Label 'Special Order:';
//     begin
//         POSTerminal.Get(Transaction."POS Terminal No.");
//         exit(true);
//     end;

//     procedure PrintTaxHeader(Transaction: Record "LSC Transaction Header"; Tray: Integer)
//     var
//         BlankStr: Text[30];
//     begin
//         if (RetailSetup."W1 for Country  Code" = RetailSetup."W1 for Country  Code"::AE) then begin
//             // IF Tray = 2 then
//             //     // BlankStr := POSPrintUtility.StringPad(' ', LineLen - 38)
//             //     BlankStr := POSPrintUtility.StringPad(' ', 38)
//             // ELSE
//             //     IF Tray = 4 then
//             //         blankStr := POSPrintUtility.StringPad(' ', InvLineLen - 38);

//             CLEAR(Value);
//             if Transaction."Sale Is Return Sale" then
//                 Value[1] := 'TAX CREDIT NOTE'
//             else
//                 Value[1] := 'TAX INVOICE';
//             NodeName[1] := 'Description';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, '#C##################'), TRUE, FALSE, TRUE, FALSE));
//             POSPrintUtility.PrintSeperator(Tray);
//         end else
//             if (RetailSetup."W1 for Country  Code" = RetailSetup."W1 for Country  Code"::ZA) then begin
//                 // IF Tray = 2 then
//                 //     // BlankStr := POSPrintUtility.StringPad(' ', LineLen - 38)
//                 //     BlankStr := POSPrintUtility.StringPad(' ', 38)
//                 // ELSE
//                 //     IF Tray = 4 then
//                 //         blankStr := POSPrintUtility.StringPad(' ', InvLineLen - 38);

//                 CLEAR(Value);
//                 if Transaction."Sale Is Return Sale" then
//                     Value[1] := '** CREDIT NOTE **'
//                 else
//                     Value[1] := 'FISCAL TAX INVOICE';
//                 NodeName[1] := 'Description';
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, '#C##################'), TRUE, TRUE, TRUE, FALSE));
//                 POSPrintUtility.PrintSeperator(Tray);
//             end;
//     end;

//     local procedure GetRevmaxSignatureText(TransactionHeader: Record "LSC Transaction Header") Signature: Text
//     var
//         InS: InStream;
//     begin
//         Clear(Signature);
//         TransactionHeader.Calcfields("Revmax Siganure.REV.FIV");
//         if TransactionHeader."Revmax Siganure.REV.FIV".HasValue then begin
//             TransactionHeader."Revmax Siganure.REV.FIV".CreateInStream(InS);
//             InS.Read(Signature);
//         end;
//     end;

//     procedure PrintRevMaxSignatureOnAfterPrintSalesSlip(var TransactionHeader: Record "LSC Transaction Header"; var POSPrintBuffer: Record "LSC POS Print Buffer"; var PrintBufferIndex: Integer; var LinesPrinted: Integer)
//     var
//         DSTR1: Text[250];
//         DSTR2: Text[250];
//         StaffName: Text;
//         blankStr: Text;
//         Tray: Integer;
//         Value: array[10] of Text[121];
//         NodeName: array[32] of Text[50];
//         POSTerminal: Record "LSC POS Terminal";
//         RetailSetup: Record "LSC Retail Setup";
//         Store: Record "LSC Store";
//         Ins: InStream;
//     begin
//         Tray := 2; // 2 slip printer, 4 document printer
//         blankStr := ' ';

//         //if POSTerminal.Get(TransactionHeader."POS Terminal No.") then begin
//         if RetailSetup.Get() then begin

//             POSPrintBuffer.Init();
//             POSPrintBuffer."Buffer Index" := PrintBufferIndex;
//             POSPrintBuffer."Station No." := Tray;
//             POSPrintBuffer."Page No." := 1;
//             POSPrintBuffer."Printed Line No." := LinesPrinted;
//             POSPrintBuffer.LineType := POSPrintBuffer.LineType::PrintBitmapBlob;
//             TransactionHeader.CalcFields("Revmax Siganure.REV.FIV");
//             if TransactionHeader."Revmax Siganure.REV.FIV".HasValue then begin
//                 TransactionHeader."Revmax Siganure.REV.FIV".CreateInStream(Ins);
//                 Ins.Read(POSPrintBuffer.Text);
//             end;
//             // POSPrintBuffer.Text := TransactionHeader."Revmax Siganure.REV.FIV";
//             POSPrintBuffer.Width := 8;
//             POSPrintBuffer.Height := 40;
//             POSPrintBuffer.BCType := 'QRCODE';
//             POSPrintBuffer.BCPos := 2;
//             POSPrintBuffer.Insert();
//             PrintBufferIndex += 1;

//             // DSTR2 := '#L############################## #L##############';
//             // Clear(Value);
//             // // Value[1] := 'Revmax Signature:';
//             // // NodeName[1] := 'RevmaxSig';
//             // Value[1] := CopyStr(GetRevmaxSignatureText(TransactionHeader), 1, 33);
//             // // Value[1] := CopyStr(TransactionHeader."Fiscal No.", 1, 33);
//             // NodeName[1] := 'RevmaxSignature';
//             // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//             // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, false, false, false, false, Tray);

//             // Clear(Value);
//             // Value[1] := CopyStr(GetRevmaxSignatureText(TransactionHeader), 34, 67);
//             // NodeName[1] := 'RevmaxSignature1';
//             // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//             // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, true, false, false, false, Tray);

//             // Clear(Value);
//             // Value[1] := CopyStr(GetRevmaxSignatureText(TransactionHeader), 68, 101);
//             // NodeName[1] := 'RevmaxSignature2';
//             // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//             // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, true, false, false, false, Tray);

//             DSTR1 := '#L################# #L#################';
//             Clear(Value);
//             Value[1] := ' ';
//             NodeName[1] := 'x';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             Clear(Value);
//             Value[1] := 'Verification Code:';
//             NodeName[1] := 'RevmaxVerification';
//             Value[2] := TransactionHeader."RevmaxVerificationCode.REV.FIV";
//             NodeName[2] := 'RevmaxVerificationCode';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             Clear(Value);
//             Value[1] := 'Revmax Serial No.:';
//             NodeName[1] := 'RevmaxSerialNo';
//             Value[2] := TransactionHeader."Revmax Device Serial.REV.FIV";
//             NodeName[2] := 'RevMaxDeviceSerial';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             Clear(Value);
//             Value[1] := 'Device ID:';
//             NodeName[1] := 'DeviceID';
//             Value[2] := TransactionHeader."Revmax Device ID.REV.FIV";
//             NodeName[2] := 'RevMaxDeviceID';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             Clear(Value);
//             Value[1] := 'Fiscal Day:';
//             NodeName[1] := 'FiscDay';
//             Value[2] := TransactionHeader."Fiscal Day.REV.FIV";
//             NodeName[2] := 'FiscalDay';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             Clear(Value);
//             Value[1] := 'Receipt No:';
//             NodeName[1] := 'DeviceID';
//             Value[2] := TransactionHeader."Receipt No.REV.FIV";
//             NodeName[2] := 'RevMaxDeviceID';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             Clear(Value);
//             Value[1] := 'Receipt Global No:';
//             NodeName[1] := 'ReceiptGlobal';
//             Value[2] := TransactionHeader."Receipt Global No..REV.FIV";
//             NodeName[2] := 'ReceiptGlobalNo';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             Clear(Value);
//             Value[1] := ' ';
//             NodeName[1] := 'x';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             // Clear(Value);
//             // Value[1] := CopyStr(TransactionHeader."Fiscal No.", 67, 33);
//             // NodeName[1] := 'FiscalNo2';
//             // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//             // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, false, false, false, false, Tray);

//             // Clear(Value);
//             // Value[1] := CopyStr(TransactionHeader."Fiscal No.", 100, 22);
//             // NodeName[1] := 'FiscalNo3';
//             // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//             // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, false, false, false, false, Tray);
//         end;
//     end;

//     // local procedure PrintRevMaxSignatureOnAfterPrintSalesSlip(var TransactionHeader: Record "LSC Transaction Header"; var POSPrintBuffer: Record "LSC POS Print Buffer"; var PrintBufferIndex: Integer; var LinesPrinted: Integer)
//     // var
//     //     DSTR1: Text[250];
//     //     DSTR2: Text[250];
//     //     StaffName: Text;
//     //     blankStr: Text;
//     //     Tray: Integer;
//     //     Value: array[10] of Text[121];
//     //     NodeName: array[32] of Text[50];
//     //     POSTerminal: Record "LSC POS Terminal";
//     //     RetailSetup: Record "LSC Retail Setup";
//     //     Store: Record "LSC Store";
//     // begin
//     //     Tray := 2; // 2 slip printer, 4 document printer
//     //     blankStr := ' ';


//     //     // if POSTerminal.Get(TransactionHeader."POS Terminal No.") then
//     //     //     if RetailSetup.Get() then begin

//     //     //         DSTR1 := '#L################ #L##############';
//     //     //         Clear(Value);
//     //     //         Value[1] := ' ';
//     //     //         NodeName[1] := 'x';
//     //     //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//     //     //         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//     //     //         Clear(Value);
//     //     //         Value[1] := 'Revmax Serial No.:';
//     //     //         NodeName[1] := 'RevmaxSerialNo';
//     //     //         //Value[2] := POSTerminal."Revmax Device Serial";
//     //     //         Value[2] := TransactionHeader."Revmax Device Serial.REV.FIV";
//     //     //         //Value[2] := 'Majigoz';
//     //     //         NodeName[2] := 'RevMaxDeviceSerial';
//     //     //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//     //     //         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//     //     //         Clear(Value);
//     //     //         Value[1] := ' ';
//     //     //         NodeName[1] := 'x';
//     //     //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//     //     //         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);

//     //     //         DSTR2 := '#L############################## #L##############';
//     //     //         Clear(Value);
//     //     //         Value[1] := CopyStr(TransactionHeader."Fiscal No.", 1, 33);
//     //     //         NodeName[1] := 'FiscalNo';
//     //     //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//     //     //         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, false, false, false, false, Tray);

//     //     //         Clear(Value);
//     //     //         Value[1] := CopyStr(TransactionHeader."Fiscal No.", 34, 33);
//     //     //         NodeName[1] := 'FiscalNo1';
//     //     //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//     //     //         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, true, false, false, false, Tray);

//     //     //         Clear(Value);
//     //     //         Value[1] := CopyStr(TransactionHeader."Fiscal No.", 67, 33);
//     //     //         NodeName[1] := 'FiscalNo2';
//     //     //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//     //     //         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, false, false, false, false, Tray);

//     //     //         Clear(Value);
//     //     //         Value[1] := CopyStr(TransactionHeader."Fiscal No.", 100, 22);
//     //     //         NodeName[1] := 'FiscalNo3';
//     //     //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//     //     //         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR2, false, false, false, false, Tray);
//     // end;

//     procedure AddPrintLineTR(pSectionID: Integer; pMaxIndex: Integer; pNodeName: array[32] of Text[50]; pValue: array[10] of Text[100]; pDesign: Text[250]; pWide: Boolean; pBold: Boolean; pHigh: Boolean; pItalic: Boolean; pTray: Integer)
//     var
//         "Field": Record "Field";
//         WSFunc: Codeunit "LSC WS Functions";
//         RecRef: RecordRef;
//         FieldRef: FieldRef;
//         Index: Integer;
//         FieldNo: Integer;
//         LastLineNo: Integer;
//         IntValue: Integer;
//         DecValue: Decimal;
//         DateValue: Date;
//         TimeValue: Time;
//         ValueText: Text[30];
//         FieldIndex: Text[50];
//         MappingID: Integer;
//     begin
//         if not WebPrinting then
//             exit;

//         if CurrentPrintID = 0 then
//             exit;

//         PrintBufferExt.SetRange("Print ID", CurrentPrintID);
//         PrintBufferExt.SetRange("Section ID", pSectionID);
//         if PrintBufferExt.FindLast then
//             LastLineNo := PrintBufferExt."Section Line No."
//         else
//             LastLineNo := 0;

//         LastLineNo := LastLineNo + 1;

//         PrintBufferExt.Init;
//         PrintBufferExt."Print ID" := CurrentPrintID;
//         PrintBufferExt."Section ID" := pSectionID;
//         PrintBufferExt."Section Line No." := LastLineNo;
//         PrintBufferExt.Layout := pDesign;
//         PrintBufferExt.Wide := pWide;
//         PrintBufferExt.Bold := pBold;
//         PrintBufferExt.High := pHigh;
//         PrintBufferExt.Italic := pItalic;
//         PrintBufferExt.Tray := pTray;
//         RecRef.GetTable(PrintBufferExt);
//         Index := 1;
//         while ((Index <= pMaxIndex) and (pNodeName[Index] <> '')) do begin
//             if pNodeName[Index] <> 'x' then begin
//                 FieldNo := WSFunc.FindFieldNoByFieldName(RecRef.Number, pNodeName[Index]);
//                 FieldRef := RecRef.Field(FieldNo);
//                 Field.Get(RecRef.Number, FieldNo);
//                 FieldIndex := FieldIndex + Format(FieldNo) + ';';
//                 case Field.Type of
//                     Field.Type::Integer:
//                         begin
//                             if pValue[Index] = '' then
//                                 ValueText := '0'
//                             else
//                                 ValueText := pValue[Index];
//                             Evaluate(IntValue, ValueText);
//                             FieldRef.Value := IntValue;
//                         end;
//                     Field.Type::Decimal:
//                         begin
//                             if pValue[Index] = '' then
//                                 ValueText := '0'
//                             else
//                                 ValueText := pValue[Index];
//                             Evaluate(DecValue, ValueText);
//                             FieldRef.Value := DecValue;
//                         end;
//                     Field.Type::Date:
//                         begin
//                             if pValue[Index] = '' then
//                                 ValueText := '0D'
//                             else
//                                 ValueText := pValue[Index];
//                             Evaluate(DateValue, ValueText);
//                             FieldRef.Value := DateValue;
//                         end;
//                     Field.Type::Time:
//                         begin
//                             if pValue[Index] = '' then
//                                 ValueText := '0T'
//                             else
//                                 ValueText := pValue[Index];
//                             Evaluate(TimeValue, ValueText);
//                             FieldRef.Value := TimeValue;
//                         end;
//                     else
//                         FieldRef.Value := pValue[Index];
//                 end;
//                 if MappingID = 0 then
//                     MappingID := FieldNo;
//             end;
//             Index := Index + 1;
//         end;
//         RecRef.SetTable(PrintBufferExt);
//         PrintBufferExt."Mapping ID" := MappingID;
//         PrintBufferExt."Field Index" := FieldIndex;
//         PrintBufferExt.Insert;
//     end;

//     procedure PrintSubHeader(var Transaction: Record "LSC Transaction Header"; Tray: Integer; PrDate: Date; PrTime: Time)
//     var
//         Staff: Record "LSC Staff";
//         DSTR1: Text[100];
//         StaffName: Text;
//         blankStr: Text;
//         IsHandled: Boolean;
//     begin
//         //PrintSubHeader
//         if IsHandled then
//             exit;

//         // if Tray = 2 then
//         //     blankStr := POSPrintUtility.StringPad(' ', LineLen - 38)
//         // else
//         //     if Tray = 4 then
//         //         blankStr := POSPrintUtility.StringPad(' ', InvLineLen - 38);

//         if blankStr = '' then
//             blankStr := ' ';
//         // if FisPOSCommand.IsNOLocalizationEnabled then begin
//         //     if Transaction."Trans. Is Mixed Sale/Refund" then
//         //         Value[1] := MixedReceiptText
//         //     else
//         //         Value[1] := SalesReceiptText;
//         //     NodeName[1] := 'Description';
//         //     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, '#C##################'), true, true, true, false));
//         //     POSPrintUtility.AddPrintLine(200, 1, NodeName, Value, DSTR1, false, false, false, false, Tray);
//         //     POSPrintUtility.PrintSeperator(Tray);
//         // end;
//         Clear(Value);
//         DSTR1 := '#L#### #L##################';
//         Value[1] := Text020 + ':';
//         NodeName[1] := 'x';
//         Value[2] := Transaction."Receipt No.";
//         NodeName[2] := 'Receipt No.';
//         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//         POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);
//         // if FisPOSCommand.IsNOLocalizationEnabled then begin
//         //     Value[1] := CopyStr(Text079, 1, 5) + ':';
//         //     NodeName[1] := 'x';
//         //     Value[2] := Transaction."POS Terminal No.";
//         //     NodeName[2] := 'Terninal No.';
//         //     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//         //     POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);
//         // end;
//         DSTR1 := '#L#### #L############' + blankStr + '#L#### #N########';
//         StaffName := Transaction."Staff ID";
//         if Staff.Get(Transaction."Staff ID") then
//             StaffName := Staff."Name on Receipt";
//         Value[1] := Text051 + ':';
//         NodeName[1] := 'x';
//         Value[2] := StaffName;
//         NodeName[2] := 'x';
//         Value[3] := Text052 + ':';
//         NodeName[3] := 'x';
//         Value[4] := Format(Transaction."Transaction No.");
//         NodeName[4] := 'Transaction No.';
//         if Transaction."Transaction No." = 0 then begin
//             Value[3] := '';
//             NodeName[3] := 'x';
//             Value[4] := '';
//             NodeName[4] := 'x';
//         end;
//         Value[5] := Transaction."Staff ID";
//         NodeName[5] := 'Staff ID';
//         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//         POSPrintUtility.AddPrintLine(200, 5, NodeName, Value, DSTR1, false, true, false, false, Tray);
//         Clear(Value);
//         DSTR1 := '#L#### #T###### #T###' + blankStr + '#L### #N#########';
//         Value[1] := Text048 + ':';
//         NodeName[1] := 'x';
//         Value[2] := Format(PrDate);
//         NodeName[2] := 'Trans. Date';
//         Value[3] := Format(PrTime, 5);
//         NodeName[3] := 'Trans. Time';
//         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//         POSPrintUtility.AddPrintLine(200, 3, NodeName, Value, DSTR1, false, true, false, false, Tray);
//         if Transaction.Comment <> '' then begin
//             Clear(Value);
//             DSTR1 := '#L#### #T############################';
//             if Transaction."Table No." <> 0 then
//                 Value[1] := Text500 + ':'
//             else
//                 Value[1] := Text367 + ':';
//             NodeName[1] := 'x';
//             Value[2] := Format(copystr(Transaction.Comment, 1, 80));
//             NodeName[2] := 'x';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//             POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);
//         end;
//         POSPrintUtility.PrintSeperator(Tray);
//     end;

//     procedure PrintCustomerInfo(var Transaction: Record "LSC Transaction Header"; Tray: Integer)
//     var
//         Customer: Record Customer;
//         POSTransLine: Record "LSC POS Trans. Line";
//         CountriesRegions: Record "Country/Region";
//         blankStr: Text;
//         DSTR1: Text[100];
//         PhoneNumber: Text[50];
//         CustomerName: Text;
//         PhoneNo: Label 'Customer Phone No';
//         VATNo: Label 'VAT No:';
//         CustVATNo: Text;
//         CustAddress: Text;
//         CustAddress2: Text;
//         CustCountry: Text;
//         CountryName: Text;
//         CustCity: Text;
//         //CustContact: Label 'Customer Phone No.';
//         CustVAT: Label 'Customer VAT No.';
//         FormatAddress: Codeunit "Format Address";
//         CustAddr: array[8] of Text[100];
//         TotalAddrLine: Integer;
//         ZALineCount: Integer;
//     begin
//         // if Tray = 2 then
//         //     blankStr := POSPrintUtility.StringPad(' ', LineLen - 38)
//         // else
//         //     if Tray = 4 then
//         //         blankStr := POSPrintUtility.StringPad(' ', InvLineLen - 38);
//         if Transaction."Customer No." <> '' then begin
//             //RetailSetup.Get();
//             //if (RetailSetup."W1 for Country  Code" = RetailSetup."W1 for Country  Code"::ZA) and ((-1 * Transaction."Gross Amount") >= 5000) then begin
//             if Customer.Get(Transaction."Customer No.") then begin
//                 FormatAddress.Customer(CustAddr, Customer);
//                 TotalAddrLine := CompressArray(CustAddr);

//                 //DSTR1 := CopyStr('#L################################################', 1, LineLen);
//                 Clear(Value);
//                 DSTR1 := '#L######################################## #L###############################';
//                 for ZALineCount := 1 to TotalAddrLine do begin
//                     Value[1] := CopyStr(CustAddr[ZALineCount], 1, 80);
//                     NodeName[1] := 'x';//StrSubstNo('Customer Address %1', i);
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                     POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);
//                 end;
//                 // Clear(Value);
//                 // DSTR1 := '#L######################################## #L###############################';
//                 // if Customer.Get(Transaction."Customer No.") then
//                 //     CustomerName := Format(Customer.Name);
//                 // Value[1] := CustomerName;
//                 // NodeName[1] := 'x';

//                 // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                 // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);

//                 // Clear(Value);
//                 // DSTR1 := '#L######################################## #L###############################';
//                 // if Customer.Get(Transaction."Customer No.") then
//                 //     CustAddress := Format(Customer.Address);
//                 // Value[1] := CustAddress;
//                 // NodeName[1] := 'x';

//                 // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                 // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);

//                 // Clear(Value);
//                 // DSTR1 := '#L################# #L###############################';
//                 // if Customer.Get(Transaction."Customer No.") then
//                 //     CustAddress2 := Format(Customer."Address 2");
//                 // Value[1] := CustAddress2;
//                 // NodeName[1] := 'x';

//                 // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                 // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);

//                 // Clear(Value);
//                 // DSTR1 := '#L################# #L###############################';
//                 // if Customer.Get(Transaction."Customer No.") then
//                 //     CustCity := Format(Customer.City);
//                 // Value[1] := CustCity;
//                 // NodeName[1] := 'x';

//                 // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                 // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);

//                 // Clear(Value);
//                 // DSTR1 := '#L################# #L###############################';
//                 // if Customer.Get(Transaction."Customer No.") then
//                 //     CustCountry := Format(Customer."Country/Region Code");
//                 // if CountriesRegions.Get(CustCountry) then
//                 //     CountryName := CountriesRegions.Name;
//                 // Value[1] := CountryName;
//                 // NodeName[1] := 'x';

//                 // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                 // POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);

//                 Clear(Value);
//                 DSTR1 := '#L################# #L###############################';
//                 // Value[1] := PhoneNo + ':';
//                 // NodeName[1] := 'x';
//                 if Customer.Get(Transaction."Customer No.") then
//                     PhoneNumber := Format(Customer."Phone No.");
//                 Value[1] := PhoneNumber;
//                 NodeName[1] := 'x';

//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                 POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);

//                 // Clear(Value);
//                 // DSTR1 := '#L###### #L###############################';
//                 // Value[1] := VATNo;
//                 // NodeName[1] := 'x';
//                 // if Customer.Get(Transaction."Customer No.") then
//                 //     CustVATNo := Format(Customer."VAT Registration No.");
//                 // Value[2] := CustVATNo;
//                 // NodeName[2] := 'x';


//                 if Customer.Get(Transaction."Customer No.") then
//                     CustVATNo := Format(Customer."VAT Registration No.");
//                 if CustVATNo <> '' then begin
//                     Clear(Value);
//                     DSTR1 := '#L###### #L###############################';
//                     Value[1] := VATNo;
//                     NodeName[1] := 'x';
//                     Value[2] := CustVATNo;
//                     NodeName[2] := 'x';

//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                     POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, true, false, false, Tray);
//                 end;
//                 POSPrintUtility.PrintSeperator(Tray);
//             end;
//         end;
//     end;
//     //end;

//     procedure PrintRecommendation(TransactionHeader: Record "LSC Transaction Header")
//     var
//         IsHandled: Boolean;
//         Item: Record Item;
//         LSRecommendsSetup: Record "LSC Recomm. Setup";
//         LSRecommendsItemBuffer: Record "LSC Recomm. Item Buffer";
//         // LSRecommendsFunctions: Codeunit "LSC LS Recommends Functions";
//         LineNo: Integer;
//         LineLength: Integer;
//         Tray: Integer;
//         DSTR1: Text[50];
//     begin
//         if IsHandled then
//             exit;

//         if not LSRecommendsSetup.FindFirst then
//             exit;

//         if not LSRecommendsSetup."Print Recommendation on Slip" then
//             exit;

//         LineLength := LineLen;
//         Tray := 2;

//         DSTR1 := CopyStr('#L################################################', 1, LineLength);

//         if LSRecommendsSetup."Show Recommendation on Total" or LSRecommendsSetup."Show Recommendation on POS" then begin
//             LSRecommendsItemBuffer.SetCurrentKey(Rating);
//             LSRecommendsItemBuffer.SetAscending(Rating, false);
//             LSRecommendsItemBuffer.SetRange("Store No.", TransactionHeader."Store No.");
//             LSRecommendsItemBuffer.SetRange("POS Terminal No.", TransactionHeader."POS Terminal No.");
//             LSRecommendsItemBuffer.SetRange("Receipt No.", TransactionHeader."Receipt No.");
//             LSRecommendsItemBuffer.SetRange(Use, true);
//         end else
//             GetRecommendedItemsForPrinting(TransactionHeader, LSRecommendsItemBuffer);

//         if LSRecommendsItemBuffer.FindSet then begin
//             POSPrintUtility.PrintLine(Tray, '');
//             Value[1] := RecommendationText;
//             NodeName[1] := 'Recommendation';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(980, 1, NodeName, Value, DSTR1, false, false, false, false, Tray);

//             LineNo := 0;
//             repeat
//                 if not FindItemInTransSalesEntry(TransactionHeader, LSRecommendsItemBuffer."Recommended Item No.") then
//                     if Item.Get(LSRecommendsItemBuffer."Recommended Item No.") then begin
//                         LineNo += 1;
//                         Value[1] := Item.Description;
//                         NodeName[1] := 'Item Description';
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                         NodeName[2] := 'Line No.';
//                         Value[2] := Format(LineNo);
//                         POSPrintUtility.AddPrintLine(990, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                     end;
//             until LSRecommendsItemBuffer.Next = 0;
//             POSPrintUtility.PrintLine(Tray, '');
//         end;
//     end;

//     procedure GetReceiptBarcodeWidthAndHeight(var pPosTerminal: Record "LSC POS Terminal"; var bcWidth: Integer; var bcHeight: Integer)
//     begin
//         if pPosTerminal."Receipt Barcode Width" > 0 then
//             bcWidth := pPosTerminal."Receipt Barcode Width"
//         else begin
//             if (ActivePrinter.Printer = ActivePrinter.Printer::"ePOS-Printer") and
//                (pPosTerminal."Print Receipt BC Type" <> pPosTerminal."Print Receipt BC Type"::QRCODE) then
//                 bcWidth := 2
//             else
//                 bcWidth := 8;
//         end;

//         if pPosTerminal."Receipt Barcode Height" > 0 then
//             bcHeight := pPosTerminal."Receipt Barcode Height"
//         else
//             bcHeight := 40;
//     end;

//     local procedure GetRecommendedItemsForPrinting(TransactionHeader: Record "LSC Transaction Header"; var LSRecommendsItemBuffer: Record "LSC Recomm. Item Buffer")
//     var
//         // LSRecommendsFunctions: Codeunit "LSC Recomm. Mgt.";
//         ErrorText: Text;
//     begin
//         //verify item
//         LSRecommendsItemBuffer.SetRange("Store No.", TransactionHeader."Store No.");
//         LSRecommendsItemBuffer.SetRange("POS Terminal No.", TransactionHeader."POS Terminal No.");
//         LSRecommendsItemBuffer.SetRange("Receipt No.", TransactionHeader."Receipt No.");
//         LSRecommendsItemBuffer.ModifyAll(Use, false);

//         // if not LSRecommendsFunctions.Initialize(true) then
//         //     exit;

//         GetRecommendationForPrinting(TransactionHeader, '', LSRecommendsItemBuffer, ErrorText);
//         LSRecommendsItemBuffer.SetCurrentKey(Rating);
//         LSRecommendsItemBuffer.SetAscending(Rating, false);
//         LSRecommendsItemBuffer.SetRange("Store No.", TransactionHeader."Store No.");
//         LSRecommendsItemBuffer.SetRange("POS Terminal No.", TransactionHeader."POS Terminal No.");
//         LSRecommendsItemBuffer.SetRange("Receipt No.", TransactionHeader."Receipt No.");
//         LSRecommendsItemBuffer.SetRange(Use, true);
//     end;

//     local procedure GetRecommendationForPrinting(TransactionHeader: Record "LSC Transaction Header"; BatchNo: Code[20]; var LSRecommendItemBuffer: Record "LSC Recomm. Item Buffer"; var ErrorText: Text): Boolean
//     var
//         Item: Record Item;
//         TransSalesEntry: Record "LSC Trans. Sales Entry";
//         POSTerminal: Record "LSC POS Terminal";
//         Store: Record "LSC Store";
//         ItemStatusLink: Record "LSC Item Status Link";
//         BOUtils: Codeunit "LSC BO Utils";
//     begin
//         Item.ClearMarks;
//         if TransactionHeader."Transaction Type" <> TransactionHeader."Transaction Type"::Sales then
//             exit(false);
//         TransSalesEntry.SetRange("Store No.", TransactionHeader."Store No.");
//         TransSalesEntry.SetRange("POS Terminal No.", TransactionHeader."POS Terminal No.");
//         TransSalesEntry.SetRange("Transaction No.", TransactionHeader."Transaction No.");
//         TransSalesEntry.SetFilter(Quantity, '<0');
//         if TransSalesEntry.FindSet then
//             repeat
//                 if Item.Get(TransSalesEntry."Item No.") then
//                     if not BOUtils.IsBlockFromRecommendation(Item."No.", '', TransSalesEntry."Variant Code", TransactionHeader."Store No.", '', Today, ItemStatusLink) then
//                         Item.Mark(true);
//             until TransSalesEntry.Next = 0;
//         Item.MarkedOnly(true);
//         exit(true);
//     end;

//     local procedure FindItemInTransSalesEntry(TransactionHeader: Record "LSC Transaction Header"; ItemNo: Code[20]): Boolean
//     var
//         TransSalesEntry: Record "LSC Trans. Sales Entry";
//     begin
//         TransSalesEntry.SetRange("Store No.", TransactionHeader."Store No.");
//         TransSalesEntry.SetRange("POS Terminal No.", TransactionHeader."POS Terminal No.");
//         TransSalesEntry.SetRange("Transaction No.", TransactionHeader."Transaction No.");
//         TransSalesEntry.SetRange("Item No.", ItemNo);
//         if TransSalesEntry.FindFirst then
//             exit(true);

//         exit(false);
//     end;

//     procedure PrintSalesInfo(var Transaction: Record "LSC Transaction Header"; Tray: Integer)
//     var
//         OrderTransaction: Record "LSC Transaction Header";
//         TransInfoCode: Record "LSC Trans. Infocode Entry";
//         Customer: Record Customer;
//         SalesEntry: Record "LSC Trans. Sales Entry";
//         LSCTransSalesEntry: Record "LSC Trans. Sales Entry";
//         Item: Record Item;
//         VATSetup: Record "LSC POS VAT Code";
//         MixMatchEntry: Record "LSC Trans. Mix & Match Entry";
//         PeriodicDiscount: Record "LSC Periodic Discount";
//         TransInfoEntry: Record "LSC Trans. Infocode Entry";
//         POSTerminal: Record "LSC POS Terminal";
//         IncExpEntry: Record "LSC Trans. Inc./Exp. Entry";
//         IncExpAcc: Record "LSC Income/Expense Account";
//         CompInfo: Record "Company Information";
//         ItemVariant: Record "Item Variant";
//         Contact: Record Contact;
//         ItemName: Text[80];
//         ItemName1: Text[80];
//         ItemNameTemp: Text[80]; //Not a very good name for a variable of type Text
//         ItemNameArr: array[20] of Text;
//         SalesLineAmount: Decimal;
//         SalesAmountVAT: array[5] of Decimal;
//         VATPerc: array[5] of Decimal;
//         VATAmount: array[5] of Decimal;
//         VATCode: array[5] of Code[10];
//         TmpVATPerc: Decimal;
//         i: Integer;
//         j: Integer;
//         k: integer;
//         SpaceStringPosition: Integer;
//         PrintItemNo: Integer;
//         VATPrinted: Boolean;
//         discText: Text[30];
//         discountSection: Boolean;
//         totalCustItemDisc: Decimal;
//         maxCounter: Integer;
//         PerDiscOffArr: array[250] of Code[20];
//         PerDiscOffAmtArr: array[250] of Decimal;
//         PerDiscOffArrCount: Integer;
//         DSTR1: Text[100];
//         QtyTxt: Text[15];
//         LineArr: array[10] of Text[50];
//         OrderByDepartment: Boolean;
//         LastDepartment: Code[10];
//         PrintItem: Boolean;
//         ItemUnitOfMeasure: Record "Item Unit of Measure";
//         TotalNumberOfItems: Decimal;
//         TotalSavings: Decimal;
//         SalesEntry2: Record "LSC Trans. Sales Entry";
//         LinkedItems: Record "LSC Linked Item";
//         CountItemOk: Boolean;
//         TransactionOrderEntry: Record "LSC Transaction Order Entry";
//         OptTypeValueEntry: Record "LSC Option Type Value Entry";
//         LineCount: Integer;
//         TransDiscountEntry: Record "LSC Trans. Discount Entry";
//         CouponHeader: Record "LSC Coupon Header";
//         DSTR2: Text[100];
//         DiscountText: Text[80];
//         OfferCode: Code[20];
//         TotalAmtForSummary: Decimal;
//         DiscountOnBlockPrintOffers: Decimal;
//         ParentItemLine: Record "LSC Trans. Sales Entry";
//         ParentItem: Record Item;
//         RecipeBufferTEMP: Record "LSC Trans. Sales Entry" temporary;
//         RecipeBufferTEMP2: Record "LSC Trans. Sales Entry" temporary;
//         RecipeBufferDetailTEMP_l: Record "LSC Trans. Discount Entry" temporary;
//         RecipeBufferTransInfoTEMP: Record "LSC Trans. Infocode Entry" temporary;
//         RecipeBufferTransInfoTextTEMP: Record "LSC Trans. Infocode Entry" temporary;
//         DiscountOnLine: Decimal;
//         IncomeExpenseAccount: Record "LSC Income/Expense Account";
//         ThisIsAHospTipsLine: Boolean;
//         TmpValue: Text[100];
//         StringLenBeforeSplitLine: Integer;
//         CompressItemOK: Boolean;
//         TipsStaff_l: Record "LSC Staff";
//         LastQuantity: Decimal;
//         ItemSoldUOMFactor: Decimal;
//         NegativeQty: Integer;
//         VATNotSet: Boolean;
//         VATPostingSetup: Record "VAT Posting Setup";
//         IsHandled: Boolean;
//         ClientSessionUtility: Codeunit "LSC Client Session Utility";
//         RetailSetup: Record "LSC Retail Setup";
//         FormatAddress: Codeunit "Format Address";
//         CustAddr: array[8] of Text[100];
//         TotalAddrLine: Integer;
//         ZALineCount: Integer;
//         CheckCopyCount: Integer; //CEN-1625
//         PrintReturnText: Boolean;
//         //VOX.WR >>
//         CurrencyExchRate: Record "Currency Exchange Rate";
//         CurrencyCode: array[10] of Code[10];
//         FirstCurrencyCode: Code[10];

//         PaymentLineCounter: Integer;
//         AdditionalCurrencies: boolean;
//         x: Integer;
//         //VOX.WR <<
//         TransPaymentLineCurrency: Record "LSC Trans. Payment Entry";
//         MultipleCurrencies: Boolean;
//     begin
//         //PrintSalesInfo
//         if IsHandled then
//             exit;

//         Clear(CurrencyCode);
//         PaymentLineCounter := 0;
//         TransPaymentLineCurrency.Reset();
//         TransPaymentLineCurrency.SetRange("Store No.", Transaction."Store No.");
//         TransPaymentLineCurrency.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//         TransPaymentLineCurrency.SetRange("Transaction No.", Transaction."Transaction No.");
//         TransPaymentLineCurrency.SetRange("Change Line", false);
//         if TransPaymentLineCurrency.FindSet() then begin
//             repeat
//                 PaymentLineCounter += 1;
//                 CurrencyCode[PaymentLineCounter] := TransPaymentLineCurrency."Currency Code";
//             until TransPaymentLineCurrency.next = 0;
//         end;

//         AdditionalCurrencies := false;
//         WHILE (x < PaymentLineCounter) and (not AdditionalCurrencies) DO BEGIN
//             x += 1;
//             if (x = 1) then
//                 FirstCurrencyCode := CurrencyCode[x];

//             AdditionalCurrencies := (CurrencyCode[x] <> FirstCurrencyCode);
//         END;


//         MultipleCurrencies := false;
//         if (not AdditionalCurrencies) then begin
//             if (CurrencyCode[1] = '') then begin // print slip in currency it is paid in zwl, USD, ZAR etc.
//                 clear(Currency);
//                 TransPaymentLineCurrency.init;
//             end else begin
//                 TransPaymentLineCurrency.setrange("Currency Code", CurrencyCode[1]);
//                 TransPaymentLineCurrency.findfirst;
//                 Currency.get(TransPaymentLineCurrency."Currency Code");
//             end;
//         end else begin
//             if (CurrencyCode[1] = '') then begin // print slip in currency it is paid in zwl, USD, ZAR etc.
//                 clear(Currency);
//                 TransPaymentLineCurrency.init;
//             end else begin
//                 TransPaymentLineCurrency.setrange("Currency Code", CurrencyCode[1]);
//                 TransPaymentLineCurrency.findfirst;
//                 Currency.get(TransPaymentLineCurrency."Currency Code");
//             end;
//         end;
//         // //VOX.WR T202LO224.0027 <<




//         // //VOX.WR <<

//         StringLenBeforeSplitLine := 11;

//         if GenPosFunc."Multiple Items Symbol" = '' then
//             GenPosFunc."Multiple Items Symbol" := ' x ';

//         TransInfoCode.SetRange("Store No.", Transaction."Store No.");
//         TransInfoCode.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//         TransInfoCode.SetRange("Transaction No.", Transaction."Transaction No.");
//         TransInfoCode.SetRange("Transaction Type", TransInfoCode."Transaction Type"::Header);
//         POSPrintUtility.PrintTransInfoCode(TransInfoCode, Tray, true);

//         Clear(Customer);

//         DSTR1 := '#T######################################';

//         if Transaction."Customer No." <> '' then begin
//             // RetailSetup.Get();
//             // if (RetailSetup."W1 for Country  Code" = RetailSetup."W1 for Country  Code"::ZA) and ((-1 * Transaction."Gross Amount") >= 5000) then begin
//             //     if Customer.Get(Transaction."Customer No.") then begin
//             //         FormatAddress.Customer(CustAddr, Customer);
//             //         TotalAddrLine := CompressArray(CustAddr);

//             //         DSTR1 := CopyStr('#L################################################', 1, LineLen);
//             //         for ZALineCount := 1 to TotalAddrLine do begin
//             //             Value[1] := CopyStr(CustAddr[ZALineCount], 1, 80);
//             //             NodeName[1] := StrSubstNo('Customer Address %1', i);
//             //             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             //             POSPrintUtility.AddPrintLine(200, 1, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             //         end;
//             //         Value[1] := Customer."VAT Registration No.";
//             //         NodeName[1] := 'VAT Registration No.';
//             //         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             //         POSPrintUtility.AddPrintLine(200, 1, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             //         POSPrintUtility.PrintSeperator(Tray);
//             //     end;
//             PrintCustomerInfo(Transaction, Tray);
//         end else begin
//             if Transaction."Post as Shipment" then begin
//                 Value[1] := Text_DelNot;
//                 NodeName[1] := 'Print Info';
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, '#C##################'), true, true, true, false));
//                 POSPrintUtility.AddPrintLine(250, 1, NodeName, Value, '#C##################', true, true, true, false, Tray);
//                 POSPrintUtility.PrintLine(Tray, '');
//             end;
//             if Customer.Get(Transaction."Customer No.") then begin
//                 Value[1] := CopyStr(Customer."No." + ' ' + Customer.Name, 1, MaxStrLen(Value[1]));
//                 NodeName[1] := 'x';
//                 Value[2] := Customer."No.";
//                 NodeName[2] := 'Customer No.';
//                 Value[3] := Customer.Name;
//                 NodeName[3] := 'Customer Name';
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(200, 3, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 POSPrintUtility.PrintSeperator(Tray);
//                 //end;
//             end;
//         end;
//         if Transaction."Sell-to Contact No." <> '' then begin
//             if Contact.Get(Transaction."Sell-to Contact No.") then begin
//                 Value[1] := CopyStr(Contact."No." + ' ' + Contact.Name, 1, MaxStrLen(Value[1]));
//                 NodeName[1] := 'x';
//                 Value[2] := Contact."No.";
//                 NodeName[2] := 'Contact No.';
//                 Value[3] := Contact.Name;
//                 NodeName[3] := 'Contact Name';
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(200, 3, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 POSPrintUtility.PrintSeperator(Tray);
//             end;
//         end;

//         PrintReturnText := true;
//         //OnBeforePrintReturnText(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted, Tray, DSTR1, PrintReturnText);

//         // if not FisPOSCommand.IsNOLocalizationEnabled then begin
//         //     if PrintReturnText then begin
//         //         if Transaction."Sale Is Return Sale" then begin
//         //             Value[1] := Text003;
//         //             NodeName[1] := 'Description';
//         //             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, '#C##################'), true, true, true, false));
//         //             POSPrintUtility.AddPrintLine(200, 1, NodeName, Value, DSTR1, false, false, false, false, Tray);
//         //             POSPrintUtility.PrintSeperator(Tray);
//         //         end;
//         //     end;
//         // end;

//         //OnAfterPrintReturnText(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted, Tray, DSTR1);

//         if not IsInvoice then begin
//             CheckCopyCount := 0;
//             IF Transaction."Sale Is Return Sale" then
//                 CheckCopyCount := 1;
//             if Transaction.GetPrintedCounter(1) > CheckCopyCount then
//                 POSPrintUtility.PrintCopyText(Tray)
//             else
//                 if bSecondPrintActive then begin
//                     DSTR1 := '#C##################';
//                     Value[1] := Text046;
//                     DSTR1 := '#C' + POSPrintUtility.StringPad('#', LineLen - 2);
//                     Value[1] := POSPrintUtility.StringPad('-', LineLen);
//                 end;
//         end;

//         if Transaction."Entry Status" = Transaction."Entry Status"::Training then
//             POSPrintUtility.PrintTrainingText(Tray);

//         PerDiscOffArrCount := 0;
//         totalCustItemDisc := 0;

//         Clear(TotalNumberOfItems);
//         Clear(TotalSavings);

//         LineCount := 0;
//         Clear(VATCode);
//         Clear(VATPerc);
//         Clear(VATAmount);
//         Clear(SalesAmountVAT);
//         Clear(SalesEntry);
//         Clear(Value);
//         tmpDeal.DeleteAll;
//         TmpPrintedSalesEntry.DeleteAll;
//         TmpPrintedDealPOSTransLine.DeleteAll;
//         if GenPosFunc."Print Disc/Cpn Info on Slip" in
//          [GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total",
//           GenPosFunc."Print Disc/Cpn Info on Slip"::"Summary information below Sub-total"] then begin
//             PeriodicDiscountInfoTEMP.Reset;
//             PeriodicDiscountInfoTEMP.DeleteAll;
//             Subtotal := 0;
//         end;
//         TotalAmt := 0;
//         TipsAmount1 := 0;
//         TipsText1 := '';
//         TipsAmount2 := 0;
//         TipsText2 := '';
//         if LocalizationExt.IsNALocalizationEnabled then begin
//             Clear(BreakdownLabel);
//             Clear(BreakdownAmt);
//             //Clear(SalesTaxCalc);
//             TempSalesLine.Reset;
//             TempSalesLine.DeleteAll;
//         end;
//         glTrans := Transaction;
//         SalesEntry.SetRange("Store No.", Transaction."Store No.");
//         SalesEntry.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//         SalesEntry.SetRange("Transaction No.", Transaction."Transaction No.");
//         OrderByDepartment := GenPosFunc."Receipt Printing by Category";
//         if OrderByDepartment then
//             SalesEntry.SetCurrentKey("Item Category Code");
//         if SalesEntry.Find('-') then begin
//             if GenPosFunc."Print Free Text on Receipt" then begin
//                 POSPrintUtility.PrintFreeTextLinesBeginning(SalesEntry, Tray, false);
//             end;
//             DSTR1 := '#L############### #R#################   ';
//             Value[1] := Text071;
//             Value[2] := Text004;
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//             POSPrintUtility.PrintSeperator(Tray);
//             //************************************************************************************************************************************************************
//             //****************************************************************************************************************************************************************
//             //****************************************************************************************************************************************************************
//             PrintItemNo := 0;
//             if POSTerminal.Get(SalesEntry."POS Terminal No.") then
//                 if POSTerminal."Receipt Setup Location" = POSTerminal."Receipt Setup Location"::Store then begin
//                     Store.Get(POSTR.GetStoreNo());
//                     case Store."Item No. on Receipt" of
//                         Store."Item No. on Receipt"::"Item Number":
//                             PrintItemNo := 1;
//                         Store."Item No. on Receipt"::"Barcode/Item Number":
//                             PrintItemNo := 2;
//                     end;
//                 end else begin
//                     case POSTerminal."Item No. on Receipt" of
//                         POSTerminal."Item No. on Receipt"::"Item Number":
//                             PrintItemNo := 1;
//                         POSTerminal."Item No. on Receipt"::"Barcode/Item Number":
//                             PrintItemNo := 2;
//                     end;
//                 end;

//             LastDepartment := '';
//             RecipeBufferTEMP.Reset;
//             RecipeBufferTEMP.DeleteAll;
//             RecipeBufferDetailTEMP_l.Reset;
//             RecipeBufferDetailTEMP_l.DeleteAll;
//             RecipeBufferTEMP2.Reset;
//             RecipeBufferTEMP2.DeleteAll;
//             RecipeBufferTransInfoTEMP.Reset;
//             RecipeBufferTransInfoTEMP.DeleteAll;
//             RecipeBufferTransInfoTextTEMP.Reset;
//             RecipeBufferTransInfoTextTEMP.DeleteAll;
//             repeat
//                 Clear(Item);
//                 if Item.Get(SalesEntry."Item No.") then;

//                 if SalesEntry."Parent Line No." = 0 then begin
//                     ParentItem := Item;
//                     ParentItemLine := SalesEntry;
//                 end;

//                 //All lines except deal lines are put into recipe-item buffer. For cases where lines must not be compressed, CompresItemOK is set as false
//                 CompressItemOK := true;
//                 if ParentItem."LSC Skip Compr. When Printed" then
//                     CompressItemOK := false;
//                 if not (SalesEntry."Orig. from Infocode" <> '') and (SalesEntry."Parent Line No." <> 0) then begin
//                     if SalesEntry."Price Change" then
//                         CompressItemOK := false;
//                     if SalesEntry."Scale Item" then
//                         CompressItemOK := false;
//                     if SalesEntry."Price in Barcode" then
//                         CompressItemOK := false;
//                     if SalesEntry.Quantity > 0 then begin
//                         CompressItemOK := false;
//                         NegativeQty += 1;
//                     end;
//                     if LastQuantity = 0 then
//                         LastQuantity := SalesEntry.Quantity;
//                     if (LastQuantity <> 0) and ((LastQuantity < 0) or (SalesEntry.Quantity < 0)) and (NegativeQty <> 0) then begin
//                         CompressItemOK := false;
//                         LastQuantity := 0;
//                     end;
//                 end;
//                 if (not SalesEntry."Deal Line") then
//                     POSPrintUtility.InsertIntoRecipeBuffer(
//                       SalesEntry, RecipeBufferTEMP, RecipeBufferTEMP2, ParentItemLine, RecipeBufferDetailTEMP_l,
//                       RecipeBufferTransInfoTEMP, RecipeBufferTransInfoTextTEMP, CompressItemOK);

//                 if POSTerminal."Print Total Savings" then begin
//                     TotalSavings := TotalSavings + SalesEntry."Discount Amount";
//                 end;

//                 if POSTerminal."Print Number of Items" then begin
//                     if (SalesEntry.Quantity < 0) then begin
//                         CountItemOk := true;
//                         if SalesEntry."Linked No. not Orig." then begin
//                             SalesEntry2.Reset;
//                             SalesEntry2.CopyFilters(SalesEntry);
//                             if SalesEntry2.Find('-') then begin
//                                 repeat
//                                     if (SalesEntry2."Item No." <> SalesEntry."Item No.") and SalesEntry2."Orig. of a Linked Item List" then begin
//                                         LinkedItems.Reset;
//                                         LinkedItems.SetRange("Item No.", SalesEntry2."Item No.");
//                                         LinkedItems.SetRange("Linked Item No.", SalesEntry."Item No.");
//                                         LinkedItems.SetFilter("Sales Type", '%1|%2', '', Transaction."Sales Type");
//                                         if LinkedItems.FindFirst then begin
//                                             if LinkedItems."Deposit Item" then
//                                                 CountItemOk := false;
//                                         end;
//                                     end;
//                                 until (SalesEntry2.Next = 0) or not CountItemOk;
//                             end;
//                         end;

//                         if CountItemOk then begin
//                             if ItemUnitOfMeasure.Get(SalesEntry."Item No.", SalesEntry."Unit of Measure") then begin
//                                 if ItemUnitOfMeasure."LSC Count as 1 on Receipt" then
//                                     TotalNumberOfItems := TotalNumberOfItems + 1
//                                 else
//                                     TotalNumberOfItems := TotalNumberOfItems + Abs(SalesEntry.Quantity);
//                             end else
//                                 TotalNumberOfItems := TotalNumberOfItems + Abs(SalesEntry.Quantity);
//                         end;

//                     end;
//                 end;

//                 if SalesEntry."Deal Line" then begin
//                     POSPrintUtility.PrintDeal(SalesEntry, Tray, PrintItemNo);
//                     POSPrintUtility.CollectDiscInfo(SalesEntry, Tray, TotalAmt, Subtotal, PeriodicDiscountInfoTEMP);
//                     if GenPosFunc."Print Disc/Cpn Info on Slip" =
//                       GenPosFunc."Print Disc/Cpn Info on Slip"::"No printing"
//                     then
//                         if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                             SalesLineAmount := SalesEntry."Net Amount"
//                         else
//                             SalesLineAmount := SalesEntry."Net Amount" + SalesEntry."VAT Amount"
//                     else
//                         if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                             SalesLineAmount :=
//                               SalesEntry."Net Amount" - SalesEntry."Discount Amount"
//                         else
//                             SalesLineAmount :=
//                               SalesEntry."Net Amount" + SalesEntry."VAT Amount"
//                               - SalesEntry."Discount Amount";
//                     if GenPosFunc."Print Disc/Cpn Info on Slip" =
//                         GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail information for each line"
//                     then
//                         TotalAmt := TotalAmt + SalesLineAmount
//                     else
//                         if GenPosFunc."Print Disc/Cpn Info on Slip" =
//                           GenPosFunc."Print Disc/Cpn Info on Slip"::"No printing"
//                         then
//                             TotalAmt := TotalAmt + SalesLineAmount;
//                     //***************************************** normal line, not deal line printed with recipe-item buffer
//                 end else begin
//                     POSPrintUtility.CollectDiscInfo(SalesEntry, Tray, TotalAmt, Subtotal, PeriodicDiscountInfoTEMP);
//                 end;

//                 totalCustItemDisc := totalCustItemDisc + SalesEntry."Infocode Discount";

//                 i := 0;
//                 j := 0;
//                 VATNotSet := true;
//                 if SalesEntry."Net Amount" > 0 then
//                     if Item.Get(SalesEntry."Item No.") then
//                         if VATPostingSetup.Get(Item."VAT Bus. Posting Gr. (Price)", Item."VAT Prod. Posting Group") then
//                             if VATSetup.Get(VATPostingSetup."LSC POS Terminal VAT Code") then
//                                 VATNotSet := false;
//                 if VATNotSet then
//                     if VATSetup.Get(SalesEntry."VAT Code") then
//                         VATNotSet := false;
//                 if (VATSetup."VAT Code" <> '') and not VATNotSet then begin
//                     repeat
//                         i := i + 1;
//                         if j = 0 then
//                             if VATCode[i] = '' then
//                                 j := i;
//                     until (VATCode[i] = VATSetup."VAT Code") or (i >= 5);
//                     if VATCode[i] <> VATSetup."VAT Code" then begin
//                         i := j;
//                         VATPerc[i] := VATSetup."VAT %";
//                         VATCode[i] := VATSetup."VAT Code";
//                     end;
//                     VATAmount[i] := VATAmount[i] + SalesEntry."VAT Amount";
//                     SalesAmountVAT[i] := SalesAmountVAT[i] + SalesEntry."Net Amount" + SalesEntry."VAT Amount";
//                 end;
//                 LineCount := LineCount + 1;
//             until SalesEntry.Next = 0;
//         end;

//         RecipeBufferTEMP.Reset;
//         RecipeBufferTEMP2.Reset;
//         RecipeBufferTEMP.SetRange("Parent Line No.", 0);
//         if OrderByDepartment then
//             RecipeBufferTEMP.SetCurrentKey("Item Category Code");
//         if RecipeBufferTEMP.Find('-') then
//             repeat
//                 if OrderByDepartment and (RecipeBufferTEMP."Item Category Code" <> LastDepartment) then begin
//                     DSTR1 := '#L######################################';
//                     Value[1] := RecipeBufferTEMP."Item Category Code";
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                     LastDepartment := RecipeBufferTEMP."Item Category Code";
//                 end;

//                 DiscountOnLine := 0;
//                 if GenPosFunc."Print Disc/Cpn Info on Slip" in
//                   [GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail information for each line",
//                    GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total",
//                    GenPosFunc."Print Disc/Cpn Info on Slip"::"Summary information below Sub-total"] then begin
//                     DiscountOnLine := -RecipeBufferTEMP."Discount Amount";
//                 end;

//                 ItemName := GetItemName(RecipeBufferTEMP."Item No.", RecipeBufferTEMP."Variant Code", Customer."Language Code", Store."Language Code");

//                 Clear(Value);
//                 DSTR1 := '#L######### #L###################';
//                 if PrintItemNo <> 0 then begin
//                     if PrintItemNo = 1 then begin
//                         Value[1] := Text074;
//                         NodeName[1] := 'x';
//                         Value[2] := RecipeBufferTEMP."Item No.";
//                         NodeName[2] := 'Item No.';
//                     end
//                     else begin
//                         if RecipeBufferTEMP."Barcode No." <> '' then begin
//                             Value[1] := Text075;
//                             NodeName[1] := 'x';
//                             Value[2] := RecipeBufferTEMP."Barcode No.";
//                             NodeName[2] := 'Barcode';
//                         end
//                         else begin
//                             Value[1] := Text074;
//                             NodeName[1] := 'x';
//                             Value[2] := RecipeBufferTEMP."Item No.";
//                             NodeName[2] := 'Item No.';
//                         end;
//                     end;
//                     Value[3] := Format(RecipeBufferTEMP."Line No.");
//                     NodeName[3] := 'Line No.';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(300, 3, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 end;


//                 if (Abs(RecipeBufferTEMP.Quantity) <> 1) or
//                    ((RecipeBufferTEMP."UOM Quantity" <> 0) and (Abs(RecipeBufferTEMP."UOM Quantity") <> 1)) or
//                    RecipeBufferTEMP."Scale Item" or               //details always printed.
//                    RecipeBufferTEMP."Price in Barcode"
//                 then begin
//                     DSTR1 := '#L######################################';
//                     Value[1] := ItemName;
//                     NodeName[1] := 'Item Description';
//                     Value[2] := Format(RecipeBufferTEMP."Line No.");
//                     NodeName[2] := 'Line No.';
//                     Value[3] := RecipeBufferTEMP."Item No.";
//                     NodeName[3] := 'Item No.';
//                     Value[4] := RecipeBufferTEMP."Variant Code";
//                     NodeName[4] := 'Variant Code';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(300, 4, NodeName, Value, DSTR1, false, false, false, false, Tray);



//                     Clear(Value);
//                     DSTR1 := '   #L################### #N########## #R';
//                     if RecipeBufferTEMP."Scale Item" or RecipeBufferTEMP."Price in Barcode" then begin
//                         if RecipeBufferTEMP."Weight Manually Entered" then
//                             DSTR1 := 'MAN #L################## #N########## #R';
//                         if ClientSessionUtility.FindLocalizedVersion = 'AU' then
//                             Value[1] := 'Net' + ' ';
//                         Value[1] :=
//                           Value[1] + FormatWeight(-RecipeBufferTEMP.Quantity, RecipeBufferTEMP."Unit of Measure") +
//                           ' ' + GenPosFunc."Multiple Items Symbol" + ' ';
//                         //RAY >>
//                         //TmpValue := POSFunctions.FormatPricePrUnit(RecipeBufferTEMP.Price, RecipeBufferTEMP."Unit of Measure");                        
//                         TmpValue := FormatPricePrUnit(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                            RecipeBufferTEMP.Price), Currency."Amount Rounding Precision"), RecipeBufferTEMP."Unit of Measure");
//                         //RAY <<
//                         if Item.Get(RecipeBufferTEMP."Item No.") then
//                             if RecipeBufferTEMP."Unit of Measure" <> Item."Base Unit of Measure" then begin
//                                 ItemSoldUOMFactor := 0;
//                                 if ItemUnitOfMeasure.Get(RecipeBufferTEMP."Item No.", RecipeBufferTEMP."Unit of Measure") then
//                                     ItemSoldUOMFactor := ItemUnitOfMeasure."Qty. per Unit of Measure";
//                                 if (ItemSoldUOMFactor <> 1) and (ItemSoldUOMFactor <> 0) then begin
//                                     Value[1] := FormatWeight(-RecipeBufferTEMP.Quantity / ItemSoldUOMFactor, RecipeBufferTEMP."Unit of Measure") +
//                                       ' ' + GenPosFunc."Multiple Items Symbol" + ' ';
//                                     //RAY >>
//                                     //TmpValue := POSFunctions.FormatPricePrUnit(RecipeBufferTEMP.Price * ItemSoldUOMFactor, RecipeBufferTEMP."Unit of Measure");
//                                     TmpValue := FormatPricePrUnit(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                                                RecipeBufferTEMP.Price), Currency."Amount Rounding Precision") * ItemSoldUOMFactor, RecipeBufferTEMP."Unit of Measure");
//                                     //RAY <<
//                                 end;
//                             end;
//                         if StrLen(TmpValue) > StringLenBeforeSplitLine then begin
//                             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, (RecipeBufferTEMP."Periodic Discount" <> 0), false, false));
//                             Value[1] := TmpValue;
//                         end else
//                             Value[1] := Value[1] + TmpValue;
//                     end else begin
//                         if RecipeBufferTEMP."Unit of Measure" = '' then
//                             RecipeBufferTEMP."Unit of Measure" := Text131;
//                         if RecipeBufferTEMP."UOM Quantity" <> 0 then begin
//                             RecipeBufferTEMP.Quantity := RecipeBufferTEMP."UOM Quantity";
//                             RecipeBufferTEMP.Price := RecipeBufferTEMP."UOM Price";
//                         end;
//                         Value[1] :=
//                           POSFunctions.FormatQty(-RecipeBufferTEMP.Quantity) + ' ' + LowerCase(RecipeBufferTEMP."Unit of Measure") +
//                           ' ' + GenPosFunc."Multiple Items Symbol" + ' ';
//                         //RAY >>
//                         //Value[1] := Value[1] + POSFunctions.FormatPrice(RecipeBufferTEMP.Price);
//                         CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                         if CurrencyExchRate.FindLast() then
//                             Value[1] := Value[1] + POSFunctions.FormatPrice(RecipeBufferTEMP.Price * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                         else
//                             Value[1] := Value[1] + POSFunctions.FormatPrice(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",//panapa
//                                                                RecipeBufferTEMP.Price), Currency."Amount Rounding Precision"));
//                         //RAY <<
//                     end;

//                     NodeName[1] := 'x';
//                     //RAY >>
//                     if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then begin
//                         CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                         if CurrencyExchRate.FindLast() then
//                             Value[2] := POSFunctions.FormatAmount(-(RecipeBufferTEMP."Net Amount") * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                         else
//                             Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                             -(RecipeBufferTEMP."Net Amount")), Currency."Amount Rounding Precision"))
//                     end
//                     else
//                 //Value[2] := POSFunctions.FormatAmount(-(RecipeBufferTEMP."Net Amount" + RecipeBufferTEMP."VAT Amount" + DiscountOnLine));

//                 //***********************************************************************************************
//                 //BINGO
//                 begin
//                         //Calculate Receipt Line Totals
//                         CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                         if CurrencyExchRate.FindLast() then
//                             Value[2] := Format((-(RecipeBufferTEMP."Net Amount" + RecipeBufferTEMP."VAT Amount") * CurrencyExchRate."LSC POS Exchange Rate Amount"))
//                         else
//                             Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                             -(RecipeBufferTEMP."Net Amount" + RecipeBufferTEMP."VAT Amount")), Currency."Amount Rounding Precision"));
//                     end;
//                     //**********************************************************************************************
//                     NodeName[2] := 'Amount';
//                     if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then begin
//                         if RecipeBufferTEMP."VAT Amount" <> 0 then begin
//                             Value[3] := 'T';
//                             NodeName[3] := 'VAT Code';
//                         end else begin
//                             Value[3] := 'N';
//                             NodeName[3] := 'VAT Code';
//                         end;
//                     end else begin
//                         Value[3] := RecipeBufferTEMP."VAT Code";
//                         NodeName[3] := 'VAT Code';
//                     end;
//                     Value[4] := Format(RecipeBufferTEMP."Line No.");
//                     NodeName[4] := 'Line No.';
//                     Value[5] := RecipeBufferTEMP."Unit of Measure";
//                     NodeName[5] := 'UOM ID';
//                     Value[6] := POSFunctions.FormatQty(-RecipeBufferTEMP.Quantity);
//                     NodeName[6] := 'Quantity';
//                     //RAY >>
//                     CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                     if CurrencyExchRate.FindLast() then
//                         Value[7] := POSFunctions.FormatPrice((RecipeBufferTEMP.Price - RecipeBufferTEMP."Discount Amount") * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                     else
//                         Value[7] := POSFunctions.FormatPrice(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                             (RecipeBufferTEMP.Price - RecipeBufferTEMP."Discount Amount")), Currency."Amount Rounding Precision"));
//                     //RAY <<                                       
//                     NodeName[7] := 'Price';
//                     //*********************************************************************************
//                     //This is what we ere looking for
//                     //************************************************************************************
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, (RecipeBufferTEMP."Periodic Discount" <> 0), false, false));
//                     POSPrintUtility.AddPrintLine(300, 7, NodeName, Value, DSTR1, false, (RecipeBufferTEMP."Periodic Discount" <> 0), false, false, Tray);

//                     Clear(Value);
//                     Value[1] := 'Disc %:';
//                     NodeName[1] := 'x';
//                     Value[2] := Format(RecipeBufferTEMP."Discount %");
//                     NodeName[2] := 'Disc %';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));

//                     if RecipeBufferTEMP."Lot No." <> '' then begin
//                         Clear(Value);
//                         Value[1] := 'Lot No.:';
//                         NodeName[1] := 'x';
//                         Value[2] := Format(RecipeBufferTEMP."Lot No.");
//                         NodeName[2] := 'Lot No';
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));

//                         Clear(Value);
//                         Value[1] := 'Expiration Date:';
//                         NodeName[1] := 'x';
//                         Value[2] := Format(RecipeBufferTEMP."Expiration Date");
//                         NodeName[2] := 'Expiration Date';
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     end;

//                     Clear(Value);
//                     Value[1] := ' ';
//                     NodeName[1] := 'x';
//                     Value[2] := ' ';
//                     NodeName[2] := 'y';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(300, 10, NodeName, Value, DSTR1, false, (RecipeBufferTEMP."Periodic Discount" <> 0), false, false, Tray);
//                 end
//                 else begin
//                     DSTR1 := '#L###################### #N########## #R';
//                     if StrLen(ItemName) > 23 then
//                         Value[1] := (CopyStr(ItemName, 1, 23) + '-') else
//                         Value[1] := ItemName;
//                     if RecipeBufferTEMP."Unit of Measure" <> '' then
//                         Value[1] := Value[1] + ' ' + LowerCase(RecipeBufferTEMP."Unit of Measure");
//                     NodeName[1] := 'x';

//                     //Calculate Receipt Line Totals
//                     if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                         //VOX.WR >>
//                         //Value[2] := POSFunctions.FormatAmount(-(RecipeBufferTEMP."Net Amount" + DiscountOnLine))
//                         Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', Currency.Code,
//                                                                -(RecipeBufferTEMP."Net Amount")), Currency."Amount Rounding Precision"))
//                     else begin
//                         CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                         if CurrencyExchRate.FindLast() then
//                             // POSFunctions.FormatPrice(RecipeBufferTEMP.Price * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                             Value[2] := POSFunctions.FormatAmount(-(RecipeBufferTEMP."Net Amount" + RecipeBufferTEMP."VAT Amount") * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                         else
//                             Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', Currency.Code,
//                                                                    -(RecipeBufferTEMP."Net Amount" + RecipeBufferTEMP."VAT Amount")), Currency."Amount Rounding Precision"));
//                     end;
//                     //VOX.WR <<
//                     NodeName[2] := 'Amount';
//                     if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then begin
//                         if RecipeBufferTEMP."VAT Amount" <> 0 then begin
//                             Value[3] := 'T';
//                             NodeName[3] := 'VAT Code';
//                         end else begin
//                             Value[3] := 'N';
//                             NodeName[3] := 'VAT Code';
//                         end;
//                     end else begin
//                         Value[3] := RecipeBufferTEMP."VAT Code";
//                         NodeName[3] := 'VAT Code';
//                     end;
//                     Value[4] := Format(RecipeBufferTEMP."Line No.");
//                     NodeName[4] := 'Line No.';

//                     Value[6] := RecipeBufferTEMP."Unit of Measure";
//                     NodeName[6] := 'UOM ID';
//                     Value[7] := POSFunctions.FormatQty(-RecipeBufferTEMP.Quantity);
//                     NodeName[7] := 'Quantity';
//                     //RAY >>
//                     CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                     if CurrencyExchRate.FindLast() then
//                         Value[8] := POSFunctions.FormatPrice((RecipeBufferTEMP.Price - RecipeBufferTEMP."Discount Amount") * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                     else
//                         Value[8] := POSFunctions.FormatPrice(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                    (RecipeBufferTEMP.Price - RecipeBufferTEMP."Discount Amount")), Currency."Amount Rounding Precision"));
//                     //RAY >>
//                     NodeName[8] := 'Price';
//                     Value[9] := RecipeBufferTEMP."Item No.";
//                     NodeName[9] := 'Item No.';
//                     Value[10] := RecipeBufferTEMP."Variant Code";
//                     NodeName[10] := 'Variant Code';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, (RecipeBufferTEMP."Periodic Discount" <> 0), false, false));

//                     Clear(Value);
//                     Value[1] := CopyStr(ItemName, 24, 48);
//                     NodeName[1] := 'Item Description';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, (RecipeBufferTEMP."Periodic Discount" <> 0), false, false));

//                     Clear(Value);
//                     Value[1] := 'Disc %:';
//                     NodeName[1] := 'x';
//                     Value[2] := Format(RecipeBufferTEMP."Discount %");
//                     NodeName[2] := 'Disc %';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));

//                     if RecipeBufferTEMP."Lot No." <> '' then begin
//                         Clear(Value);
//                         Value[1] := 'Lot No.:';
//                         NodeName[1] := 'x';
//                         Value[2] := Format(RecipeBufferTEMP."Lot No.");
//                         NodeName[2] := 'Lot No';
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));

//                         Clear(Value);
//                         Value[1] := 'Expiration Date:';
//                         NodeName[1] := 'x';
//                         Value[2] := Format(RecipeBufferTEMP."Expiration Date");
//                         NodeName[2] := 'Expiration Date';
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     end;

//                     Clear(Value);
//                     Value[1] := ' ';
//                     NodeName[1] := 'x';
//                     Value[2] := ' ';
//                     NodeName[2] := 'y';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(300, 10, NodeName, Value, DSTR1, false, (RecipeBufferTEMP."Periodic Discount" <> 0), false, false, Tray);
//                 end;
//                 if GenPosFunc."Print Free Text on Receipt" then
//                     POSPrintUtility.PrintFreeTextLinesFromBuffer(RecipeBufferTEMP, RecipeBufferTransInfoTextTEMP, Tray, false);

//                 PrintItemPOSText(RecipeBufferTEMP."Item No.", Customer."Language Code", Store."Language Code", RecipeBufferTEMP."Line No.", Tray);

//                 RecipeBufferTransInfoTEMP.SetRange("Store No.", Transaction."Store No.");
//                 RecipeBufferTransInfoTEMP.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//                 RecipeBufferTransInfoTEMP.SetRange("Transaction No.", Transaction."Transaction No.");
//                 RecipeBufferTransInfoTEMP.SetRange("Transaction Type", RecipeBufferTransInfoTEMP."Transaction Type"::"Sales Entry");
//                 RecipeBufferTransInfoTEMP.SetRange("Line No.", RecipeBufferTEMP."Line No.");
//                 POSPrintUtility.PrintTransInfoCode(RecipeBufferTransInfoTEMP, Tray, false);

//                 if GenPosFunc."Print Disc/Cpn Info on Slip" in
//                   [GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total",
//                   GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail information for each line"]
//                 then begin
//                     RecipeBufferDetailTEMP_l.Reset;
//                     RecipeBufferDetailTEMP_l.SetRange("Store No.", RecipeBufferTEMP."Store No.");
//                     RecipeBufferDetailTEMP_l.SetRange("POS Terminal No.", RecipeBufferTEMP."POS Terminal No.");
//                     RecipeBufferDetailTEMP_l.SetRange("Transaction No.", RecipeBufferTEMP."Transaction No.");
//                     RecipeBufferDetailTEMP_l.SetRange(RecipeLineNo, RecipeBufferTEMP."Line No.");
//                     if RecipeBufferDetailTEMP_l.FindSet then
//                         repeat
//                             if RecipeBufferDetailTEMP_l."Offer Type" = RecipeBufferDetailTEMP_l."Offer Type"::Line then
//                                 DiscountText := Text084
//                             else
//                                 DiscountText := Format(RecipeBufferDetailTEMP_l."Offer Type");
//                             Clear(PeriodicDiscount);
//                             if RecipeBufferDetailTEMP_l."Offer Type" = RecipeBufferDetailTEMP_l."Offer Type"::Coupon then begin
//                                 if CouponHeader.Get(RecipeBufferDetailTEMP_l."Offer No.") then
//                                     DiscountText := CouponHeader.Description;
//                             end else
//                                 if PeriodicDiscount.Get(RecipeBufferDetailTEMP_l."Offer No.") then
//                                     DiscountText := PeriodicDiscount.Description
//                                 else
//                                     case RecipeBufferDetailTEMP_l."Offer Type" of
//                                         RecipeBufferDetailTEMP_l."Offer Type"::Total:
//                                             DiscountText := Text024;
//                                         RecipeBufferDetailTEMP_l."Offer Type"::Line:
//                                             DiscountText := Text084;
//                                         else
//                                             DiscountText := Format(RecipeBufferDetailTEMP_l."Offer Type");
//                                     end;
//                             DiscountText := ConvertStr(DiscountText, '&', '+');
//                             if not PeriodicDiscount."Block Printing" then begin
//                                 if not RecipeBufferTEMP."Deal Line" then begin
//                                     if RecipeBufferDetailTEMP_l."Discount Amount" <> 0 then begin
//                                         if not ((RecipeBufferDetailTEMP_l."Offer Type" = RecipeBufferDetailTEMP_l."Offer Type"::Total) and
//                                           (GenPosFunc."Print Disc/Cpn Info on Slip" =
//                                           GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total")) then begin
//                                             DSTR2 := '   #L################# #N############   ';
//                                             Value[1] := DiscountText;
//                                             NodeName[1] := 'Detail Text';
//                                             //RAY >>
//                                             //Value[2] := POSFunctions.FormatAmount(-RecipeBufferDetailTEMP_l."Discount Amount");
//                                             Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                -RecipeBufferDetailTEMP_l."Discount Amount"), Currency."Amount Rounding Precision"));
//                                             //RAY <<
//                                             NodeName[2] := 'Detail Amount';
//                                             Value[3] := Format(RecipeBufferTEMP."Line No.");
//                                             NodeName[3] := 'Line No.';
//                                             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//                                             POSPrintUtility.AddPrintLine(360, 3, NodeName, Value, DSTR2, false, false, false, false, Tray);
//                                         end;
//                                     end;
//                                     if RecipeBufferDetailTEMP_l.Points <> 0 then begin
//                                         DSTR2 := '   #L################# #N############   ';
//                                         Value[1] := DiscountText;
//                                         NodeName[1] := 'Detail Text';
//                                         Value[2] := POSFunctions.FormatAmount(RecipeBufferDetailTEMP_l.Points) + ' ' + Text232;
//                                         NodeName[2] := 'x';
//                                         Value[3] := Format(RecipeBufferTEMP."Line No.");
//                                         NodeName[3] := 'Line No.';
//                                         Value[4] := POSFunctions.FormatAmount(RecipeBufferDetailTEMP_l.Points);
//                                         NodeName[4] := 'Detail Amount';
//                                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, false, false, false));
//                                         POSPrintUtility.AddPrintLine(360, 4, NodeName, Value, DSTR2, false, false, false, false, Tray);
//                                     end;
//                                 end;
//                             end;
//                         until RecipeBufferDetailTEMP_l.Next = 0;
//                 end;

//                 RecipeBufferTEMP2.SetRange("Parent Line No.", RecipeBufferTEMP."Line No.");
//                 if RecipeBufferTEMP2.FindSet then
//                     repeat
//                         ItemName := GetItemName(RecipeBufferTEMP2."Item No.", RecipeBufferTEMP2."Variant Code", Customer."Language Code", Store."Language Code");

//                         DSTR1 := '#L######################################';
//                         Value[1] := ItemName;
//                         NodeName[1] := 'Item Description';
//                         Value[2] := Format(RecipeBufferTEMP2."Line No.");
//                         NodeName[2] := 'Line No.';
//                         Value[3] := RecipeBufferTEMP2."Item No.";
//                         NodeName[3] := 'Item No.';
//                         Value[4] := RecipeBufferTEMP2."Variant Code";
//                         NodeName[4] := 'Variant Code';
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                         POSPrintUtility.AddPrintLine(300, 4, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                         if RecipeBufferTEMP2."Unit of Measure" = '' then
//                             RecipeBufferTEMP2."Unit of Measure" := Text131;
//                         if RecipeBufferTEMP2."UOM Quantity" <> 0 then begin
//                             RecipeBufferTEMP2.Quantity := RecipeBufferTEMP2."UOM Quantity";
//                             //RAY >>
//                             //RecipeBufferTEMP2.Price := RecipeBufferTEMP2."UOM Price";
//                             RecipeBufferTEMP2.Quantity := Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                             RecipeBufferTEMP2."UOM Price"), Currency."Amount Rounding Precision");
//                             //RAY <<
//                         end;
//                         DSTR1 := '#L###################### #N########## #R';
//                         Value[1] :=
//                           POSFunctions.FormatQty(-RecipeBufferTEMP2.Quantity) + ' ' + LowerCase(RecipeBufferTEMP2."Unit of Measure") +
//                           ' ' + GenPosFunc."Multiple Items Symbol" + ' ';
//                         //RAY >>
//                         //Value[1] := Value[1] + POSFunctions.FormatPrice(RecipeBufferTEMP2.Price);
//                         Value[1] := Value[1] + POSFunctions.FormatPrice(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                            RecipeBufferTEMP2.Price), Currency."Amount Rounding Precision"));
//                         //RAY <<
//                         NodeName[1] := 'x';
//                         if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                             //RAY >>
//                             //Value[2] := POSFunctions.FormatAmount(-(RecipeBufferTEMP2."Net Amount"))
//                             Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                -(RecipeBufferTEMP2."Net Amount")), Currency."Amount Rounding Precision"))
//                         else
//                             //Value[2] := POSFunctions.FormatAmount(-(RecipeBufferTEMP2."Net Amount" + RecipeBufferTEMP2."VAT Amount"));
//                             Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                -(RecipeBufferTEMP2."Net Amount" + RecipeBufferTEMP2."VAT Amount")), Currency."Amount Rounding Precision"));
//                         //VOX.WR <<
//                         NodeName[2] := 'Amount';
//                         Value[3] := RecipeBufferTEMP2."VAT Code";
//                         NodeName[3] := 'VAT Code';
//                         Value[4] := Format(RecipeBufferTEMP2."Line No.");
//                         NodeName[4] := 'Line No.';
//                         Value[5] := RecipeBufferTEMP2."Unit of Measure";
//                         NodeName[5] := 'UOM ID';
//                         Value[6] := POSFunctions.FormatQty(-RecipeBufferTEMP2.Quantity);
//                         NodeName[6] := 'Quantity';
//                         //RAY >>
//                         //Value[7] := POSFunctions.FormatPrice(RecipeBufferTEMP2.Price);
//                         Value[7] := POSFunctions.FormatPrice(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                            RecipeBufferTEMP2.Price), Currency."Amount Rounding Precision"));
//                         //VOX.WR <<
//                         NodeName[7] := 'Price';

//                         //***************************************************************************************************************************
//                         /* NOT DOWN HERE -> WE HAVE TO GO UP */
//                         //*****************************************************************************************************************************

//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, (RecipeBufferTEMP2."Periodic Discount" <> 0), false, false));
//                         POSPrintUtility.AddPrintLine(300, 7, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                     until RecipeBufferTEMP2.Next = 0;
//             until RecipeBufferTEMP.Next = 0;

//         if LineCount > 0 then
//             POSPrintUtility.PrintSeperator(Tray);

//         if (not Globals.UseSalesTax) or (not LocalizationExt.IsNALocalizationEnabled) then begin
//             if totalCustItemDisc <> 0 then begin
//                 DSTR1 := '#L################# #R###############   ';
//                 Value[1] := Text086;
//                 NodeName[1] := 'Total Text';
//                 //RAY >>
//                 //Value[2] := POSFunctions.FormatAmount(totalCustItemDisc);
//                 Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                            totalCustItemDisc), Currency."Amount Rounding Precision"));
//                 //RAY <<
//                 NodeName[2] := 'Total Amount';
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(600, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             end;

//             if Transaction."Customer Discount" <> 0 then begin
//                 DSTR1 := '#L################# #R###############   ';
//                 Value[1] := Text085;
//                 NodeName[1] := 'Total Text';
//                 //RAY >>
//                 //Value[2] := POSFunctions.FormatAmount(-Transaction."Customer Discount");
//                 Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                            -Transaction."Customer Discount"), Currency."Amount Rounding Precision"));
//                 //VOX.WR <<
//                 NodeName[2] := 'Total Amount';
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(600, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             end;

//             if (totalCustItemDisc <> 0) or (Transaction."Customer Discount" <> 0) then
//                 POSPrintUtility.PrintSeperator(Tray);
//         end;

//         IncExpEntry.SetRange("Store No.", Transaction."Store No.");
//         IncExpEntry.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//         IncExpEntry.SetRange("Transaction No.", Transaction."Transaction No.");
//         if IncExpEntry.Find('-') then begin
//             repeat
//                 IncExpAcc.Get(IncExpEntry."Store No.", IncExpEntry."No.");
//                 if (IncExpAcc."Gratuity Type" = IncExpAcc."Gratuity Type"::Tips) and
//                   (IncExpAcc."Account Type" = IncExpAcc."Account Type"::Expense)
//                 then begin
//                     if not (TipsStaff_l.Get(IncExpEntry."Staff ID")) then
//                         TipsStaff_l."Name on Receipt" := IncExpEntry."Staff ID";
//                     IncExpAcc.Description :=
//                       CopyStr(IncExpAcc.Description + ' ' + TipsStaff_l."Name on Receipt", 1, MaxStrLen(IncExpAcc.Description));
//                 end;
//                 DSTR1 := '#L#################### #N############';
//                 Value[1] := IncExpAcc.Description;
//                 NodeName[1] := 'Inc./Exp. Description';
//                 if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                     //RAY >>
//                     //Value[2] := POSFunctions.FormatAmount(-IncExpEntry."Net Amount")
//                     POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                                        -IncExpEntry."Net Amount"), Currency."Amount Rounding Precision"))
//                 else
//                     //Value[2] := POSFunctions.FormatAmount(-IncExpEntry.Amount);
//                     POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                                        -IncExpEntry.Amount), Currency."Amount Rounding Precision"));
//                 //RAY >>
//                 NodeName[2] := 'Amount';
//                 Value[3] := IncExpEntry."VAT Code";
//                 NodeName[3] := 'VAT Code';
//                 Value[4] := Format(IncExpEntry."Line No.");
//                 NodeName[4] := 'Line No.';
//                 Value[5] := IncExpEntry."No.";
//                 NodeName[5] := 'Income/Expense No.';
//                 DSTR1 := '#L#################### #N############ #R';

//                 if IncExpEntry."VAT Code" <> '' then begin
//                     i := 0;
//                     j := 0;
//                     if VATSetup.Get(IncExpEntry."VAT Code") then begin
//                         repeat
//                             i := i + 1;
//                             if j = 0 then
//                                 if VATCode[i] = '' then
//                                     j := i;
//                         until (VATCode[i] = VATSetup."VAT Code") or (i >= 5);
//                         if VATCode[i] <> VATSetup."VAT Code" then begin
//                             i := j;
//                             VATPerc[i] := VATSetup."VAT %";
//                             VATCode[i] := VATSetup."VAT Code";
//                         end;
//                         VATAmount[i] := VATAmount[i] + IncExpEntry."VAT Amount";
//                         if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                             SalesAmountVAT[i] := SalesAmountVAT[i] + IncExpEntry."Net Amount"
//                         else
//                             SalesAmountVAT[i] := SalesAmountVAT[i] + IncExpEntry.Amount;
//                     end;
//                 end;
//                 if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                     TotalAmt := TotalAmt + IncExpEntry."Net Amount"
//                 else
//                     TotalAmt := TotalAmt + IncExpEntry.Amount;

//                 if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                     Subtotal := Subtotal + IncExpEntry."Net Amount"
//                 else
//                     Subtotal := Subtotal + IncExpEntry.Amount;

//                 ThisIsAHospTipsLine := false;
//                 if IncExpEntry."No." <> '' then begin
//                     if IncExpEntry."No." = HospitalityType."Tips Income Acc. 1" then begin
//                         ThisIsAHospTipsLine := true;
//                         TipsAmount1 := TipsAmount1 + IncExpEntry.Amount;
//                         if TipsText1 = '' then begin
//                             IncomeExpenseAccount.Reset;
//                             IncomeExpenseAccount.SetRange("Store No.", Transaction."Store No.");
//                             IncomeExpenseAccount.SetRange("No.", IncExpEntry."No.");
//                             if IncomeExpenseAccount.FindFirst then
//                                 TipsText1 := IncomeExpenseAccount.Description
//                             else
//                                 TipsText1 := Text321;
//                         end
//                     end
//                     else
//                         if IncExpEntry."No." = HospitalityType."Tips Income Acc. 2" then begin
//                             ThisIsAHospTipsLine := true;
//                             TipsAmount2 := TipsAmount2 + IncExpEntry.Amount;
//                             if TipsText2 = '' then begin
//                                 IncomeExpenseAccount.Reset;
//                                 IncomeExpenseAccount.SetRange("Store No.", Transaction."Store No.");
//                                 IncomeExpenseAccount.SetRange("No.", IncExpEntry."No.");
//                                 if IncomeExpenseAccount.FindFirst then
//                                     TipsText2 := IncomeExpenseAccount.Description
//                                 else
//                                     TipsText2 := Text321;
//                             end;
//                         end;
//                 end;
//                 if not ThisIsAHospTipsLine then begin
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(340, 5, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                     if Transaction."Customer Order ID" <> '' then begin
//                         Clear(Value);
//                         Value[1] := 'ID: ' + Transaction."Customer Order ID";
//                         NodeName[1] := 'Customer Order ID';
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                         POSPrintUtility.AddPrintLine(340, 5, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                     end;
//                     Value[1] := Format(IncExpEntry."Line No.");
//                     NodeName[1] := 'Line No.';
//                     NodeName[2] := 'Extra Info Line';
//                     if IncExpAcc."Slip Text 1" <> '' then begin
//                         POSPrintUtility.PrintLine(Tray, IncExpAcc."Slip Text 1");
//                         Value[2] := IncExpAcc."Slip Text 1";
//                         POSPrintUtility.AddPrintLine(350, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                     end;
//                     if IncExpAcc."Slip Text 2" <> '' then begin
//                         POSPrintUtility.PrintLine(Tray, IncExpAcc."Slip Text 2");
//                         Value[2] := IncExpAcc."Slip Text 2";
//                         POSPrintUtility.AddPrintLine(350, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                     end;
//                 end;
//                 TransInfoEntry.SetRange("Store No.", Transaction."Store No.");
//                 TransInfoEntry.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//                 TransInfoEntry.SetRange("Transaction No.", Transaction."Transaction No.");
//                 TransInfoEntry.SetRange("Transaction Type", TransInfoEntry."Transaction Type"::"Income/Expense Entry");
//                 TransInfoEntry.SetRange("Line No.", IncExpEntry."Line No.");
//                 POSPrintUtility.PrintTransInfoCode(TransInfoEntry, Tray, false);
//             until IncExpEntry.Next = 0;
//             POSPrintUtility.PrintSeperator(Tray);
//         end;
//         //****************************************************************************************************************************************
//         //******************************************************************************************************************************************
//         //******************************************************************************************************************************************
//         if Transaction."Transaction Type" = Transaction."Transaction Type"::Sales then
//             if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                 PrintTotal(Transaction, Tray, 3, true)
//             else
//                 PrintTotal(Transaction, Tray, 3, false);

//         if not Transaction."Post as Shipment" then
//             PrintPaymInfo(Transaction, Tray);

//         if POSTerminal."Print Number of Items" and (TotalNumberOfItems <> 0) then begin
//             Clear(Value);
//             DSTR1 := '#L####################### #R#########';
//             Value[1] := Text151;
//             NodeName[1] := 'Total Text';
//             Value[2] := POSFunctions.FormatQty(TotalNumberOfItems);
//             NodeName[2] := 'Total Amount';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             POSPrintUtility.PrintSeperator(Tray);
//         end;

//         if POSTerminal."Print Total Savings" and (TotalSavings <> 0) then begin
//             Clear(Value);
//             DSTR1 := '#L####################### #R#########';
//             Value[1] := Text152;
//             NodeName[1] := 'Total Text';
//             Value[2] := POSFunctions.FormatAmount(TotalSavings);
//             NodeName[2] := 'Total Amount';
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             POSPrintUtility.PrintSeperator(Tray);
//         end;

//         VATPrinted := false;
//         if not GenPosFunc."Skip VAT on Receipt" and not Transaction."Post as Shipment" then begin
//             for i := 1 to 5 do begin
//                 if VATCode[i] <> '' then begin
//                     if i = 1 then begin
//                         DSTR1 := '#R##### #R######## #R#### #R########';
//                         Value[1] := Text063 + '%';
//                         Value[2] := Text063_2;
//                         Value[3] := Text063;
//                         Value[4] := Text004;
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     end;
//                     DSTR1 := '#L #N## #N########### #N## #N###########';
//                     VATPrinted := true;
//                     Value[1] := VATCode[i];
//                     NodeName[1] := 'VAT Code';
//                     Value[2] := Format(VATPerc[i]);
//                     NodeName[2] := 'VAT %';
//                     //RAY >>                

//                     CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                     if CurrencyExchRate.FindLast() then
//                         Value[3] := POSFunctions.FormatAmount((-SalesAmountVAT[i] + VATAmount[i]) * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                     else
//                         Value[3] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                -SalesAmountVAT[i] + VATAmount[i]), Currency."Amount Rounding Precision"));
//                     //RAY <<
//                     NodeName[3] := 'Net Amount';
//                     //RAY >>
//                     //Value[4] := POSFunctions.FormatAmount(-VATAmount[i]);
//                     Value[4] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                            -VATAmount[i]), Currency."Amount Rounding Precision"));
//                     //RAY <<
//                     NodeName[4] := 'VAT Amount';
//                     //RAY >>
//                     CurrencyExchRate.SetRange("Currency Code", TransPaymentLineCurrency."Currency Code");
//                     if CurrencyExchRate.FindLast() then
//                         Value[5] := POSFunctions.FormatAmount(-SalesAmountVAT[i] * CurrencyExchRate."LSC POS Exchange Rate Amount")
//                     else
//                         Value[5] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                -SalesAmountVAT[i]), Currency."Amount Rounding Precision"));
//                     //RAY <<
//                     NodeName[5] := 'Amount';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(900, 5, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 end;
//             end;

//             if CompInfo.Get then
//                 if (CompInfo."VAT Registration No." <> '') and (GenPosFunc."VAT Reg.No. on Receipt") then begin
//                     POSPrintUtility.PrintLine(Tray, '');
//                     Value[1] := Text133;
//                     NodeName[1] := 'x';
//                     Value[2] := CompInfo."VAT Registration No.";
//                     NodeName[2] := 'VAT Registration No.';
//                     DSTR1 := '#L########### #L###################   ';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(200, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 end;
//         end;
//         if VATPrinted then
//             POSPrintUtility.PrintSeperator(Tray);

//         if POSTerminal."Print Discount Detail" then begin
//             DSTR1 := '#L################# #R###############   ';
//             discountSection := false;
//             if (PerDiscOffArrCount > 0) then begin
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(CopyStr(Text088, 1, LineLen), false, false, false, false));
//                 discountSection := true;
//             end;

//             for i := 1 to PerDiscOffArrCount do begin
//                 maxCounter := 0;
//                 MixMatchEntry.SetRange("Store No.", SalesEntry."Store No.");
//                 MixMatchEntry.SetRange("POS Terminal No.", SalesEntry."POS Terminal No.");
//                 MixMatchEntry.SetRange("Transaction No.", SalesEntry."Transaction No.");
//                 if MixMatchEntry.Find('-') then
//                     repeat
//                         if MixMatchEntry."Mix & Match Group" = PerDiscOffArr[i] then
//                             if MixMatchEntry.Counter > maxCounter then
//                                 maxCounter := MixMatchEntry.Counter;
//                     until MixMatchEntry.Next = 0;

//                 if PeriodicDiscount.Get(PerDiscOffArr[i]) then begin
//                     if maxCounter = 0 then
//                         Value[1] := PeriodicDiscount.Description
//                     else
//                         Value[1] := Format(maxCounter) + 'x ' + PeriodicDiscount.Description;
//                 end else
//                     Value[1] := Format(PeriodicDiscount.Type);
//                 //RAY >>
//                 //Value[2] := POSFunctions.FormatAmount(PerDiscOffAmtArr[i]);
//                 Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                            PerDiscOffAmtArr[i]), Currency."Amount Rounding Precision"));
//                 //VOX.WR <<
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             end;
//         end;

//         if discountSection then
//             POSPrintUtility.PrintSeperator(Tray);

//         if Tray = 2 then
//             POSPrintUtility.PrintCardSlipFromEFTEmbedded('E', Transaction);

//         glTrans.Init;
//         //OnAfterPrintSalesInfo(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted, Tray);
//     end;

//     local procedure FormatWeight(Dec: Decimal; UOM: Code[10]): Text[30]
//     var
//         AppMan: Codeunit "LSC AutoFormatMgt Ext.";
//         WeightDisplayFormat: Text[80];
//     begin
//         if WeightDisplayFormat = '' then
//             WeightDisplayFormat := AppMan.DoAutoFormatTranslateExt(99001450, UOM);
//         exit(Format(Dec, 0, WeightDisplayFormat) + LowerCase(UOM));
//     end;

//     local procedure FormatPricePrUnit(Dec: Decimal; UOM: Code[10]): Text[30]
//     var
//         POSSESSION: Codeunit "LSC POS Session";
//     begin
//         if POSSESSION.PlacementOfLCYInWeightAfterAmount then
//             exit(POSFunctions.FormatPrice(Dec) + POSSESSION.GetValue("LSC POS Tag"::"CURRSYM") + '/' + LowerCase(UOM))
//         else
//             exit(POSSESSION.GetValue("LSC POS Tag"::"CURRSYM") + POSFunctions.FormatPrice(Dec) + '/' + LowerCase(UOM));
//     end;

//     local procedure PrintPaymInfo(Transaction: Record "LSC Transaction Header";
//             Tray: Integer)
//     var
//         PaymEntry: Record "LSC Trans. Payment Entry";
//         Tendertype: Record "LSC Tender Type";
//         Tendercard: Record "LSC Tender Type Card Setup";
//         Currency: Record Currency;
//         TransInfoCode: Record "LSC Trans. Infocode Entry";
//         DSTR1: Text[100];
//         DSTR2: Text[100];
//         Payment: Text[30];
//         tmpStr: Text[50];
//         i: Integer;
//         CouponEntry: Record "LSC Trans. Coupon Entry";
//         IsHandled: Boolean;
//         TenderTypeCurrencySetup: Record "LSC Tender Type Currency Setup"; // VOX. WR >><<
//         CurrencyExchRate: Record "Currency Exchange Rate"; //VOX.WR >> <<
//     begin
//         //OnBeforePrintPaymInfo(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted, DSTR1, IsHandled);
//         // if IsHandled then
//         //     exit;

//         DSTR1 := '#L############## #R## #R#############   ';
//         Clear(PaymEntry);
//         PaymEntry.SetRange("Store No.", Transaction."Store No.");
//         PaymEntry.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//         PaymEntry.SetRange("Transaction No.", Transaction."Transaction No.");
//         if PaymEntry.Find('-') then begin
//             repeat
//                 Clear(Value);
//                 Payment := PaymEntry."Tender Type";
//                 if Tendertype.Get(PaymEntry."Store No.", PaymEntry."Tender Type") then begin
//                     if PaymEntry."Change Line" and (Tendertype."Change Line on Receipt" <> '') then
//                         // VOX.WR >>
//                         //Payment := Tendertype."Change Line on Receipt"
//                         IF (PaymEntry."Currency Code" <> '') then
//                             Payment := Tendertype."Change Line on Receipt" + ' ' + PaymEntry."Currency Code"
//                         else
//                             Payment := Tendertype."Change Line on Receipt" + ' ' + Globals.GetValue('CURRSYM')
//                     // VOX.WR <<
//                     else
//                         //VOX.WR >>
//                         //Payment := Tendertype.Description;
//                         if (PaymEntry."Currency Code" <> '') then begin
//                             TenderTypeCurrencySetup.SetRange("Store No.", PaymEntry."Store No.");
//                             TenderTypeCurrencySetup.SetRange("Tender Type Code", PaymEntry."Tender Type");
//                             TenderTypeCurrencySetup.SetRange("Currency Code", PaymEntry."Currency Code");
//                             if TenderTypeCurrencySetup.FindFirst() then begin
//                                 Payment := TenderTypeCurrencySetup.Description;
//                             end else
//                                 Payment := PaymEntry."Currency Code";
//                         end else
//                             Payment := Tendertype.Description;
//                     //VOX.WR <<
//                 end
//                 else
//                     Clear(Tendertype);
//                 if not Tendertype."Auto Account Payment Tender" then begin
//                     Value[1] := Payment;
//                     NodeName[1] := 'Tender Description';
//                     if (Tendertype."Function" = Tendertype."Function"::Coupons) and (PaymEntry.Quantity > 1) then
//                         Value[2] := Format(PaymEntry.Quantity);
//                     NodeName[2] := 'Quantity';
//                     //VOX.WR >> Change to foreign currency
//                     //Value[3] := POSFunctions.FormatAmount(-PaymEntry."Amount Tendered");
//                     Value[3] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                                                -PaymEntry."Amount in Currency"), Currency."Amount Rounding Precision"));
//                     //VOX.WR <<
//                     NodeName[3] := 'Amount In Tender';
//                     Value[4] := PaymEntry."Tender Type";
//                     NodeName[4] := 'Tender Type';
//                     Value[5] := Format(PaymEntry."Line No.");
//                     NodeName[5] := 'Line No.';
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, true, false, false));
//                     POSPrintUtility.AddPrintLine(700, 5, NodeName, Value, DSTR1, false, true, false, false, Tray);
//                     if (Tendertype."Function" = Tendertype."Function"::Card) then begin
//                         DSTR2 := '  #L##################################  ';
//                         if Tendercard.Get(PaymEntry."Store No.", PaymEntry."Tender Type", PaymEntry."Card No.") then begin
//                             if Tendercard.Description <> '' then begin
//                                 Value[1] := Tendercard.Description;
//                                 NodeName[1] := 'Card Name';
//                                 Value[2] := Format(PaymEntry."Line No.");
//                                 NodeName[2] := 'Line No.';
//                                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, true, false, false));
//                                 POSPrintUtility.AddPrintLine(700, 2, NodeName, Value, DSTR2, false, true, false, false, Tray);
//                             end;
//                         end;
//                         if PaymEntry."Card or Account" <> '' then begin
//                             tmpStr := PaymEntry."Card or Account";
//                             for i := 1 to StrLen(tmpStr) - 6 do
//                                 tmpStr[i] := '*';
//                             Value[1] :=
//                               CopyStr(tmpStr, 1, 4) + ' ' +
//                               CopyStr(tmpStr, 5, 4) + ' ' +
//                               CopyStr(tmpStr, 9, 4) + ' ' +
//                               CopyStr(tmpStr, 13, 4) + ' ' +
//                               CopyStr(tmpStr, 17, 4);
//                             NodeName[1] := 'Detail Text';
//                             Value[2] := Format(PaymEntry."Line No.");
//                             NodeName[2] := 'Line No.';
//                             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, true, false, false));
//                             POSPrintUtility.AddPrintLine(700, 2, NodeName, Value, DSTR2, false, true, false, false, Tray);
//                         end;
//                     end
//                     else
//                         if Tendertype."Card/Account No." then begin
//                             DSTR2 := '  #L##################################  ';
//                             Value[1] := Tendertype."Ask for Card/Account" + ' ' + PaymEntry."Card or Account";
//                             NodeName[1] := 'Detail Text';
//                             Value[2] := Format(PaymEntry."Line No.");
//                             NodeName[2] := 'Line No.';
//                             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, true, false, false));
//                             POSPrintUtility.AddPrintLine(700, 2, NodeName, Value, DSTR2, false, true, false, false, Tray);
//                         end;

//                     //VOX.WR >> Remove foreign tender display as slip will be in foreign currency
//                     /*
//                     if Tendertype."Foreign Currency" then begin
//                         if PaymEntry."Amount in Currency" = 0 then
//                             PaymEntry."Amount in Currency" := 1;
//                         Currency.Get(PaymEntry."Currency Code");
//                         DSTR2 := '  #L###### #L####################       ';
//                         Value[1] := Currency.Code;
//                         NodeName[1] := 'Currency Code';
//                         Value[2] := POSFunctions.FormatCurrency(-PaymEntry."Amount in Currency", PaymEntry."Currency Code") +
//                         ' @ ' + Format(Round(PaymEntry."Exchange Rate", 0.001, '='));
//                         NodeName[2] := 'x';
//                         Value[3] := Format(PaymEntry."Line No.");
//                         NodeName[3] := 'Line No.';
//                         Value[4] := POSFunctions.FormatCurrency(-PaymEntry."Amount in Currency", PaymEntry."Currency Code");
//                         NodeName[4] := 'Amount In Currency';
//                         Value[5] := Format(PaymEntry."Exchange Rate");
//                         NodeName[5] := 'Exchange Rate';
//                         PrintLine(Tray, FormatLine(FormatStr(Value, DSTR2), false, true, false, false));
//                         AddPrintLine(700, 5, NodeName, Value, DSTR2, false, true, false, false, Tray);
//                     end;
//                     */
//                     if Tendertype."Foreign Currency" then begin
//                         if PaymEntry."Amount in Currency" = 0 then
//                             PaymEntry."Amount in Currency" := 1;

//                         Currency.Get(PaymEntry."Currency Code");
//                     end else begin
//                         if (PaymEntry."Currency Code" = '') then
//                             Currency.Get('ZWL')
//                         else
//                             Currency.Get(PaymEntry."Currency Code");
//                     end;

//                     DSTR2 := '  #L###### #L####################       ';
//                     Value[1] := Currency.Code;
//                     NodeName[1] := 'Currency Code';

//                     if (TransPaymentLineCurrency."Currency Code" <> PaymEntry."Currency Code") then begin
//                         if (TransPaymentLineCurrency."Currency Code" <> 'USD') then begin // print all exchange rates with zwl slip
//                             Value[2] := POSFunctions.FormatCurrency(-PaymEntry."Amount in Currency", PaymEntry."Currency Code") +
//                             ' @ ' + Format(Round(CurrencyExchRate.ExchangeRate(Transaction.Date, TransPaymentLineCurrency."Currency Code") * PaymEntry."Exchange Rate", Currency."Amount Rounding Precision", '='));
//                         end else begin
//                             if (TransPaymentLineCurrency."Currency Code" = 'USD') and (PaymEntry."Currency Code" = '') then begin // only print zwl exchange with usd slip
//                                 Value[2] := POSFunctions.FormatCurrency(-PaymEntry."Amount in Currency", PaymEntry."Currency Code") +
//                                 ' @ ' + Format(Round(CurrencyExchRate.ExchangeRate(Transaction.Date, TransPaymentLineCurrency."Currency Code") * PaymEntry."Exchange Rate", Currency."Amount Rounding Precision", '='));
//                             end else
//                                 Value[2] := POSFunctions.FormatCurrency(-PaymEntry."Amount in Currency", PaymEntry."Currency Code");
//                         end;

//                     end else begin
//                         Value[2] := POSFunctions.FormatCurrency(-PaymEntry."Amount in Currency", PaymEntry."Currency Code");
//                     end;

//                     // NodeName[2] := 'x';
//                     // Value[3] := Format(PaymEntry."Line No.");
//                     // NodeName[3] := 'Line No.';
//                     // Value[4] := POSFunctions.FormatCurrency(-PaymEntry."Amount in Currency", PaymEntry."Currency Code");
//                     // NodeName[4] := 'Amount In Currency';
//                     // Value[5] := Format(PaymEntry."Exchange Rate");
//                     // NodeName[5] := 'Exchange Rate';
//                     // POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR2), false, true, false, false));
//                     // POSPrintUtility.AddPrintLine(700, 5, NodeName, Value, DSTR2, false, true, false, false, Tray);
//                     //end;

//                     //VOX.WR <<

//                     TransInfoCode.SetRange("Store No.", Transaction."Store No.");
//                     TransInfoCode.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//                     TransInfoCode.SetRange("Transaction No.", Transaction."Transaction No.");
//                     TransInfoCode.SetRange("Transaction Type", TransInfoCode."Transaction Type"::"Payment Entry");
//                     TransInfoCode.SetRange("Line No.", PaymEntry."Line No.");
//                     POSPrintUtility.PrintTransInfoCode(TransInfoCode, Tray, false);
//                 end;
//             until PaymEntry.Next = 0;
//             // VOX.WR >> Remove rounding value printing on slip
//             //            if not Globals.UseSalesTax or not LocalizationExt.IsNALocalizationEnabled then begin
//             //                if Transaction.Rounded <> 0 then begin
//             //                    PrintLine(Tray, '');
//             //                    DSTR1 := '#L################# #R###############   ';
//             //                    Value[1] := Text093;
//             //                    NodeName[1] := 'x';
//             //                    Value[2] := POSFunctions.FormatAmount(Transaction.Rounded);
//             //                    NodeName[2] := 'Rounding Amount';
//             //                    PrintLine(Tray, FormatLine(FormatStr(Value, DSTR1), false, true, false, false));
//             //                    AddPrintLine(200, 5, NodeName, Value, DSTR2, false, true, false, false, Tray);
//             //                end;
//             //            end;
//             // VOX.WR << Remove rounding value printing on slip
//             POSPrintUtility.PrintSeperator(Tray);
//         end;
//         //OnAfterPrintPaymInfo(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted, DSTR1, Tray, Tendertype);
//     end;

//     procedure PrintTotal(Transaction: Record "LSC Transaction Header"; Tray: Integer; RightIndent: Integer; PrintTax: Boolean): Boolean
//     var
//         DSTR1: Text[50];
//         SecTotal: Decimal;
//         CurrencyExchRate: Record "Currency Exchange Rate";
//         Total: Decimal;
//         TotalAmtForSummary: Decimal;
//         gltesttotal: Label 'gl total';
//         SecSubTotal: Decimal;
//         TotalDiscAmt: Decimal;
//         TotalDiscountCode: Code[20];
//         lPOSTransPeriodicDisc: Record "LSC POS Trans. Per. Disc. Type";
//         IsHandled: Boolean;
//         ReturnValue: Boolean;
//         ZWL: Code[20];
//         USD: Code[20];
//         CurrencyExchangeRate: Record "Currency Exchange Rate";
//         TransPaymentLineCurrency1: Record "LSC Trans. Payment Entry";
//         TransPaymentLineCurrency2: Record "LSC Trans. Payment Entry";
//         ChangeAmount: Decimal;
//         AmountAfterChange: Decimal;
//     begin
//         //OnBeforePrintTotal(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted, DSTR1, IsHandled, ReturnValue);
//         ChangeAmount := 0;
//         TransPaymentLineCurrency2.SetRange("Transaction No.", Transaction."Transaction No.");
//         TransPaymentLineCurrency2.SetRange("Receipt No.", Transaction."Receipt No.");
//         TransPaymentLineCurrency2.SetRange("Store No.", Transaction."Store No.");
//         TransPaymentLineCurrency2.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//         TransPaymentLineCurrency2.SetRange("Change Line", true);
//         if TransPaymentLineCurrency2.FindFirst() then
//             ChangeAmount := TransPaymentLineCurrency2."Amount in Currency";

//         TransPaymentLineCurrency1.Reset();
//         TransPaymentLineCurrency1.SetRange("Transaction No.", Transaction."Transaction No.");
//         TransPaymentLineCurrency1.SetRange("Receipt No.", Transaction."Receipt No.");
//         TransPaymentLineCurrency1.SetRange("Store No.", Transaction."Store No.");
//         TransPaymentLineCurrency1.SetRange("POS Terminal No.", Transaction."POS Terminal No.");
//         if TransPaymentLineCurrency1.FindFirst() then;

//         Clear(Value);
//         Clear(Currency);

//         Total := -Transaction."Gross Amount" - Transaction."Income/Exp. Amount" + totSPOAmount;
//         TotalDiscAmt := 0;

//         if GenPosFunc."Display Secondary Total Curr" and (GenPosFunc."Secondary Total Currency" <> '') then begin
//             if not Currency.Get(GenPosFunc."Secondary Total Currency") then
//                 Clear(Currency);
//             SecTotal := Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, Transaction."Trans. Currency", Currency.Code,
//                               Total), Currency."Amount Rounding Precision");
//         end;
//         if (GenPosFunc."Print Disc/Cpn Info on Slip" =
//             GenPosFunc."Print Disc/Cpn Info on Slip"::"Summary information below Sub-total") or
//            (GenPosFunc."Print Disc/Cpn Info on Slip" =
//             GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total") or
//            (GenPosFunc."Print Disc/Cpn Info on Slip" =
//             GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail information for each line") then begin
//             PeriodicDiscountInfoTEMP.Reset;
//             PeriodicDiscountInfoTEMP.SetCurrentKey(Status, Type);
//             NodeName[1] := 'Total Text';
//             NodeName[2] := 'Total Amount';
//             if PeriodicDiscountInfoTEMP.FindSet then begin
//                 DSTR1 := '#L################# #R###############   ';
//                 // VOX.WR >> 
//                 if (TransPaymentLineCurrency."Currency Code" <> '') then
//                     Value[1] := Text042 + ' ' + TransPaymentLineCurrency."Currency Code"
//                 else
//                     // VOX.WR <<
//                     Value[1] := Text042 + ' ' + Globals.GetValue('CURRSYM');

//                 // VOX.WR >>
//                 Value[2] := POSFunctions.FormatAmount(-Subtotal + TipsAmount1 + TipsAmount2);
//                 //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                 //-Subtotal + TipsAmount1 + TipsAmount2), Currency."Amount Rounding Precision"));
//                 // VOX.WR <<
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 TotalAmtForSummary := Subtotal;
//                 repeat
//                     if (GenPosFunc."Print Disc/Cpn Info on Slip" =
//                       GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total") and
//                       (PeriodicDiscountInfoTEMP.Description <> Text024) then
//                         PeriodicDiscountInfoTEMP."Discount Amount Value" := 0;
//                     if PeriodicDiscountInfoTEMP."Discount Amount Value" <> 0 then begin
//                         DSTR1 := '#L################# #R###############   ';
//                         Value[1] := PeriodicDiscountInfoTEMP.Description;
//                         // VOX.WR >>
//                         Value[2] := POSFunctions.FormatAmount(-PeriodicDiscountInfoTEMP."Discount Amount Value");
//                         //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                         //       -PeriodicDiscountInfoTEMP."Discount Amount Value"), Currency."Amount Rounding Precision"));
//                         // VOX.WR <<
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                         POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                         TotalAmtForSummary := TotalAmtForSummary + PeriodicDiscountInfoTEMP."Discount Amount Value";
//                         TotalDiscAmt := TotalDiscAmt + PeriodicDiscountInfoTEMP."Discount Amount Value";
//                     end;
//                     if PeriodicDiscountInfoTEMP."Discount % Value" <> 0 then begin   //Points
//                         DSTR1 := '#L################# #R###############   ';
//                         Value[1] := PeriodicDiscountInfoTEMP.Description;
//                         Value[2] := POSFunctions.FormatAmount(PeriodicDiscountInfoTEMP."Discount % Value") + ' ' + Text232;
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                         POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                     end;
//                 until PeriodicDiscountInfoTEMP.Next = 0;

//                 // if PrintTax and LocalizationExt.IsNALocalizationEnabled then
//                 //     POSPrintUtility.PrintTransTaxInfo(Transaction, Tray, RightIndent); Do not delete whendeleting comments to clean code

//                 DSTR1 := '#L################# #R###############   ';
//                 // VOX.WR >> 
//                 if (TransPaymentLineCurrency."Currency Code" <> '') then
//                     Value[1] := Text005 + ' ' + TransPaymentLineCurrency."Currency Code"
//                 else
//                     // VOX.WR <<
//                 Value[1] := Text005 + ' ' + Globals.GetValue('CURRSYM');

//                 if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                     // VOX.WR >>
//                     Value[2] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2)
//                 //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                 //                                                 Total + TipsAmount1 + TipsAmount2), Currency."Amount Rounding Precision"))
//                 // VOX.WR <<
//                 else
//                     // VOX.WR >>
//                     Value[2] := POSFunctions.FormatAmount(-TotalAmtForSummary + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                 //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                 //                                                 -TotalAmtForSummary + TipsAmount1 + TipsAmount2 + totSPOAmount), Currency."Amount Rounding Precision"));
//                 // VOX.WR <<

//                 if GenPosFunc."Display Secondary Total Curr" and (GenPosFunc."Secondary Total Currency" <> '') and (SecTotal <> 0) then begin
//                     DSTR1 := '#L####### #R######### #R#############   ';
//                     Value[1] := Text005 + ' ' + Globals.GetValue('CURRSYM');
//                     Value[2] := Currency.Code + Format(SecTotal, 0, ApplMan.DoAutoFormatTranslateExt(1, Currency.Code));

//                     if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                         Value[3] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2)
//                     else
//                         Value[3] := POSFunctions.FormatAmount(-TotalAmtForSummary + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                     NodeName[2] := 'Sec.Curr';
//                     NodeName[3] := 'Total Amount';
//                 end;
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 if TipsAmount1 <> 0 then begin
//                     DSTR1 := '#L################# #R###############   ';
//                     Value[1] := TipsText1 + ' ' + Globals.GetValue('CURRSYM');
//                     Value[2] := POSFunctions.FormatAmount(-TipsAmount1);
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 end;
//                 if TipsAmount2 <> 0 then begin
//                     DSTR1 := '#L################# #R###############   ';
//                     Value[1] := TipsText2 + ' ' + Globals.GetValue('CURRSYM');
//                     Value[2] := POSFunctions.FormatAmount(-TipsAmount2);
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 end;
//                 if (GenPosFunc."Print Disc/Cpn Info on Slip" = GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total") and
//                   (Transaction."Discount Amount" <> TotalDiscAmt) then begin
//                     lPOSTransPeriodicDisc.DiscType := lPOSTransPeriodicDisc.DiscType::Total;
//                     TotalDiscountCode := Format(lPOSTransPeriodicDisc.DiscType);
//                     if PeriodicDiscountInfoTEMP.FindSet then
//                         repeat
//                             if PeriodicDiscountInfoTEMP."No." <> TotalDiscountCode then begin
//                                 DSTR1 := '#L###################################   ';
//                                 Value[1] := ' ' + CopyStr(PeriodicDiscountInfoTEMP.Description, 1, 18) + ' ' +

//                     // VOX.WR >>
//                     POSFunctions.FormatAmount(PeriodicDiscountInfoTEMP."Discount Amount Value");
//                                 //POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                                 //                                                 PeriodicDiscountInfoTEMP."Discount Amount Value"), Currency."Amount Rounding Precision"));
//                                 // VOX.WR <<
//                                 Value[2] := '';
//                                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                                 POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                             end;
//                         until PeriodicDiscountInfoTEMP.Next = 0;
//                 end;
//             end
//             else begin
//                 if LocalizationExt.IsNALocalizationEnabled then begin
//                     if Globals.UseSalesTax then begin
//                         DSTR1 := '#L################# #R###############   ';
//                         // VOX.WR >> 
//                         if (TransPaymentLineCurrency."Currency Code" <> '') then
//                             Value[1] := Text042 + ' ' + TransPaymentLineCurrency."Currency Code"
//                         else
//                             // VOX.WR <<
//                             Value[1] := Text042 + ' ' + Globals.GetValue('CURRSYM');
//                         if GenPosFunc."Print Disc/Cpn Info on Slip" in
//                             [GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total",
//                             GenPosFunc."Print Disc/Cpn Info on Slip"::"Summary information below Sub-total"] then
//                             // VOX.WR >>
//                             Value[2] := POSFunctions.FormatAmount(-Subtotal + TipsAmount1 + TipsAmount2 + totSPOAmount)
//                         //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                         //                                         -Subtotal + TipsAmount1 + TipsAmount2 + totSPOAmount), Currency."Amount Rounding Precision"))
//                         // VOX.WR <<
//                         else
//                             // VOX.WR >>
//                             Value[2] := POSFunctions.FormatAmount(-Subtotal - TotalAmt + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                         //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                         //                                         -Subtotal - TotalAmt + TipsAmount1 + TipsAmount2 + totSPOAmount), Currency."Amount Rounding Precision"));
//                         // VOX.WR <<
//                         POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     end;

//                     // if PrintTax then
//                     //     POSPrintUtility.PrintTransTaxInfo(Transaction, Tray, RightIndent);
//                 end;
//                 DSTR1 := '#L################# #R###############   ';
//                 //VOX.WR >>
//                 IF (TransPaymentLineCurrency1."Currency Code" <> '') then
//                     value[1] := Text005 + ' ' + TransPaymentLineCurrency1."Currency Code"
//                 else
//                     //VOX.WR <<
//                     //Value[1] := Text005 + ' ' + Globals.GetValue('CURRSYM');
//                     Value[1] := Text005 + ' ' + 'USD';
//                 if GenPosFunc."Print Disc/Cpn Info on Slip" in
//                     [GenPosFunc."Print Disc/Cpn Info on Slip"::"Detail for each line and Sub-total",
//                     GenPosFunc."Print Disc/Cpn Info on Slip"::"Summary information below Sub-total"] then begin
//                     if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then begin
//                         //VOX.WR >>
//                         //Value[2] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2)
//                         // Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtLCYToFCY(Transaction.Date, TransPaymentLineCurrency."Currency Code",
//                         //       Total + TipsAmount1 + TipsAmount2, 0.1), Currency."Amount Rounding Precision"))

//                         // Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                         //                                     Total + TipsAmount1 + TipsAmount2), Currency."Amount Rounding Precision"))

//                         // ZWL := 'ZWL';
//                         // CurrencyExchangeRate.SetRange("Currency Code", ZWL);
//                         // CurrencyExchangeRate.FindLast();

//                         //Currency.Get(ZWL);
//                         //CurrencyExchangeRate.Get(ZWL,)
//                         //Value[2] := Format(Total * CurrencyExchangeRate."Relational Exch. Rate Amount")
//                         //Value[2] := Format(5.5);
//                         // Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                         // Total), Currency."Amount Rounding Precision"));
//                         Value[2] := Format(TransPaymentLineCurrency1."Amount in Currency" + ChangeAmount);// Total Amount is passed here
//                         //VOX.WR <<
//                     end else
//                         //VOX.WR >>
//                         //Value[2] := POSFunctions.FormatAmount(-Subtotal + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                         // Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                         //            -Subtotal + TipsAmount1 + TipsAmount2 + totSPOAmount), Currency."Amount Rounding Precision"));
//                     Value[2] := Format(TransPaymentLineCurrency1."Amount in Currency" + ChangeAmount, 0, '<Precision, 2:2><Standard Format,0>');// Total Amount is passed here
//                     //VOX.WR <<
//                     if GenPosFunc."Display Secondary Total Curr" and (GenPosFunc."Secondary Total Currency" <> '') and (SecTotal <> 0) then begin
//                         SecSubTotal := Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, Transaction."Trans. Currency", Currency.Code,
//                                        Total), Currency."Amount Rounding Precision");
//                         DSTR1 := '#L####### #R######### #R#############   ';
//                         Value[1] := Text005 + ' ' + Globals.GetValue('CURRSYM');
//                         Value[2] := Currency.Code + Format(SecSubTotal, 0, ApplMan.DoAutoFormatTranslateExt(1, Currency.Code));
//                         Value[3] := POSFunctions.FormatAmount(-Subtotal + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                         NodeName[2] := 'Sec.Curr';
//                         NodeName[3] := 'Total Amount';
//                     end;
//                 end
//                 else begin
//                     if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                         //VOX.WR >>
//                         Value[2] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2)
//                     //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, Currency.Code, TransPaymentLineCurrency."Currency Code",
//                     //          Total + TipsAmount1 + TipsAmount2), Currency."Amount Rounding Precision"))
//                     else
//                         Value[2] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                     //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, Currency.Code, TransPaymentLineCurrency."Currency Code",
//                     //          Total + TipsAmount1 + TipsAmount2 + totSPOAmount), Currency."Amount Rounding Precision"));
//                     //VOX.WR <<
//                     if GenPosFunc."Display Secondary Total Curr" and (GenPosFunc."Secondary Total Currency" <> '') and (SecTotal <> 0) then begin
//                         DSTR1 := '#L####### #R######### #R#############   ';
//                         Value[1] := Text005 + ' ' + Globals.GetValue('CURRSYM');
//                         Value[2] := Currency.Code + Format(SecTotal, 0, ApplMan.DoAutoFormatTranslateExt(1, Currency.Code));
//                         Value[3] := POSFunctions.FormatAmount(-TotalAmt + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                         NodeName[2] := 'Sec.Curr';
//                         NodeName[3] := 'Total Amount';
//                     end;
//                 end;
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false)); //Receipt Total Amount prints here
//                 POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 if TipsAmount1 <> 0 then begin
//                     DSTR1 := '#L################# #R###############   ';
//                     Value[1] := TipsText1 + ' ' + Globals.GetValue('CURRSYM');
//                     Value[2] := POSFunctions.FormatAmount(-TipsAmount1);
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 end;
//                 if TipsAmount2 <> 0 then begin
//                     DSTR1 := '#L################# #R###############   ';
//                     Value[1] := TipsText2 + ' ' + Globals.GetValue('CURRSYM');
//                     Value[2] := POSFunctions.FormatAmount(-TipsAmount2);
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                     POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 end;
//             end;
//         end
//         else begin
//             if LocalizationExt.IsNALocalizationEnabled then begin
//                 if Globals.UseSalesTax then begin
//                     DSTR1 := '#L################# #R###############   ';
//                     // VOX.WR >>
//                     Value[1] := Text042 + ' ' + Globals.GetValue('CURRSYM');
//                     Value[2] := POSFunctions.FormatAmount(-Subtotal + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                     // IF (TransPaymentLineCurrency."Currency Code" <> '') then
//                     //     Value[1] := Text042 + ' ' + TransPaymentLineCurrency."Currency Code"
//                     // else
//                     //     Value[1] := Text042 + ' ' + Globals.GetValue('CURRSYM');
//                     // Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//                     //                 -Subtotal + TipsAmount1 + TipsAmount2 + totSPOAmount), Currency."Amount Rounding Precision"));

//                     //VOX.WR <<
//                     POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 end;

//                 // if PrintTax then
//                 //     POSPrintUtility.PrintTransTaxInfo(Transaction, Tray, RightIndent);
//             end;
//             NodeName[1] := 'Total Text';
//             NodeName[2] := 'Total Amount';
//             DSTR1 := '#L################# #R###############   ';
//             //VOX.WR >>
//             IF (TransPaymentLineCurrency."Currency Code" <> '') then
//                 value[1] := Text005 + ' ' + TransPaymentLineCurrency."Currency Code"
//             else
//                 //VOX.WR <<
//                 Value[1] := Text005 + ' ' + Globals.GetValue('CURRSYM');
//             if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                 //VOX.WR >>
//                 Value[2] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2)
//             //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//             //                     Total + TipsAmount1 + TipsAmount2), Currency."Amount Rounding Precision"))
//             else
//                 Value[2] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2 + totSPOAmount);
//             //Value[2] := POSFunctions.FormatAmount(Round(CurrencyExchRate.ExchangeAmtFCYToFCY(Transaction.Date, '', TransPaymentLineCurrency."Currency Code",
//             //                     Total + TipsAmount1 + TipsAmount2 + totSPOAmount), Currency."Amount Rounding Precision"));
//             //VOX.WR <<
//             if GenPosFunc."Display Secondary Total Curr" and (GenPosFunc."Secondary Total Currency" <> '') and (SecTotal <> 0) then begin
//                 DSTR1 := '#L####### #R######### #R#############   ';
//                 Value[1] := Text005 + ' ' + Globals.GetValue('CURRSYM');
//                 Value[2] := Currency.Code + Format(SecTotal, 0, ApplMan.DoAutoFormatTranslateExt(1, Currency.Code));
//                 if Globals.UseSalesTax and LocalizationExt.IsNALocalizationEnabled then
//                     Value[3] := POSFunctions.FormatAmount(Total + TipsAmount1 + TipsAmount2)
//                 else
//                     Value[3] := POSFunctions.FormatAmount(-TotalAmt + TipsAmount1 + TipsAmount2 + totSPOAmount);
//                 NodeName[2] := 'Sec.Curr';
//                 NodeName[3] := 'Total Amount';
//             end;
//             POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//             POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             if TipsAmount1 <> 0 then begin
//                 DSTR1 := '#L################# #R###############   ';
//                 Value[1] := TipsText1 + ' ' + Globals.GetValue('CURRSYM');
//                 Value[2] := POSFunctions.FormatAmount(-TipsAmount1);
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             end;
//             if TipsAmount2 <> 0 then begin
//                 DSTR1 := '#L################# #R###############   ';
//                 Value[1] := TipsText2 + ' ' + Globals.GetValue('CURRSYM');
//                 Value[2] := POSFunctions.FormatAmount(-TipsAmount2);
//                 POSPrintUtility.PrintLine(Tray, POSPrintUtility.FormatLine(POSPrintUtility.FormatStr(Value, DSTR1), false, false, false, false));
//                 POSPrintUtility.AddPrintLine(800, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//             end;
//         end;
//         //OnAfterPrintTotal(Transaction, PrintBuffer, PrintBufferIndex, LinesPrinted, DSTR1);
//     end;

//     local procedure PrintItemPOSText(ItemNo: Code[20]; CustLanguageCode: Code[10]; StoreLanguageCode: Code[10]; LineNo: Integer; Tray: Integer)
//     var
//         IsHandled: Boolean;
//         ItemPosTextHeader: Record "LSC Item POS Text Header";
//         ItemPosTextLine: Record "LSC Item POS Text Line";
//         TextFound: Boolean;
//         DSTR1: Text[100];
//     begin
//         if IsHandled then
//             exit;

//         TextFound := false;
//         Clear(ItemPosTextHeader);
//         if CustLanguageCode <> '' then
//             if ItemPosTextHeader.Get(ItemNo, ItemPosTextHeader."Text Type"::"Receipt Text", CustLanguageCode) then
//                 TextFound := true;
//         if not TextFound then
//             if StoreLanguageCode <> '' then
//                 if ItemPosTextHeader.Get(ItemNo, ItemPosTextHeader."Text Type"::"Receipt Text", StoreLanguageCode) then
//                     TextFound := true;
//         if not TextFound then
//             if ItemPosTextHeader.Get(ItemNo, ItemPosTextHeader."Text Type"::"Receipt Text", '') then
//                 TextFound := true;

//         if TextFound then begin
//             ItemPosTextLine.Reset;
//             ItemPosTextLine.SetRange("Item No.", ItemPosTextHeader."Item No.");
//             ItemPosTextLine.SetRange("Text Type", ItemPosTextLine."Text Type"::"Receipt Text");
//             ItemPosTextLine.SetRange("Language Code", ItemPosTextHeader."Language Code");
//             DSTR1 := '#T######################################';
//             if ItemPosTextLine.Find('-') then
//                 repeat
//                     Value[1] := ItemPosTextLine.Text;
//                     NodeName[1] := 'Extra Info Line';
//                     Value[2] := Format(LineNo);
//                     NodeName[2] := 'Line No.';
//                     POSPrintUtility.PrintLine(Tray, ItemPosTextLine.Text);
//                     POSPrintUtility.AddPrintLine(350, 2, NodeName, Value, DSTR1, false, false, false, false, Tray);
//                 until ItemPosTextLine.Next = 0;
//         end;
//     end;

//     procedure GetItemName(ItemNo: Code[20]; VariantCode: Code[20]; CustLanguageCode: Code[10]; StoreLanguageCode: Code[10]): Text
//     var
//         Item: Record Item;
//         ItemVariant: Record "Item Variant";
//         ItemName: Text;
//         Handled: Boolean;
//     begin
//         //CEN-2031 -
//         //CEN-2031 +
//         if Item.Get(ItemNo) then begin
//             if (VariantCode <> '') and
//                (ItemVariant.Get(ItemNo, VariantCode))
//             then
//                 ItemName := CopyStr(ItemVariant.Description, 1, 80)
//             else
//                 ItemName := CopyStr(Item.Description, 1, 80);
//         end else begin
//             ItemName := ItemNo;
//             //CEN-2031 exit(ItemName);
//         end;

//         GetItemNameTranslation(ItemNo, VariantCode, CustLanguageCode, StoreLanguageCode, ItemName);
//         exit(ItemName);
//     end;

//     local procedure GetItemNameTranslation(ItemNo: Code[20]; VariantCode: Code[20]; CustLanguageCode: Code[10]; StoreLanguageCode: Code[10]; var ItemName: Text)
//     var
//         ItemTranslation: Record "Item Translation";
//     begin
//         Clear(ItemTranslation);
//         if CustLanguageCode <> '' then begin
//             if not ItemTranslation.Get(ItemNo, VariantCode, CustLanguageCode) then
//                 if StoreLanguageCode <> '' then
//                     if ItemTranslation.Get(ItemNo, VariantCode, StoreLanguageCode) then;
//         end else
//             if StoreLanguageCode <> '' then
//                 if ItemTranslation.Get(ItemNo, VariantCode, StoreLanguageCode) then;

//         if ItemTranslation.Description <> '' then
//             ItemName := CopyStr(ItemTranslation.Description, 1, 20);
//     end;



//     var
//         Text008: Label 'Original trans. no. ';
//         Text011: Label 'Gross Sales';
//         Text012: Label 'Discount';
//         Text013: Label 'Trans. no.';
//         Text014: Label 'Auth. no.';
//         Text002: Label 'Expires';
//         Text004: Label 'Amount';
//         Text020: Label 'Slip';
//         Text021: Label 'Transaction';
//         Text048: Label 'Date';
//         Text051: Label 'Staff';
//         Text052: Label 'Trans';
//         Text063: Label 'VAT';
//         Text063_2: Label 'Net.Amt';
//         Text078: Label 'Store no.';
//         Text079: Label 'Terminal';
//         Text080: Label 'VAT Registration No.';
//         Text005: Label 'Total ';
//         Text009: Label 'Float entry';
//         Text010: Label 'Remove tender';
//         Text001: Label 'Insert document in printer.';
//         Text003: Label 'RETURN';
//         Text006: Label 'Paid into account no.';
//         Text007: Label 'Charge my account no.';
//         Text015: Label 'Charged to my debetcard';
//         Text016: Label 'Charged to my creditcard';
//         Text017: Label 'Refunded to above card';
//         Text018: Label 'Cardholder signature';
//         Text019: Label 'Operator signature';
//         Text022: Label 'MERCHANT COPY';
//         Text023: Label 'CARDHOLDER COPY';
//         Text024: Label 'Total Discount';
//         Text025: Label 'R E F U N D';
//         Text026: Label 'V O I D';
//         Text027: Label 'Total Net Sales';
//         Text028: Label 'No. of Transactions';
//         Text029: Label 'Items Sold';
//         Text030: Label 'No. of Refunds';
//         Text031: Label 'No. of Suspended';
//         Text032: Label 'No. of Voided Transactions';
//         Text033: Label 'SUSPENDED';
//         Text034: Label 'No. of Training';
//         Text035: Label 'Accumulated Net Sales';
//         Text036: Label 'VOID TRANSACTION';
//         Text037: Label 'No. of Open Drawer';
//         Text039: Label 'DRAWER COPY';
//         Text040: Label 'COPY WITH REMOVAL';
//         Text042: Label 'Subtotal';
//         Text043: Label 'Total disc.';
//         Text044: Label 'Service Charge';
//         Text046: Label '** COPY **';
//         Text047: Label '** TRAINING **';
//         Text071: Label 'Description';
//         Text074: Label 'Item No.: ';
//         Text075: Label 'Barcode: ';
//         Text081: Label 'Mix & Match';
//         Text082: Label 'Multibuy';
//         Text083: Label 'Discount Offer';
//         Text084: Label 'Line Discount';
//         Text085: Label 'Customer Discount';
//         Text086: Label 'Infocode Discount';
//         Text088: Label 'Discount Details';
//         Text093: Label 'Rounding';
//         Text094: Label 'Signature';
//         Text096: Label 'Remove document';
//         Text097: Label 'Please insert new page in printer.';
//         Text106: Label 'Z-REPORT';
//         Text107: Label 'X-REPORT';
//         Text108: Label 'Y-REPORT';
//         Text112: Label 'Tender declaration:';
//         Text116: Label 'Z-Report ID:';
//         Text117: Label 'Y-Report ID:';
//         Text121: Label 'million';
//         Text122: Label 'thousand';
//         Text123: Label ',one,two,three,four,five,six,seven,eight,nine';
//         Text124: Label 'hundred';
//         Text125: Label 'and';
//         Text126: Label ',,twenty,thirty,forty,fifty,sixty,seventy,eighty,ninety';
//         Text127: Label 'zero,one,two,three,four,five,six,seven,eight,nine,ten,eleven,';
//         Text128: Label 'twelve,thirteen,fourteen,fifteen,sixteen,seventeen,eighteen,nineteen';
//         Text129: Label 'The length of the barcode is not correct.';
//         Text130: Label '%1 for %2 is missing in %3.';
//         Text131: Label 'pcs';
//         Text132: Label 'Exp.';
//         Text133: Label 'VAT RegNo.:';
//         Text134: Label 'No. of Paying Customers';
//         Text139: Label 'No. of logins';
//         Text140: Label 'Error in Transacton Server connection ';
//         Text141: Label 'THIS Z IS FOR TERMINAL %1 ONLY!';
//         Text500: Label 'Table';
//         // PosSetup: Record "POS Hardware Profile";
//         // TendDeclEntry: Record "Trans. Tender Declar. Entry";
//         // TempTendDeclEntry: Record "Trans. Tender Declar. Entry" temporary;
//         // PaymEntry: Record "LSC Trans. Payment Entry";
//         // TenderType: Record "Tender Type";
//         // GenLedSetup: Record "General Ledger Setup";
//         Currency: Record Currency;
//         // RetailLocation: Record "Distribution Location";
//         UOM: Record "Unit of Measure";
//         GenPosFunc: Record "LSC POS Func. Profile";
//         Store: Record "LSC Store";
//         // TempTransInfoCode: Record "Trans. Infocode Entry" temporary;
//         glTrans: Record "LSC Transaction Header";
//         tmpDeal: Record "LSC Offer" temporary;
//         TmpPrintedSalesEntry: Record "LSC Trans. Sales Entry" temporary;
//         TmpPrintedDealPOSTransLine: Record "LSC POS Trans. Line" temporary;
//         // PrintBuffer: Record "LSC POS Print Buffer" temporary;
//         PeriodicDiscountInfoTEMP: Record "LSC Periodic Discount" temporary;
//         HospitalityType: Record "LSC Hospitality Type";
//         // POSTransPeriodicDiscTEMP: Record "POS Trans. Periodic Disc." temporary;
//         PrintBufferExt: Record "LSC POS Print Buffer Ext." temporary;
//         ActivePrinter: Record "LSC POS Printer";
//         // ActivePrintHeader: Record "POS Print Header";
//         // ActivePrintLine: Record "POS Print Line";
//         // TmpDealHdrTransLine: Record "POS Trans. Line" temporary;
//         // CustomerOrderHeader_Temp: Record "Customer Order Header" temporary;
//         // CustomerOrderLine_Temp: Record "Customer Order Line" temporary;
//         // CustomerOrderPayment_Temp: Record "Customer Order Payment" temporary;
//         // CustomerOrderDiscountLine_Temp: Record "Customer Order Discount Line" temporary;
//         TempSalesLine: Record "Sales Line" temporary;
//         TaxArea: Record "Tax Area";
//         RetailSetup: Record "LSC Retail Setup";
//         Globals: Codeunit "LSC POS Session";
//         BOUTIL: Codeunit "LSC BO Utils";
//         ApplMan: Codeunit "LSC AutoFormatMgt Ext.";
//         POSFunctions: Codeunit "LSC POS Functions";
//         // RetailHelper: Codeunit "LS Retail  helper";
//         POSGUI: Codeunit "LSC POS GUI";
//         PosPriceUtil: Codeunit "LSC POS Price Utility";
//         Value: array[10] of Text[80];
//         GlobalScreenLines: array[300] of Text[250];
//         CpnBarcodeMaskSymbology: Text[30];
//         TipsText1: Text;
//         TipsText2: Text;
//         MailRecipients: Text;
//         MailSubject: Text;
//         NodeName: array[32] of Text[50];
//         LastErrorText: Text;
//         OverrideWindowPrinterName: Text;
//         SalesReceiptText: Label 'Sales Receipt';
//         ReturnReceiptText: Label 'Return Receipt';
//         MixedReceiptText: Label 'Sale/Refund Receipt';
//         tmpCode: Code[50];
//         TerminalNo: Code[10];
//         LocalTotal: Decimal;
//         totSPOAmount: Decimal;
//         Subtotal: Decimal;
//         TotalAmt: Decimal;
//         TipsAmount1: Decimal;
//         TipsAmount2: Decimal;
//         POSSlipTotAmt: Decimal;
//         POSSlipSubTotAmt: Decimal;
//         TotalLCYInCurrency: Decimal;
//         DesignWidthMultiplier: Decimal;
//         LineLen: Integer;
//         InvLineLen: Integer;
//         LinesPrinted: Integer;
//         PageNo: Integer;
//         Sign: Integer;
//         gNoSuspPOSTransactionsVoided: Integer;
//         PrintBufferIndex: Integer;
//         CurrentPrintID: Integer;
//         ActivePrintEntryNo: Integer;
//         ActiveFontType: Option Normal,Bold,Wide,High,WideAndHight,Italic;
//         IsInvoice: Boolean;
//         Text_DelNot: Label 'DELIVERY';
//         Text501: Label 'Deal';
//         Text502: Label 'Deal Modifier';
//         Text142: Label 'REJECTED';
//         Text143: Label 'Quantity';
//         Text144: Label 'Balance';
//         Text145: Label 'Voided';
//         VoidedVoucher: Boolean;
//         Text146: Label 'SEAT:';
//         Text147: Label 'Negative Adjustment';
//         Text148: Label 'ItemNo./Variant';
//         Text149: Label 'Payment';
//         Text150: Label 'Change';
//         Text151: Label 'Number of Items:';
//         Text152: Label 'Total Savings:';
//         Text153: Label 'Transaction Server Error';
//         Text154: Label 'No. Susp. with Payment';
//         Text155: Label 'Suspended Prepayment';
//         Text156: Label 'CID-REPORT';
//         Text157: Label 'To Bank:';
//         Text158: Label 'Bag No.';
//         Text159: Label 'Tender Type';
//         Text160: Label 'Qty.';
//         Text161: Label '%1 Transactions are pending';
//         Text162: Label 'Denomination';
//         Text163: Label 'SAFE TRANSACTION';
//         Text164: Label 'BANK TRANSACTION';
//         Text165: Label 'Coupon';
//         CouponPrinting: Boolean;
//         Text166: Label '%1 for %2 is missing';
//         BreakdownLabel: array[4] of Text[30];
//         BreakdownAmt: array[4] of Decimal;
//         BrkIdx: Integer;
//         PrevPrintOrder: Integer;
//         PrevTaxPercent: Decimal;
//         bSecondPrintActive: Boolean;
//         Text167: Label 'FLOAT TRANSACTION';
//         Text201: Label 'until';
//         Text215: Label 'ERROR printing on station: ';
//         Text216: Label 'SPO';
//         Text217: Label 'Pre-Receipt';
//         Text218: Label 'Prev. Prepayments';
//         Text230: Label 'System Voided';
//         CpnPrinting: Boolean;
//         Text231: Label 'TABLE TRANSFER';
//         Text232: Label 'Points';
//         Text233: Label 'TODAY';
//         Text234: Label 'For the table';
//         Text235: Label 'No. of Covers';
//         Text236: Label 'No. of Split Trans.';
//         Text237: Label 'Avg. Covers/Table';
//         Text238: Label 'Avg. Paying Cust/Tbl';
//         Text239: Label 'Pre-Receipt COPY %1';
//         DiffText: Label '   Difference';
//         Text300: Label 'Foreign Currency:';
//         Text301: Label 'Local and Foreign:';
//         Text320: Label 'Float';
//         Text321: Label 'Tips';
//         Text10001: Label 'Sales Tax';
//         Text10002: Label 'Other Taxes';
//         WebPrinting: Boolean;
//         Text322: Label 'ITEM DESC                            Qty';
//         Text323: Label 'Date Time Printed';
//         Text324: Label 'Receipt No.';
//         Text325: Label 'KOT No.';
//         Text326: Label 'POS ID';
//         Text327: Label 'Time Due';
//         Text328: Label 'Station';
//         Text329: Label 'Staff ID';
//         Text330: Label 'Staff Name';
//         Text331: Label 'Table';
//         Text332: Label 'Covers';
//         Text333: Label 'Order ID';
//         Text334: Label '(Backup)';
//         Text335: Label 'KOT Voided';
//         Text336: Label 'Sales Type';
//         Text350: Label 'No Printer Found for print task %1 %2 in Hardware Profile %3';
//         Text351: Label 'Device Role %1 %2 not found';
//         Text352: Label 'No Email Recipients specified';
//         Text353: Label 'Printing %1';
//         DisplayOpen: Boolean;
//         Text354: Label 'POS Printer %1 does not exist';
//         Text355: Label 'Error on Insert into %1\%2. %3';
//         Text356: Label '%1 [%2] is missing %3';
//         FiscalON: Boolean;
//         OnlyFiscal: Boolean;
//         NoPrint_BufferOnly: Boolean;
//         gSavePrintBuffer: Boolean;
//         Text357: Label 'Cash';
//         Text358: Label 'Private Code';
//         Text359: Label 'Charged:  ';
//         Text360: Label 'Auth.no: ';
//         Text361: Label 'TerminalRefno:';
//         Text362: Label 'AID: ';
//         Text363: Label 'TVR: ';
//         Text364: Label 'TSI: ';
//         Text365: Label 'P U R C H A S E ';
//         Text366: Label 'Civic registration number';
//         Text367: Label 'ID';
//         Text369: Label 'Merchant ID: ';
//         Text370: Label 'Terminal ID:';
//         Text371: Label 'Cashier ID:';
//         Text384: Label 'Batch Ref.: ';
//         Text385: Label 'Settlement';
//         ConfirmSlipText: Label 'Print Sales Slip?';
//         RecommendationText: Label 'You might also like:   ';
//         RushOrderText: Label '** RUSH ORDER **';
//         OrderCompletedText: Label 'Order completed';
//         Text240: Label 'Amount';
//         Text241: Label 'Price check';
//         Text242: Label 'Copy receipts';
//         Text243: Label 'Pro forma receipts';
//         Text244: Label 'including ,excluding ';
//         Text245: Label 'Voided lines';
//         Text246: Label 'Open Drawer zero registration';
//         CannotSendMailErr: Label 'You cannot send the email.\Verify that the email settings are correct.';
//         NoTipsToPrintText: Label 'No tips to print\for %1 = ''%2''';
//         RePrintCopy: Label '*** COPY %1 ***';
//         LocalizationExt: Codeunit "LSC Retail Localization Ext.";
//         ESC: Text[1];
//         KDSwebServiceCalling: Boolean;
//         UseTransactionStoreAndPOSForPrintHeader: Boolean;
//     // FisPOSCommand: Codeunit "LSC Fiscal POS Commands";
// }