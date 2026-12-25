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

unit ProjectOptionsFrm;

interface

uses
  LCLIntf, LCLType, LMessages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, ExtDlgs,
  StdCtrls, ExtCtrls, Buttons, ComCtrls, main, Project, ProjectTypes, Spin, ValEdit,
  CompOptionsFrame, Grids, DataFrm, ProjectWindowsTab;

type
  TProjectOptionsFrm = class(TForm)
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    btnHelp: TBitBtn;
    dlgOpen: TOpenDialog;
    PageControl: TPageControl;
    tabGeneral: TTabSheet;
    tabFilesDir: TTabSheet;
    lblPrjName: TLabel;
    grpType: TGroupBox;
    lstType: TListBox;
    edProjectName: TEdit;
    btnDirUp: TSpeedButton;
    btnDirDown: TSpeedButton;
    SubTabs: TComboBox;
    DirectoryPanel: TPanel;
    lstDirList: TListBox;
    btnDirAdd: TButton;
    btnDirDelete: TButton;
    btnDirReplace: TButton;
    edDirEntry: TEdit;
    btnDirDelInval: TButton;
    tabOutputDir: TTabSheet;
    lblExeOutput: TLabel;
    lblObjOutput: TLabel;
    edExeOutput: TEdit;
    edObjOutput: TEdit;
    tabMakefile: TTabSheet;
    IncMakeLabel: TLabel;
    lbMakeIncludes: TListBox;
    btnMakUp: TSpeedButton;
    btnMakDown: TSpeedButton;
    edMakeInclude: TEdit;
    btnMakReplace: TButton;
    btnMakAdd: TButton;
    btnMakDelete: TButton;
    btnMakDelInval: TButton;
    dlgMakeInclude: TOpenDialog;
    InfoMakeBtn: TSpeedButton;
    edOverridenOutput: TEdit;
    tabFiles: TTabSheet;
    lvFiles: TTreeView;
    grpUnitOptions: TGroupBox;
    chkCompile: TCheckBox;
    chkCompileCpp: TCheckBox;
    tabCompiler: TTabSheet;
    chkOverrideBuildCmd: TCheckBox;
    txtOverrideBuildCmd: TMemo;
    lblFname: TLabel;
    lblPrjFname: TLabel;
    lblUnits: TLabel;
    lblPrjUnits: TLabel;
    lblPrjOutputFname: TLabel;
    lblPrjOutput: TLabel;
    chkLink: TCheckBox;
    lblPriority: TLabel;
    spnPriority: TSpinEdit;
    tabCompOpts: TTabSheet;
    CompOptionsFrame1: TCompOptionsFrame;
    cmbCompiler: TComboBox;
    lblCompilerSet: TLabel;
    lblAdditions: TLabel;
    lblCompiler: TLabel;
    edCompiler: TMemo;
    lblCppCompiler: TLabel;
    edCppCompiler: TMemo;
    lblLinker: TLabel;
    edLinker: TMemo;
    btnAddLib: TBitBtn;
    cbUseCustomMakefile: TCheckBox;
    edCustomMakefile: TEdit;
    dlgCustomMake: TOpenDialog;
    btnBrowse: TSpeedButton;
    btnExeOutDir: TSpeedButton;
    btnObjOutDir: TSpeedButton;
    btnCustomMakeBrowse: TSpeedButton;
    btnMakeBrowse: TSpeedButton;
    edLogOutput: TEdit;
    lblLogOutput: TLabel;
    btnLogOutputDir: TSpeedButton;
    chkLogOutput: TCheckBox;
    lblOverrideOutput: TLabel;
    OptionsTip: TLabel;
    OptionsLink: TLabel;
    chkDefCpp: TCheckBox;
    lblCompilerHint: TLabel;
    chkOverrideOutput: TCheckBox;
    procedure ListClick(Sender: TObject);
    procedure EditChange(SEnder: TObject);
    procedure ButtonClick(Sender: TObject);
    procedure UpDownClick(Sender: TObject);
    procedure BrowseClick(Sender: TObject);
    procedure SubTabsChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FitLayout(Sender: TObject);
    procedure BrowseExecutableOutDirClick(Sender: TObject);
    procedure BrowseLogDirClick(Sender: TObject);
    procedure btnMakeBrowseClick(Sender: TObject);
    procedure btnMakClick(Sender: TObject);
    procedure MakButtonClick(Sender: TObject);
    procedure edMakeIncludeChange(Sender: TObject);
    procedure lbMakeIncludesClick(Sender: TObject);
    procedure InfoMakeBtnClick(Sender: TObject);
    procedure btnHelpClick(Sender: TObject);
    procedure chkOverrideOutputClick(Sender: TObject);
    procedure chkCompileClick(Sender: TObject);
    procedure lvFilesChange(Sender: TObject; Node: TTreeNode);
    procedure cmbCompilerChange(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
    procedure btnAddLibClick(Sender: TObject);
    procedure txtOverrideBuildCmdChange(Sender: TObject);
    procedure spnPriorityChange(Sender: TObject);
    procedure btnCustomMakeBrowseClick(Sender: TObject);
    procedure cbUseCustomMakefileClick(Sender: TObject);
    procedure lbMakeIncludesDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure btnLogOutputDirClick(Sender: TObject);
    procedure chkLogOutputClick(Sender: TObject);
    procedure OptionsLinkClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    fCompilerSnapshots: array of TCompilerOptionsValues;
    fWindowsTab: TProjectWindowsTab;
    procedure UpdateDirButtons;
    procedure UpdateMakButtons;
    procedure LoadText;
    function DefaultBuildCommand(idx: integer): String;
    procedure SaveDirSettings;
  public
    fOldIndex: integer;
    fDirectoryIndex: Integer;
    fDirectoryLoaded: Boolean;
    fProjectCopy: TProject; // owned detached working copy
    destructor Destroy; override;
    procedure SetInterface(Source: TProject); // fProjectCopy -> UI
    procedure GetInterface(Destination: TProject); // UI -> fProjectCopy
  end;

implementation

uses DialogLayout, MacSupport,
  FileCtrl, devCFG, Utils, MultiLangSupport, Version, Math, devPlatform, MakeNames;

{$R *.lfm}

procedure TProjectOptionsFrm.UpdateDirButtons;
begin
  btnDirAdd.Enabled := edDirEntry.Text <> '';
  if lstDirList.ItemIndex >= 0 then begin
    btnDirDelete.Enabled := true;
    btnDirReplace.Enabled := btnDirAdd.Enabled;
    btnDirUp.Enabled := lstDirList.ItemIndex > 0;
    btnDirDown.Enabled := lstDirList.ItemIndex<(lstDirList.Items.Count - 1);
  end else begin
    btnDirDelete.Enabled := false;
    btnDirReplace.Enabled := false;
    btnDirUp.Enabled := false;
    btnDirDown.Enabled := false;
  end;
  btnDirDelInval.Enabled := lstDirList.Items.Count > 0;
end;

procedure TProjectOptionsFrm.UpdateMakButtons;
begin
  btnMakAdd.Enabled := edMakeInclude.Text <> '';
  if lbMakeIncludes.ItemIndex >= 0 then begin
    btnMakDelete.Enabled := true;
    btnMakReplace.Enabled := btnMakAdd.Enabled;
    btnMakUp.Enabled := lbMakeIncludes.ItemIndex > 0;
    btnMakDown.Enabled := lbMakeIncludes.ItemIndex<(lbMakeIncludes.Items.Count - 1);
  end else begin
    btnMakDelete.Enabled := false;
    btnMakReplace.Enabled := false;
    btnMakUp.Enabled := false;
    btnMakDown.Enabled := false;
  end;
  btnMakDelInval.Enabled := lbMakeIncludes.Items.Count > 0;
end;

procedure TProjectOptionsFrm.BrowseClick(Sender: TObject);
var
  NewItem: String;
begin
  NewItem := Trim(edDirEntry.Text);
  if (NewItem <> '') and SysUtils.DirectoryExists(NewItem) then
    newitem := edDirEntry.Text
  else
    newitem := fProjectCopy.Directory;

  case SubTabs.ItemIndex of
    0: begin // Lib tab
        if NewSelectDirectory('Library Directory', '', NewItem) then
          edDirEntry.Text := NewItem;
      end;
    1: begin // Include tab
        if NewSelectDirectory('Include Directory', '', NewItem) then
          edDirEntry.Text := NewItem;
      end;
    2: begin // Resource dir Tab
        if NewSelectDirectory('Resource Directory', '', NewItem) then
          edDirEntry.Text := NewItem;
      end;
  end;
  edDirEntry.SetFocus;
end;

procedure TProjectOptionsFrm.ButtonClick(Sender: TObject);
var
  idx: integer;
  item: String;
begin
  item := TrimRight(edDirEntry.Text);
  case TComponent(Sender).Tag of
    1: begin
        lstDirList.Items[lstDirList.ItemIndex] := item;
        case SubTabs.ItemIndex of
          0: fProjectCopy.Options.Libs[lstDirList.ItemIndex] := item;
          1: fProjectCopy.Options.Includes[lstDirList.ItemIndex] := item;
          2: fProjectCopy.Options.ResourceIncludes[lstDirList.ItemIndex] := item;
        end;
      end;
    2: begin
        lstDirList.Items.Add(item);
        case SubTabs.ItemIndex of
          0: fProjectCopy.Options.Libs.Add(item);
          1: fProjectCopy.Options.Includes.Add(item);
          2: fProjectCopy.Options.ResourceIncludes.Add(item);
        end;
      end;
    3: begin
        case SubTabs.ItemIndex of
          0: fProjectCopy.Options.Libs.Delete(lstDirList.ItemIndex);
          1: fProjectCopy.Options.Includes.Delete(lstDirList.ItemIndex);
          2: fProjectCopy.Options.ResourceIncludes.Delete(lstDirList.ItemIndex);
        end;
        lstDirList.DeleteSelected;
      end;
    4: begin
        if lstDirList.Items.Count > 0 then
          for idx := lstDirList.Items.Count - 1 downto 0 do
            if not SysUtils.DirectoryExists(lstDirList.Items[idx]) then begin
              case SubTabs.ItemIndex of
                0: fProjectCopy.Options.Libs.Delete(idx);
                1: fProjectCopy.Options.Includes.Delete(idx);
                2: fProjectCopy.Options.ResourceIncludes.Delete(idx);
              end;
              lstDirList.Items.Delete(idx);
            end;
      end;
  end;
  edDirEntry.Clear;
  UpdateDirButtons;
end;

procedure TProjectOptionsFrm.EditChange(Sender: TObject);
begin
  UpdateDirButtons;
end;

procedure TProjectOptionsFrm.ListClick(Sender: TObject);
begin
  UpdateDirButtons;
  if lstDirList.Itemindex <> -1 then
    edDirEntry.Text := lstDirList.Items[lstDirList.Itemindex];
end;

procedure TProjectOptionsFrm.UpDownClick(Sender: TObject);
var
  idx: integer;
begin
  idx := lstDirList.ItemIndex;
  if Sender = btnDirUp then begin
    lstDirList.Items.Exchange(lstDirList.ItemIndex, lstDirList.ItemIndex - 1);
    lstDirList.ItemIndex := idx - 1;
  end else if Sender = btnDirDown then begin
    lstDirList.Items.Exchange(lstDirList.ItemIndex, lstDirList.ItemIndex + 1);
    lstDirList.ItemIndex := idx + 1;
  end;
  UpdateDirButtons;
end;

destructor TProjectOptionsFrm.Destroy;
var I: Integer;
begin
  inherited Destroy;
  for I := 0 to High(fCompilerSnapshots) do
    if I < devCompilerSets.Count then devCompilerSets[I].INIOptions := fCompilerSnapshots[I];
  fProjectCopy.Free;
end;

procedure TProjectOptionsFrm.GetInterface(Destination: TProject);
var
  I: integer;
begin
  SaveDirSettings;
  Destination.Options.Assign(fProjectCopy.Options);
  for I := 0 to fProjectCopy.Units.Count-1 do begin
    Destination.Units[I].Compile := fProjectCopy.Units[I].Compile;
    Destination.Units[I].CompileCpp := fProjectCopy.Units[I].CompileCpp;
    Destination.Units[I].Link := fProjectCopy.Units[I].Link;
    Destination.Units[I].Priority := fProjectCopy.Units[I].Priority;
    Destination.Units[I].OverrideBuildCmd := fProjectCopy.Units[I].OverrideBuildCmd;
    Destination.Units[I].BuildCmd := fProjectCopy.Units[I].BuildCmd;
  end;
  with Destination.Options do begin

    // General tab
    useGPP := chkDefCpp.Checked;
    typ := lstType.ItemIndex;

    // Files tab

    // Compiler tab
    if (cmbCompiler.ItemIndex < devCompilerSets.Count) and (cmbCompiler.ItemIndex >= 0) then
      CompilerOptions := Copy(devCompilerSets[cmbCompiler.ItemIndex].INIOptions);
    CompilerSet := cmbCompiler.ItemIndex;

    // Options tab
    CompilerCmd := '';
    for I := 0 to edCompiler.Lines.Count - 1 do
      CompilerCmd := CompilerCmd + edCompiler.Lines[I] + '_@@_';

    CppCompilerCmd := '';
    for I := 0 to edCppCompiler.Lines.Count - 1 do
      CppCompilerCmd := CppCompilerCmd + edCppCompiler.Lines[I] + '_@@_';

    LinkerCmd := '';
    for I := 0 to edLinker.Lines.Count - 1 do
      LinkerCmd := LinkerCmd + edLinker.Lines[I] + '_@@_';

    // Directories tab
    SaveDirSettings;

    // Build tab
    ExeOutput := edExeOutput.Text;
    ObjectOutput := edObjOutput.Text;
    LogOutput := edLogOutput.Text;
    LogOutputEnabled := chkLogOutput.Checked;
    OverrideOutput := chkOverrideOutput.Checked;
    OverridenOutput := edOverridenOutput.Text;

    // Makefile tab
    if cbUseCustomMakefile.Checked and FileExists(edCustomMakefile.Text) then
      UseCustomMakefile := true
    else
      UseCustomMakefile := false;
    CustomMakefile := edCustomMakefile.Text;
    MakeIncludes.Clear;
    MakeIncludes.AddStrings(lbMakeIncludes.Items);

    // Windows tab
    fWindowsTab.Store(Destination.Options);
  end;
end;

procedure TProjectOptionsFrm.SetInterface(Source: TProject);
var
  I, cntSrc, cntHdr, cntRes, cntOther: integer;
begin
  fDirectoryLoaded := False;
  FreeAndNil(fProjectCopy);
  fProjectCopy := Source.OptionsCopy;
  SetLength(fCompilerSnapshots, devCompilerSets.Count);
  for I := 0 to devCompilerSets.Count-1 do
    fCompilerSnapshots[I] := Copy(devCompilerSets[I].INIOptions);

  with fProjectCopy.Options do begin

    // General Tab
    lstType.ItemIndex := typ;
    edProjectName.Text := fProjectCopy.Name;
    lblPrjFname.Caption := fProjectCopy.FileName;
    lblPrjOutputFname.Caption := fProjectCopy.Executable;
    chkDefCpp.Checked := useGPP;

    cntSrc := 0;
    cntHdr := 0;
    cntRes := 0;
    cntOther := 0;
    for I := 0 to fProjectCopy.Units.Count - 1 do
      case GetFileTyp(fProjectCopy.Units[I].FileName) of
        utcSrc, utcppSrc: Inc(cntSrc);
        utcHead, utcppHead: Inc(cntHdr);
        utResSrc: Inc(cntRes);
      else
        Inc(cntOther);
      end;
    lblPrjUnits.Caption := Format(Lang[ID_POPT_UNITSFORMAT], [fProjectCopy.Units.Count, cntSrc, cntHdr, cntRes,
      cntOther]);

    // Files tab

    // Compiler tab
    for I := 0 to devCompilerSets.Count - 1 do
      cmbCompiler.Items.Add(devCompilerSets[i].Name);
    cmbCompiler.ItemIndex := CompilerSet;
    CompOptionsFrame1.Enabled := (devCompilerSets.Count > 0);
    fOldIndex := CompilerSet;
    if (CompilerSet < devCompilerSets.Count) and (CompilerSet >= 0) then begin
      devCompilerSets[CompilerSet].INIOptions := fProjectCopy.Options.CompilerOptions;
      CompOptionsFrame1.fCurrentIndex := cmbCompiler.ItemIndex;
      CompOptionsFrame1.FillOptions;
    end;

    // Options tab
    edCompiler.Lines.Text := StringReplace(CompilerCmd, '_@@_', #13#10, [rfReplaceAll]);
    edCppCompiler.Lines.Text := StringReplace(CppCompilerCmd, '_@@_', #13#10, [rfReplaceAll]);
    edLinker.Lines.Text := StringReplace(LinkerCmd, '_@@_', #13#10, [rfReplaceAll]);

    // Directories tab
    SubTabsChange(Self);

    // Build tab
    edExeOutput.Text := ExeOutput;
    edObjOutput.Text := ObjectOutput;
    edLogOutput.Text := LogOutput;
    chkLogOutput.Checked := LogOutputEnabled;
    chkOverrideOutput.Checked := OverrideOutput;
    if not chkLogOutput.Checked then
      edLogOutput.Enabled := false;
    if OverrideOutput and (OverridenOutput <> '') then
      edOverridenOutput.Text := ExtractFilename(OverridenOutput)
    else
      edOverridenOutput.Text := ExtractFilename(fProjectCopy.Executable);
    edOverridenOutput.Enabled := OverrideOutput;

    // Makefile tab
    UpdateMakButtons;
    cbUseCustomMakefile.Checked := fProjectCopy.Options.UseCustomMakefile;
    edCustomMakefile.Text := fProjectCopy.Options.CustomMakefile;
    cbUseCustomMakefileClick(nil);
    lbMakeIncludes.Items.AddStrings(MakeIncludes);

    // Windows tab
    fWindowsTab.Load(fProjectCopy.Options, fProjectCopy.Directory);
  end;
end;

procedure TProjectOptionsFrm.SaveDirSettings;
var
  sl: TStrings;
begin
  sl := nil;
  case fDirectoryIndex of
    0: sl := fProjectCopy.Options.Libs;
    1: sl := fProjectCopy.Options.Includes;
    2: sl := fProjectCopy.Options.ResourceIncludes;
  end;
  if assigned(sl) then begin
    sl.Clear;
    sl.AddStrings(lstDirList.Items);
  end;
end;

procedure TProjectOptionsFrm.SubTabsChange(Sender: TObject);
begin
  if not Assigned(fProjectCopy) or (SubTabs.ItemIndex < 0) then Exit;
  if fDirectoryLoaded then SaveDirSettings;
  fDirectoryIndex := SubTabs.ItemIndex;
  fDirectoryLoaded := True;
  case SubTabs.ItemIndex of
    0: lstDirList.Items := fProjectCopy.Options.Libs;
    1: lstDirList.Items := fProjectCopy.Options.Includes;
    2: lstDirList.Items := fProjectCopy.Options.ResourceIncludes;
  end;
  UpdateDirButtons;
end;

procedure TProjectOptionsFrm.FitLayout(Sender: TObject);
begin
  chkDefCpp.AutoSize := False;
  chkDefCpp.Width := grpType.ClientWidth - chkDefCpp.Left - 8;
  chkDefCpp.Height := 32;
  OptionsLink.Top := tabCompiler.ClientHeight - OptionsLink.Height - 4;
  OptionsTip.Top := OptionsLink.Top - OptionsTip.Height - 4;
  CompOptionsFrame1.Height := OptionsTip.Top - CompOptionsFrame1.Top - 8;
  LayoutDirectoryEditor(Self, DirectoryPanel, SubTabs, lstDirList, edDirEntry, btnBrowse,
    btnDirUp, btnDirDown, [btnDirReplace, btnDirAdd, btnDirDelete, btnDirDelInval]);
  btnMakReplace.Top := tabMakefile.ClientHeight - btnMakReplace.Height - 8;
  btnMakAdd.Top := btnMakReplace.Top;
  btnMakDelete.Top := btnMakReplace.Top;
  btnMakDelInval.Top := btnMakReplace.Top;
  edMakeInclude.Top := btnMakReplace.Top - edMakeInclude.Height - 8;
  btnMakeBrowse.Top := edMakeInclude.Top;
  lbMakeIncludes.Height := edMakeInclude.Top - lbMakeIncludes.Top - 8;
  chkCompile.Top := Max(chkCompile.Top, spnPriority.Top + spnPriority.Height + 8);
  chkLink.Top := chkCompile.Top + chkCompile.Height + 8;
  chkCompileCpp.Top := chkLink.Top + chkLink.Height + 8;
  chkOverrideBuildCmd.Top := chkCompileCpp.Top + chkCompileCpp.Height + 8;
  txtOverrideBuildCmd.Top := chkOverrideBuildCmd.Top + chkOverrideBuildCmd.Height + 8;
  txtOverrideBuildCmd.Height := Max(16, grpUnitOptions.ClientHeight - txtOverrideBuildCmd.Top - 8);
  FitMacCheckBoxes(tabFiles);
end;

procedure TProjectOptionsFrm.FormCreate(Sender: TObject);
begin
  fWindowsTab := TProjectWindowsTab.CreateIn(PageControl);
  LoadText;

  PageControl.OnChange := FitLayout;

  // Set default compiler set selection
  fOldIndex := -1;

  // Create file tree
  lvFiles.Images := MainForm.ProjectView.Images;
  lvFiles.Items.Assign(MainForm.ProjectView.Items);
  lvFiles.Items[0].Expand(False);
end;

procedure TProjectOptionsFrm.LoadText;
begin
  // Set interface font
  Font.Name := devData.InterfaceFont;
  Font.Size := devData.InterfaceFontSize;

  Caption := Lang[ID_POPT];

  // Tab captions
  tabGeneral.Caption := Lang[ID_POPT_GENTAB];
  tabFiles.Caption := Lang[ID_POPT_FILESTAB];
  tabCompiler.Caption := Lang[ID_SHEET_COMP];
  tabCompOpts.Caption := Lang[ID_PARAM_CAPTION];
  tabFilesDir.Caption := Lang[ID_POPT_DIRTAB];
  tabOutputDir.Caption := Lang[ID_POPT_OUTTAB];
  tabMakefile.Caption := Lang[ID_POPT_MAKTAB];

  // General tab
  lblPrjName.Caption := Lang[ID_POPT_PRJNAME];
  lblFname.Caption := Lang[ID_PROPS_FILENAME];
  lblPrjOutput.Caption := Lang[ID_POPT_OUTPUTFILENAME];
  lblUnits.Caption := Lang[ID_POPT_FILES];
  grpType.Caption := Lang[ID_POPT_GRP_TYPE];
  chkDefCpp.Caption := Lang[ID_POPT_DEFCPP];
  dlgOpen.Title := Lang[ID_POPT_OPENOBJ];

  // Populate project type list
  lstType.Clear;
  lstType.Items.Add(Lang[ID_POPT_TYPE1]);
  lstType.Items.Add(Lang[ID_POPT_TYPE2]);
  lstType.Items.Add(Lang[ID_POPT_TYPE3]);
  lstType.Items.Add(Lang[ID_POPT_TYPE4]);

  // Files tab
  grpUnitOptions.Caption := Lang[ID_POPT_UNITOPTS];
  lblPriority.Caption := Lang[ID_POPT_BUILDPRIORITY];
  chkCompile.Caption := Lang[ID_POPT_COMPUNIT];
  chkCompileCpp.Caption := Lang[ID_POPT_UNITUSEGPP];
  chkOverrideBuildCmd.Caption := Lang[ID_POPT_OVERRIDEBUILDCMD];
  chkLink.Caption := Lang[ID_POPT_LINKUNIT];

  // Compiler tab
  lblCompilerSet.Caption := Lang[ID_POPT_COMP];
  lblCompilerHint.Caption := Lang[iD_POPT_COMPCUSTOMHINT];
  OptionsTip.Caption := Lang[ID_COPT_COMPILERTIP];

  // Options tab
  lblAdditions.Caption := Lang[ID_POPT_ADDITIONAL];
  lblCompiler.Caption := Lang[ID_POPT_CCOMP];
  lblCppCompiler.Caption := Lang[ID_POPT_CPPCOMP];
  lblLinker.Caption := Lang[ID_POPT_LINKER];
  btnAddLib.Caption := Lang[ID_BTN_ADD];
  btnAddLib.Hint := Lang[ID_POPT_ADDLIBRARY];
  btnAddLib.ShowHint := True;

  // Directories tab
  SubTabs.Items.Clear;
  SubTabs.Items.Append(Lang[ID_POPT_LIBDIRS]);
  SubTabs.Items.Append(Lang[ID_POPT_INCDIRS]);
  SubTabs.Items.Append(Lang[ID_POPT_RESDIRS]);
  SubTabs.ItemIndex := 0;
  btnDirReplace.Caption := Lang[ID_BTN_REPLACE];
  btnDirAdd.Caption := Lang[ID_BTN_ADD];
  btnDirDelete.Caption := Lang[ID_BTN_DELETE];
  btnDirDelInval.Caption := Lang[ID_BTN_DELINVAL];

  // Output tab
  lblExeOutput.Caption := Lang[ID_POPT_EXEOUT];
  lblObjOutput.Caption := Lang[ID_POPT_OBJOUT];
  lblLogOutput.Caption := Lang[ID_POPT_LOGAUTOSAVE];
  lblOverrideOutput.Caption := Lang[ID_POPT_OVERRIDEOUT];

  // Makefile tab
  cbUseCustomMakefile.Caption := Lang[ID_POPT_USECUSTOMMAKEFILE];
  InfoMakeBtn.Caption := Lang[ID_POPT_INFOCUSTOMMAKEFILE];
  IncMakeLabel.Caption := Lang[ID_POPT_INCFILEMAKEFILE];
  btnMakReplace.Caption := Lang[ID_BTN_REPLACE];
  btnMakAdd.Caption := Lang[ID_BTN_ADD];
  btnMakDelete.Caption := Lang[ID_BTN_DELETE];
  btnMakDelInval.Caption := Lang[ID_BTN_DELINVAL];

  // Misc. buttons
  btnOk.Caption := Lang[ID_BTN_OK];
  btnCancel.Caption := Lang[ID_BTN_CANCEL];
  btnHelp.Caption := Lang[ID_BTN_HELP];
  ScaleDialogForFont(Self);
end;

procedure TProjectOptionsFrm.BrowseExecutableOutDirClick(Sender: TObject);
var
  Dir: String;
begin
  if fProjectCopy.Options.ExeOutput <> '' then
    Dir := ExpandFileto(fProjectCopy.Options.ExeOutput, fProjectCopy.Directory)
  else
    Dir := fProjectCopy.Directory;
  if NewSelectDirectory('Select Directory', '', Dir) then
    edExeOutput.Text := ExtractRelativePath(fProjectCopy.Directory, Dir);
end;

procedure TProjectOptionsFrm.BrowseLogDirClick(Sender: TObject);
var
  Dir: String;
begin
  if fProjectCopy.Options.ObjectOutput <> '' then
    Dir := ExpandFileto(fProjectCopy.Options.ObjectOutput, fProjectCopy.Directory)
  else
    Dir := fProjectCopy.Directory;
  if NewSelectDirectory('Select Directory', '', Dir) then
    edObjOutput.Text := ExtractRelativePath(fProjectCopy.Directory, Dir);
end;

procedure TProjectOptionsFrm.btnLogOutputDirClick(Sender: TObject);
var
  Dir: String;
begin
  if fProjectCopy.Options.LogOutput <> '' then
    Dir := ExpandFileto(fProjectCopy.Options.LogOutput, fProjectCopy.Directory)
  else
    Dir := fProjectCopy.Directory;
  if NewSelectDirectory('Select Directory', '', Dir) then
    edLogOutput.Text := ExtractRelativePath(fProjectCopy.Directory, Dir);
end;

procedure TProjectOptionsFrm.btnMakeBrowseClick(Sender: TObject);
begin
  if dlgMakeInclude.Execute then
    edMakeInclude.Text := ExtractRelativePath(fProjectCopy.FileName, dlgMakeInclude.FileName);
  edMakeInclude.SetFocus;
end;

procedure TProjectOptionsFrm.btnMakClick(Sender: TObject);
var
  i: Integer;
begin
  i := lbMakeIncludes.ItemIndex;
  if i < 0 then
    exit;
  if Sender = btnMakUp then begin
    lbMakeIncludes.Items.Exchange(lbMakeIncludes.ItemIndex, lbMakeIncludes.ItemIndex - 1);
    lbMakeIncludes.ItemIndex := i - 1;
  end else if Sender = btnMakDown then begin
    lbMakeIncludes.Items.Exchange(lbMakeIncludes.ItemIndex, lbMakeIncludes.ItemIndex + 1);
    lbMakeIncludes.ItemIndex := i + 1;
  end;

  UpdateMakButtons;
end;

procedure TProjectOptionsFrm.MakButtonClick(Sender: TObject);
var
  i: Integer;
begin
  case (Sender as TComponent).Tag of
    1: begin
        lbMakeIncludes.Items[lbMakeIncludes.ItemIndex] := (edMakeInclude.Text);
      end;
    2: begin
        lbMakeIncludes.Items.Add(edMakeInclude.Text);
      end;
    3: begin
        lbMakeIncludes.DeleteSelected;
      end;
    4: begin
        i := 0;
        while i < lbMakeIncludes.Items.Count do begin
          if not FileExists(lbMakeIncludes.Items[i]) then begin
            lbMakeIncludes.Items.Delete(i);
            i := -1;
          end;
          i := i + 1;
        end;
      end;
  end;
  edMakeInclude.Clear;
  UpdateMakButtons;
end;

procedure TProjectOptionsFrm.edMakeIncludeChange(Sender: TObject);
begin
  UpdateMakButtons;
end;

procedure TProjectOptionsFrm.lbMakeIncludesClick(Sender: TObject);
begin
  UpdateMakButtons;
  edMakeInclude.Text := lbMakeIncludes.Items[lbMakeIncludes.Itemindex];
end;

procedure TProjectOptionsFrm.InfoMakeBtnClick(Sender: TObject);
begin
  Application.MessageBox(
    'Dev-C++''s Makefile has two important targets:' + #13#10 +
    '- all (which builds the executable)' + #13#10 +
    '- clean (which cleans up object files)' + #13#10 + #13#10 +
    '''all'' depends on 2 targets: all-before and all-after. All-before' + #13#10 +
    'gets called before the compilation process, and all-after gets' + #13#10 +
    'called after the compilation process.' + #13#10 +
    '''clean'' depends on the target clean-custom, which gets called' + #13#10 +
    'before the cleaning process.' + #13#10 + #13#10 +
    'You can change the Makefile''s behavior by defining the targets' + #13#10 +
    'that ''all'' and ''clean'' depend on.',
    'Information', MB_ICONINFORMATION);
end;

procedure TProjectOptionsFrm.btnHelpClick(Sender: TObject);
begin
  OpenManual;
end;

procedure TProjectOptionsFrm.chkOverrideOutputClick(Sender: TObject);
begin
  edOverridenOutput.Enabled := chkOverrideOutput.Checked;
end;

procedure TProjectOptionsFrm.lvFilesChange(Sender: TObject; Node: TTreeNode);
var
  idx: integer;
  filetype: TExUnitType;
begin
  if not Assigned(Node) then begin
    chkCompile.Enabled := False;
    chkCompileCpp.Enabled := False;
    chkLink.Enabled := False;
    chkOverrideBuildCmd.Enabled := False;
    txtOverrideBuildCmd.Enabled := False;
    spnPriority.Enabled := False;
    Exit;
  end;

  // disable events
  chkCompile.OnClick := nil;
  chkCompileCpp.OnClick := nil;
  chkLink.OnClick := nil;
  chkOverrideBuildCmd.OnClick := nil;
  txtOverrideBuildCmd.OnChange := nil;
  spnPriority.OnChange := nil;

  idx := PtrInt(Node.Data);
  if (Node.Level > 0) and (idx <> -1) then begin // unit

    // Check once instead of a lot of times...
    filetype := GetFileTyp(fProjectCopy.Units[idx].FileName);

    if fProjectCopy.Units[idx].OverrideBuildCmd then
      txtOverrideBuildCmd.Text := StringReplace(fProjectCopy.Units[idx].BuildCmd, '<CRTAB>', #13#10, [rfReplaceAll])
    else
      txtOverrideBuildCmd.Text := DefaultBuildCommand(idx);
    chkOverrideBuildCmd.Checked := fProjectCopy.Units[idx].OverrideBuildCmd;

    chkCompile.Enabled := not (filetype in [utcHead, utcppHead]);
    chkCompile.Checked := fProjectCopy.Units[idx].Compile;
    chkCompileCpp.Enabled := chkCompile.Checked and (filetype in [utcSrc, utcppSrc]);
    chkCompileCpp.Checked := fProjectCopy.Units[idx].CompileCpp;
    chkLink.Enabled := chkCompile.Enabled and (filetype <> utResSrc);
    chkLink.Checked := fProjectCopy.Units[idx].Link;
    spnPriority.Enabled := chkCompile.Checked and chkCompile.Enabled;
    spnPriority.Value := fProjectCopy.Units[idx].Priority;
    chkOverrideBuildCmd.Enabled := chkCompile.Checked and (lvFiles.SelectionCount = 1) and not (filetype in [utcHead,
      utcppHead, utResSrc]);
    txtOverrideBuildCmd.Enabled := chkOverrideBuildCmd.Enabled and chkOverrideBuildCmd.Checked;
  end else begin // project parent node
    chkCompile.Enabled := False;
    chkCompileCpp.Enabled := False;
    chkLink.Enabled := False;
    chkOverrideBuildCmd.Enabled := False;
    txtOverrideBuildCmd.Enabled := False;
    spnPriority.Enabled := False;
  end;

  // enable events
  chkCompile.OnClick := chkCompileClick;
  chkCompileCpp.OnClick := chkCompileClick;
  chkLink.OnClick := chkCompileClick;
  chkOverrideBuildCmd.OnClick := chkCompileClick;
  txtOverrideBuildCmd.OnChange := txtOverrideBuildCmdChange;
  spnPriority.OnChange := spnPriorityChange;
end;

procedure TProjectOptionsFrm.chkCompileClick(Sender: TObject);
  procedure DoNode(Node: TTreeNode);
  var
    I: integer;
    idx: integer;
  begin
    for I := 0 to Node.Count - 1 do begin
      idx := PtrInt(Node[I].Data);
      if idx <> -1 then begin // unit
        fProjectCopy.Units[idx].Compile := chkCompile.Checked;
        fProjectCopy.Units[idx].CompileCpp := chkCompileCpp.Checked;
      end else if Node[I].HasChildren then
        DoNode(Node[I]);
    end;
  end;
var
  I: integer;
  idx: integer;
begin
  for I := 0 to lvFiles.SelectionCount - 1 do begin
    idx := PtrInt(lvFiles.Selections[I].Data);
    if idx <> -1 then begin // unit
      fProjectCopy.Units[idx].Compile := chkCompile.Checked;
      fProjectCopy.Units[idx].CompileCpp := chkCompileCpp.Checked;
      fProjectCopy.Units[idx].Link := chkLink.Checked;
      if lvFiles.SelectionCount = 1 then begin
        fProjectCopy.Units[idx].OverrideBuildCmd := chkOverrideBuildCmd.Checked;

        txtOverrideBuildCmd.OnChange := nil;
        txtOverrideBuildCmd.Text := StringReplace(txtOverrideBuildCmd.Text, '<CRTAB>', #13#10, [rfReplaceAll]);

        spnPriority.Enabled := chkCompile.Checked;
        chkOverrideBuildCmd.Enabled := chkCompile.Checked and (GetFileTyp(fProjectCopy.Units[idx].FileName) <>
          utResSrc);
        if chkCompile.Checked and (GetFileTyp(fProjectCopy.Units[idx].FileName) = utOther) then begin
          // non-standard source files, *must* override the build command
          chkCompileCpp.Enabled := False;
          txtOverrideBuildCmd.Enabled := True;
          chkOverrideBuildCmd.Checked := True;
          if txtOverrideBuildCmd.Text = '' then
            txtOverrideBuildCmd.Text := '<override this command>';
        end else begin
          chkCompileCpp.Enabled := chkCompile.Checked and (GetFileTyp(fProjectCopy.Units[idx].FileName) <> utResSrc);
          if chkCompileCpp.Checked then begin
            txtOverrideBuildCmd.Text := StringReplace(txtOverrideBuildCmd.Text, '$(CC)', '$(CPP)', [rfReplaceAll]);
            txtOverrideBuildCmd.Text := StringReplace(txtOverrideBuildCmd.Text, '$(CFLAGS)', '$(CXXFLAGS)',
              [rfReplaceAll]);
          end else begin
            txtOverrideBuildCmd.Text := StringReplace(txtOverrideBuildCmd.Text, '$(CPP)', '$(CC)', [rfReplaceAll]);
            txtOverrideBuildCmd.Text := StringReplace(txtOverrideBuildCmd.Text, '$(CXXFLAGS)', '$(CFLAGS)',
              [rfReplaceAll]);
          end;
          txtOverrideBuildCmd.Enabled := chkOverrideBuildCmd.Enabled and chkOverrideBuildCmd.Checked;
        end;
        fProjectCopy.Units[idx].BuildCmd := txtOverrideBuildCmd.Text;
        txtOverrideBuildCmd.OnChange := txtOverrideBuildCmdChange;
      end;
    end else if lvFiles.Selections[I].HasChildren then
      DoNode(lvFiles.Selections[I]);
  end;
end;

procedure TProjectOptionsFrm.cmbCompilerChange(Sender: TObject);
begin
  if fOldIndex = cmbCompiler.ItemIndex then
    Exit;

  // If true, continue, otherwise, revert selection change
  if (fOldIndex <> -1) and (MessageDlg(Lang[ID_POPT_DISCARDCUSTOM], mtConfirmation, [mbYes, mbNo], 0) = mrNo) then begin
    cmbCompiler.ItemIndex := fOldIndex;
    Exit;
  end;

  // Discard changes made to the old set...
  if fOldIndex <> -1 then
    devCompilerSets.LoadSet(fOldIndex);

  // And update UI
  CompOptionsFrame1.fCurrentIndex := cmbCompiler.ItemIndex;
  CompOptionsFrame1.FillOptions;

  fOldIndex := cmbCompiler.ItemIndex;
end;

procedure TProjectOptionsFrm.btnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TProjectOptionsFrm.btnOkClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TProjectOptionsFrm.btnAddLibClick(Sender: TObject);
var
  s: String;
  i: integer;
begin
  with TOpenDialog.Create(Self) do try
    Filter := BuildFilter([FLT_LIBRARIES]);
    Options := Options + [ofAllowMultiSelect];

    // Start in the lib folder
    if Assigned(devCompilerSets.CompilationSet) and (devCompilerSets.CompilationSet.LibDir.Count > 0) then
      InitialDir := devCompilerSets.CompilationSet.LibDir[0];

    if Execute then begin
      for i := 0 to Files.Count - 1 do begin
        S := ExtractRelativePath(fProjectCopy.Directory, Files[i]);
        S := GenMakePath1(S);
        edLinker.Lines.Add(S);
      end;
    end;
  finally
    Free;
  end;
end;

function TProjectOptionsFrm.DefaultBuildCommand(idx: integer): String;
var
  tfile, ofile: String;
begin
  Result := '';
  if not (GetFileTyp(fProjectCopy.Units[idx].FileName) in [utcSrc, utcppSrc]) then
    Exit;

  tfile := MakeSourceName(fProjectCopy.FileName, fProjectCopy.Units[idx].FileName);
  if fProjectCopy.Options.WindowsGame.Enabled then
    ofile := MakeObjectName(fProjectCopy.FileName, fProjectCopy.Units[idx].FileName, fProjectCopy.Options.ObjectOutput, '.win.o')
  else
    ofile := MakeObjectName(fProjectCopy.FileName, fProjectCopy.Units[idx].FileName, fProjectCopy.Options.ObjectOutput, OBJ_EXT);
  if fProjectCopy.Units[idx].CompileCpp then
    Result := '$(CPP) -c ' + MakeShellArg(tfile) + ' -o ' + MakeShellArg(ofile) + ' $(CXXFLAGS)'
  else
    Result := '$(CC) -c ' + MakeShellArg(tfile) + ' -o ' + MakeShellArg(ofile) + ' $(CFLAGS)';
end;

procedure TProjectOptionsFrm.txtOverrideBuildCmdChange(Sender: TObject);
var
  idx: integer;
begin
  if not Assigned(lvFiles.Selected) or not txtOverrideBuildCmd.Enabled then
    Exit;
  idx := PtrInt(lvFiles.Selected.Data);
  if (lvFiles.Selected.Level > 0) and (idx <> -1) then // unit
    fProjectCopy.Units[idx].BuildCmd := StringReplace(txtOverrideBuildCmd.Text, #13#10, '<CRTAB>', [rfReplaceAll]);
end;

procedure TProjectOptionsFrm.spnPriorityChange(Sender: TObject);
var
  I, idx: integer;
begin
  if not Assigned(lvFiles.Selected) or not spnPriority.Enabled then
    Exit;
  for I := 0 to lvFiles.SelectionCount - 1 do begin
    idx := PtrInt(lvFiles.Selections[I].Data);
    if (lvFiles.Selections[I].Level > 0) and (idx <> -1) then // unit
      fProjectCopy.Units[idx].Priority := spnPriority.Value;
  end;
end;

procedure TProjectOptionsFrm.btnCustomMakeBrowseClick(Sender: TObject);
begin
  if dlgCustomMake.Execute then
    edCustomMakefile.Text := ExtractRelativePath(fProjectCopy.FileName, dlgCustomMake.FileName);
  edCustomMakefile.SetFocus;
end;

procedure TProjectOptionsFrm.cbUseCustomMakefileClick(Sender: TObject);
  procedure ColorDisabled(W: TWinControl);
  begin
    if not W.Enabled then
      W.Brush.Color := clBtnFace
    else
      W.Brush.Color := clWindow;
    W.Repaint;
  end;
begin
  edCustomMakefile.Enabled := cbUseCustomMakefile.Checked;
  btnCustomMakeBrowse.Enabled := cbUseCustomMakefile.Checked;
  InfoMakeBtn.Enabled := not cbUseCustomMakefile.Checked;
  lbMakeIncludes.Enabled := not cbUseCustomMakefile.Checked;
  edMakeInclude.Enabled := not cbUseCustomMakefile.Checked;
  btnMakUp.Enabled := not cbUseCustomMakefile.Checked;
  btnMakDown.Enabled := not cbUseCustomMakefile.Checked;
  btnMakeBrowse.Enabled := not cbUseCustomMakefile.Checked;
  btnMakReplace.Enabled := not cbUseCustomMakefile.Checked;
  btnMakAdd.Enabled := not cbUseCustomMakefile.Checked;
  btnMakDelete.Enabled := not cbUseCustomMakefile.Checked;
  btnMakDelInval.Enabled := not cbUseCustomMakefile.Checked;

  // I want the disabled controls to be *shown* as disabled...
  ColorDisabled(edCustomMakefile);
  ColorDisabled(edMakeInclude);
  ColorDisabled(lbMakeIncludes);

  UpdateMakButtons;
end;

procedure TProjectOptionsFrm.lbMakeIncludesDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State:
  TOwnerDrawState);
begin
  btnMakUp.Enabled := lbMakeIncludes.Items.Count > 0;
  btnMakDown.Enabled := lbMakeIncludes.Items.Count > 0;
end;

procedure TProjectOptionsFrm.chkLogOutputClick(Sender: TObject);
begin
  edLogOutput.Enabled := chkLogOutput.Checked;
end;

procedure TProjectOptionsFrm.OptionsLinkClick(Sender: TObject);
begin
  OpenDocument(TLabel(Sender).Caption);
end;

procedure TProjectOptionsFrm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // Correct memory leak in VCL
  CompOptionsFrame1.vle.Strings.Clear;

  Action := caHide; // The modal caller owns and frees the working copy.
end;

end.

