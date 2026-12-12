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

unit FindFrm;

interface

uses
  LCLIntf, LCLType, LMessages, Editor, SysUtils, Classes, Graphics, Controls, Forms, SynEdit,
  StdCtrls, ExtCtrls, SynEditTypes, Clipbrd, ComCtrls, Menus, SynEditCompat;

type
  TFindAction = (faFind, faFindFiles, faReplace, faReplaceFiles);
  TFindForm = class(TForm)
    btnExecute: TButton;
    btnCancel: TButton;
    FindMode: TComboBox;
    FindPanel: TPanel;
    lblFind: TLabel;
    cboFindText: TComboBox;
    grpOptions: TGroupBox;
    cbMatchCase: TCheckBox;
    cbWholeWord: TCheckBox;
    grpDirection: TGroupBox;
    rbForward: TRadioButton;
    rbBackward: TRadioButton;
    grpScope: TGroupBox;
    rbGlobal: TRadioButton;
    rbSelectedOnly: TRadioButton;
    grpOrigin: TGroupBox;
    rbFromCursor: TRadioButton;
    rbEntireScope: TRadioButton;
    grpWhere: TGroupBox;
    rbProjectFiles: TRadioButton;
    rbOpenFiles: TRadioButton;
    cbPrompt: TCheckBox;
    cboReplaceText: TComboBox;
    lblReplace: TLabel;
    FindPopup: TPopupMenu;
    FindCopy: TMenuItem;
    FindPaste: TMenuItem;
    FindCut: TMenuItem;
    N1: TMenuItem;
    FindSelAll: TMenuItem;
    rbCurFile: TRadioButton;
    procedure btnExecuteClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnCancelClick(Sender: TObject);
    procedure FindModeChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FindCutClick(Sender: TObject);
    procedure FindCopyClick(Sender: TObject);
    procedure FindPasteClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FindSelAllClick(Sender: TObject);
    procedure cboFindTextKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure cboReplaceTextKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    fSearchOptions: TSynSearchOptions;
    fCurFile: String;
    fTabIndex: integer;
    fTempSynEdit: TSynEditEx;
    procedure LoadText;
    procedure LayoutSearchDialog;
    procedure FindAllAction(Sender: TObject; const aSearch, aReplace: String; Line, Column: integer; var Action:
      TSynReplaceAction);
    function Execute(editor: TSynEditEx; action: TFindAction): integer;
  public
    property TabIndex: integer read fTabIndex write fTabIndex;
  end;

var
  FindForm: TFindForm = nil;

implementation

uses DialogLayout, MacSupport,
  main, Dialogs, MultiLangSupport, devCFG, Utils, SynEditMiscClasses, Math;

{$R *.lfm}

function TFindForm.Execute(editor: TSynEditEx; action: TFindAction): integer;
var
  caretbackup, blockbeginbackup, blockendbackup: TBufferCoord;
  onreplacebackup: TReplaceTextEvent;
  toplinebackup: integer;
begin

  // Only modify the caret when using 'from cursor' and when the selection is ignored
  if not (ssoEntireScope in fSearchOptions) and not (ssoSelectedOnly in fSearchOptions) then begin

    // When using find, start at end of selection
    if action = faFind then begin
      if (ssoBackwards in fSearchOptions) then begin
        if editor.SelAvail then
          editor.CaretX := editor.BlockBegin.Char;
      end else begin
        if editor.SelAvail then
          editor.CaretX := editor.BlockEnd.Char;
      end;

      // When using replace, start at begin of selection
    end else if action = faReplace then begin
      if (ssoBackwards in fSearchOptions) then begin
        if editor.SelAvail then
          editor.CaretX := editor.BlockEnd.Char;
      end else begin
        if editor.SelAvail then
          editor.CaretX := editor.BlockBegin.Char;
      end;
    end;
  end;

  // Back some data up
  caretbackup := editor.CaretXY;
  blockbeginbackup := editor.BlockBegin;
  blockendbackup := editor.BlockEnd;
  toplinebackup := editor.TopLine;
  onreplacebackup := editor.OnReplaceText;

  // When using find in files, report each find using OnReplaceText
  if action = faFindFiles then
    editor.OnReplaceText := FindAllAction;

  result := editor.SearchReplace(cboFindText.Text, cboReplaceText.Text, fSearchOptions);

  // Don't touch editors which we are only scanning
  if action in [faFindFiles] then begin

    // Put backup back into place
    editor.CaretXY := caretbackup;
    editor.BlockBegin := blockbeginbackup;
    editor.BlockEnd := blockendbackup;
    editor.TopLine := toplinebackup;
  end;

  editor.OnReplaceText := onreplacebackup;
end;

procedure TFindForm.btnExecuteClick(Sender: TObject);
var
  I, findcount: integer;
  e: TEditor;
  actiontype: TFindAction;
begin

  findcount := 0;

  case FindMode.ItemIndex of
    0: actiontype := faFind;
    1: actiontype := faFindFiles;
    2: actiontype := faReplace;
    3: actiontype := faReplaceFiles;
  else
    Exit;
  end;

  // Add input to history
  if (cboFindText.Text <> '') then begin
    if cboFindText.Items.IndexOf(cboFindText.Text) = -1 then
      cboFindText.AddItem(cboFindText.Text, nil);
  end else begin
    Application.MessageBox(PChar(Lang[ID_ERR_SEARCHCANNOTBEEMPTY]),
      PChar(Lang[ID_INFO]),
      MB_ICONINFORMATION);
    cboFindText.SetFocus;
    Exit;
  end;

  // Add nonempty strings to history
  if (cboReplaceText.Text <> '') and (actiontype in [faReplace, faReplaceFiles]) then
    if cboReplaceText.Items.IndexOf(cboReplaceText.Text) = -1 then
      cboReplaceText.AddItem(cboReplaceText.Text, nil);

  fSearchOptions := [];

  // Apply options
  if cbMatchCase.Checked then
    Include(fSearchOptions, ssoMatchCase);
  if cbWholeWord.Checked then
    Include(fSearchOptions, ssoWholeWord);
  if cbPrompt.Checked or (actiontype = faFindFiles) then // do a fake prompted replace when using find in files
    Include(fSearchOptions, ssoPrompt);

  // Apply scope, when visible
  if grpScope.Visible then begin
    if rbSelectedOnly.Checked then
      Include(fSearchOptions, ssoSelectedOnly);
  end;

  // Apply direction, when visible
  if grpDirection.Visible then begin
    if rbBackward.Checked then
      Include(fSearchOptions, ssoBackwards);
  end;

  // Apply origin, when visible
  if grpOrigin.Visible then begin
    if rbEntireScope.Checked then
      Include(fSearchOptions, ssoEntireScope);
  end;

  // Use entire scope for file finding/replacing
  if actiontype in [faFindFiles, faReplaceFiles] then
    Include(fSearchOptions, ssoEntireScope);

  // do a fake prompted replace when using find in files
  if actiontype in [faFindFiles, faReplace, faReplaceFiles] then
    Include(fSearchOptions, ssoReplace);

  if actiontype in [faFindFiles, faReplaceFiles] then
    Include(fSearchOptions, ssoReplaceAll);

  MainForm.FindOutput.Items.BeginUpdate;
  try
    // Find the first one, then quit
    if actiontype = faFind then begin
      e := MainForm.EditorList.GetEditor;
      if Assigned(e) then
        Inc(findcount, Execute(e.Text, faFind));

      // Replace first, find to next
    end else if actiontype = faReplace then begin
      e := MainForm.EditorList.GetEditor;

      if Assigned(e) then begin
        Inc(findcount, Execute(e.Text, faReplace));
        if findcount > 0 then begin
          Exclude(fSearchOptions, ssoReplace);
          Inc(findcount, Execute(e.Text, faFind));
        end;
      end;

      // Or find everything
    end else begin

      // Enumerate results in message view when finding in files
      if actiontype = faFindFiles then
        MainForm.FindOutput.Clear;

      // loop through pagecontrol
      if rbOpenFiles.Checked then begin

        // loop through editors, add results to message control
        for I := 0 to MainForm.EditorList.PageCount - 1 do begin
          e := MainForm.EditorList[i];
          if Assigned(e) then begin
            fCurFile := e.FileName;

            // Bring an editor up front if we use prompting
            if (actiontype = faReplaceFiles) and (ssoPrompt in fSearchOptions) then
              e.Activate;

            Inc(findcount, Execute(e.Text, actiontype));
          end;
        end;

        // loop through project
      end else if rbProjectFiles.Checked then begin
        for I := 0 to MainForm.Project.Units.Count - 1 do begin
          e := MainForm.Project.Units[i].Editor;
          fCurFile := MainForm.Project.Units[i].FileName;

          // file is already open, use memory
          if Assigned(e) then begin

            // Bring an editor up front if we use prompting
            if (actiontype = faReplaceFiles) and (ssoPrompt in fSearchOptions) then
              e.Activate;

            Inc(findcount, Execute(e.Text, actiontype));

            // not open? load from disk
          end else if FileExists(fCurFile) then begin

            if (actiontype = faReplaceFiles) then begin

              // we have to open an editor...
              if ssoPrompt in fSearchOptions then begin
                e := MainForm.EditorList.GetEditorFromFileName(fCurFile);
                if Assigned(e) then begin
                  e.Activate;

                  Inc(findcount, Execute(e.Text, actiontype));

                  // Save and close
                  if e.Save then
                    MainForm.Project.CloseUnit(MainForm.Project.Units.IndexOf(e));
                end;
              end else begin

                // Stealth replace
                fTempSynEdit.Lines.LoadFromFile(fCurFile);
                Inc(findcount, Execute(fTempSynEdit, actiontype));
                fTempSynEdit.Lines.SaveToFile(fCurFile);
              end;
            end else begin

              // Only finding...
              fTempSynEdit.Lines.LoadFromFile(fCurFile);
              Inc(findcount, Execute(fTempSynEdit, actiontype));
            end;
          end;
        end;

        // Don't loop, only pass single file
      end else if rbCurFile.Checked then begin
        e := MainForm.EditorList.GetEditor;

        if Assigned(e) then begin

          fCurFile := e.FileName;

          Inc(findcount, Execute(e.Text, actiontype));
        end;
      end;
    end;
  finally
    MainForm.FindOutput.Items.EndUpdate;
  end;

  if actiontype = faFindFiles then begin
    MainForm.MessageControl.ActivePage := MainForm.FindSheet;
    if findcount > 0 then
      MainForm.FindSheet.Caption := Lang[ID_SHEET_FIND] + ' (' + IntToStr(findcount) + ')';
    MainForm.OpenCloseMessageSheet(TRUE);
  end else if findcount = 0 then begin
    Application.MessageBox(PChar(Format(Lang[ID_MSG_TEXTNOTFOUND], [cboFindText.Text])),
      PChar(Lang[ID_INFO]),
      MB_ICONINFORMATION);
    cboFindText.SetFocus;
  end;
end;

procedure TFindForm.FindAllAction(Sender: TObject; const aSearch, aReplace: String; Line, Column: integer; var
  Action: TSynReplaceAction);
begin
  MainForm.AddFindOutputItem(IntToStr(Line), IntToStr(Column), fCurFile, TCustomSynEdit(Sender).Lines[Line - 1],
    aSearch);
  action := raSkip;
end;

procedure TFindForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // update devData
  devData.CaseSensitive := cbMatchCase.Checked;
  devData.Wholewords := cbWholeWord.Checked;
  devData.PromptReplace := cbPrompt.Checked;

  devData.ScopeIsSelected := rbSelectedOnly.Checked;
  devData.DirBackward := rbBackward.Checked;
  devData.OriginEntireScope := rbEntireScope.Checked;

  if rbProjectFiles.Checked then
    devData.SearchWhere := 0
  else if rbOpenFiles.Checked then
    devData.SearchWhere := 1
  else if rbCurFile.Checked then
    devData.SearchWhere := 2;

  // Save some memory
  fTempSynEdit.ClearAll;

  Action := caHide;
end;

procedure TFindForm.btnCancelClick(Sender: TObject);
begin
  Close;
end;

procedure TFindForm.FindModeChange(Sender: TObject);
var
  isfind, isfindfiles, isreplace, isreplacefiles: boolean;
begin
  isfind := (FindMode.ItemIndex = 0);
  isfindfiles := (FindMode.ItemIndex = 1);
  isreplace := (FindMode.ItemIndex = 2);
  isreplacefiles := (FindMode.ItemIndex = 3);

  lblReplace.Visible := isreplace or isreplacefiles;
  cboReplaceText.Visible := isreplace or isreplacefiles;

  grpOrigin.Visible := isfind or isreplace;
  grpScope.Visible := isfind or isreplace;
  grpWhere.Visible := isfindfiles or isreplacefiles;
  grpDirection.Visible := isfind or isreplace;
  // grpOption is always visible

  // Disable project search option when none is open
  rbProjectFiles.Enabled := Assigned(MainForm.Project);
  if not Assigned(MainForm.Project) then
    rbOpenFiles.Checked := true;

  // Disable prompt when doing finds
  cbPrompt.Enabled := isreplace or isreplacefiles;

  if not isreplace and not isreplacefiles then begin
    Caption := Lang[ID_FIND_FINDTAB];
    btnExecute.Caption := Lang[ID_BTN_FIND]
  end else begin
    Caption := Lang[ID_FIND_REPLACE];
    btnExecute.Caption := Lang[ID_BTN_REPLACE];
  end;
end;

procedure TFindForm.LoadText;
begin
  // Set interface font
  Font.Name := devData.InterfaceFont;
  Font.Size := devData.InterfaceFontSize;

  Caption := Lang[ID_FIND];

  //tabs
  FindMode.Items.Clear;
  FindMode.Items.Add(Lang[ID_FIND_FINDTAB]);
  FindMode.Items.Add(Lang[ID_FIND_FINDALLTAB]);
  FindMode.Items.Add(Lang[ID_FIND_REPLACE]);
  FindMode.Items.Add(Lang[ID_FIND_REPLACEFILES]);

  //controls
  lblFind.Caption := StringReplace(Lang[ID_FIND_TEXT], '&', '', [rfReplaceAll]);
  lblReplace.Caption := StringReplace(Lang[ID_FIND_REPLACEWITH], '&', '', [rfReplaceAll]);
  grpOptions.Caption := Lang[ID_FIND_GRP_OPTIONS];
  cbMatchCase.Caption := Lang[ID_FIND_CASE];
  cbWholeWord.Caption := Lang[ID_FIND_WWORD];
  cbPrompt.Caption := Lang[ID_FIND_PROMPTREPLACE];

  grpWhere.Caption := Lang[ID_FIND_GRP_WHERE];
  rbProjectFiles.Caption := Lang[ID_FIND_PRJFILES];
  rbOpenFIles.Caption := Lang[ID_FIND_OPENFILES];
  rbCurFile.Caption := Lang[ID_FIND_CURRENTFILE];

  grpScope.Caption := Lang[ID_FIND_GRP_SCOPE];
  rbGlobal.Caption := Lang[ID_FIND_GLOBAL];
  rbSelectedOnly.Caption := Lang[ID_FIND_SELONLY];

  grpOrigin.Caption := Lang[ID_FIND_GRP_ORIGIN];
  rbFromCursor.Caption := Lang[ID_FIND_CURSOR];
  rbEntireScope.Caption := Lang[ID_FIND_ENTIRE];

  grpDirection.Caption := Lang[ID_FIND_GRP_DIRECTION];
  rbForward.Caption := Lang[ID_FIND_FORE];
  rbBackward.Caption := Lang[ID_FIND_BACK];

  //buttons
  btnExecute.Caption := Lang[ID_BTN_FIND];
  btnCancel.Caption := Lang[ID_BTN_CANCEL];

  FindCut.Caption := Lang[ID_ITEM_CUT];
  FindCopy.Caption := Lang[ID_ITEM_COPY];
  FindPaste.Caption := Lang[ID_ITEM_PASTE];
  FindSelAll.Caption := Lang[ID_ITEM_SELECTALL];
end;

procedure TFindForm.LayoutSearchDialog;
const
  Gap = 12;
var
  Row, W, Col, Y, I, Needed: Integer;
  Item: TControl;
  procedure PlaceGroup(Group: TGroupBox; X, Top: Integer; const Items: array of TControl);
  var
    J: Integer;
  begin
    Group.SetBounds(X, Top, Col, 4 * Row + Gap);
    for J := 0 to High(Items) do
      Items[J].SetBounds(Gap, Gap + J * Row, Col - 2 * Gap, Row);
  end;
begin
  Canvas.Font.Assign(Font);
  Row := Canvas.TextHeight('Ágj') + 10;
  if Row < 26 then Row := 26;
  // Keep the operation selector readable, including its translated captions.
  W := 4 * Gap;
  for I := 0 to FindMode.Items.Count - 1 do
    W := Max(W, Canvas.TextWidth(FindMode.Items[I]) + 36 + 2 * Gap);
  // Native check boxes auto-size independently of the nominal row width.
  Needed := 0;
  for I := 0 to ComponentCount - 1 do
   if (Components[I] is TCheckBox) or (Components[I] is TRadioButton) then begin
    Item := TControl(Components[I]);
    Canvas.Font.Assign(TCheckBox(Item).Font);
    Needed := Max(Needed, Canvas.TextWidth(StringReplace(TCheckBox(Item).Caption,
      '&', '', [rfReplaceAll])) + 56);
  end;
  W := Max(W, 2 * Needed + 3 * Gap);
  if W < 620 then W := 620;
  ClientWidth := W;
  Col := (W - 3 * Gap) div 2;
  FindMode.SetBounds(Gap, Gap, W - 2 * Gap, Row);
  Y := Gap;
  lblFind.SetBounds(Gap, Y, W - 2 * Gap, Row);
  cboFindText.SetBounds(Gap, Y + Row, W - 2 * Gap, Row);
  lblReplace.SetBounds(Gap, Y + 2 * Row + Gap, W - 2 * Gap, Row);
  cboReplaceText.SetBounds(Gap, Y + 3 * Row + Gap, W - 2 * Gap, Row);
  Inc(Y, 4 * Row + 2 * Gap);
  PlaceGroup(grpOptions, Gap, Y, [cbMatchCase, cbWholeWord, cbPrompt]);
  PlaceGroup(grpDirection, Col + 2 * Gap, Y, [rbForward, rbBackward]);
  PlaceGroup(grpWhere, Col + 2 * Gap, Y, [rbProjectFiles, rbOpenFiles, rbCurFile]);
  Inc(Y, grpOptions.Height + Gap);
  PlaceGroup(grpScope, Gap, Y, [rbGlobal, rbSelectedOnly]);
  PlaceGroup(grpOrigin, Col + 2 * Gap, Y, [rbFromCursor, rbEntireScope]);
  // Two-option groups need less vertical room.
  grpScope.Height := 3 * Row + Gap;
  grpOrigin.Height := grpScope.Height;
  FindPanel.SetBounds(0, Row + 2 * Gap, W, Y + grpScope.Height + Gap);
  ClientHeight := FindPanel.Top + FindPanel.Height + Row + 2 * Gap;
  btnExecute.SetBounds(Gap, FindPanel.Top + FindPanel.Height + Gap, 140, Row);
  btnCancel.SetBounds(W - 140 - Gap, btnExecute.Top, 140, Row);
  FitMacCheckBoxes(Self);
  FitDialogToWorkArea(Self, Monitor.WorkAreaRect);
end;

procedure TFindForm.FormCreate(Sender: TObject);
begin
  LoadText;

  // Create a temporary editor for closed file searching
  fTempSynEdit := TSynEditEx.Create(Self);
  fTempSynEdit.Visible := False;
  fTempSynEdit.Parent := Self;
  fTempSynEdit.WantTabs := devEditor.UseTabs;
  fTempSynEdit.TabWidth := devEditor.TabSize;
end;

procedure TFindForm.FormShow(Sender: TObject);
begin
  FindMode.ItemIndex := fTabIndex;

  // apply previous settings
  cbMatchCase.Checked := devData.CaseSensitive;
  cbWholeWord.Checked := devData.Wholewords;
  cbPrompt.Checked := devData.PromptReplace;

  rbSelectedOnly.Checked := devData.ScopeIsSelected;
  rbBackward.Checked := devData.DirBackward;
  rbEntireScope.Checked := devData.OriginEntireScope;

  case devData.SearchWhere of
    0: rbProjectFiles.Checked := true;
    1: rbOpenFIles.Checked := true;
    2: rbCurFile.Checked := true;
  end;

  ActiveControl := cboFindText;

  FindModeChange(nil);
  LayoutSearchDialog;
end;

procedure TFindForm.FindCutClick(Sender: TObject);
begin
  if cboFindText.Focused then begin
    Clipboard.AsText := cboFindText.SelText;
    cboFindText.SelText := '';
  end else if cboReplaceText.Focused then begin
    Clipboard.AsText := cboReplaceText.SelText;
    cboReplaceText.SelText := '';
  end;
end;

procedure TFindForm.FindCopyClick(Sender: TObject);
begin
  if cboFindText.Focused then
    Clipboard.AsText := cboFindText.SelText
  else if cboReplaceText.Focused then
    Clipboard.AsText := cboReplaceText.SelText;
end;

procedure TFindForm.FindPasteClick(Sender: TObject);
begin
  if cboFindText.Focused then
    cboFindText.SelText := Clipboard.AsText
  else if cboReplaceText.Focused then
    cboReplaceText.SelText := Clipboard.AsText;
end;

procedure TFindForm.FindSelAllClick(Sender: TObject);
begin
  if cboFindText.Focused then
    cboFindText.SelectAll
  else if cboReplaceText.Focused then
    cboReplaceText.SelectAll;
end;

procedure TFindForm.FormDestroy(Sender: TObject);
begin
  fTempSynEdit.Free;
end;

procedure TFindForm.cboFindTextKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_TAB then begin
    cboFindText.SelText := #9;
    Key := 0; // prevent propagation
  end;
end;

procedure TFindForm.cboReplaceTextKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_TAB then begin
    cboReplaceText.SelText := #9;
    Key := 0; // prevent propagation
  end;
end;

end.

