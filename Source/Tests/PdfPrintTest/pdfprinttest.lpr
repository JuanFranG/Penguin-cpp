program pdfprinttest;
{$mode objfpc}{$H+}
uses SysUtils, PdfPrint;
procedure TestPDF;
var Lines:TPrintLines; Options:TPdfPrintOptions; I,Pages:Integer;
begin
 Options:=Default(TPdfPrintOptions);
 Options.Title:='Penguin PDF regression'; Options.FontSize:=9;
 Options.TabWidth:=4; Options.FontFamily:='monospace';
 Options.WordWrap:=True; Options.LineNumbers:=True;
 SetLength(Lines,150);
 for I:=0 to High(Lines) do begin
  Lines[I].Number:=I+1; SetLength(Lines[I].Segments,1);
  Lines[I].Segments[0].Text:='int value = 42;';
 end;
 Pages:=WritePrintPDF(Lines,Options,ExtractFilePath(ParamStr(0))+'print-output.pdf');
 if Pages<2 then raise Exception.Create('Expected a multipage PDF');
 WriteLn('[OK] multipage PDF export');
end;
var Error:String; Started:QWord; Expected:Integer;
begin
 Expected:=StrToInt(ParamStr(1));
 if Expected=1 then TestPDF;
 Started:=GetTickCount64;
 if Ord(PrintPDF('test.pdf','printer','test',1,Error))<>Expected then
   raise Exception.Create('Unexpected print result: '+Error);
 if Expected=0 then begin
   if (GetTickCount64-Started<9000) or (GetTickCount64-Started>15000) then
     raise Exception.Create('Print timeout was not bounded');
   if Pos('time limit',Error)=0 then raise Exception.Create('Missing timeout diagnostic');
 end;
 WriteLn('[OK] printing result and bounded wait');
end.
