{ Integration tests use real Cocoa/Qt5 controls and deterministic dialog replies. }
unit SafetyInterfaces;
{$mode objfpc}{$H+}
interface
uses cwstring, InterfaceBase,
 {$IFDEF DARWIN} CocoaWSFactory, CocoaInt, CocoaWSDialogs,
 {$ELSE} QtWSFactory, QtInt, QtWSDialogs, {$ENDIF}
 LCLType, Forms, Controls, Dialogs, WSLCLClasses;
type TTestWidgetSet=class({$IFDEF DARWIN}TCocoaWidgetSet{$ELSE}TQtWidgetSet{$ENDIF})
 function PromptUser(const Caption,Msg:String; Kind:LongInt; Buttons:PLongInt;
  Count,DefaultIndex,EscapeResult:LongInt):LongInt; override;
 function AskUser(const DialogCaption,DialogMessage:String; DialogType:LongInt; Buttons:TDialogButtons;
  HelpCtx:LongInt):LongInt; override;
 function RequestInput(const Caption,Prompt:String; MaskInput:Boolean; var Value:String):Boolean; override;
end;
TTestFileDialog=class({$IFDEF DARWIN}TCocoaWSFileDialog{$ELSE}TQtWSFileDialog{$ENDIF})
 class procedure ShowModal(const Dialog:TCommonDialog); override;
end;
var InputValue,SaveName:String; InputAccepted:Boolean=True; SaveAccepted:Boolean=False;
LastDialog, LastButtons: String;
DialogReply: LongInt = 2; DialogCount: Integer = 0;
implementation
function TTestWidgetSet.PromptUser(const Caption,Msg:String; Kind:LongInt; Buttons:PLongInt;
 Count,DefaultIndex,EscapeResult:LongInt):LongInt;
begin
 Inc(DialogCount); LastDialog:=Msg; WriteLn('Dialog: ',Msg);
 if Pos('risk data corruption',Msg)>0 then begin DumpExceptionBackTrace(Output); Flush(Output) end; // an unhandled error
 Result:=DialogReply;
end;
// Dialogs with their own button texts: answered like the others, Yes or No
function TTestWidgetSet.AskUser(const DialogCaption,DialogMessage:String; DialogType:LongInt; Buttons:TDialogButtons;
 HelpCtx:LongInt):LongInt;
var I:Integer;
begin
 Inc(DialogCount); LastDialog:=DialogMessage; LastButtons:='';
 for I:=0 to Buttons.Count-1 do LastButtons:=LastButtons+'['+Buttons[I].Caption+']';
 WriteLn('Dialog: ',DialogMessage,' ',LastButtons);
 if DialogReply=idButtonYes then Result:=mrYes else Result:=mrNo;
end;
function TTestWidgetSet.RequestInput(const Caption,Prompt:String; MaskInput:Boolean; var Value:String):Boolean;
begin Value:=InputValue; Result:=InputAccepted end;
class procedure TTestFileDialog.ShowModal(const Dialog:TCommonDialog);
begin
 if SaveAccepted then begin TFileDialog(Dialog).FileName:=SaveName; Dialog.UserChoice:=mrOK end
 else Dialog.UserChoice:=mrCancel;
end;
var SaveDialog:TSaveDialog;
initialization
 CreateWidgetset(TTestWidgetSet);
 SaveDialog:=TSaveDialog.Create(nil); SaveDialog.Free;
 RegisterWSComponent(TSaveDialog,TTestFileDialog);
finalization FreeWidgetSet;
end.
