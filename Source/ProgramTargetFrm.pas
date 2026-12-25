{ SPDX-License-Identifier: GPL-2.0-or-later }
// Asks once which computer a program is for (see ProgramTarget)
unit ProgramTargetFrm;
{$mode objfpc}{$H+}
interface
uses ProgramTarget, WindowsGameCore;
type
  TTargetAnswer = (taCancelled, taLater, taChosen);
var
  // Automated runs answer nothing: tests and the manual captures switch this off
  AskProgramTarget: Boolean = True;
// Compiling: the answer is needed now, so "decide when compiling" becomes Cancel
function ChooseProgramTarget(const ProgramName: String; Need: TWindowsNeed; const Reason, DataDirectory: String;
  Compiling: Boolean; var Target: TProgramTarget; out Always: Boolean): TTargetAnswer;
// The code uses a header that Target lacks. Target may become Windows
procedure ConfirmLackingTarget(const Reason: String; var Target: TProgramTarget);
implementation
uses Classes, SysUtils, Forms, Graphics, Controls, StdCtrls, Dialogs, Math, MultiLangSupport;
type
  TTargetForm = class(TForm)
  private
    Choices: array[ptHost..ptOther] of TRadioButton;
    AlwaysBox: TCheckBox;
    LaterButton, OkButton: TButton;
    procedure FitText(Sender: TObject);
  public
    constructor CreateDialog(const ProgramName: String; Suggested: TProgramTarget; Compiling: Boolean);
    function Target: TProgramTarget;
  end;

constructor TTargetForm.CreateDialog(const ProgramName: String; Suggested: TProgramTarget; Compiling: Boolean);
const
  Descriptions: array[ptHost..ptOther] of Integer = (80242, 80243, 80244);
var
  T: TProgramTarget;
  Title: TLabel;
  Y: Integer;
  function NewLabel(const S: String; Left, Top: Integer): TLabel;
  begin
    Result := TLabel.Create(Self); Result.Parent := Self; Result.AutoSize := False; Result.WordWrap := True;
    Result.Caption := S; Result.SetBounds(Left, Top, 520 - Left - 20, 40);
  end;
begin
  inherited CreateNew(Screen.ActiveCustomForm);
  Caption := ProgramName; Position := poMainFormCenter;
  BorderStyle := bsDialog; BorderIcons := [biSystemMenu]; Font.Assign(Screen.SystemFont);
  ClientWidth := 520; OnShow := @FitText;
  Title := NewLabel(Lang[80240], 20, 18); Title.Font.Style := [fsBold]; Title.Height := 22;
  NewLabel(Lang[80241], 20, 42).Height := 36;
  Y := 90;
  for T := ptHost to ptOther do begin
    Choices[T] := TRadioButton.Create(Self); Choices[T].Parent := Self; Choices[T].Name := 'Target' + IntToStr(Ord(T));
    Choices[T].Caption := TargetName(T); Choices[T].SetBounds(20, Y, 480, 22);
    if T = Suggested then Choices[T].Caption := Format(Lang[80252], [TargetName(T)]);
    Choices[T].Checked := T = Suggested;
    NewLabel(Lang[Descriptions[T]], 42, Y + 23);
    Y := Y + 70;
  end;
  AlwaysBox := TCheckBox.Create(Self); AlwaysBox.Parent := Self; AlwaysBox.Name := 'AlwaysBox';
  AlwaysBox.Caption := Lang[80245]; AlwaysBox.SetBounds(20, Y + 4, 480, 22);
  OkButton := TButton.Create(Self); OkButton.Parent := Self; OkButton.Caption := Lang[ID_BTN_OK];
  OkButton.ModalResult := mrOk; OkButton.Default := True;
  LaterButton := TButton.Create(Self); LaterButton.Parent := Self; LaterButton.Cancel := True; LaterButton.ModalResult := mrCancel;
  if Compiling then LaterButton.Caption := Lang[ID_BTN_CANCEL] else LaterButton.Caption := Lang[80246];
  LaterButton.SetBounds(20, Y + 44, 200, 28); OkButton.SetBounds(400, Y + 44, 100, 28);
  ClientHeight := Y + 90;
end;

procedure TTargetForm.FitText(Sender: TObject);
begin
  // Translations are longer than English
  Canvas.Font.Assign(Font);
  LaterButton.Width := Min(360, Max(120, Canvas.TextWidth(LaterButton.Caption) + 32));
  ActiveControl := OkButton;
end;

function TTargetForm.Target: TProgramTarget;
begin
  for Result := ptHost to ptOther do
    if Choices[Result].Checked then Exit;
  Result := ptUndecided;
end;

function ChooseProgramTarget(const ProgramName: String; Need: TWindowsNeed; const Reason, DataDirectory: String;
  Compiling: Boolean; var Target: TProgramTarget; out Always: Boolean): TTargetAnswer;
var
  F: TTargetForm;
begin
  Always := False;
  Result := taLater;
  if not AskProgramTarget then Exit;
  F := TTargetForm.CreateDialog(ProgramName, SuggestedTarget(Need, DataDirectory), Compiling);
  try
    if F.ShowModal = mrOk then begin
      Target := F.Target; Always := F.AlwaysBox.Checked;
      Result := taChosen;
    end else if Compiling then
      Result := taCancelled;
  finally F.Free end;
  if (Result = taChosen) and TargetLacks(Target, Need, Reason, DataDirectory) then
    ConfirmLackingTarget(Reason, Target);
end;

procedure ConfirmLackingTarget(const Reason: String; var Target: TProgramTarget);
begin
  if QuestionDlg(Lang[80250], Format(Lang[80247], [Reason]), mtWarning,
    [mrYes, Lang[80248], 'IsDefault', mrNo, Format(Lang[80249], [TargetName(Target)]), 'IsCancel'], 0) = mrYes then
    Target := ptWindows;
end;

end.
