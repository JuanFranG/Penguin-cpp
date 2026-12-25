{
    This file is part of Dev-C++
    Copyright (c) 2004 Bloodshed Software

    Dev-C++ is free software; you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation; either version 2 of the License, or
    (at your option) any later version.

    Dev-C++ is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with Dev-C++; if not, write to the Free Software
    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
}

unit ClangFormatterOptionsFrm;

interface

uses
  LCLIntf, LCLType, LMessages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, Buttons,
  StdCtrls, Inifiles, ExtCtrls, ComCtrls, Spin, Math, CompOptionsFrame, CompOptionsList, SynEdit,
  Editor;

type
  TClangFormatterOptionsForm = class(TForm)
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    btnHelp: TBitBtn;
    btnExecute: TBitBtn;
    lblBracketAlignmentStyle: TLabel;
    cmbBracketAlignmentStyle: TComboBox;
    synExample: TSynEdit;
    grpOptions: TGroupBox;
    lblPoweredBy: TLabel;
    spIndentWidth: TSpinEdit;
    lblCommand: TLabel;
    bvCustom: TBevel;
    lblPreview: TLabel;
    chkBracedListStyle: TCheckBox;
    memFullCommand: TMemo;
    spColumnLimit: TSpinEdit;
    chkColumnLimit: TCheckBox;
    lblBasedOnStyle: TLabel;
    coBasedOnStyle: TComboBox;
    spTabWidth: TSpinEdit;
    chkIndentWidth: TCheckBox;
    chkTabWidth: TCheckBox;
    procedure btnCancelClick(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
    procedure btnHelpClick(Sender: TObject);
    procedure btnExecuteClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure OptionChange(Sender: TObject);
    procedure CommandChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure FitLayout(Sender: TObject);
  private
    fCreating: Boolean;
    fValid: Boolean;
    fPreviewError: TMemo;
    procedure LoadText;
    procedure LoadSettings;
    procedure LoadSampleText;
    procedure CreateScratchFile;
    procedure SaveSettings;
    function GetFullCommand: String;
  end;

implementation

uses DialogLayout,
  main, FileCtrl, Version, devCFG, Utils, MultiLangSupport, DataFrm, devPlatform;

{$R *.lfm}

procedure TClangFormatterOptionsForm.btnCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TClangFormatterOptionsForm.btnExecuteClick(Sender: TObject);
begin
  devFormatterClang.ExecFromOpt := true;
  SaveSettings;
end;

procedure TClangFormatterOptionsForm.btnOkClick(Sender: TObject);
begin
  SaveSettings;
end;

procedure TClangFormatterOptionsForm.btnHelpClick(Sender: TObject);
begin
  if fValid then
    OpenDocument('https://clang.llvm.org/docs/ClangFormatStyleOptions.html');
end;

procedure TClangFormatterOptionsForm.LoadText;
begin
  // Set interface font
  Font.Name := devData.InterfaceFont;
  Font.Size := devData.InterfaceFontSize;

  Caption := Lang[ID_FORMATTER_WINDOW];
  btnOk.Caption := Lang[ID_BTN_OK];
  btnCancel.Caption := Lang[ID_BTN_CANCEL];
  btnHelp.Caption := Lang[ID_BTN_HELP];
  btnExecute.Caption := Lang[80326];
  grpOptions.Caption := Lang[ID_FORMATTER_OPTIONS];

  lblBasedOnStyle.Caption := Lang[ID_FORMATTER_BASEDONSTYLE];
  lblBracketAlignmentStyle.Caption := Lang[ID_FORMATTER_BRACKETALIGNMENTSTYLE];
  chkIndentWidth.Caption := Lang[ID_FORMATTER_INDENTWIDTH];
  chkBracedListStyle.Caption := Lang[ID_FORMATTER_BRACEDLISTSTYLE];
  chkTabWidth.Caption := Lang[ID_FORMATTER_TABWIDTH];
  chkColumnLimit.Caption := Lang[ID_FORMATTER_COLUMNLIMIT];

  cmbBracketAlignmentStyle.Items[0] := Lang[80331];
  coBasedOnStyle.Items[0] := Lang[80331];
  lblCommand.Caption := Lang[ID_FORMATTER_COMMAND];
  lblPreview.Caption := Lang[ID_FORMATTER_PREVIEW];
  if fValid then
    lblPoweredBy.Caption := Format(Lang[ID_FORMATTER_POWEREDBY], [devFormatterClang.GetVersion])
  else
    lblPoweredBy.Caption := Lang[ID_FORMATTER_CLANG_POWEREDBYFAIL];
end;

procedure TClangFormatterOptionsForm.FormCreate(Sender: TObject);
begin
  fCreating := True; // prevents spamming of astyle commands when initializing UI
  try
    // Missing optional tools are reported inline; their preview is not executed.
    fValid := devFormatterClang.Validate;

    btnExecute.Enabled := fValid;
    // Translate
    LoadText;

    // Load dummy text from current file or dummy file
    LoadSampleText;

    // Create scratch file
    CreateScratchFile;

    // Load settings
    LoadSettings;
  finally
    fCreating := False;
    CommandChange(Sender);
  end;
end;

procedure TClangFormatterOptionsForm.LoadSampleText;
var
  e: TEditor;
  FileName: String;
begin
  // Create a rough copy of the current file
  e := MainForm.EditorList.GetEditor;
  if Assigned(e) then begin
    FileName := e.FileName;
    synExample.Text := e.Text.Text;
  end else
    FileName := 'main.cpp';
  devEditor.AssignEditor(synExample, FileName);
  synExample.BorderStyle := bsSingle;
end;

procedure TClangFormatterOptionsForm.CreateScratchFile;
begin
  synExample.Lines.SaveToFile(FormatterTempFile('DummyInput.cpp'));
end;

procedure TClangFormatterOptionsForm.LoadSettings;
begin
  with devFormatterClang do begin
    //Set Base style
    coBasedOnStyle.ItemIndex := BasedOnStyle;

    //Set Bracket Alignment Style
    cmbBracketAlignmentStyle.ItemIndex := BracketAlignmentStyle;

    //Set Indent Width
    chkIndentWidth.Checked := ModifyIndentWidth;
    spIndentWidth.Value := IndentWidth;

    //Set Braced List Style
    chkBracedListStyle.Checked := BracedListStyle;

    //Set Modify Tab Width
    chkTabWidth.Checked := ModifyTabWidth;
    spTabWidth.Value := TabWidth;


    //Set Column Limit
    chkColumnLimit.Checked := ModifyColumnLimit;
    spColumnLimit.Value := ColumnLimit;

    // Set full command
    memFullCommand.Text := FullCommand;
  end;
end;

procedure TClangFormatterOptionsForm.SaveSettings;
begin
  with devFormatterClang do begin
    //Set Base style
    BasedOnStyle := coBasedOnStyle.ItemIndex;

    //Set Bracket Alignment Style
    BracketAlignmentStyle := cmbBracketAlignmentStyle.ItemIndex;

    //Set Indent Width
    ModifyIndentWidth := chkIndentWidth.Checked;
    IndentWidth := spIndentWidth.Value;

    //Set Braced List Style
    BracedListStyle := chkBracedListStyle.Checked;

    //Set Modify Tab Width
    ModifyTabWidth := chkTabWidth.Checked;
    TabWidth := spTabWidth.Value;


    //Set Column Limit
    ModifyColumnLimit := chkColumnLimit.Checked;
    ColumnLimit := spColumnLimit.Value;

    // Set full command
    FullCommand := memFullCommand.Text;
  end;
end;

procedure TClangFormatterOptionsForm.OptionChange(Sender: TObject);
begin
  if fCreating then
    Exit;

  // Update UI
  memFullCommand.Text := GetFullCommand;
end;

procedure TClangFormatterOptionsForm.CommandChange(Sender: TObject);
var
  ClangOutput, DummyFileName: String;
begin
  if fCreating then Exit;
  if not fValid then begin
    lblPreview.Caption := Lang[ID_FORMATTER_PREVIEW] + ' ' + Lang[ID_FORMATTER_CLANG_POWEREDBYFAIL];
    Exit;
  end;
  // Apply to dummy file
  DummyFileName := FormatterTempFile('DummyInput.cpp');
  ClangOutput := devFormatterClang.FormatFile(DummyFileName, memFullCommand.Text);

  // Errors are separate from source code and must never replace the sample file.
  if devFormatterClang.LastExitCode <> 0 then begin
    if not Assigned(fPreviewError) then begin
      fPreviewError := TMemo.Create(Self);
      fPreviewError.Parent := Self;
      fPreviewError.ReadOnly := True;
      fPreviewError.ScrollBars := ssAutoBoth;
      fPreviewError.Font.Assign(Font);
    end;
    fPreviewError.BoundsRect := synExample.BoundsRect;
    fPreviewError.Text := ClangOutput;
    fPreviewError.Visible := True;
    synExample.Visible := False;
    btnExecute.Enabled := False;
    Exit;
  end;
  if Assigned(fPreviewError) then fPreviewError.Visible := False;
  synExample.Visible := True;
  btnExecute.Enabled := True;
  if FileExists(DummyFileName) then begin
    synExample.Lines.Text := ClangOutput;
    synExample.Lines.SaveToFile(DummyFileName);
  end else
    synExample.Lines.Text := Format(Lang[ID_FORMATTER_CLANG_LOADERROR], [DummyFileName]);
end;

// copy of TdevFormatter.GetFullCommand

function TClangFormatterOptionsForm.GetFullCommand: String;
begin
  Result := '"--style={';

  // Add based style
  case coBasedOnStyle.ItemIndex of
    1: Result := Result + 'BasedOnStyle: LLVM, ';
    2: Result := Result + 'BasedOnStyle: Google, ';
    3: Result := Result + 'BasedOnStyle: Chromium, ';
    4: Result := Result + 'BasedOnStyle: Mozilla, ';
    5: Result := Result + 'BasedOnStyle: WebKit, ';
    6: Result := Result + 'BasedOnStyle: Microsoft, ';
    7: Result := Result + 'BasedOnStyle: GNU, ';
  end;

  // Add Bracket Alignment Style
  case cmbBracketAlignmentStyle.ItemIndex of
    1: Result := Result + 'AlignAfterOpenBracket: Align, ';
    2: Result := Result + 'AlignAfterOpenBracket: DontAlign, ';
    3: Result := Result + 'AlignAfterOpenBracket: AlwaysBreak, ';
  end;

  // Add IndentWidth
  if chkIndentWidth.Checked then
    Result := Result + 'IndentWidth: ' + IntToStr(spIndentWidth.Value) + ', ';

  //Add Braced List Style
  if chkBracedListStyle.Checked then
    Result := Result + 'Cpp11BracedListStyle: true, ';

  //Add Tab Width
  if chkTabWidth.Checked then
    Result := Result + 'TabWidth: ' + IntToStr(spTabWidth.Value) + ', ';

  //Add Column Limit
  if chkColumnLimit.Checked then
    Result := Result + 'ColumnLimit: ' + IntToStr(spColumnLimit.Value) + ', ';

  Result := Result + 'Language: Cpp}"';
end;

procedure TClangFormatterOptionsForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TClangFormatterOptionsForm.FitLayout(Sender: TObject);
const Gap=8; Margin=16;
var ColumnWidth,RightColumn,Row,TextHeight,Y,ButtonWidth,NeededWidth,I:Integer;
begin
  AutoScroll := False;
  DisableAlign;
  try
  for I:=0 to ControlCount-1 do Controls[I].Anchors:=[akLeft,akTop];
  Canvas.Font.Assign(Font);
  TextHeight := Canvas.TextHeight('Ag') + 4;
  Row := Max(28, TextHeight + 8);
  ButtonWidth := Max(96, Max(Canvas.TextWidth(btnExecute.Caption),
    Max(Canvas.TextWidth(btnOk.Caption), Max(Canvas.TextWidth(btnCancel.Caption),
      Canvas.TextWidth(btnHelp.Caption)))) + 32);
  NeededWidth := 2 * Max(Canvas.TextWidth(lblBracketAlignmentStyle.Caption),
    Canvas.TextWidth(lblBasedOnStyle.Caption)) + 3 * Margin;
  NeededWidth := Max(NeededWidth, 2 * Max(Canvas.TextWidth(chkIndentWidth.Caption),
    Canvas.TextWidth(chkColumnLimit.Caption)) + 2 * 76 + 3 * Margin);
  ClientWidth := Max(ClientWidth, Max(NeededWidth, 4 * ButtonWidth + 3 * Gap + 2 * Margin));
  grpOptions.SetBounds(8, 8, ClientWidth - 16, grpOptions.Height);
  grpOptions.HandleNeeded;
  ColumnWidth := (grpOptions.ClientWidth - 3 * Margin) div 2;
  RightColumn := ColumnWidth + 2 * Margin;
  lblBasedOnStyle.SetBounds(Margin, Gap, ColumnWidth, TextHeight);
  lblBracketAlignmentStyle.SetBounds(RightColumn, Gap, ColumnWidth, TextHeight);
  Y := Gap + TextHeight + Gap;
  coBasedOnStyle.SetBounds(Margin, Y, ColumnWidth, Row);
  cmbBracketAlignmentStyle.SetBounds(RightColumn, Y, ColumnWidth, Row);
  Inc(Y, Row + Gap);
  chkIndentWidth.AutoSize := False;
  chkTabWidth.AutoSize := False;
  chkColumnLimit.AutoSize := False;
  chkBracedListStyle.AutoSize := False;
  chkIndentWidth.SetBounds(Margin, Y, ColumnWidth - 76, Row);
  spIndentWidth.SetBounds(Margin + ColumnWidth - 64, Y, 64, Row);
  chkBracedListStyle.SetBounds(RightColumn, Y, ColumnWidth, Row);
  Inc(Y, Row + Gap);
  chkTabWidth.SetBounds(Margin, Y, ColumnWidth - 76, Row);
  spTabWidth.SetBounds(Margin + ColumnWidth - 64, Y, 64, Row);
  chkColumnLimit.SetBounds(RightColumn, Y, ColumnWidth - 76, Row);
  spColumnLimit.SetBounds(RightColumn + ColumnWidth - 64, Y, 64, Row);
  Inc(Y, Row + Gap);
  bvCustom.Top := Y; Inc(Y, Gap);
  lblCommand.SetBounds(Margin, Y, grpOptions.ClientWidth - 2 * Margin, TextHeight);
  Inc(Y, TextHeight + Gap);
  memFullCommand.SetBounds(Margin, Y, grpOptions.ClientWidth - 2 * Margin, 2 * Row);
  grpOptions.Height := Y + memFullCommand.Height + Gap + (grpOptions.Height - grpOptions.ClientHeight);
  lblPreview.Top := grpOptions.Top + grpOptions.Height + Gap;
  synExample.SetBounds(8, lblPreview.Top + lblPreview.Height + Gap, ClientWidth - 16, 200);
  Y := synExample.Top + synExample.Height + Gap;
  btnExecute.SetBounds(ClientWidth - 8 - 4 * ButtonWidth - 3 * Gap, Y, ButtonWidth, Row);
  btnOk.SetBounds(btnExecute.Left + ButtonWidth + Gap, Y, ButtonWidth, Row);
  btnCancel.SetBounds(btnOk.Left + ButtonWidth + Gap, Y, ButtonWidth, Row);
  btnHelp.SetBounds(btnCancel.Left + ButtonWidth + Gap, Y, ButtonWidth, Row);
  lblPoweredBy.AutoSize := False; lblPoweredBy.WordWrap := True;
  lblPoweredBy.SetBounds(Margin, Y + Row + Gap, ClientWidth - 2 * Margin, 2 * TextHeight);
  if fValid then
    ClientHeight := lblPoweredBy.Top + lblPoweredBy.Height
  else
    ClientHeight := Y + Row + Gap; // the preview already says that it is missing
  lblPoweredBy.Visible := fValid;
  finally EnableAlign end;
  FitDialogToWorkArea(Self, Monitor.WorkAreaRect);
end;

procedure TClangFormatterOptionsForm.FormActivate(Sender: TObject);
begin
  ActiveControl := nil;
end;

end.

