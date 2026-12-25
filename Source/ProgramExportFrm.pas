{ SPDX-License-Identifier: GPL-2.0-or-later }
// File > Export > For another computer: what goes in the .zip (see ProgramExport)
unit ProgramExportFrm;
{$mode objfpc}{$H+}
interface
uses ProgramExport;
type
  // The programs that can be compiled here. Empty names: that system cannot
  TExportTools = record
    Make, WindowsMake, WindowsC, WindowsCpp, Windres: String;
  end;
var
  // Automated runs: the .zip to write, instead of asking for its name
  ExportAnswer: String = '';
// Asks, builds and saves. True when a .zip was written
function ExportProgram(const Prog: TExportProgram; System: TExportSystem; const Tools: TExportTools;
  const DataDirectory, TempDirectory: String): Boolean;
implementation
uses Classes, SysUtils, StrUtils, Forms, Graphics, Controls, StdCtrls, CheckLst, Dialogs, Math, FileUtil, MultiLangSupport, devPlatform, ToolRunner;
type
  TExportForm = class(TForm)
  private
    Prog: TExportProgram;
    Files: TExportFiles;
    Needs: TExportNeeds;
    Found: TStringList;
    Tools: TExportTools;
    DataDirectory, TempDirectory, SavedAs: String;
    Systems: array[TExportSystem] of TRadioButton;
    List: TCheckListBox;
    Notes: TMemo;
    SaveButton: TButton;
    procedure Refresh(Sender: TObject);
    procedure AddFiles(Sender: TObject);
    procedure Save(Sender: TObject);
    procedure FillList;
    procedure LockRequired(Sender: TObject);
    function System: TExportSystem;
    function CanBuild: Boolean;
    function Chosen: TExportFiles;
    function Build(const Folder: String; out Output: String; out Cancelled: Boolean): Boolean;
  public
    constructor CreateDialog(const AProg: TExportProgram; Suggested: TExportSystem; const ATools: TExportTools);
    destructor Destroy; override;
  end;

function Translated(ID: Integer): String;
begin
  Result := Lang[ID];
end;

constructor TExportForm.CreateDialog(const AProg: TExportProgram; Suggested: TExportSystem; const ATools: TExportTools);
var
  S: TExportSystem;
  X: Integer;
  function NewLabel(const S: String; Top: Integer): TLabel;
  begin
    Result := TLabel.Create(Self); Result.Parent := Self; Result.AutoSize := False; Result.WordWrap := True;
    Result.Caption := S; Result.SetBounds(20, Top, 520, 22);
  end;
  function NewButton(ID, Left: Integer; const AName: String): TButton;
  begin
    Result := TButton.Create(Self); Result.Parent := Self; Result.Name := AName; Result.Caption := Lang[ID];
    Result.SetBounds(Left, 440, 160, 28); Result.Anchors := [akLeft, akBottom];
  end;
begin
  inherited CreateNew(Screen.ActiveCustomForm);
  Prog := AProg; Tools := ATools; Found := TStringList.Create;
  Caption := Lang[80262]; Position := poMainFormCenter; BorderStyle := bsDialog; BorderIcons := [biSystemMenu];
  Font.Assign(Screen.SystemFont); ClientWidth := 560; ClientHeight := 484;
  NewLabel(Lang[80263], 18).Font.Style := [fsBold];
  X := 20;
  for S := Low(TExportSystem) to High(TExportSystem) do begin
    Systems[S] := TRadioButton.Create(Self); Systems[S].Parent := Self; Systems[S].Name := 'System' + IntToStr(Ord(S));
    Systems[S].Caption := SystemNames[S]; Systems[S].SetBounds(X, 46, 120, 22); Systems[S].Checked := S = Suggested;
    Systems[S].OnChange := @Refresh; Inc(X, 140);
  end;
  NewLabel(Lang[80264], 82);
  List := TCheckListBox.Create(Self); List.Parent := Self; List.Name := 'FileList'; List.SetBounds(20, 108, 520, 180);
  Notes := TMemo.Create(Self); Notes.Parent := Self; Notes.Name := 'Notes'; Notes.ReadOnly := True; Notes.WordWrap := True;
  Notes.ScrollBars := ssAutoVertical; Notes.TabStop := False; Notes.SetBounds(20, 300, 520, 126);
  NewButton(80269, 20, 'AddButton').OnClick := @AddFiles;
  with NewButton(ID_BTN_CANCEL, 210, 'CancelButton') do begin Cancel := True; ModalResult := mrCancel end;
  SaveButton := NewButton(80270, 380, 'SaveButton'); SaveButton.Default := True; SaveButton.OnClick := @Save;
  CollectExport(Prog, Files, Needs, Found, @Translated);
  FillList; List.OnClickCheck := @LockRequired;
  ActiveControl := SaveButton;
end;

destructor TExportForm.Destroy;
begin
  Found.Free;
  inherited Destroy;
end;

function TExportForm.System: TExportSystem;
begin
  for Result := Low(TExportSystem) to High(TExportSystem) do
    if Systems[Result].Checked then Exit;
  Result := HostSystem;
end;

procedure TExportForm.FillList;
var
  I: Integer;
begin
  // The ticks of the entries that were there stay
  for I := List.Count to High(Files) do begin
    if Files[I].Required then List.Items.Add(Format(Lang[80293], [ExportName(Prog, Files, Files[I].FileName)]))
    else List.Items.Add(ExportName(Prog, Files, Files[I].FileName));
    List.Checked[I] := Files[I].Required or Files[I].Mentioned;
  end;
  LockRequired(nil);
end;

// ItemEnabled would do it, but not in Cocoa
procedure TExportForm.LockRequired(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to High(Files) do
    if Files[I].Required and not List.Checked[I] then List.Checked[I] := True;
  Refresh(nil);
end;

function TExportForm.CanBuild: Boolean;
begin
  if Prog.OwnMakefile then Exit(False);
  if System = esWindows then Result := (Tools.WindowsC <> '') and (Tools.WindowsCpp <> '')
  else Result := (System = HostSystem) and (Tools.Make <> '');
end;

procedure TExportForm.Refresh(Sender: TObject);
var
  Parts: String;
  I: Integer;
  procedure Part(const S: String);
  begin
    if Parts <> '' then Parts := Parts + ', ';
    Parts := Parts + S;
  end;
begin
  if not Assigned(Notes) then Exit;
  Notes.Lines.BeginUpdate;
  try
    Notes.Clear;
    for I := 0 to Found.Count - 1 do Notes.Lines.Add(Found[I]);
    if (Needs.WindowsHeader <> '') and (System <> esWindows) then
      Notes.Lines.Add(Format(Lang[80272], [Needs.WindowsHeader, SystemNames[System]]));
    if Prog.OwnMakefile then Notes.Lines.Add(Format(Lang[80278], [SystemNames[System]]));
    Parts := '';
    if not Prog.OwnMakefile then Part(Lang[80266]);
    if Needs.Graphics then Part(Format(Lang[80267], ['graphics.h']));
    if Needs.Console then Part(Format(Lang[80267], ['conio.h, system()']));
    if (Needs.Classic <> '') and (System <> esWindows) then Part(Format(Lang[80267], ['itoa, strrev...']));
    if CanBuild then Part(Lang[80268]);
    if Parts <> '' then Notes.Lines.Add(Format(Lang[80265], [Parts]));
    if not CanBuild and not Prog.OwnMakefile then
      Notes.Lines.Add(Format(Lang[80292], [SystemNames[System], SystemNames[System]]));
    if (Length(Prog.Units) = 1) and (Prog.Units[0].FileName = Prog.MainFile) and (Needs.WindowsHeader = '') and
      not (Needs.Console or Needs.Graphics or Needs.StdCpp or ((System <> esWindows) and (Needs.Classic <> ''))) and (Length(Chosen) = 1) then
      Notes.Lines.Add(Format(Lang[80271], [ExtractFileName(Prog.MainFile)]));
  finally Notes.Lines.EndUpdate end;
end;

function TExportForm.Chosen: TExportFiles;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to High(Files) do
    if List.Checked[I] then begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Files[I];
    end;
end;

procedure TExportForm.AddFiles(Sender: TObject);
var
  Dialog: TOpenDialog;
  I, K: Integer;
  Known: Boolean;
begin
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Options := Dialog.Options + [ofAllowMultiSelect, ofFileMustExist];
    Dialog.InitialDir := ExtractFileDir(Prog.MainFile);
    if not Dialog.Execute then Exit;
    for I := 0 to Dialog.Files.Count - 1 do begin
      Known := False;
      for K := 0 to High(Files) do
        if Files[K].FileName = Dialog.Files[I] then begin List.Checked[K] := True; Known := True end;
      if Known then Continue;
      SetLength(Files, Length(Files) + 1);
      Files[High(Files)].FileName := Dialog.Files[I];
      Files[High(Files)].Required := False; Files[High(Files)].Mentioned := True;
    end;
    FillList;
  finally Dialog.Free end;
end;

// In the folder that will be sent: it also proves that nothing is missing there
function TExportForm.Build(const Folder: String; out Output: String; out Cancelled: Boolean): Boolean;
var
  Args: TStringList;
  Outcome: TProcessResult;
  Make: String;
begin
  Make := Tools.Make; Output := '';
  Args := TStringList.Create;
  try
    if System = esWindows then begin
      if Tools.WindowsMake <> '' then Make := Tools.WindowsMake;
      Args.Add('CC=' + StringReplace(Tools.WindowsC, ' ', '\ ', [rfReplaceAll]));
      Args.Add('WINDRES=' + StringReplace(Tools.Windres, ' ', '\ ', [rfReplaceAll]));
      Args.Add('CXX=' + StringReplace(Tools.WindowsCpp, ' ', '\ ', [rfReplaceAll]));
    end;
    Args.Insert(0, Make);
    Result := RunToolWithProgress(Make, Folder, Lang[80262], Output, Outcome, 10 * 60 * 1000, Args);
    Cancelled := Outcome.Cancelled and (Output = '');
  finally Args.Free end;
end;

procedure TExportForm.Save(Sender: TObject);
var
  Dialog: TSaveDialog;
  Work, Root, MakeFolder, Output, ZipName: String;
  Picked: TExportFiles;
  Built, Cancelled: Boolean;
begin
  Dialog := TSaveDialog.Create(Self);
  Work := '';
  try
    Dialog.InitialDir := ExtractFileDir(ExcludeTrailingPathDelimiter(ExtractFilePath(Prog.MainFile)));
    Dialog.FileName := Prog.Name + '-' + SystemNames[System] + '.zip'; Dialog.DefaultExt := 'zip';
    Dialog.Filter := 'ZIP (*.zip)|*.zip'; Dialog.Options := Dialog.Options + [ofOverwritePrompt, ofPathMustExist];
    ZipName := ExportAnswer;
    if ZipName = '' then begin
      if not Dialog.Execute then Exit;
      ZipName := Dialog.FileName;
    end;
    try
      Picked := Chosen; Built := False;
      Work := IncludeTrailingPathDelimiter(TempDirectory) + 'export-' + IntToHex(Random(MaxInt), 8);
      Root := Work + '/' + Prog.Name + '-' + SystemNames[System];
      if DirectoryExists(Work) or not ForceDirectories(Root) then raise EInOutError.Create(Work);
      MakeFolder := StageExport(Prog, Picked, Needs, System, Root, DataDirectory, @Translated);
      if CanBuild then begin
        Built := Build(MakeFolder, Output, Cancelled);
        if Cancelled then Exit;
        if not Built then begin
          Output := StringReplace(Output, Work + '/', '', [rfReplaceAll]);
          if Length(Output) > 1200 then Output := Copy(Output, 1, 1200) + '...';
          if QuestionDlg(Caption, Format(Lang[80275], [SystemNames[System], Output]), mtWarning,
            [mrYes, Lang[80276], mrNo, Lang[ID_BTN_CANCEL], 'IsDefault', 'IsCancel'], 0) <> mrYes then Exit;
          DeleteFile(IncludeTrailingPathDelimiter(MakeFolder) + ExportBinary(Prog, System));
        end;
        RemoveExportObjects(Root);
      end;
      if System = esLinux then RemoveLinuxLibraries(MakeFolder);
      if not Prog.OwnMakefile then
        WriteExportGuide(Prog, Needs, System, Root, MakeFolder, Built,
          FileExists(IncludeTrailingPathDelimiter(MakeFolder) + 'penguin-libs/Compat/native/lib/libpenguin-native.a'), @Translated);
      // Whole or not at all: a failure keeps the .zip that was there
      ZipFolder(Root, Work + '/new.zip');
      if not CopyFile(Work + '/new.zip', ZipName + '.part') or not RenameFile(ZipName + '.part', ZipName) then begin
        DeleteFile(ZipName + '.part');
        raise EInOutError.Create(ZipName);
      end;
      SavedAs := ZipName;
      ModalResult := mrOk;
    except
      on E: Exception do MessageDlg(Format(Lang[80279], [E.Message]), mtError, [mbOK], 0);
    end;
  finally
    if Work <> '' then DeleteDirectory(Work, False);
    Dialog.Free;
  end;
end;

function ExportProgram(const Prog: TExportProgram; System: TExportSystem; const Tools: TExportTools;
  const DataDirectory, TempDirectory: String): Boolean;
var
  F: TExportForm;
begin
  F := TExportForm.CreateDialog(Prog, System, Tools);
  try
    F.DataDirectory := DataDirectory; F.TempDirectory := TempDirectory;
    Result := F.ShowModal = mrOk;
    if Result then MessageDlg(Format(Lang[80277], [F.SavedAs]), mtInformation, [mbOK], 0);
  finally F.Free end;
end;

end.
