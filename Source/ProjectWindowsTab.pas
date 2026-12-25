{ SPDX-License-Identifier: GPL-2.0-or-later }
// Project options: the icon, visual styles and version of a Windows program
unit ProjectWindowsTab;
{$mode objfpc}{$H+}
interface
uses Classes, Controls, ComCtrls, StdCtrls, ExtCtrls, Spin, ProjectTypes;
type
  TProjectWindowsTab = class(TTabSheet)
  private
    Folder, IconName: String;
    Picture: TImage;
    IconLabel: TLabel;
    RemoveButton: TButton;
    Styles, Version: TCheckBox;
    Numbers: array[0..3] of TSpinEdit;
    Texts: array[0..4] of TEdit;
    procedure ChooseIcon(Sender: TObject);
    procedure ChooseFromLibrary(Sender: TObject);
    procedure RemoveIcon(Sender: TObject);
    procedure VersionClick(Sender: TObject);
    procedure ShowIcon(const FileName: String);
  public
    constructor CreateIn(Pages: TPageControl);
    procedure Load(Options: TProjOptions; const ProjectFolder: String);
    procedure Store(Options: TProjOptions);
  end;
implementation
uses SysUtils, Dialogs, FileUtil, Graphics, IconFrm, MultiLangSupport, Utils;

constructor TProjectWindowsTab.CreateIn(Pages: TPageControl);
var
  I: Integer;
  function Place(C: TControl; const AName: String; X, Y, W, H: Integer): TControl;
  begin
    C.Parent := Self; C.Name := AName; C.SetBounds(X, Y, W, H); Result := C;
  end;
  // Named, because ScaleDialogForFont skips the controls without a name
  procedure Text(const AName, S: String; X, Y, W: Integer);
  var L: TLabel;
  begin
    L := TLabel.Create(Self); Place(L, AName, X, Y, W, 18); L.AutoSize := False; L.Caption := S;
  end;
  function Button(const AName: String; ID, X: Integer; Click: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self); Place(Result, AName, X, 34, 108, 25); Result.Caption := Lang[ID]; Result.OnClick := Click;
  end;
begin
  inherited Create(Pages.Owner);
  PageControl := Pages; Name := 'tabWindows'; Caption := Lang[80296];
  Picture := TImage.Create(Self); Place(Picture, 'imgWindowsIcon', 12, 12, 48, 48); Picture.Proportional := True; Picture.Stretch := True; Picture.Center := True;
  IconLabel := TLabel.Create(Self); Place(IconLabel, 'lblWindowsIcon', 76, 12, 436, 18); IconLabel.AutoSize := False; IconLabel.ShowAccelChar := False;
  Button('btnWindowsIcon', 80298, 76, @ChooseIcon); Button('btnIconLibrary', 80299, 192, @ChooseFromLibrary);
  RemoveButton := Button('btnRemoveIcon', ID_BTN_DELETE, 308, @RemoveIcon);
  Styles := TCheckBox.Create(Self); Place(Styles, 'chkWindowsStyles', 12, 72, 500, 22); Styles.Caption := Lang[ID_POPT_SUPPORTXP];
  Version := TCheckBox.Create(Self); Place(Version, 'chkWindowsVersion', 12, 98, 500, 22); Version.Caption := Lang[ID_POPT_INCLUDEVERSION]; Version.OnClick := @VersionClick;
  for I := 0 to 3 do begin
    Numbers[I] := TSpinEdit.Create(Self); Place(Numbers[I], 'spnVersion' + IntToStr(I), 32 + I * 90, 126, 78, 24);
    Numbers[I].MaxValue := 65535;
  end;
  for I := 0 to High(Texts) do begin
    Text('lblVersion' + IntToStr(I), Lang[80304 + I], 32, 162 + I * 29, 170);
    Texts[I] := TEdit.Create(Self); Place(Texts[I], 'edtVersion' + IntToStr(I), 206, 158 + I * 29, 306, 24); Texts[I].Text := '';
  end;
end;

procedure TProjectWindowsTab.ShowIcon(const FileName: String);
begin
  IconName := FileName;
  Picture.Picture.Clear;
  RemoveButton.Enabled := FileName <> '';
  IconLabel.Caption := Lang[80297] + ' ' + FileName;
  if FileName <> '' then
    try
      LoadIconFile(Picture.Picture.Icon, ExpandFileto(FileName, Folder));
    except
      on E: Exception do
        if FileExists(ExpandFileto(FileName, Folder)) then IconLabel.Caption := FileName + ': ' + E.Message
        else IconLabel.Caption := Format(Lang[80295], [FileName]);
    end;
end;

procedure TProjectWindowsTab.VersionClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to High(Numbers) do Numbers[I].Enabled := Version.Checked;
  for I := 0 to High(Texts) do Texts[I].Enabled := Version.Checked;
end;

procedure TProjectWindowsTab.ChooseIcon(Sender: TObject);
var
  Dialog: TOpenDialog;
begin
  Dialog := TOpenDialog.Create(Self);
  try
    Dialog.Filter := 'ICO (*.ico)|*.ico'; Dialog.InitialDir := Folder; Dialog.Options := Dialog.Options + [ofFileMustExist];
    if Dialog.Execute then ShowIcon(ExtractRelativePath(IncludeTrailingPathDelimiter(Folder), Dialog.FileName));
  finally Dialog.Free end;
end;

// A copy next to the project, so that it can be moved to another computer
procedure TProjectWindowsTab.ChooseFromLibrary(Sender: TObject);
var
  Library_: TIconForm;
  Target: String;
begin
  Library_ := TIconForm.Create(Self);
  try
    if (Library_.ShowModal <> mrOk) or (Library_.Selected = '') then Exit;
    Target := IncludeTrailingPathDelimiter(Folder) + ExtractFileName(Library_.Selected);
    if not FileExists(Target) and not CopyFile(Library_.Selected, Target) then begin
      MessageDlg(Format(Lang[ID_ERR_SAVEFILE], [Target]), mtError, [mbOK], 0); Exit;
    end;
    ShowIcon(ExtractFileName(Target));
  finally Library_.Free end;
end;

procedure TProjectWindowsTab.RemoveIcon(Sender: TObject);
begin
  ShowIcon('');
end;

procedure TProjectWindowsTab.Load(Options: TProjOptions; const ProjectFolder: String);
begin
  Folder := ProjectFolder;
  ShowIcon(Options.Icon);
  Styles.Checked := Options.SupportXPThemes; Version.Checked := Options.IncludeVersionInfo;
  with Options.VersionInfo do begin
    Numbers[0].Value := Major; Numbers[1].Value := Minor; Numbers[2].Value := Release; Numbers[3].Value := Build;
    Texts[0].Text := FileDescription; Texts[1].Text := ProductName; Texts[2].Text := CompanyName;
    Texts[3].Text := LegalCopyright; Texts[4].Text := ProductVersion;
  end;
  VersionClick(nil);
end;

procedure TProjectWindowsTab.Store(Options: TProjOptions);
begin
  Options.Icon := IconName;
  Options.SupportXPThemes := Styles.Checked; Options.IncludeVersionInfo := Version.Checked;
  with Options.VersionInfo do begin
    Major := Numbers[0].Value; Minor := Numbers[1].Value; Release := Numbers[2].Value; Build := Numbers[3].Value;
    FileDescription := Texts[0].Text; ProductName := Texts[1].Text; CompanyName := Texts[2].Text;
    LegalCopyright := Texts[3].Text; ProductVersion := Texts[4].Text;
  end;
end;

end.
