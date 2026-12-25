program integrationtest;
{$mode delphi}
uses cthreads, SafetyInterfaces, GuiAudit, DialogLayout, FindFrm, Debugger, CPUFrm, CodeCompletion, Forms, Classes, SysUtils, BaseUnix, Dialogs, ComCtrls, ActnList,
 InterfaceBase, LCLType, Controls, main, Editor, Project, Templates, devCFG, FileTransactions,
 MultiLangSupport, Version, Compiler, devExec, ProjectOptionsFrm, ProjectTypes, WindowsGameFrm, Types, WindowsGameCore, devPlatform, Process, LCLIntf, FileUtil, WindowsSetupFrm, ExtCtrls, StdCtrls, IniFiles, AboutFrm, UpdateCheckFrm, Graphics, Math, SynGutterLineNumber, SynEditCompat, DataFrm, EditorOptFrm, NewProjectFrm, NewTemplateFrm, IncrementalFrm, ClangFormatterOptionsFrm, RemoveUnitFrm, IconFrm, PdfPrint, ToolRunner, EnviroFrm, PenguinTheme, PenguinPalette, Utils, LCLStrConsts, devMonitorTypes, ProgramTarget, ProgramTargetFrm, ProgramExportFrm, CheckLst, EditorPrint, StrUtils, Spin, Sockets, devFileMonitor, MacSupport, ProfileAnalysisFrm, PageTabs;
{$R ../../penguin-cpp.res}
type TProbeCompiler=class(TCompiler)
 procedure BeginCommand(const Command:String);
end;
TSetupReplacementThread=class(TThread)
 protected procedure Execute; override;
end;
TRunner=class
 procedure Run(Data:PtrInt);
end;
TCallbacks=class
 ReplacementThread:TThread;
 LogText,ExpectedRelease:String;
 UpdateLinksValid:Boolean;
 ExportForms,ExportChoice:Integer; Exporting:Boolean; ExportReport,ExportNotes:String;
 TargetChoice,TargetForms,TargetTicks:Integer; TargetAlways:Boolean; TargetReport:String;
 Successes,Ends,SetupTicks,LayoutStage:Integer; SetupFailureShown,LayoutValid:Boolean;
 procedure InspectUpdateDialog(Sender:TObject);
 procedure CancelTool(Sender:TObject);
 procedure InspectCompatibilityDialog(Sender:TObject);
 procedure ChooseIncludedTools(Sender:TObject);
 procedure CancelSetupOnError(Sender:TObject);
 procedure AnswerTarget(Sender:TObject);
 procedure AnswerExport(Sender:TObject);
  procedure AnswerIcon(Sender:TObject);
 procedure AnswerWorkflow(Sender:TObject);
 destructor Destroy; override;
 procedure Success;
 procedure Finish;
 procedure Log(const Text:String);
 procedure Diagnostic(const Line,Col,Name,Message:String);
end;
procedure TProbeCompiler.BeginCommand(const Command:String);
begin LaunchThread(Command,'') end;
function ControlsFit(Parent:TWinControl):Boolean;
var I,J:Integer; Item,Other:TControl; Overlap:TRect;
begin
 Result:=False;
 for I:=0 to Parent.ControlCount-1 do begin
  Item:=Parent.Controls[I]; if not Item.Visible then Continue;
  if (Item.Left<0) or (Item.Top<0) or (Item.Left+Item.Width>Parent.ClientWidth) or
    (Item.Top+Item.Height>Parent.ClientHeight) then begin WriteLn('Outside: ',Item.Name,' ',Item.Left,',',Item.Top,' ',Item.Width,'x',Item.Height,' parent ',Parent.Name,' ',Parent.ClientWidth,'x',Parent.ClientHeight); Exit end;
  for J:=0 to I-1 do begin
   Other:=Parent.Controls[J];
   if Other.Visible and IntersectRect(Overlap,Item.BoundsRect,Other.BoundsRect) then begin WriteLn('Overlap: ',Parent.Name,'/',Item.Name,' with ',Other.Name); Exit end;
  end;
  if (Item is TPanel) and not ControlsFit(TWinControl(Item)) then Exit;
 end;
 Result:=True;
end;
{$IFDEF DARWIN}
function objc_getClass(Name:PChar):Pointer; cdecl; external name 'objc_getClass';
function sel_registerName(Name:PChar):Pointer; cdecl; external name 'sel_registerName';
procedure objc_msgSend; cdecl; external name 'objc_msgSend';
type TNativeIsKind = function(Obj,Selector,Arg:Pointer):Boolean; cdecl;
 TNativeMessage = function(Obj,Selector:Pointer):Pointer; cdecl;
 TNativeIntegerMessage = function(Obj,Selector:Pointer):PtrInt; cdecl;
{$ENDIF}
procedure SaveFormImage(Form:TCustomForm; const Name:String);
var Image:TBitmap; PNG:TPortableNetworkGraphic; Folder:String;
{$IFDEF DARWIN} Window:Pointer; Output:String; Number:PtrInt; WasVisible:Boolean; {$ENDIF}
begin
 Folder:=GetEnvironmentVariable('PENGUIN_GUI_SCREENSHOTS'); if Folder='' then Exit;
 ForceDirectories(Folder);
{$IFDEF DARWIN}
 if GetEnvironmentVariable('PENGUIN_NATIVE_CAPTURE')='1' then begin
  WasVisible:=Form.Visible;
  if not WasVisible then Form.Show;
  Form.BringToFront; Application.ProcessMessages; Application.ProcessMessages;
  Window:=Pointer(Form.Handle);
  if not TNativeIsKind(@objc_msgSend)(Window,sel_registerName('isKindOfClass:'),objc_getClass('NSWindow')) then
   Window:=TNativeMessage(@objc_msgSend)(Window,sel_registerName('window'));
  Number:=TNativeIntegerMessage(@objc_msgSend)(Window,sel_registerName('windowNumber'));
  try
   if not RunCommand('/usr/sbin/screencapture',['-x','-o','-l',IntToStr(Number),
     IncludeTrailingPathDelimiter(Folder)+Name+'.png'],Output) then
     raise Exception.Create('Native screenshot failed for '+Name+': '+Output);
  finally if not WasVisible then Form.Hide end;
  Exit;
 end;
{$ENDIF}
 Image:=Form.GetFormImage; PNG:=TPortableNetworkGraphic.Create;
 try PNG.Assign(Image); PNG.SaveToFile(IncludeTrailingPathDelimiter(Folder)+Name+'.png');
 finally PNG.Free; Image.Free end;
end;
procedure TCallbacks.CancelTool(Sender:TObject);
var Form:TCustomForm; Button:TComponent;
begin
 Inc(SetupTicks);
 Form:=Screen.ActiveCustomForm;
 if not Assigned(Form) or (Form.ClassName<>'TToolDialog') then Exit;
 Button:=Form.FindComponent('CancelTool');
 if Button is TButton then begin
  SaveFormImage(Form,'cancel-external-tool');
  TButton(Button).Click;
  TTimer(Sender).Enabled:=False;
 end;
end;
procedure TCallbacks.InspectUpdateDialog(Sender:TObject);
var F:TCustomForm; Repo,Notes,Retry:TComponent;
begin
 Inc(SetupTicks); F:=Screen.ActiveCustomForm;
 if not Assigned(F) or (F.ClassName<>'TUpdateForm') then Exit;
 Repo:=F.FindComponent('RepositoryLink'); Notes:=F.FindComponent('ReleaseNotesLink');
 Retry:=F.FindComponent('RetryButton');
 if (Retry is TButton) and TButton(Retry).Enabled then begin
  UpdateLinksValid:=(Repo is TLabel) and (Notes is TLabel) and ControlsFit(F);
  if UpdateLinksValid then
   UpdateLinksValid:=(TLabel(Repo).Hint=DEVCPP_REPOSITORY_URL) and
    (TLabel(Notes).Hint=ExpectedRelease) and Assigned(TLabel(Notes).OnClick) and
    (TLabel(Notes).Cursor=crHandPoint) and (TLabel(Notes).Caption=Lang[80018]);
  if ExpectedRelease=DEVCPP_RELEASE_URL then SaveFormImage(F,'updates-offline')
  else SaveFormImage(F,'updates-new');
  F.ModalResult:=mrCancel; TTimer(Sender).Enabled:=False;
 end else if SetupTicks>100 then begin F.ModalResult:=mrCancel; TTimer(Sender).Enabled:=False end;
end;
procedure TCallbacks.InspectCompatibilityDialog(Sender:TObject);
var Form:TCustomForm; I:Integer; Selector:TComponent;
begin
 Form:=Screen.ActiveCustomForm;
 if not Assigned(Form) or (Form.ClassName<>'TGameForm') then Exit;
 if LayoutStage=0 then begin
  LayoutValid:=ControlsFit(Form);
  Selector:=Form.FindComponent('ConsoleProfile');
  LayoutValid:=LayoutValid and (Selector is TComboBox);
  if Selector is TComboBox then begin
   LayoutValid:=LayoutValid and (TComboBox(Selector).Items.Count=4) and
    (Pos('UTF-8',TComboBox(Selector).Items[0])>0) and (Pos('437',TComboBox(Selector).Items[1])>0) and
    (Pos('1252',TComboBox(Selector).Items[2])>0);
   TComboBox(Selector).ItemIndex:=Ord(wcOEM437);
  end;
  Inc(LayoutStage);
  for I:=0 to Form.ComponentCount-1 do
   if (Form.Components[I] is TButton) and (TButton(Form.Components[I]).Caption=Lang[80223]) then
    begin TButton(Form.Components[I]).Click; Break end;
 end else begin
  LayoutValid:=LayoutValid and (Form.ClientHeight>500) and ControlsFit(Form);
  Form.ModalResult:=mrCancel; TTimer(Sender).Enabled:=False;
 end;
end;
// What a student does after the GCC notice: the included tools, then Save
procedure TCallbacks.ChooseIncludedTools(Sender:TObject);
var Form:TCustomForm; I:Integer; Wanted:String; Button:TButton;
begin
 Form:=Screen.ActiveCustomForm;
 if not Assigned(Form) or (Form.ClassName<>'TGameForm') then Exit;
 if LayoutStage=0 then Wanted:=Lang[80224] else Wanted:=Lang[80109];
 for I:=0 to Form.ComponentCount-1 do if Form.Components[I] is TButton then begin
  Button:=TButton(Form.Components[I]);
  if Button.Caption<>Wanted then Continue;
  if LayoutStage=0 then LayoutValid:=Button.Visible and ControlsFit(Form);
  Inc(LayoutStage); Button.Click; Break;
 end;
end;
procedure TSetupReplacementThread.Execute;
var UntilTime:QWord;
begin
 UntilTime:=GetTickCount64+5000;
 while not Terminated and (GetTickCount64<UntilTime) do Sleep(10);
end;
destructor TCallbacks.Destroy;
begin
 if Assigned(ReplacementThread) then begin
  ReplacementThread.Terminate; ReplacementThread.WaitFor; ReplacementThread.Free;
 end;
 inherited Destroy;
end;
// Answers "Which computer is this program for?"; -1 closes it
procedure TCallbacks.AnswerTarget(Sender:TObject);
var F:TCustomForm; I:Integer; Always:TCheckBox;
begin
 Inc(TargetTicks);
 F:=Screen.ActiveCustomForm;
 if not Assigned(F) or (F.ClassName<>'TTargetForm') or not F.Visible or (F.ModalResult<>0) then Exit;
 Inc(TargetForms); TargetReport:='';
 for I:=1 to 3 do if (F.FindComponent('Target'+IntToStr(I)) as TRadioButton).Checked then TargetReport:=IntToStr(I);
 if not ControlsFit(F) then TargetReport:='overlap';
 SaveFormImage(F,'program-target');
 Always:=F.FindComponent('AlwaysBox') as TCheckBox; Always.Checked:=TargetAlways;
 if TargetChoice<0 then F.ModalResult:=mrCancel
 else begin (F.FindComponent('Target'+IntToStr(TargetChoice)) as TRadioButton).Checked:=True; F.ModalResult:=mrOk end;
end;
procedure TCallbacks.AnswerIcon(Sender:TObject);
var I:Integer; F:TIconForm;
begin
 for I:=0 to Screen.CustomFormCount-1 do if (Screen.CustomForms[I] is TIconForm) and Screen.CustomForms[I].Visible then begin
  F:=TIconForm(Screen.CustomForms[I]); (Sender as TTimer).Enabled:=False; F.IconView.Items[0].Selected:=True; F.ModalResult:=mrOk; Exit;
 end;
end;
procedure TCallbacks.AnswerExport(Sender:TObject);
var F:TCustomForm; List:TCheckListBox; I:Integer;
begin
 F:=nil; for I:=0 to Screen.CustomFormCount-1 do if Screen.CustomForms[I].ClassName='TExportForm' then F:=Screen.CustomForms[I];
 if not Assigned(F) or not F.Visible or (F.ModalResult<>0) or Exporting then Exit;
 Inc(ExportForms);
 if ExportForms>1 then begin F.ModalResult:=mrCancel; Exit end; // a second round: it was not saved
 (F.FindComponent('System'+IntToStr(ExportChoice)) as TRadioButton).Checked:=True; Application.ProcessMessages;
 List:=F.FindComponent('FileList') as TCheckListBox; ExportReport:='';
 List.Checked[0]:=False; List.OnClickCheck(List); // the program itself cannot be left out
 for I:=0 to List.Count-1 do ExportReport:=ExportReport+BoolToStr(List.Checked[I],'+','-')+List.Items[I]+LineEnding;
 ExportNotes:=(F.FindComponent('Notes') as TMemo).Text;
 if not ControlsFit(F) then ExportNotes:='overlap';
 F.Color:=$F0F0F0; Application.ProcessMessages; SaveFormImage(F,'program-export');
 Exporting:=True; (F.FindComponent('SaveButton') as TButton).Click; Exporting:=False;
end;
procedure TCallbacks.AnswerWorkflow(Sender:TObject); begin AnswerTarget(Sender); AnswerExport(Sender) end;
procedure TCallbacks.CancelSetupOnError(Sender:TObject);
var F:TCustomForm; Details:TComponent;
begin
 Inc(SetupTicks); F:=Screen.ActiveCustomForm;
 if Assigned(F) and (F.ClassName='TSetupForm') then begin
  Details:=F.FindComponent('SetupErrorDetails');
  if (Details is TMemo) and TMemo(Details).Visible then begin
   if not Assigned(ReplacementThread) then ReplacementThread:=TSetupReplacementThread.Create(False);
   WriteLn('Setup error details: ',TMemo(Details).Text);
   SetupFailureShown:=TMemo(Details).ReadOnly and (Pos('Compiler unavailable',TMemo(Details).Text)>0) and ControlsFit(F);
   F.ModalResult:=mrCancel; TTimer(Sender).Enabled:=False;
  end else if SetupTicks>4000 then F.ModalResult:=mrCancel;
 end;
end;
procedure TCallbacks.Success; begin Inc(Successes) end;
procedure TCallbacks.Finish; begin Inc(Ends) end;
procedure TCallbacks.Log(const Text:String); begin LogText:=LogText+Text+LineEnding; WriteLn(Text) end;
procedure TCallbacks.Diagnostic(const Line,Col,Name,Message:String); begin WriteLn(Name,':',Line,':',Message) end;
var C:TProbeCompiler; Hooks:TCallbacks;
Dir,SourceRoot:String; E:TEditor; P:TProject; OptionsDialog:TProjectOptionsFrm; OriginalCompile:Boolean; Section:Integer; Values:TCompilerOptionsValues;
procedure Check(Value:Boolean; const Name:String);
begin
 if not Value then begin
  WriteLn('[FAIL] ',Name); Flush(Output);
  raise Exception.Create(Name);
 end;
 WriteLn('[OK] ',Name); Flush(Output); // a crash loses buffered text
end;
procedure AllLanguagesTest;
var Files,English:TStringList; Search:TSearchRec; I,J,ID,Checked:Integer; Text:String; Used:PtrUInt;
begin
 Files:=TStringList.Create; English:=TStringList.Create;
 try
  English.LoadFromFile(devDirs.Lang+'English.lng');
  if FindFirst(devDirs.Lang+'*.lng',faAnyFile,Search)=0 then begin
   repeat Files.Add(Search.Name) until FindNext(Search)<>0;
   FindClose(Search);
  end;
  Files.Sort;
  Check(Files.Count>=32,'all bundled language files are present');
  Used:=GetFPCHeapStatus.CurrHeapUsed;
  for I:=0 to Files.Count-1 do begin
   devData.Ini.WriteString('Options','Language','""'+Files[I]+'""');
   devData.ReadSelf;
   Check(devData.Language=Files[I],'nested legacy preference resolves: '+Files[I]);
   Lang.Open(devData.Language); Checked:=0;
   for J:=0 to English.Count-1 do
    if TryStrToInt(English.Names[J],ID) and (English.ValueFromIndex[J]<>'') then begin
     Text:=Lang[ID];
     if (Text='') or (Pos('translation missing',Text)>0) then
      Check(False,Files[I]+' missing translation and fallback: '+IntToStr(ID));
     Inc(Checked);
    end;
   Check(Checked>1000,'complete language and fallback coverage: '+Files[I]);
   Check((Pos('Dev-Cpp',Lang[ID_FORMATTER_ASTYLE_NOTVALID])=0) and
     (Pos('sudo apt',Lang[ID_FORMATTER_ASTYLE_NOTVALID])=0),
     'formatter diagnostic has no obsolete platform installation path: '+Files[I]);
   if SameText(Files[I],'Japanese.lng') then
    Check(Pos('ﾄﾞｷｭﾒﾝﾄ',Lang[27070])>0,'Japanese half-width kana are not cut');
   if SameText(Files[I],'Russian.lng') then
    Check((Lang[ID_EOPT_SIZE]='Размер:') and (Lang[ID_EOPT_SIZE]<>Lang[ID_EOPT_LIGATURE]),
      'Russian font size and font ligatures use distinct correct translation IDs');
  end;
  Check(GetFPCHeapStatus.CurrHeapUsed<Used+16*1024*1024,'reading every language does not lose memory');
 finally
  devData.Language:='English.lng'; Lang.Open(devData.Language);
  English.Free; Files.Free;
 end;
end;
// What the user should not wait for more than. An emulated computer needs more
function Soon:QWord;
begin
 if GetEnvironmentVariable('PENGUIN_TEST_SLOW')='1' then Result:=20000 else Result:=3000;
end;
procedure WaitCompile;
var Start:QWord;
begin
 Start:=GetTickCount64;
 // Windows SDK + STL compilation can exceed five seconds under CI emulation.
 // Keep a finite deadline; this is a build wait, not the cancellation deadline.
 while C.Compiling and (GetTickCount64-Start<120000) do CheckSynchronize(10);
 Check(not C.Compiling,'compiler completes');
end;
procedure WaitMainCompile;
var Start:QWord;
begin
 Start:=GetTickCount64;
 repeat
  CheckSynchronize(10);
  MainForm.actCompileUpdate(MainForm.actCompile);
 until MainForm.actCompile.Enabled or (GetTickCount64-Start>60000);
 Check(MainForm.actCompile.Enabled,'IDE compilation completes');
end;
procedure NewAttempt;
begin
 C.Free; C:=TProbeCompiler.Create;
 C.OnCompSuccess:=Hooks.Success; C.OnCompEnd:=Hooks.Finish;
end;
function ReadText(const Name:String):String;
var L:TStringList;
begin L:=TStringList.Create;try L.LoadFromFile(Name);Result:=L.Text finally L.Free end end;
procedure SetReply(Value:Integer);
begin
 case Value of
  mrYes: DialogReply:=idButtonYes;
  mrNo: DialogReply:=idButtonNo;
  mrCancel: DialogReply:=idButtonCancel;
 else DialogReply:=idButtonOK end;
end;
procedure WelcomeLayoutTest;
var I:Integer; Buttons:array[0..2] of TControl; Bounds:TRect;
begin
 MainForm.Show;
 try
  for I:=0 to 1 do begin
   MainForm.WindowState:=wsNormal;
   if I=0 then MainForm.SetBounds(0,0,1024,768) else MainForm.SetBounds(0,0,1440,900);
   Application.ProcessMessages; Application.ProcessMessages;
   Buttons[0]:=MainForm.ButtonNewDocument; Buttons[1]:=MainForm.ButtonOpenDocument; Buttons[2]:=MainForm.ButtonOptions;
   Check(not MainForm.PanelRight.AutoSize,'welcome actions are not moved by panel autosizing');
   Check((Buttons[0].Top>=20) and (Buttons[0].Top=Buttons[1].Top) and (Buttons[1].Top=Buttons[2].Top) and
    (Buttons[0].Left+Buttons[0].Width<=Buttons[1].Left) and
    (Buttons[1].Left+Buttons[1].Width<=Buttons[2].Left) and
    (Buttons[2].Left+Buttons[2].Width<=MainForm.PanelRight.ClientWidth),
    'welcome New/Open/Options stay ordered inside their column after resizing');
   Check(not IntersectRect(Bounds,Buttons[0].BoundsRect,MainForm.ButtonChangeTheme.BoundsRect),
    'welcome primary and secondary actions do not overlap');
   SaveFormImage(MainForm,'welcome-'+IntToStr(I));
  end;
 finally MainForm.Hide end;
end;

procedure IconLibraryTest;
var
  Form: TIconForm;
  PreviousIcons: String;
  Search: TSearchRec;
begin
  PreviousIcons := devDirs.Icons;
  ForceDirectories(Dir+'icon library');
  Check(FindFirst(SourceRoot+'/Icons/*.ico',faAnyFile,Search)=0,'icon fixture exists');
  try
    Check(CopyFile(SourceRoot+'/Icons/'+Search.Name,Dir+'icon library/valid.ico'),'copy valid icon');
  finally FindClose(Search) end;
  AtomicWriteFile(Dir+'icon library/broken.ico','broken icon');
  devDirs.Icons:=Dir+'icon library'; Form:=nil;
  try
    Form:=TIconForm.Create(MainForm);
    Form.Show; Application.ProcessMessages;
    Check((Form.IconView.Items.Count=1) and (Form.ImageList.Count=1),
      'icon library loads valid files and skips a damaged icon');
    Form.IconView.Items[0].Selected:=True;
    Form.btnOkClick(nil);
    Check(Form.Selected=Dir+'icon library/valid.ico','icon selection returns the actual file');
    SaveFormImage(Form,'icon-library');
  finally Form.Free; devDirs.Icons:=PreviousIcons end;
end;

procedure DialogRegressionTest;
var NewProject:TNewProjectForm; Search:TIncrementalForm; Formatter:TClangFormatterOptionsForm;
 OldTemplates,OldDir,OldFile,Before:String; Edit:TEditor;
begin
 MainForm.Show; Application.ProcessMessages;
 OldTemplates:=devDirs.Templates; devDirs.Templates:=SourceRoot+'/Templates/';
 NewProject:=nil;
 try
  NewProject:=TNewProjectForm.Create(MainForm); NewProject.Show; Application.ProcessMessages;
  Check((NewProject.ProjView.Columns.Count>0) and (NewProject.ProjView.Items.Count>0),
   'new project shows named templates in a native list with columns');
  Check(Assigned(NewProject.ProjView.Selected) and NewProject.btnOK.Enabled and Assigned(NewProject.GetTemplate),
   'selected project template can be used immediately');
  Check(NewProject.CategorySelector.Items.Count>=2,'project categories are visible in the native selector');
  NewProject.CategorySelector.ItemIndex:=1;
  NewProject.CategoryChange(nil);
  Check(Assigned(NewProject.GetTemplate) and
    SameText(NewProject.GetTemplate.Category,NewProject.CategorySelector.Text),
    'changing category updates the selected project template');
 finally NewProject.Free; devDirs.Templates:=OldTemplates end;
 Edit:=MainForm.EditorList.NewEditor(Dir+'search-sample.cpp',False,False);
 Edit.Text.Text:='int search_token = 1;';
 Search:=TIncrementalForm.Create(MainForm);
 try
  Search.Editor:=Edit.Text; Search.Edit.Text:='search_token';
  Check(Search.Edit.Color=clWindow,'search text set before Show keeps its normal background');
  Search.Show; Application.ProcessMessages;
  Check((Search.ClientHeight>=Search.Edit.Top+Search.Edit.Height) and
   (Search.Edit.Left+Search.Edit.Width<Search.btnPrev.Left) and
   (Search.btnPrev.Left+Search.btnPrev.Width<Search.btnNext.Left) and
   (Search.btnNext.Left+Search.btnNext.Width<=Search.ClientWidth),
   'incremental search keeps input and both buttons inside a non-overlapping window');
 finally Search.Free; MainForm.EditorList.ForceCloseEditor(Edit) end;
 Edit:=MainForm.EditorList.NewEditor(Dir+'formatter-sample.cpp',False,False);
 Edit.Text.Text:='int format_test = 1;';
 OldDir:=devFormatterClang.ClangDir; OldFile:=devFormatterClang.ClangFile;
 ForceDirectories(Dir+'formatter-bin');
 AtomicWriteFile(Dir+'formatter-bin/clang-format','#!/bin/sh'+LineEnding+'echo FORMATTER_FAILED >&2'+LineEnding+'exit 2'+LineEnding);
 fpChmod(Dir+'formatter-bin/clang-format',&700);
 devFormatterClang.ClangDir:=ExtractRelativePath(devDirs.Exec,Dir+'formatter-bin/'); devFormatterClang.ClangFile:='clang-format';
 Formatter:=nil;
 try
  Formatter:=TClangFormatterOptionsForm.Create(MainForm);
  Before:=ReadText(FormatterTempFile('DummyInput.cpp'));
  Formatter.CommandChange(nil);
  Check((devFormatterClang.LastExitCode=2) and not Formatter.btnExecute.Enabled,
   'failed formatter preview disables execution');
  Check((Pos('format_test',Formatter.synExample.Text)>0) and
   (Pos('FORMATTER_FAILED',Formatter.synExample.Text)=0) and
   (ReadText(FormatterTempFile('DummyInput.cpp'))=Before),
   'formatter error never replaces the sample source or scratch file');
 finally
  Formatter.Free;
  devFormatterClang.ClangDir:=OldDir; devFormatterClang.ClangFile:=OldFile;
  MainForm.EditorList.ForceCloseEditor(Edit);
 end;
end;

procedure EditorAppearanceTest;
const Counts:array[0..3] of Integer=(9,99,999,10000);
 Sizes:array[1..3] of Integer=(6,24,72);
var Edit:TEditor; Part:TSynGutterLineNumber; I,J,K,Digits,Before,BaseSize,X,Y,Row,Delta:Integer;
 Image:TBitmap; FoundMark:Boolean; Options:TEditorOptForm;
begin
 Check(Pos('"',devEditor.Font.Name)=0,'editor font recovers legacy wrapping quotes');
 Check(devEditor.Font.Size=15,'nested font settings load even without an Editor parent section');
 Check(Screen.Fonts.IndexOf(devEditor.Font.Name)>=0,'editor font is available on this platform');
 Check(MainForm.LeftPageControl.Width<=MainForm.ClientWidth div 3,
  'oversized saved project sidebar preserves space for the editor');
 AtomicWriteFile(Dir+'appearance.cpp','#include <iostream>'+LineEnding+'int main() { return 0; }');
 MainForm.Show;
 MainForm.OpenFile(Dir+'appearance.cpp');
 Edit:=MainForm.EditorList.FileIsOpen(Dir+'appearance.cpp');
 Check(Assigned(Edit) and not MainForm.MainPanel.Visible,'opening C++ shows the editor instead of the welcome overlay');
 try
  Application.ProcessMessages;
  Options:=TEditorOptForm.Create(MainForm);
  try
   Check((Options.edEditorSize.MinValue=6) and (Options.edEditorSize.MaxValue=72),
    'font options use the same size limits as keyboard and wheel zoom');
   Check(Options.edGutterWidth.MaxValue=12,'gutter width control stays within the supported digit range');
   Check(not Options.cbGutterFnt.Enabled and not Options.cboGutterFont.Enabled and
    not Options.edGutterSize.Enabled and (Options.edGutterSize.Value=Options.edEditorSize.Value),
    'line number font options reflect the native shared editor font');
  finally Options.Free end;
  Edit.Text.Canvas.Font.Assign(Edit.Text.Font);
  Check(Abs(Edit.Text.Canvas.TextWidth('MMMMMMMM')-Edit.Text.Canvas.TextWidth('iiiiiiii'))<=2,
   'opened C++ file uses monospaced glyph widths');
  Part:=nil;
  for I:=0 to Edit.Text.Gutter.Parts.Count-1 do begin
   WriteLn('Gutter part: ',Edit.Text.Gutter.Parts[I].ClassName,' left=',
    Edit.Text.Gutter.Parts[I].Left,' width=',Edit.Text.Gutter.Parts[I].Width);
   if Edit.Text.Gutter.Parts[I] is TSynGutterLineNumber then
    Part:=TSynGutterLineNumber(Edit.Text.Gutter.Parts[I]);
  end;
  Check(Assigned(Part),'line number gutter is present');
  WriteLn('Gutter minimum digits: saved=',devEditor.GutterSize,' actual=',Part.DigitCount);
  BaseSize:=devEditor.Font.Size;
  for I:=Low(Counts) to High(Counts) do begin
   Edit.Text.Lines.BeginUpdate;
   try
    Edit.Text.Lines.Clear;
    for J:=1 to Counts[I] do Edit.Text.Lines.Add('int value = 0;');
   finally Edit.Text.Lines.EndUpdate end;
   Application.ProcessMessages;
   Digits:=Max(Part.DigitCount,Length(IntToStr(Counts[I])));
   Before:=Edit.Text.Gutter.Width;
   for K:=1 to 3 do begin
    Delta:=(Sizes[K]-BaseSize)*120;
    MainForm.ZoomEditors(Delta); Application.ProcessMessages;
    WriteLn('Gutter metrics: lines=',Counts[I],' size=',devEditor.Font.Size,
     ' char=',Edit.Text.CharWidth,' numbers=',Part.Width,' gutter=',Edit.Text.Gutter.Width);
    Check(Part.Width<=Digits*Edit.Text.CharWidth+3,'number column fits digit count after zoom');
    X:=GutterMarkLeft(Edit.Text,dmMain.GutterImages.Width);
    Check((X>=0) and (X+dmMain.GutterImages.Width<=Part.Left),
     'breakpoint icons remain outside the number column at every zoom');
    MainForm.ZoomEditors(-Delta); Application.ProcessMessages;
    Check((devEditor.Font.Size=BaseSize) and (Abs(Edit.Text.Gutter.Width-Before)<=1),
     'repeated zoom returns to original gutter width without accumulated growth');
   end;
  end;
  ApplyGutter(Edit.Text,True,False,True,False,False,4);
  Application.ProcessMessages;
  Check(Edit.Text.Gutter.AutoSize and not Part.AutoSize,'fixed digit count still allows total gutter width to follow font zoom');
  Check(Part.Width<=4*Edit.Text.CharWidth+3,'fixed digit count takes effect immediately without a zoom');
  Before:=Part.Width;
  MainForm.ZoomEditors(9*120); Application.ProcessMessages;
  WriteLn('Fixed gutter metrics: before=',Before,' after=',Part.Width,' char=',Edit.Text.CharWidth,' digits=',Part.DigitCount);
  Check((Part.Width>Before) and (Part.Width<=4*Edit.Text.CharWidth+3),'fixed gutter width follows four digits when zooming');
  MainForm.ZoomEditors(-9*120); Application.ProcessMessages;
  ApplyGutter(Edit.Text,True,True,True,False,False,devEditor.GutterSize);
  Application.ProcessMessages;
  Check(Part.AutoSize and (Part.Width<=5*Edit.Text.CharWidth+3),'automatic gutter resumes fitting the actual line count');
  Edit.Text.Lines.Text:='int f() {'+LineEnding+'  int x = 1;'+LineEnding+
   '  return x;'+LineEnding+'}'+LineEnding+LineEnding+'int value = 0;';
  Edit.Text.CollapseAll; Application.ProcessMessages;
  Row:=Edit.Text.TextXYToScreenXY(Point(1,6)).Y;
  Check(Row<6,'folding changes the visible row of the breakpoint line');
  Edit.ToggleBreakpoint(6);
  Image:=TBitmap.Create;
  try
   Image.SetSize(Edit.Text.Gutter.Width,Edit.Text.ClientHeight);
   Image.Canvas.Brush.Color:=clFuchsia; Image.Canvas.FillRect(Rect(0,0,Image.Width,Image.Height));
   Edit.Text.OnPaint(Edit.Text,Image.Canvas);
   FoundMark:=False;
   for Y:=(Row-1)*Edit.Text.LineHeight to Min(Row*Edit.Text.LineHeight-1,Image.Height-1) do
    for X:=0 to Part.Left-1 do
     if Image.Canvas.Pixels[X,Y]<>clFuchsia then FoundMark:=True;
   Check(FoundMark,'breakpoint icon follows its logical line after folding');
  finally Image.Free; Edit.ToggleBreakpoint(6); Edit.Text.UncollapseAll end;
  Edit.Text.Lines.Text:='#include <iostream>'+LineEnding+'int main() { return 0; }';
  SaveFormImage(MainForm,'editor-appearance');
 finally
  Edit.Text.Modified:=False; MainForm.EditorList.CloseEditor(Edit); MainForm.Hide;
 end;
end;

procedure ReleaseLinksTest;
var About:TAboutForm; Timer:TTimer; Hook:TCallbacks; OldPath,Script:String; I:Integer;
begin
 About:=TAboutForm.Create(MainForm);
 try
  About.Show; Application.ProcessMessages; SaveFormImage(About,'about');
  About.ClientWidth:=640; Application.ProcessMessages;
  Check((About.paBanner.Width=About.ClientWidth) and (About.imgBanner.Width=About.paBanner.ClientWidth) and
   About.imgBanner.Proportional and not About.paBanner.ParentBackground and (About.paBanner.Color=$00FCEEDA),
   'About header fills available width while preserving image proportions');
  SaveFormImage(About,'about-wide');
  About.ClientWidth:=480; Application.ProcessMessages;
  Check((Pos(DEVCPP_VERSION,About.lblVersion.Caption)>0) and Assigned(About.lblVersion.OnClick) and
   (Pos(DEVCPP_RELEASE_URL,About.lblVersion.Hint)=1),'About version links to its own release notes');
  Check((About.lblCreator.Caption=DEVCPP_CREATOR) and
   (Pos('/COPYING.txt',About.lblLicense.Hint)>0) and ControlsFit(About) and ControlsFit(About.grpLinks),
   'About is compact, credits its creator and links the license without overlap');
  Check((About.lblRepositoryURL.Hint=DEVCPP_REPOSITORY_URL) and
   (About.lblRepositoryURL.Left+About.lblRepositoryURL.Width<=About.grpLinks.ClientWidth),
   'About repository hyperlink fits its group');
 finally About.Free end;
{$IFDEF DARWIN}
 // Whatever the Mac's own theme is, the system colors must be the IDE's
 SetDarkAppearance(True);
 Check(IsDarkColor(clWindow) and IsDarkColor(clBtnFace) and not IsDarkColor(clWindowText),'dark IDE resolves dark system colors');
 SetDarkAppearance(False);
 Check(not IsDarkColor(clWindow) and not IsDarkColor(clBtnFace) and IsDarkColor(clWindowText),'light IDE resolves light system colors on any Mac');
{$ENDIF}
 Check(Pos('manual/guide/',OnlineManualURL)>0,'online documentation opens the illustrated guide');
 OldPath:=ChildPath; ForceDirectories(Dir+'update-tools'); Script:=Dir+'update-tools/curl';
 Timer:=TTimer.Create(nil); Hook:=TCallbacks.Create;
 try
  ChildPath:=Dir+'update-tools'+PathSeparator+GetEnvironmentVariable('PATH');
  for I:=0 to 1 do begin
   if I=0 then begin
    AtomicWriteFile(Script,'#!/bin/sh'+LineEnding+'printf %s https://github.com/JuanFranG/Penguin-cpp/releases/tag/v0.5.6'+LineEnding);
    Hook.ExpectedRelease:='https://github.com/JuanFranG/Penguin-cpp/releases/tag/v0.5.6';
   end else begin
    AtomicWriteFile(Script,'#!/bin/sh'+LineEnding+'exit 7'+LineEnding);
    Hook.ExpectedRelease:=DEVCPP_RELEASE_URL;
   end;
   fpChmod(Script,&700); Hook.SetupTicks:=0; Hook.UpdateLinksValid:=False;
   Timer.Interval:=80; Timer.OnTimer:=Hook.InspectUpdateDialog; Timer.Enabled:=True;
   Check(not ShowUpdateCheck,'closing update check does not request installation');
   Check(Hook.UpdateLinksValid,'update links work for available release and network failure without overlap');
  end;
 finally ChildPath:=OldPath; Timer.Free; Hook.Free end;
end;

procedure CompatibilityLayoutTest;
var Config:TWindowsGameConfig; Timer:TTimer; Hook:TCallbacks;
begin
 DiscoverWindowsGameConfig(SourceRoot+'/',Config);
 Timer:=TTimer.Create(nil); Hook:=TCallbacks.Create;
 try
  Timer.Interval:=80; Timer.OnTimer:=Hook.InspectCompatibilityDialog; Timer.Enabled:=True;
  Check(not ConfigureWindowsGame(Config),'compatibility profile selection can be cancelled');
  Check(Hook.LayoutValid,'Cocoa compatibility controls fit without overlap in compact and advanced views');
  Check(Config.ConsoleProfile=wcUTF8,'cancel does not persist the selected console profile');
 finally Timer.Free; Hook.Free end;
end;

procedure SetupErrorTest;
var Config:TWindowsGameConfig; Timer:TTimer; Hook:TCallbacks;
begin
 DiscoverWindowsGameConfig(SourceRoot+'/',Config); Config.Toolchain:=Dir+'missing-compiler';
 Timer:=TTimer.Create(nil); Hook:=TCallbacks.Create;
 try
  Timer.Interval:=50; Timer.OnTimer:=Hook.CancelSetupOnError; Timer.Enabled:=True;
  Check(not EnsureWindowsEnvironment(Config,GetUserDataDir,True),'failed setup remains recoverable and can be cancelled');
  Check(Assigned(Hook.ReplacementThread) and not Hook.ReplacementThread.Finished,
   'closing setup does not join another thread that reused the completed worker handle');
  Check(Hook.SetupFailureShown,'setup displays a readable copyable error instead of only a log path');
 finally Timer.Free; Hook.Free end;
end;

// Debugging with GCC MinGW-w64 chosen: the notice, its two answers, and the change to LLVM
procedure WindowsGCCNoticeTest(const Config:TWindowsGameConfig);
var Bin,Tools,Source:String; Edit:TEditor; Mine:TWindowsGameConfig; Timer:TTimer; Hook:TCallbacks; Before:Integer; Changed:Boolean; OpenProject:TProject;
begin
 Tools:=IncludeTrailingPathDelimiter(Config.Toolchain);
 if DirectoryExists(Tools+'bin') then Tools:=Tools+'bin/';
 if not FileExists(Tools+'lldb-dap') then Exit;
 // Real compilers under GCC's names, in a folder without LLVM's other tools
 Bin:=Dir+'gcc tools/'; ForceDirectories(Bin); ForceDirectories(Config.DataDirectory+'Compat/windows/runtime/bin');
 fpSymlink(PChar(Tools+'clang'),PChar(Bin+'x86_64-w64-mingw32-gcc')); fpSymlink(PChar(Tools+'clang'),PChar(Bin+'x86_64-w64-mingw32-g++'));
 fpSymlink(PChar(ExcludeTrailingPathDelimiter(Config.Toolchain)),PChar(Config.DataDirectory+'Compat/windows/toolchain'));
 fpSymlink(PChar(Config.Runner),PChar(Config.DataDirectory+'Compat/windows/runtime/bin/wine'));
 Source:=Dir+'gcc notice.cpp'; AtomicWriteFile(Source,'#include <windows.h>'+LineEnding+'int main(){return 0;}');
 OpenProject:=MainForm.Project; MainForm.Project:=nil; Hook:=TCallbacks.Create; Timer:=TTimer.Create(nil);
 Edit:=MainForm.EditorList.NewEditor(Source,False,False);
 try
  Mine:=Config; Mine.Mode:=cmAutomatic; Mine.Toolchain:=ExcludeTrailingPathDelimiter(Bin);
  MainForm.Compiler.StandaloneConfig:=Mine; MainForm.Compiler.Target:=ctFile; MainForm.Compiler.SourceFile:=Source;
  Check(MainForm.Compiler.SelectCompatibility and MainForm.Compiler.WindowsActive and
    (MainForm.Compiler.WindowsTool('lldb-dap')=''),'GCC tools have no LLDB');
  Before:=DialogCount; SetReply(mrNo);
  Check(not MainForm.WindowsToolReady('lldb-dap',Changed) and not Changed and (DialogCount=Before+2) and
    (LastDialog=Lang[80113]),'ignoring the GCC notice keeps GCC and shows the error');
  Check(LastButtons='[Take me there][Keep GCC]','the GCC notice says what each button does');
  Lang.Open('Spanish.lng');
  try
   Check(not MainForm.WindowsToolReady('lldb-dap',Changed) and (LastButtons='[Llévame allí][Seguir con GCC]') and
     (LastDialog=Lang[80113]) and (Pos('LLVM',LastDialog)>0),'the GCC notice is translated to Spanish');
  finally Lang.Open('English.lng') end;
  Check(MainForm.Compiler.StandaloneConfig.Toolchain=Mine.Toolchain,'ignoring the notice changes no setting');
  Before:=DialogCount; SetReply(mrYes);
  Timer.Interval:=80; Timer.OnTimer:=Hook.ChooseIncludedTools; Timer.Enabled:=True;
  Check(MainForm.WindowsToolReady('lldb-dap',Changed) and Changed,'the notice leads to the compatibility window and LLVM');
  Timer.Enabled:=False;
  Check(Hook.LayoutValid and (DialogCount=Before+1) and (Pos('LLVM',LastDialog)>0),'the included tools button is offered there');
  Check(MainForm.WindowsToolReady('lldb-dap',Changed) and not Changed and (DialogCount=Before+1),'LLVM shows no notice');
 finally
  Timer.Free; Hook.Free; SetReply(mrOK);
  Edit.Text.Modified:=False; MainForm.EditorList.CloseEditor(Edit); MainForm.Project:=OpenProject;
  MainForm.Compiler.StandaloneConfig:=Config;
 end;
end;

// Rosetta in Docker ends any Wine program at its first processor exception
function NoDebugger:Boolean; begin Result:=GetEnvironmentVariable('PENGUIN_TEST_NO_DEBUGGER')='1' end;

// The times of fixtures/profile.cpp in the window
procedure CheckTimes(const System:String);
var Profile:TProfileAnalysisForm; Sum:Double; I:Integer;
 function Value(const Name:String; Column:Integer):Double; var K:Integer; begin
  Result:=-1;
  for K:=0 to Profile.lvFlat.Items.Count-1 do if (Profile.lvFlat.Items[K].Caption=Name) or StartsStr(Name+'(',Profile.lvFlat.Items[K].Caption) then
   Exit(StrToFloat(Trim(Profile.lvFlat.Items[K].SubItems[Column])));
 end;
begin
 Profile:=TProfileAnalysisForm.Create(MainForm);
 try
  Profile.Show; Application.ProcessMessages; SaveFormImage(Profile,'profile-times-'+System); Sum:=0;
  for I:=0 to Profile.lvFlat.Items.Count-1 do begin WriteLn(Profile.lvFlat.Items[I].Caption,'|',Profile.lvFlat.Items[I].SubItems.CommaText); Sum:=Sum+StrToFloat(Profile.lvFlat.Items[I].SubItems[0]) end;
  Check((Profile.lvFlat.Items.Count>8) and StartsStr('lenta(',Profile.lvFlat.Items[0].Caption),System+': the slow function is the first one');
  Check((Value('rapida',3)=107) and (Value('recursiva',3)=21) and (Value('lanza',3)=400) and (Value('lenta',3)=3),System+': the calls are exact, also with exceptions');
  Check((Abs(Sum-100)<1.5) and (Value('main',0)<8) and (Value('duerme',2)<0.1),System+': waiting for two threads or sleeping is not work');
  Check((Value('recursiva',2)<Value('lenta',2)) and (Value('recursiva',1)<0.02) and (Value('main',2)>=Value('recursiva',2)),System+': recursion counts its time once');
  Check((Value('ordena',1)>0) and (Value('menor',3)>10000) and (Value('atrapa',2)<0.1) and (Profile.lvFlat.Items.Count=9),System+': the library''s time goes to who uses it');
  Profile.spnMinCount.Value:=100; Profile.btnApply.Click; Profile.ProfilePageControlChange(nil);
  Check((Value('lenta',3)<0) and (Value('rapida',3)=107),System+': functions with few calls can be hidden');
 finally Profile.Free end;
end;

// fixtures/profile_window.cpp: closing the window ends the program without its exit functions
procedure CheckClosedWindow(const System:String);
var Profile:TProfileAnalysisForm; I:Integer; Found:Boolean;
begin
 Profile:=TProfileAnalysisForm.Create(MainForm); Found:=False;
 try
  Profile.Show; Application.ProcessMessages;
  for I:=0 to Profile.lvFlat.Items.Count-1 do if StartsStr('dibuja(',Profile.lvFlat.Items[I].Caption) then Found:=Trim(Profile.lvFlat.Items[I].SubItems[3])='5';
  Check(Found,System+': closing the window of graphics.h keeps the profile');
 finally Profile.Free end;
end;
procedure NativeClosedWindowTest;
var Source,Output,OldExec,OldName:String; Edit:TEditor; Native:TdevCompilerSet; Saved,Config:TWindowsGameConfig; Started:QWord; OpenProject:TProject; OldOption:Integer;
begin
 if not FileExists(SourceRoot+'/Compat/native/lib/libpenguin-graphics.a') then begin WriteLn('[SKIP] profile of a closed window: run Compat/native/build-graphics.sh'); Exit end;
 Source:=Dir+'ventana.cpp'; Check(CopyFile(SourceRoot+'/Source/Tests/SafetyTest/fixtures/profile_window.cpp',Source),'window fixture');
 Native:=devCompilerSets.CompilationSet; OldExec:=devDirs.Exec; OldName:=Native.gppName; OldOption:=Native.GetOption(PROFILE_OPTION);
 OpenProject:=MainForm.Project; MainForm.Project:=nil; Saved:=MainForm.Compiler.StandaloneConfig; Config:=Saved; Config.Mode:=cmNative;
 Edit:=MainForm.EditorList.NewEditor(Source,False,False); MainForm.Show; Edit.Activate;
 try
  MainForm.Compiler.StandaloneConfig:=Config; devDirs.Exec:=IncludeTrailingPathDelimiter(SourceRoot); Native.gppName:={$IFDEF DARWIN}'clang++'{$ELSE}'g++'{$ENDIF};
  Native.SetOption(PROFILE_OPTION,1); MainForm.actCompileExecute(nil); Started:=GetTickCount64;
  repeat CheckSynchronize(10); Application.ProcessMessages until not MainForm.Compiler.Compiling or (GetTickCount64-Started>60000);
  if not MainForm.Compiler.Succeeded then WriteLn(MainForm.LogOutput.Lines.Text);
  Check(MainForm.Compiler.Succeeded and FileExists(ChangeFileExt(Source,EXE_EXT)),'a graphics program that is profiled builds');
  RunCommandInDir(Dir,'/usr/bin/env',['SDL_VIDEODRIVER=dummy','perl','-e','alarm 20; exec @ARGV',ChangeFileExt(Source,EXE_EXT)],Output);
  CheckClosedWindow('native');
 finally
  Native.SetOption(PROFILE_OPTION,OldOption); Native.gppName:=OldName; devDirs.Exec:=OldExec; MainForm.Compiler.StandaloneConfig:=Saved;
  MainForm.EditorList.ForceCloseEditor(Edit); MainForm.Project:=OpenProject;
 end;
end;

// Also with GCC
procedure WindowsProfileTest(Config:TWindowsGameConfig; Native:TdevCompilerSet);
var Command:TStringList; Source,Exe,Output,Key:String; Edit:TEditor; Code,OldProfile:Integer; OpenProject:TProject; Saved:TWindowsGameConfig;
begin
 Config.Mode:=cmWindows; Config.Enabled:=True; // it has no windows.h
 Source:=Dir+'perfil windows.cpp'; Exe:=ChangeFileExt(Source,'.exe');
 Check(CopyFile(SourceRoot+'/Source/Tests/SafetyTest/fixtures/profile.cpp',Source),'profile fixture');
 Command:=TStringList.Create; OldProfile:=Native.GetOption(PROFILE_OPTION); Saved:=MainForm.Compiler.StandaloneConfig;
 OpenProject:=MainForm.Project; MainForm.Project:=nil; // a standalone file
 Edit:=MainForm.EditorList.NewEditor(Source,False,False);
 try
  Native.SetOption(PROFILE_OPTION,1); C.CompilerSet:=Native; C.StandaloneConfig:=Config; C.SourceFile:=Source;
  Check(C.Compile,'Windows profile build starts'); WaitCompile;
  Check(C.Succeeded,'Windows profile build links');
  Check(WindowsGameCommand(Config,Exe,'','',Command)=wgOK,'the profiled Windows program can be run'); Key:=Command[0]; Command.Delete(0);
  RunCommandInDir(Dir,Key,Command.ToStringArray,Output,Code);
  Check(FileExists(Exe+TIMES_EXT),'the profiled Windows program leaves its times');
  MainForm.Compiler.StandaloneConfig:=Config; MainForm.Compiler.SourceFile:=Source; MainForm.Compiler.Target:=ctFile; MainForm.Compiler.SelectCompatibility; CheckTimes('windows');
  Check(CopyFile(SourceRoot+'/Source/Tests/SafetyTest/fixtures/profile_window.cpp',Source) and DeleteFile(Exe) and DeleteFile(Exe+TIMES_EXT),'window fixture');
  Check(C.Compile,'Windows graphics profile build starts'); WaitCompile; Check(C.Succeeded,'Windows graphics profile build links');
  RunCommandInDir(Dir,Key,Command.ToStringArray,Output,Code); CheckClosedWindow('windows');
 finally
  Native.SetOption(PROFILE_OPTION,OldProfile); MainForm.Compiler.StandaloneConfig:=Saved; Command.Free;
  Edit.Text.Modified:=False; MainForm.EditorList.CloseEditor(Edit); MainForm.Project:=OpenProject;
 end;
end;

procedure WindowsToolsTest(const Config:TWindowsGameConfig; Native:TdevCompilerSet; Hooks:TCallbacks);
const Lines:array[0..11] of String=('#include <windows.h>','#include <stdio.h>','int suma(int a,int b)','{',
  '    int total = a + b;','    return total;','}','int main()','{','    int x = suma(2, 3);',
  '    printf("x=%d\n", x);','    return x + 2;');
var Command:TStringList; Source,Exe,Output,Key:String; Edit:TEditor; Port,I,OldDebug:Integer; Started:QWord; OpenProject:TProject;
  procedure WaitUntilPaused(Line:Integer; const Name:String);
  begin
   Started:=GetTickCount64;
   repeat Application.ProcessMessages; CheckSynchronize(10)
   until (MainForm.Debugger.Paused and PWatchVar(MainForm.Debugger.WatchVarList[0])^.Available and
     (Edit.Text.CaretY=Line)) or not MainForm.Debugger.Executing or (GetTickCount64-Started>90000);
   Check(MainForm.Debugger.Paused and (Edit.Text.CaretY=Line),Name+' (line '+IntToStr(Edit.Text.CaretY)+')');
  end;
begin
 Source:=Dir+'debug windows.cpp'; Output:='';
 for I:=0 to High(Lines) do Output:=Output+Lines[I]+LineEnding;
 AtomicWriteFile(Source,Output+'}'+LineEnding);
 Command:=TStringList.Create; OldDebug:=Native.GetOption('-g3');
 MainForm.Compiler.StandaloneConfig:=Config;
 OpenProject:=MainForm.Project; MainForm.Project:=nil; // a standalone file
 Edit:=MainForm.EditorList.NewEditor(Source,False,False);
 try
  // Completion: the headers of the compiler that builds the file
  Started:=GetTickCount64;
  MainForm.SelectParserTarget(Source); MainForm.CppParser.ParseFile(Source,False,True);
  WriteLn('Windows headers parsed in ',GetTickCount64-Started,' ms');
  Output:=MainForm.CppParser.GetHeaderFileName(Source,'#include <windows.h>');
  Check(FileExists(Output) and (Pos(ExtractFileDir(Config.Toolchain),Output)+Pos('mingw',LowerCase(Output))>0),
    'completion finds windows.h in the Windows compiler: '+Output);
  Check(Assigned(MainForm.CppParser.FindStatementOf('CreateWindowExA',nil)) and
    Assigned(MainForm.CppParser.FindStatementOf('WNDCLASSA',nil)),'completion knows Win32 functions and types');
  Output:=MainForm.CppParser.GetHeaderFileName(Source,'#include <graphics.h>');
  Check(FileExists(Output),'completion finds the included graphics.h');
  if MainForm.Compiler.WindowsTool('lldb-dap')='' then begin
   C.CompilerSet:=Native; C.StandaloneConfig:=Config; C.SourceFile:=Source; C.SelectCompatibility;
  end;
  if NoDebugger then begin WriteLn('[SKIP] Windows debugger: PENGUIN_TEST_NO_DEBUGGER'); Exit end;
  if C.WindowsTool('lldb-dap')='' then begin
   WriteLn('[SKIP] Windows debugger: this toolchain has no LLDB'); Exit;
  end;
  Native.SetOption('-g3',1); C.CompilerSet:=Native; C.StandaloneConfig:=Config; C.SourceFile:=Source;
  Check(C.Compile,'Windows build with debug information starts'); WaitCompile;
  Check(C.Succeeded,'Windows build with debug information links the debug server');
  Exe:=ChangeFileExt(Source,'.exe');
  MainForm.Debugger.AddWatchVar('b'); MainForm.Debugger.AddBreakPoint(6,Edit);
  Check(MainForm.Debugger.StartWindows(Exe,C.WindowsTool('lldb-dap'),Port),'the Windows debugger starts');
  Check(WindowsGameCommand(Config,Exe,'','',Command,Port)=wgOK,'command for the program under the debugger');
  Key:=Command[0]; Command.Delete(0);
  devExecutor.ExecuteAndWatch(Key,Command,Dir,nil);
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10)
  until MainForm.Debugger.Paused or not MainForm.Debugger.Executing or (GetTickCount64-Started>90000);
  Check(MainForm.Debugger.Paused and (Edit.Text.CaretY=10),'a Windows program pauses at the start of main');
  MainForm.Debugger.Continue; WaitUntilPaused(6,'a breakpoint stops the Windows program at its line');
  Key:=PWatchVar(MainForm.Debugger.WatchVarList[0])^.Node.Text;
  Check(Pos('3',Key)>0,'a watch shows the value of the Windows variable: '+Key);
  MainForm.Debugger.Finish;
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10)
  until (MainForm.Debugger.Paused and (Edit.Text.CaretY=10)) or not MainForm.Debugger.Executing or (GetTickCount64-Started>30000);
  Check(MainForm.Debugger.Paused and (Edit.Text.CaretY=10),'leaving a function returns to its caller');
  MainForm.Debugger.Next;
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10)
  until (MainForm.Debugger.Paused and (Edit.Text.CaretY=11)) or not MainForm.Debugger.Executing or (GetTickCount64-Started>30000);
  Check(MainForm.Debugger.Paused and (Edit.Text.CaretY=11),'stepping reaches the next line');
  MainForm.Debugger.Continue;
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until not MainForm.Debugger.Executing or (GetTickCount64-Started>30000);
  Check(not MainForm.Debugger.Executing and (Pos('7',MainForm.DebugOutput.Lines.Text)>0),
    'the session ends with the exit code of the Windows program');
  // Stop while it is paused
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until not devExecutor.Running or (GetTickCount64-Started>30000);
  Check(MainForm.Debugger.StartWindows(Exe,C.WindowsTool('lldb-dap'),Port),'a second Windows session starts');
  WindowsGameCommand(Config,Exe,'','',Command,Port); Key:=Command[0]; Command.Delete(0);
  devExecutor.ExecuteAndWatch(Key,Command,Dir,nil);
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until MainForm.Debugger.Paused or (GetTickCount64-Started>90000);
  MainForm.Debugger.Stop;
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until not devExecutor.Running or (GetTickCount64-Started>30000);
  Check(not devExecutor.Running,'Stop ends the paused Windows program');
 finally
  MainForm.Debugger.Stop; MainForm.Debugger.DeleteWatchVars(True); MainForm.Debugger.DeleteBreakPointsOf(Edit);
  Native.SetOption('-g3',OldDebug);
  Edit.Text.Modified:=False; MainForm.EditorList.CloseEditor(Edit); Command.Free;
  MainForm.Project:=OpenProject;
 end;
end;

function PortAnswers(Port:Integer):Boolean;
var S:LongInt; A:TInetSockAddr;
begin
 S:=fpSocket(AF_INET,SOCK_STREAM,0); FillChar(A,SizeOf(A),0); A.sin_family:=AF_INET; A.sin_port:=HToNs(Port); A.sin_addr:=StrToNetAddr('127.0.0.1');
 Result:=fpConnect(S,@A,SizeOf(A))=0; CloseSocket(S);
end;

// Run > Attach to process, with a Windows program that Penguin started
procedure WindowsAttachTest(Config:TWindowsGameConfig; Native:TdevCompilerSet);
var Command:TStringList; Source,Exe,Output,Key,Secret,Lldb:String; Edit:TEditor; Port,OldDebug,I,Before:Integer; OpenProject:TProject; Saved:TWindowsGameConfig; Started:QWord;
 procedure Launch(const Params:String); begin
  Port:=FreeLoopbackPort; Secret:=RandomKey; Command.Clear;
  Check((Length(Secret)=32) and (WindowsGameCommand(Config,Exe,Params,'',Command,Port,Secret)=wgOK),'the program can be started for a later attach');
  Key:=Command[0]; Command.Delete(0); devExecutor.ExecuteAndWatch(Key,Command,Dir,nil); Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until (GetTickCount64-Started>60000) or PortAnswers(Port);
  Sleep(1500);
 end;
 function WatchesKnown:Boolean; var K:Integer; begin Result:=True; for K:=0 to MainForm.Debugger.WatchVarList.Count-1 do Result:=Result and PWatchVar(MainForm.Debugger.WatchVarList[K])^.Available end;
 procedure Settle(Wanted:Boolean; const Name:String); begin
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until (MainForm.Debugger.Paused=Wanted) or not MainForm.Debugger.Executing or (GetTickCount64-Started>90000);
  Started:=GetTickCount64; repeat Application.ProcessMessages; CheckSynchronize(10) until ((GetTickCount64-Started>700) and (MainForm.Debugger.Paused=Wanted) and (not Wanted or WatchesKnown)) or not MainForm.Debugger.Executing or (GetTickCount64-Started>90000);
  if MainForm.Debugger.Paused<>Wanted then WriteLn(MainForm.DebugOutput.Lines.Text);
  Check(MainForm.Debugger.Executing and (MainForm.Debugger.Paused=Wanted),Name);
 end;
 function Watch(Index:Integer):String; begin Result:=PWatchVar(MainForm.Debugger.WatchVarList[Index])^.Node.Text; WriteLn('watch ',Result,' line ',Edit.Text.CaretY) end;
begin
 Lldb:=''; Source:=Dir+'adjuntar.cpp'; Exe:=ChangeFileExt(Source,'.exe'); Config.Mode:=cmWindows; Config.Enabled:=True;
 Check(CopyFile(SourceRoot+'/Source/Tests/SafetyTest/fixtures/attach.cpp',Source),'attach fixture');
 Command:=TStringList.Create; OldDebug:=Native.GetOption('-g3'); Saved:=MainForm.Compiler.StandaloneConfig;
 OpenProject:=MainForm.Project; MainForm.Project:=nil; Edit:=MainForm.EditorList.NewEditor(Source,False,False);
 try
  Native.SetOption('-g3',1); C.CompilerSet:=Native; C.StandaloneConfig:=Config; C.Target:=ctFile; C.SourceFile:=Source;
  Check(C.Compile,'attach fixture build starts'); WaitCompile; Check(C.Succeeded,'attach fixture builds with debug information');
  if NoDebugger then begin WriteLn('[SKIP] attach to a Windows program: PENGUIN_TEST_NO_DEBUGGER'); Exit end;
  Lldb:=C.WindowsTool('lldb-dap'); if Lldb='' then begin WriteLn('[SKIP] attach to a Windows program: this toolchain has no LLDB'); Exit end;
  // The loop
  Launch(''); Check(devExecutor.Running,'the program runs without waiting for a debugger');
  Before:=DialogCount; Check(not MainForm.Debugger.AttachWindows(Exe,Lldb,Port,RandomKey) and (DialogCount=Before+1) and devExecutor.Running,'a wrong key is refused and the program goes on');
  MainForm.Debugger.AddWatchVar('vueltas'); MainForm.Debugger.AddWatchVar('limite');
  Check(MainForm.Debugger.AttachWindows(Exe,Lldb,Port,Secret),'the debugger attaches'); Settle(True,'an endless loop stops');
  Check((Edit.Text.CaretY in [13,14]) and (Pos('1000',Watch(1))>0) and (Pos('vueltas',Watch(0))>0),'at its line, with its variables'); Output:=Watch(0);
  for I:=1 to 3 do begin MainForm.Debugger.Next; Settle(True,'steps'); Check(Edit.Text.CaretY in [13,14,15],'inside the loop, line '+IntToStr(Edit.Text.CaretY)) end;
  MainForm.Debugger.Continue; Settle(False,'the program goes on'); Check(devExecutor.Running,'and runs');
  MainForm.Debugger.AddBreakPoint(14,Edit); Settle(True,'a new breakpoint stops it'); Check(Edit.Text.CaretY=14,'at the breakpoint');
  MainForm.Debugger.DeleteBreakPointsOf(Edit); MainForm.Debugger.Stop;
  Started:=GetTickCount64; repeat Application.ProcessMessages; CheckSynchronize(10) until GetTickCount64-Started>2000;
  Check(devExecutor.Running and not MainForm.Debugger.Executing,'leaving the debugger does not end the program');
  // Again, and to the end
  MainForm.Debugger.AddWatchVar('salir'); Check(MainForm.Debugger.AttachWindows(Exe,Lldb,Port,Secret),'it can be attached to again'); Settle(True,'and stops again');
  MainForm.Debugger.Assign('salir','1'); MainForm.Debugger.Continue; Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until not MainForm.Debugger.Executing or (GetTickCount64-Started>60000);
  Check(Pos('7',MainForm.DebugOutput.Lines.Text)>0,'its loop can be ended by changing a variable');
  Started:=GetTickCount64; repeat Application.ProcessMessages; CheckSynchronize(10) until not devExecutor.Running or (GetTickCount64-Started>30000);
  Check(not devExecutor.Running,'and the program ends');
  // Inside Windows
  MainForm.Debugger.DeleteWatchVars(True); MainForm.Debugger.AddWatchVar('total'); MainForm.Debugger.AddWatchVar('segundos');
  Launch('300'); Check(MainForm.Debugger.AttachWindows(Exe,Lldb,Port,Secret),'the debugger attaches to a program that waits'); Settle(True,'it stops');
  Check((Edit.Text.CaretY=21) and (Pos('600',Watch(0))>0) and (Pos('300',Watch(1))>0),'and shows the line that waits, with its variables');
  MainForm.Debugger.Next; Settle(False,'a step waits for Windows, as the program does');
  MainForm.Debugger.Pause; Settle(True,'Pause stops it too'); Check(Edit.Text.CaretY=21,'at the same line');
  MainForm.Debugger.Stop; devExecutor.Reset; Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until not devExecutor.Running or (GetTickCount64-Started>30000);
  Check(not devExecutor.Running,'Stop execution ends it');
  Launch('20'); Check(MainForm.Debugger.AttachWindows(Exe,Lldb,Port,Secret),'a short wait'); Settle(True,'also stops'); Check(Edit.Text.CaretY=21,'at the wait');
  MainForm.Debugger.Next; Started:=GetTickCount64; repeat Application.ProcessMessages; CheckSynchronize(10) until GetTickCount64-Started>500; Settle(True,'the step ends when Windows returns');
  Check(Edit.Text.CaretY=22,'at the next line'); MainForm.Debugger.Next; Settle(True,'and another'); Check((Edit.Text.CaretY=23) and (Pos('41',Watch(0))>0),'runs it');
 finally
  MainForm.Debugger.Stop; MainForm.Debugger.DeleteWatchVars(True); MainForm.Debugger.DeleteBreakPointsOf(Edit); if devExecutor.Running then devExecutor.Reset;
  Native.SetOption('-g3',OldDebug); MainForm.Compiler.StandaloneConfig:=Saved; Command.Free;
  Edit.Text.Modified:=False; MainForm.EditorList.CloseEditor(Edit); MainForm.Project:=OpenProject;
 end;
end;

// The same from the menus: Run, and then Attach to process. A window project has no terminal
procedure WindowsAttachMenuTest(Config:TWindowsGameConfig);
var Folder:String; Started:QWord; Project:TProject; Before:Integer;
 procedure Wait(Condition,Milliseconds:Integer); begin
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10)
  until ((Condition=0) and not MainForm.Compiler.Compiling) or ((Condition=1) and MainForm.Debugger.Paused) or ((Condition=2) and not devExecutor.Running) or (GetTickCount64-Started>Milliseconds);
 end;
begin
 if NoDebugger or not FileExists(ExtractFilePath(ExpandFileName(Config.Toolchain)+'/bin/')+'lldb-dap') then Exit;
 Folder:=Dir+'adjuntar menu/'; ForceDirectories(Folder); Check(CopyFile(SourceRoot+'/Source/Tests/SafetyTest/fixtures/attach.cpp',Folder+'main.cpp'),'attach project');
 AtomicWriteFile(Folder+'Adjuntar.dev','[Project]'+LineEnding+'FileName=Adjuntar.dev'+LineEnding+'Name=Adjuntar'+LineEnding+'Type=0'+LineEnding+'Ver=2'+LineEnding+'IsCpp=1'+LineEnding+'UnitCount=1'+LineEnding+LineEnding+
  '[Unit1]'+LineEnding+'FileName=main.cpp'+LineEnding+'CompileCpp=1'+LineEnding+'Compile=1'+LineEnding+'Link=1'+LineEnding+'Priority=1000'+LineEnding);
 MainForm.Show; MainForm.actCloseAllExecute(nil); MainForm.OpenProject(Folder+'Adjuntar.dev'); Project:=MainForm.Project;
 try
  Config.Mode:=cmWindows; Config.Enabled:=True; Project.Options.WindowsGame:=Config; Project.SetCompilerOption('-g3',1); Project.OpenUnit(0).Activate; Check(Project.GetCompilerOption('-g3')=1,'a project without saved options can turn one on');
  MainForm.actCompileExecute(nil); Wait(0,90000); Check(MainForm.Compiler.Succeeded and FileExists(Project.Executable),'the project builds with debug information');
  MainForm.actAttachProcess.Update; Check(MainForm.actAttachProcess.Enabled and not MainForm.Compiler.CanAttachWindows,'nothing to attach to yet');
  Before:=DialogCount; MainForm.actAttachProcessExecute(nil); Check((DialogCount=Before+1) and (LastDialog=Lang[80111]),'and it says how');
  MainForm.actRunExecute(nil); Wait(9,4000); Check(devExecutor.Running,'Run starts it');
  MainForm.actAttachProcess.Update; Check(MainForm.actAttachProcess.Enabled and MainForm.Compiler.CanAttachWindows,'the menu can attach to it');
  Started:=GetTickCount64; repeat Application.ProcessMessages; CheckSynchronize(50) until PortAnswers(MainForm.Compiler.AttachPort) or (GetTickCount64-Started>120000); Wait(9,2000); // Wine starts
  MainForm.actAttachProcessExecute(nil); Wait(1,90000); Check(MainForm.Debugger.Paused,'and stops its loop'); MainForm.actAttachProcess.Update; Check(not MainForm.actAttachProcess.Enabled,'only once');
  MainForm.Debugger.Stop; Check(devExecutor.Running,'it goes on without the debugger'); MainForm.actStopExecuteExecute(nil); Wait(2,30000);
  Check(not devExecutor.Running and not MainForm.Compiler.CanAttachWindows,'until it is stopped');
  Project.SetCompilerOption('-g3',0); MainForm.actRebuildExecute(nil); Wait(0,90000); MainForm.actRunExecute(nil); Wait(9,3000);
  Check(devExecutor.Running and not MainForm.Compiler.CanAttachWindows,'a program without debug information opens no port'); MainForm.actStopExecuteExecute(nil); Wait(2,30000);
 finally MainForm.Debugger.Stop; if devExecutor.Running then devExecutor.Reset; Project.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.actCloseAllExecute(nil) end;
end;

// Only these, with an environment that is installed already
procedure QuickAttachTest;
var Config:TWindowsGameConfig;
begin
 DiscoverWindowsGameConfig(IncludeTrailingPathDelimiter(GetEnvironmentVariable('PENGUIN_RESOURCES_DATA')),Config);
 Config.Toolchain:=GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN'); Config.Runner:=GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_RUNNER'); Config.Prefix:=GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_PREFIX');
 C:=TProbeCompiler.Create; try MainForm.Show; C.Target:=ctFile; WindowsToolsTest(Config,devCompilerSets.CompilationSet,nil); WindowsAttachMenuTest(Config); WindowsAttachTest(Config,devCompilerSets.CompilationSet) finally C.Free end;
end;

procedure MenuAttach; // with what WindowsBuildTests installed
var Config:TWindowsGameConfig;
begin
 if GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN')='' then Exit;
 DiscoverWindowsGameConfig(Dir+'resources/',Config);
 Config.Toolchain:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN')); Config.Runner:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_RUNNER')); Config.Prefix:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_PREFIX'));
 WindowsAttachMenuTest(Config);
end;

procedure WindowsBuildTests;
const PlatformHeader = '#include <winsock2.h>'+#10+
  '#/**/include /* Windows API */ <windows.h>'+#10+
  '#include <conio.h>'+#10+'#include <conio2.h>'+#10+'#include <mmsystem.h>';
var Config:TWindowsGameConfig; ProjectCopy:TProject; Commands,Text:TStringList;
  Repo,Resources,Probe,Marker,Output,OldDir,ManagedPrefix,Server:String; Recovery:TSearchRec; Monitor:TTimer; Watcher:TCallbacks; Native:TdevCompilerSet;
  procedure RunProbe(const Executable,Page:String);
  var Exe:String;
  begin
    Marker:=Dir+'runtime-marker'; DeleteFile(Marker);
    Check(WindowsGameCommand(Config,Executable,'','',Commands)=wgOK,'Windows probe command');
    Exe:=Commands[0]; Commands.Delete(0); Commands.Add(Marker); Commands.Add(Page);
    Check(RunCommand(Exe,Commands.ToStringArray,Output) and FileExists(Marker),
      'compiled executable has the selected CRT console profile');
  end;
begin
 if GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN')='' then begin
  WriteLn('[SKIP] Windows compiler integration: no test toolchain configured'); Exit;
 end;
 Repo:=SourceRoot; OldDir:=GetCurrentDir; Resources:=Dir+'resources/'; ProjectCopy:=nil;
 ForceDirectories(Resources+'Compat/windows/tools/bin');
 fpSymlink(PChar(ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_MAKE'))),
  PChar(Resources+'Compat/windows/tools/bin/make'));
 Check(CopyFile(Repo+'/Compat/windows/console-startup.c',Resources+'Compat/windows/console-startup.c'),'copy console support fixture');
 Check(CopyFile(Repo+'/Compat/windows/self-test.cpp',Resources+'Compat/windows/self-test.cpp'),'copy setup self-test fixture');
 ForceDirectories(Resources+'Compat/windows/include');
 Check(CopyFile(Repo+'/Compat/windows/include/conio.h',Resources+'Compat/windows/include/conio.h') and
   CopyFile(Repo+'/Compat/windows/include/conio2.h',Resources+'Compat/windows/include/conio2.h') and
   CopyFile(Repo+'/Compat/windows/include/graphics.h',Resources+'Compat/windows/include/graphics.h'),
   'copy Windows conio and graphics headers into the selected environment');
 Check(CopyFile(Repo+'/Compat/windows/debug-server.c',Resources+'Compat/windows/debug-server.c'),'copy debug server fixture');
 Check(fpSymlink(PChar(ExpandFileName(Repo+'/Compat/windows/include-case')),PChar(Resources+'Compat/windows/include-case'))=0,
   'link the header spellings into the selected environment');
 ForceDirectories(Resources+'Compat/common/include/penguin');
 Check(CopyFile(Repo+'/Compat/common/include/penguin/colors.h',Resources+'Compat/common/include/penguin/colors.h') and
   CopyFile(Repo+'/Compat/common/include/penguin/console_scan.h',Resources+'Compat/common/include/penguin/console_scan.h') and
   CopyFile(Repo+'/Compat/common/include/penguin/bgi.h',Resources+'Compat/common/include/penguin/bgi.h') and
   CopyFile(Repo+'/Compat/common/include/penguin/text_screen.h',Resources+'Compat/common/include/penguin/text_screen.h'),
   'copy shared palette names into the selected environment');
 ForceDirectories(Resources+'Compat/common/profile');
 Check(CopyFile(Repo+'/Compat/common/profile/profile.c',Resources+'Compat/common/profile/profile.c') and
   CopyFile(Repo+'/Compat/common/profile/profile.h',Resources+'Compat/common/profile/profile.h'),'copy the profile sources');
 ForceDirectories(Resources+'Compat/common/include/bits');
 Check(CopyFile(Repo+'/Compat/common/include/bits/stdc++.h',Resources+'Compat/common/include/bits/stdc++.h'),
   'copy shared C++ header into the selected environment');
 DiscoverWindowsGameConfig(Resources,Config); Config.Mode:=cmWindows; Config.Enabled:=True;
 Config.Toolchain:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN'));
 Config.Runner:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_RUNNER'));
 Config.Prefix:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_PREFIX'));
 Native:=devCompilerSets.DefaultSet;
 ManagedPrefix:=WindowsDefaultPrefix(GetUserDataDir); ForceDirectories(ManagedPrefix);
 AtomicWriteFile(ManagedPrefix+'/partial-user-data','preserve this');
 Server:=ExtractFilePath(Config.Runner)+'wineserver';
 Check(RunCommand('/usr/bin/env',['WINEPREFIX='+ManagedPrefix,Server,'-p10'],Output),'start an isolated server for partial-prefix recovery');
 Config.Prefix:='';
 Monitor:=TTimer.Create(nil); Watcher:=TCallbacks.Create;
 Monitor.Interval:=50; Monitor.OnTimer:=Watcher.CancelSetupOnError; Monitor.Enabled:=True;
 Check(EnsureWindowsEnvironment(Config,GetUserDataDir,True),'partial prefix recovers through the real setup worker');
 Check(WindowsEnvironmentIsReady(Config,GetUserDataDir),'recovered environment passes the real self-test');
 Check(FindFirst(ManagedPrefix+'.incomplete-*',faDirectory,Recovery)=0,'partial prefix has a recovery backup');
 Check(FileExists(ExtractFilePath(ManagedPrefix)+Recovery.Name+'/partial-user-data'),'recovery backup preserves the original data'); FindClose(Recovery);
 Config.Prefix:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_PREFIX'));
 Commands:=TStringList.Create; Text:=TStringList.Create; Hooks:=TCallbacks.Create;
 try
  Probe:=Dir+'stand alone $(touch injected).cpp';
  // <Windows.h>: on Linux only the compatibility spelling can resolve it.
  Text.Text := '#include <Windows.h>'+LineEnding+'#include <stdio.h>'+LineEnding+
    '#include <stdlib.h>'+LineEnding+'#include <wchar.h>'+LineEnding+'#include <locale.h>'+LineEnding+'#include <string.h>'+LineEnding+
    'int main(int n,char **v){ wchar_t w=0; if(n<3)return 9; '+
    'if(atoi(v[2])==0){if(strcmp(setlocale(LC_CTYPE,0),"C"))return 5;}else if(atoi(v[2])==437){if(mbtowc(&w,"\xda",1)!=1||w!=0x250c)return 8;}'+
    // GCC's MSVCRT has no UTF-8 locale; only the included UCRT toolchain can pass this one.
    LineEnding+'#ifdef _UCRT'+LineEnding+
    'else {if(mbtowc(&w,"\xc3\xb1",2)!=2||w!=0xf1)return 7;}'+
    LineEnding+'#endif'+LineEnding+
    'FILE*f=fopen(v[1],"wb");if(!f)return 6;fputs("CONSOLE_BUILD_OK",f);fclose(f);return 0;}';
  Text.SaveToFile(Probe);
  C:=TProbeCompiler.Create;
  try
   C.CompilerSet:=Native; C.StandaloneConfig:=Config; C.Target:=ctFile; C.SourceFile:=Probe;
   C.OnCompSuccess:=Hooks.Success; C.OnCompEnd:=Hooks.Finish; C.OnLogEntry:=Hooks.Log; C.OnOutput:=Hooks.Diagnostic;
   Check(C.Compile,'standalone Windows compilation starts'); WaitCompile;
   Check(C.Succeeded and FileExists(ChangeFileExt(Probe,'.exe')),'standalone Windows console support links');
   RunProbe(ChangeFileExt(Probe,'.exe'),'65001');
   Check(not FileExists(Dir+'injected'),'console build preserves literal shell metacharacters');
   Config.ConsoleProfile:=wcOEM437; C.StandaloneConfig:=Config;
   Check(C.Compile,'standalone OEM compilation starts'); WaitCompile;
   Check(C.Succeeded,'standalone OEM console support links'); RunProbe(ChangeFileExt(Probe,'.exe'),'437');
   Config.ConsoleProfile:=wcProgram; C.StandaloneConfig:=Config;
   Check(C.Compile,'standalone program-controlled build starts'); WaitCompile;
   Check(C.Succeeded,'program-controlled standalone links'); RunProbe(ChangeFileExt(Probe,'.exe'),'0');
   Config.ConsoleProfile:=wcOEM437;
  finally C.Free end;
  ProjectCopy:=TProject.Create(Dir+'Windows console.dev','Console integration'); MainForm.Project:=ProjectCopy;
  ProjectCopy.Options.WindowsGame:=Config; ProjectCopy.Options.typ:=dptCon; ProjectCopy.Options.useGPP:=True;
  ProjectCopy.Options.CompilerSet:=devCompilerSets.DefaultSetIndex;
  ProjectCopy.Options.CompilerOptions:=Copy(Native.INIOptions); ProjectCopy.Options.ObjectOutput:=Dir+'obj with spaces';
  ProjectCopy.AddUnit(Probe,ProjectCopy.Node,False); ProjectCopy.ResolveCompatibility;
  C:=TProbeCompiler.Create;
  try
   C.CompilerSet:=Native; C.Project:=ProjectCopy; C.Target:=ctProject;
   C.OnCompSuccess:=Hooks.Success; C.OnCompEnd:=Hooks.Finish; C.OnLogEntry:=Hooks.Log; C.OnOutput:=Hooks.Diagnostic;
   Check(C.Compile,'Windows project compilation starts'); WaitCompile;
   Check(C.Succeeded,'generated Makefile builds console support'); RunProbe(ProjectCopy.Executable,'437');
   ProjectCopy.Options.WindowsGame.ConsoleProfile:=wcUTF8; Config.ConsoleProfile:=wcUTF8;
   Check(C.Compile,'Windows project profile change starts'); WaitCompile;
   Check(C.Succeeded,'profile change relinks the Windows project'); RunProbe(ProjectCopy.Executable,'65001');
   ProjectCopy.Options.WindowsGame.ConsoleProfile:=wcProgram; Config.ConsoleProfile:=wcProgram;
   Check(C.Compile,'project program-controlled build starts'); WaitCompile;
   Check(C.Succeeded,'program-controlled project relinks without startup support'); RunProbe(ProjectCopy.Executable,'0');
   Text.Text := '#include <windows.h>'+LineEnding+
     '#include <bits/stdc++.h>'+LineEnding+'#include <math.h>'+LineEnding+'#include <stdlib.h>'+LineEnding+
     'int main(int n,char**v){if(n<2||!GetCurrentProcessId()||fabs(sqrt(81.)-9.)>1e-6)return 1;'+
     'std::vector<int>a{1,2,3};if(std::accumulate(a.begin(),a.end(),0)!=6)return 2;'+
     'void*p=malloc(8);if(!p)return 3;free(p);(void)_kbhit();'+
     'clrscr();gotoxy(1,1);textcolor(7);textbackground(0);(void)wherex();(void)wherey();'+
     'HANDLE e=CreateEventA(0,TRUE,FALSE,0);if(!e)return 4;SetEvent(e);'+
     'if(WaitForSingleObject(e,1000)!=WAIT_OBJECT_0)return 5;CloseHandle(e);'+
     'HDC dc=CreateCompatibleDC(0);if(!dc)return 7;DeleteDC(dc);'+
     'TIMECAPS tc;if(timeGetDevCaps(&tc,sizeof(tc))!=TIMERR_NOERROR)return 8;'+
     'WSADATA wd;if(WSAStartup(MAKEWORD(2,2),&wd))return 9;'+
     'SOCKET s=socket(AF_INET,SOCK_DGRAM,IPPROTO_UDP);if(s==INVALID_SOCKET)return 10;'+
     'closesocket(s);WSACleanup();'+
     'FILE*f=fopen(v[1],"wb");if(!f)return 6;fputs("WINDOWS_HEADERS_OK",f);fclose(f);return 0;}';
   ForceDirectories(Dir+'Windows headers');
   AtomicWriteFile(Dir+'Windows headers/platform-api.h',PlatformHeader);
   Text.Text:=StringReplace(Text.Text,'#include <windows.h>','#include <platform-api.h>',[]);
   Text.SaveToFile(Probe);
   ProjectCopy.Options.Includes.Add('Windows headers');
   ProjectCopy.Options.WindowsGame.Mode:=cmAutomatic;
   ProjectCopy.ResolveCompatibility;
   Check(ProjectCopy.Options.WindowsGame.Enabled,'Automatic project detects Windows in a custom include directory');
   Check(C.RebuildAll,'combined Windows and standard header project rebuild starts'); WaitCompile;
   Check(C.Succeeded,'Windows project finds bits in its selected resource directory');
   RunProbe(ProjectCopy.Executable,'0');
   Check(Trim(ReadText(Marker))='WINDOWS_HEADERS_OK',
     'Windows API, GDI, WinMM, Winsock and standard libraries execute together');
   C.Clean; WaitCompile;
   Check(not FileExists(ProjectCopy.Executable+'.penguin-console.win.o'),'Clean removes console support from an earlier profile');
  finally C.Free end;
  // A standalone source follows local headers without project include settings.
  Text.Text:=StringReplace(Text.Text,'#include <platform-api.h>','#include "platform-api.h"',[]);
  Text.SaveToFile(Probe);
  AtomicWriteFile(Dir+'platform-api.h',PlatformHeader);
  Config.Mode:=cmAutomatic; Config.ConsoleProfile:=wcProgram;
  C:=TProbeCompiler.Create;
  try
   C.CompilerSet:=Native; C.StandaloneConfig:=Config; C.Target:=ctFile; C.SourceFile:=Probe;
   C.OnCompSuccess:=Hooks.Success; C.OnCompEnd:=Hooks.Finish; C.OnLogEntry:=Hooks.Log; C.OnOutput:=Hooks.Diagnostic;
   Check(C.SelectCompatibility and C.WindowsActive,'Automatic standalone follows a local Windows header');
   Check(C.Compile,'Automatic standalone Windows compilation starts'); WaitCompile;
   Check(C.Succeeded,'standalone finds shared bits in the selected environment');
   RunProbe(ChangeFileExt(Probe,'.exe'),'0');
   Check(Trim(ReadText(Marker))='WINDOWS_HEADERS_OK','Automatic standalone executes Windows and standard APIs');
   C.CompilerSet:=Native; C.SourceFile:=Dir+'conio c.c';
   AtomicWriteFile(C.SourceFile,'#include <conio2.h>'+LineEnding+'#include <stdio.h>'+LineEnding+
     'int main(int n,char**v){if(n<2)return 1;clrscr();gotoxy(2,2);'+
     'textcolor(YELLOW);textbackground(BLUE);(void)wherex();(void)wherey();'+
     'FILE*f=fopen(v[1],"wb");if(!f)return 2;fputs("CONIO_C_OK",f);fclose(f);return 0;}');
   Check(C.Compile,'C standalone selects Windows from conio2 and starts compilation'); WaitCompile;
   Check(C.Succeeded,'C compiler finds the Windows conio extension');
   RunProbe(ChangeFileExt(C.SourceFile,'.exe'),'0');
   Check(Trim(ReadText(Marker))='CONIO_C_OK','C standalone executes with the conio extension');
   C.CompilerSet:=Native; C.SourceFile:=Dir+'graphics.cpp';
   AtomicWriteFile(C.SourceFile,'#include <graphics.h>'+LineEnding+'#include <stdio.h>'+LineEnding+
     'int main(int n,char**v){int gd=DETECT,gm;if(n<2)return 1;initgraph(&gd,&gm,"");'+
     'if(graphresult()!=grOk)return 2;setcolor(RED);circle(100,100,50);if(getpixel(150,100)!=RED)return 3;closegraph();'+
     'FILE*f=fopen(v[1],"wb");if(!f)return 4;fputs("GRAPHICS_OK",f);fclose(f);return 0;}');
   Check(C.Compile,'graphics.h standalone selects Windows and starts compilation'); WaitCompile;
   Check(C.Succeeded,'graphics.h standalone links without extra libraries');
   RunProbe(ChangeFileExt(C.SourceFile,'.exe'),'0');
   Check(Trim(ReadText(Marker))='GRAPHICS_OK','graphics.h program opens its window and draws');
   C.CompilerSet:=Native; C.SourceFile:=Dir+'pausa.cpp';
   AtomicWriteFile(C.SourceFile,'#include <cstdlib>'+LineEnding+'int main(){system("pause");}');
   Check(C.SelectCompatibility and C.WindowsActive,'system("pause") alone selects Windows when its environment exists');
   Check(C.Compile,'system("pause") standalone starts compilation'); WaitCompile;
   Check(C.Succeeded,'system("pause") standalone compiles for Windows');
   C.CompilerSet:=Native;
   AtomicWriteFile(C.SourceFile,'#ifdef _WIN32'+LineEnding+'#include <windows.h>'+LineEnding+'#endif'+LineEnding+'int main(){return 0;}');
   Check(C.SelectCompatibility and not C.WindowsActive,'windows.h behind #ifdef _WIN32 keeps portable code native');
   C.SourceFile:=Probe;
   // Each IDE build action supplies its selected base compiler profile again.
   C.CompilerSet:=Native;
   Config.Mode:=cmNative; C.StandaloneConfig:=Config;
   Check(C.SelectCompatibility and not C.WindowsActive,'explicit Native overrides Windows header detection');
   AtomicWriteFile(Probe,'#include <bits/stdc++.h>'+LineEnding+'#include <math.h>'+LineEnding+
     '#include <stdlib.h>'+LineEnding+'int main(){return 0;}');
   Config.Mode:=cmAutomatic; C.StandaloneConfig:=Config;
   Check(C.SelectCompatibility and not C.WindowsActive,'portable standard headers keep Automatic standalone native');
   WindowsGCCNoticeTest(Config);
   WindowsToolsTest(Config,Native,Hooks);
   WindowsProfileTest(Config,Native);
   WindowsAttachTest(Config,Native);
  finally C.Free end;
 finally
  MainForm.Project:=nil; ProjectCopy.Free; Commands.Free; Text.Free; Hooks.Free;
  RunCommand('/usr/bin/env',['WINEPREFIX='+ManagedPrefix,Server,'-k'],Output);
  RunCommand('/usr/bin/env',['WINEPREFIX='+ManagedPrefix,Server,'-w'],Output);
  Monitor.Free; Watcher.Free;
  SetCurrentDir(OldDir);
 end;
end;

procedure LegacyResourceMigrationTest;
var Legacy:TProject; Before,Backup,Name:String; Ini:TMemIniFile;
begin
 Name:=Dir+'legacy-resources.dev'; Backup:=Name+'.bak';
 AtomicWriteFile(Dir+'resource with spaces.rc','1 RCDATA { 1 }');
 AtomicWriteFile(Name,'[Project]'+LineEnding+'Name=Legacy'+LineEnding+'Ver=2'+LineEnding+
  'Type=1'+LineEnding+'UnitCount=1'+LineEnding+
  'Resources="dialog.RC";"resource with spaces.rc";;'+LineEnding+
  '[Unit1]'+LineEnding+'FileName=resource-main.cpp'+LineEnding+'Compile=1'+LineEnding+'Link=1'+LineEnding);
 AtomicWriteFile(Backup,'existing user backup'); Before:=ReadText(Name);
 Legacy:=TProject.Create(Name,DEV_INTERNAL_OPEN); MainForm.Project:=Legacy;
 try
  Check((Legacy.Units.Count=3) and (ExtractFileName(Legacy.Units[1].FileName)='dialog.RC') and
   (ExtractFileName(Legacy.Units[2].FileName)='resource with spaces.rc'),
   'legacy resources become numbered units and preserve spaces');
  Check((ReadText(Name)=Before) and (Trim(ReadText(Backup))='existing user backup'),
   'opening legacy resource project preserves its file and existing backup');
  Check(Legacy.SaveAll,'explicit save commits the migrated resource units');
 finally MainForm.Project:=nil; Legacy.Free end;
 Ini:=TMemIniFile.Create(Name);
 try
  Check((Ini.ReadInteger('Project','UnitCount',0)=3) and (Ini.ReadString('Project','Icon','missing')='') and not Ini.ValueExists('Project','Resources') and
   (Ini.ReadString('Unit2','FileName','')='dialog.RC') and
   (Ini.ReadString('Unit3','FileName','')='resource with spaces.rc'),
   'saved legacy project retains all resources in valid UnitN sections');
 finally Ini.Free end;
 Legacy:=TProject.Create(Name,DEV_INTERNAL_OPEN); MainForm.Project:=Legacy;
 try Check(Legacy.Units.Count=3,'reopening migrated resource project does not duplicate units');
 finally MainForm.Project:=nil; Legacy.Free end;
end;

procedure LegacyResourceTests;
var Proj:TProject; Builder:TCompiler; Hook:TCallbacks; Config:TWindowsGameConfig;
    Ini:TMemIniFile; OriginalDir,Makefile,Custom:String; I:Integer;
 procedure WaitBuilder;
 var Start:QWord;
 begin
  Start:=GetTickCount64;
  while Builder.Compiling and (GetTickCount64-Start<60000) do CheckSynchronize(10);
  Check(not Builder.Compiling,'resource regression compiler completes');
 end;
begin
 Check(MainForm.FindComponent('ImportItem')=nil,'incomplete importer has no menu entry');
 Check((MainForm.FindComponent('actRunTests')=nil) and (MainForm.FindComponent('actDonate')=nil),
   'obsolete test and donation actions are not loaded');
 OriginalDir:=GetCurrentDir; Hook:=TCallbacks.Create; Builder:=TCompiler.Create;
 Proj:=TProject.Create(Dir+'resources.dev','Resources'); MainForm.Project:=Proj;
 try
  ForceDirectories(Dir+'build caller');
  Check(SetCurrentDir(Dir+'build caller'), 'enter a directory outside the build project');
  ForceDirectories(Dir+'project headers');
  AtomicWriteFile(Dir+'project headers/value.h', '#define EXIT_VALUE 0');
  AtomicWriteFile(Dir+'resource-main.cpp', '#include <value.h>'+LineEnding+'int main() { return EXIT_VALUE; }');
  Proj.Options.Includes.Add('project headers');
  Proj.Options.ObjectOutput := 'object files';
  Proj.Options.ExeOutput := 'built programs';
  AtomicWriteFile(Dir+'dialog.RC','1 RCDATA { 1 }');
  AtomicWriteFile(Dir+'linked.RES','resource bytes');
  Proj.AddUnit(Dir+'resource-main.cpp',Proj.Node,False);
  Proj.AddUnit(Dir+'dialog.RC',Proj.Node,False);
  Proj.AddUnit(Dir+'linked.RES',Proj.Node,False);
  Proj.Units[2].Compile:=False; Proj.Units[2].Link:=False;
  Config:=Proj.Options.WindowsGame; Config.Mode:=cmNative; Config.Enabled:=False;
  Proj.Options.WindowsGame:=Config; Proj.Options.useGPP:=True;
  Builder.CompilerSet:=devCompilerSets.CompilationSet; Builder.Target:=ctProject;
  Builder.Project:=Proj; Builder.OnLogEntry:=Hook.Log; Builder.OnCompSuccess:=Hook.Success;
  MainForm.ScanActiveProject;
  Check(MainForm.CppParser.GetHeaderFileName(Dir+'resource-main.cpp','#include <value.h>')=
    Dir+'project headers/value.h', 'parser resolves project-relative headers from another working directory');
  MainForm.Project:=nil;
  MainForm.ScanActiveProject;
  Check(MainForm.CppParser.GetHeaderFileName(Dir+'resource-main.cpp','#include <value.h>')='value.h',
    'standalone parser discards include paths from the closed project');
  MainForm.Project:=Proj;
  Makefile:=Dir+DEV_MAKE_FILE; AtomicWriteFile(Makefile,'previous makefile');
  SetReply(mrOK);
  Check(not Builder.Compile,'native project rejects an active RC instead of skipping it');
  Check((Pos('dialog.RC',LastDialog)>0) and not Builder.Compiling and not Builder.Succeeded and
    (Builder.ErrorCount=1) and (Hook.Successes=0),'resource rejection is visible and cannot trigger Run');
  Check(not Builder.RebuildAll,'Rebuild also rejects unsupported resources before cleaning');
  Builder.BuildMakeFile;
  Check(Trim(ReadText(Makefile))='previous makefile','rejected resource generation preserves existing Makefile');
  Proj.Units[1].Compile:=False; Proj.Units[2].Link:=True;
  Check(not Builder.Compile,'precompiled RES requested for linking is not silently dropped');
  Proj.Units[2].Link:=False;
  Proj.Options.ObjFiles.Add('linked.RES');
  Check(not Builder.Compile,'resource listed as an extra linker input is not silently dropped');
  Proj.Options.ObjFiles.Clear;
  Proj.Options.PrivateResource:='legacy_private.rc'; Proj.Options.Icon:='legacy.ico';
  Proj.Options.ResourceIncludes.Add('legacy-includes');
  Proj.Options.IncludeVersionInfo:=True; Proj.Options.SupportXPThemes:=True;
  Proj.Options.VersionInfo.AutoIncBuildNr:=True; Proj.Options.VersionInfo.Build:=7;
  Hook.LogText:='';
  Check(Builder.Compile,'native project with inactive resources can compile');
  WaitBuilder;
  Check(Builder.Succeeded and FileExists(Proj.Executable),'native source still builds with preserved Windows metadata');
  Check((ExtractFileName(GetCurrentDir)='build caller') and DirectoryExists(Dir+'object files') and
    not DirectoryExists('object files') and not DirectoryExists('built programs'),
    'generating and running make preserves the IDE directory and creates outputs beside the project');
  Proj.Options.typ := dptStat;
  Check(Builder.Compile, 'static library build starts from outside the project');
  WaitBuilder;
  Check(Builder.Succeeded and FileExists(Proj.Executable), 'static library is built in project output');
  Proj.Options.typ := dptDyn;
  Check(Builder.Compile, 'shared library build starts from outside the project');
  WaitBuilder;
  Check(Builder.Succeeded and FileExists(Proj.Executable), 'shared library is built in project output');
  Proj.Options.typ := dptCon;
  Check(Pos(Lang[ID_LOG_PRESERVEDRESOURCES],Hook.LogText)>0,'native build explains that Windows metadata is not applied');
  Check(Proj.SaveAll,'resource metadata project saves');
  Ini:=TMemIniFile.Create(Proj.FileName);
  try
   Check((Ini.ReadString('Project','PrivateResource','')='legacy_private.rc') and
    (Ini.ReadString('Project','Icon','')='legacy.ico') and
    (Pos('legacy-includes',Ini.ReadString('Project','ResourceIncludes',''))>0) and
    Ini.ReadBool('Project','IncludeVersionInfo',False) and Ini.ReadBool('Project','SupportXPThemes',False) and
    (Proj.Options.VersionInfo.Build=7) and (Ini.ReadInteger('VersionInfo','Build',-1)=7),'native build and save preserve resource metadata and build number');
  finally Ini.Free end;
  Config.Mode:=cmWindows; Proj.Options.WindowsGame:=Config;
  Proj.Options.PrivateResource:=''; Proj.Options.Icon:='';
  Proj.Options.IncludeVersionInfo:=False; Proj.Options.SupportXPThemes:=False;
  Config.Mode:=cmNative; Proj.Options.WindowsGame:=Config;
  AtomicWriteFile(Dir+'blocked output','ordinary file');
  Proj.Options.ObjectOutput := 'blocked output/subdirectory';
  Check(not Builder.Compile and (Pos('blocked output', LastDialog)>0),
    'unusable output directory stops the build with the failing path');
  Proj.Options.ObjectOutput := 'object files';
  Config.Mode:=cmWindows; Proj.Options.WindowsGame:=Config;
  Proj.Units[1].Compile:=True;
  // Cleaning remains available even when the source project contains resources.
  Config.Mode:=cmNative; Proj.Options.WindowsGame:=Config;
  Builder.Clean;
  WaitBuilder;
  // Custom native Makefiles own the resource pipeline, without generated-build promises.
  Config.Mode:=cmNative; Proj.Options.WindowsGame:=Config;
  Custom:=Dir+'custom-resource.mk';
  AtomicWriteFile(Custom,'all:'+LineEnding+#9+'touch custom-resource-built'+LineEnding);
  Proj.Options.UseCustomMakefile:=True; Proj.Options.CustomMakefile:=ExtractFileName(Custom);
  Check(Proj.MakeFileName=Custom, 'relative custom Makefile resolves beside the project');
  Builder.OnCompSuccess:=nil;
  Check(Builder.Compile,'native custom Makefile can provide its own resource pipeline');
  WaitBuilder;
  Check(Builder.Succeeded and FileExists(Dir+'custom-resource-built'),'native custom resource build actually runs without completion callbacks');
  Builder.Target:=ctFile; Builder.SourceFile:=Dir+'dialog.RC';
  for I:=0 to 1 do begin
   if I=0 then Config.Mode:=cmNative else Config.Mode:=cmWindows;
   Builder.StandaloneConfig:=Config;
   Check(not Builder.Compile,'standalone resource compilation is rejected consistently');
  end;
 finally
  Builder.Free; MainForm.Project:=nil; Proj.Free; Hook.Free; SetCurrentDir(OriginalDir);
 end;
end;

procedure TestProjectUnitPaths(Project: TProject);
var
  PreviousDirectory, OtherDirectory: String;
  Opened, OtherEditor: TEditor;
begin
  PreviousDirectory := GetCurrentDir;
  OtherDirectory := Dir + 'other-project';
  ForceDirectories(OtherDirectory);
  AtomicWriteFile(OtherDirectory + '/empty.cpp', 'other file');
  OtherEditor := MainForm.EditorList.NewEditor(OtherDirectory + '/empty.cpp', False, False);
  try
    Project.Units[0].FileName := 'empty.cpp';
    Check(SetCurrentDir(OtherDirectory), 'enter competing project directory');
    OtherDirectory := GetCurrentDir; // macOS resolves /var to /private/var.
    Opened := Project.OpenUnit(0);
    Check(Assigned(Opened) and (Opened.FileName = Dir + 'empty.cpp') and
      (Opened <> OtherEditor), 'relative member opens the file beside its project');
    Check(SameFileName(GetCurrentDir, OtherDirectory), 'opening a member preserves the working directory');
    Check(Project.OpenUnit(0) = Opened, 'reopening the relative member reuses its editor');
    Project.CloseUnit(0);
    Project.Units[0].FileName := 'missing.cpp';
    AtomicWriteFile(OtherDirectory + '/missing.cpp', 'wrong file');
    DialogCount := 0;
    Check((Project.OpenUnit(0) = nil) and (DialogCount = 1),
      'missing project member reports failure despite same name in working directory');
  finally
    Project.Units[0].FileName := Dir + 'empty.cpp';
    SetCurrentDir(PreviousDirectory);
    MainForm.EditorList.ForceCloseEditor(OtherEditor);
  end;
end;

procedure TestOpenEditorMembership(Project: TProject);
var
  Path: String;
  Tab, FirstTab: TEditor;
  Added: TProjUnit;
  I: Integer;
begin
  FirstTab := Project.OpenUnit(0);
  Path := Dir + 'added.cpp';
  AtomicWriteFile(Path, 'int added;');
  MainForm.OpenFile(Path);
  Tab := MainForm.EditorList.GetEditor;
  Check((Tab.FileName = Path) and (MainForm.GetCompileTarget = ctFile),
    'standalone tab targets a single file');
  Added := Project.AddUnit(Path, Project.Node, True);
  Check(Assigned(Added) and (Added.Editor = Tab) and not Tab.Text.Modified and
    (MainForm.GetCompileTarget = ctProject), 'adding an open file immediately targets the project');

  Tab.Text.Text := 'unsaved text';
  Tab.Text.Modified := True;
  Added.Priority := 1;
  Project.Units.SortByPriority;
  Project.RebuildNodes;
  I := Project.Units.IndexOf(Tab);
  Check((I = 0) and (Project.Units[I] = Added) and (Added.Editor = Tab) and
    Tab.Text.Modified and (Trim(Tab.Text.Text) = 'unsaved text'),
    'changing unit priority preserves the open tab and its edits');
  Check((MainForm.EditorList.FileIsOpen(Dir+'empty.cpp')=FirstTab) and
    (Project.Units.IndexOf(FirstTab)=1), 'sorting also keeps the displaced editor alive');

  SetReply(mrCancel);
  Check(not Project.RemoveEditor(I, True) and (Added.Editor = Tab) and
    (MainForm.GetCompileTarget = ctProject), 'cancelling removal keeps the tab in its project');
  Check(Project.RemoveEditor(I, False) and (Project.Units.IndexOf(Tab) = -1) and
    not Tab.InProject and Tab.Text.Modified and (MainForm.GetCompileTarget = ctFile),
    'detaching a member keeps its edits and returns F11 to the single file');

  Added := Project.AddUnit(Path, Project.Node, True);
  SetReply(mrNo);
  Check(MainForm.EditorList.CloseEditor(Tab) and (Added.Editor = nil) and
    (Project.GetUnitFromString(Path) >= 0), 'closing the tab keeps the project member');
  MainForm.OpenFile(Path);
  Check((MainForm.EditorList.GetEditor = Added.Editor) and (MainForm.GetCompileTarget = ctProject),
    'reopening the closed member targets the project');
  Check(Project.RemoveEditor(Project.Units.IndexOf(Added.Editor), True) and
    (MainForm.EditorList.FileIsOpen(Path) = nil) and FileExists(Path),
    'removing and closing the member preserves its file on disk');
  Project.CloseUnit(Project.Units.IndexOf(FirstTab));
end;

// A change that waits to be told while the IDE stops watching, as when it compiles
type TMonitorProbe=class Monitor:TdevFileMonitor; Changes:Integer; procedure Changed(Sender:TObject; ChangeType:TdevMonitorChangeType; Filename:String); end;
procedure TMonitorProbe.Changed(Sender:TObject; ChangeType:TdevMonitorChangeType; Filename:String);
begin Inc(Changes); Monitor.BeginUpdate; Monitor.EndUpdate end;
procedure FileMonitorTest;
var Probe:TMonitorProbe; I:Integer; Name:String;
begin
 Probe:=TMonitorProbe.Create; Probe.Monitor:=TdevFileMonitor.Create(nil); Name:=Dir+'vigilado.cpp';
 try
  Probe.Monitor.OnNotifyChange:=Probe.Changed; AtomicWriteFile(Name,'1'); Probe.Monitor.Monitor(Name);
  for I:=1 to 3 do begin
   Sleep(100); AtomicWriteFile(Name,StringOfChar('x',I*10)); Sleep(1300); // noticed, and not told yet
   Probe.Monitor.BeginUpdate; Probe.Monitor.EndUpdate;
  end;
  CheckSynchronize(10); Check(Probe.Changes=3,'a file that changes while the IDE stops watching is told once');
 finally Probe.Monitor.Free; Probe.Free end;
end;

procedure NativeProfilerTest;
var
  Source, ProgramPath, Output:String;
  Edit:TEditor;
{$IFNDEF DARWIN}
  Profile:TProfileAnalysisForm;
  I:Integer;
  Found:Boolean;
{$ELSE}
  Native:TdevCompilerSet; Saved,Config:TWindowsGameConfig; Started:QWord; OldExec,OldName:String; Before:Integer; OpenProject:TProject;
{$ENDIF}
begin
{$IFDEF DARWIN}
  Source:=Dir+'perfil ñ.cpp'; ProgramPath:=ChangeFileExt(Source,EXE_EXT); Native:=devCompilerSets.CompilationSet; OldExec:=devDirs.Exec;
  Check(CopyFile(SourceRoot+'/Source/Tests/SafetyTest/fixtures/profile.cpp',Source),'profile fixture');
  OpenProject:=MainForm.Project; MainForm.Project:=nil; // a standalone file
  Edit:=MainForm.EditorList.NewEditor(Source,False,False); MainForm.Show; Edit.Activate;
  Saved:=MainForm.Compiler.StandaloneConfig; Config:=Saved; Config.Mode:=cmNative; MainForm.Compiler.StandaloneConfig:=Config;
  try
   devDirs.Exec:=IncludeTrailingPathDelimiter(SourceRoot); Native.SetOption(PROFILE_OPTION,1); OldName:=Native.gppName; Native.gppName:='clang++'; MainForm.actCompileExecute(nil); Started:=GetTickCount64;
   repeat CheckSynchronize(10); Application.ProcessMessages until not MainForm.Compiler.Compiling or (GetTickCount64-Started>60000);
   Check(MainForm.Compiler.Succeeded and FileExists(ProgramPath),'a program that measures its times builds');
   Check(RunCommandInDir(Dir,ProgramPath,[],Output) and FileExists(ProgramPath+TIMES_EXT),'the program leaves its times next to it');
   CheckTimes('macos');
   Before:=DialogCount; MainForm.actProfileExecute(nil); Application.ProcessMessages;
   Check(Assigned(ProfileAnalysisForm) and (ProfileAnalysisForm.lvFlat.Items.Count>8) and (DialogCount=Before),'Profile shows the times that are there'); ProfileAnalysisForm.Close; Application.ProcessMessages;
   AtomicWriteFile(ProgramPath+TIMES_EXT,'penguin-profile 1'); MainForm.actProfileExecute(nil); Application.ProcessMessages;
   Check((ProfileAnalysisForm.lvFlat.Items.Count=0) and (Trim(ProfileAnalysisForm.memFlat.Lines.Text)=Lang[80316]),'an incomplete file is explained'); ProfileAnalysisForm.Close; Application.ProcessMessages;
   MainForm.actDeleteProfileExecute(nil); Check(not FileExists(ProgramPath+TIMES_EXT),'the profiling information can be deleted');
  finally Native.gppName:=OldName; MainForm.Project:=OpenProject; devDirs.Exec:=OldExec; Native.SetOption(PROFILE_OPTION,0); MainForm.Compiler.StandaloneConfig:=Saved; MainForm.EditorList.ForceCloseEditor(Edit) end;
{$ELSE}
  Source:=Dir+'profile-main.cpp'; ProgramPath:=ChangeFileExt(Source, EXE_EXT);
  AtomicWriteFile(Source,'__attribute__((noinline)) int counted(int x){return x+1;}'+LineEnding+
    'int main(){volatile int n=0;for(int i=0;i<7;i++)n=counted(n);return 0;}');
  Check(RunCommand('/usr/bin/g++',['-O0','-pg',Source,'-o',ProgramPath],Output),
    'GCC compiles the profiler fixture');
  Check(RunCommandInDir(Dir,ProgramPath,[],Output),'profiler fixture runs and writes its profile');
  Edit:=MainForm.EditorList.NewEditor(Source,False,False);
  Profile:=TProfileAnalysisForm.Create(MainForm);
  try
    Profile.Show; Application.ProcessMessages;
    Found:=False;
    for I:=0 to Profile.lvFlat.Items.Count-1 do
      if Pos('counted',Profile.lvFlat.Items[I].Caption)>0 then
        Found:=Trim(Profile.lvFlat.Items[I].SubItems[3])='7';
    Check(Found,'profiler window shows seven real calls after the external tool completes');
    // With real times gprof writes other units
    MainForm.EditorList.ForceCloseEditor(Edit); Source:=Dir+'profile-times.cpp'; ProgramPath:=ChangeFileExt(Source,EXE_EXT); DeleteFile(Dir+GPROF_CHECKFILE);
    Check(CopyFile(SourceRoot+'/Source/Tests/SafetyTest/fixtures/profile.cpp',Source) and RunCommand('/usr/bin/g++',['-O0','-pg',Source,'-o',ProgramPath,'-lpthread'],Output) and RunCommandInDir(Dir,ProgramPath,[],Output),'a slow program is profiled');
    Edit:=MainForm.EditorList.NewEditor(Source,False,False); Profile.Free; Profile:=TProfileAnalysisForm.Create(MainForm); Profile.Show; Application.ProcessMessages;
    Check((Profile.lvFlat.Items.Count>5) and (Profile.lvFlat.Items[0].Caption='lenta(double)') and (Trim(Profile.lvFlat.Items[0].SubItems[3])='3') and (StrToFloat(Trim(Profile.lvFlat.Items[0].SubItems[2]))>0.2),
      'gprof: the slow function is the first one, with its time');
  finally Profile.Free; MainForm.EditorList.ForceCloseEditor(Edit) end;
{$ENDIF}
end;

procedure InterfaceMatrix;
const Languages:array[0..1] of String=('English.lng','Spanish.lng');
 FormClasses:array[0..4] of TFormClass=(TAboutForm,TNewProjectForm,TEditorOptForm,TEnviroForm,TIconForm);
var L,Theme,Size,I,OldSize:Integer; Form:TForm; Rows:TStringList; Folder,Name,OldTemplates,OldIcons:String;
begin
 if GetEnvironmentVariable('PENGUIN_GUI_MATRIX')<>'1' then Exit;
 Folder:=GetEnvironmentVariable('PENGUIN_GUI_SCREENSHOTS');
 OldSize:=devData.InterfaceFontSize; Rows:=TStringList.Create;
 OldTemplates:=devDirs.Templates; OldIcons:=devDirs.Icons;
 devDirs.Templates:=SourceRoot+'/Templates/'; devDirs.Icons:=SourceRoot+'/Icons/';
 try
  Rows.Add('form'+#9+'language'+#9+'theme'+#9+'font_points'+#9+'width'+#9+'height'+#9+'root_controls_fit'+#9+'visual_review');
  for L:=0 to 1 do
   for Theme:=0 to 1 do
    for Size:=0 to 1 do begin
     Lang.Open(Languages[L]);
     devData.InterfaceFontSize:=10+4*Size;
     ApplyApplicationPalette(Theme=1); SetDarkAppearance(Theme=1);
     for I:=0 to High(FormClasses) do begin
      Form:=FormClasses[I].Create(MainForm);
      try
       Form.Show; Application.ProcessMessages;
       Name:='matrix-'+Form.ClassName+'-'+IntToStr(L)+'-'+IntToStr(Theme)+'-'+IntToStr(Size);
       if Form is TAboutForm then
        Check(ControlsFit(Form), 'About controls fit with large fonts and translated captions');
       if Form is TNewProjectForm then begin
        Check(ControlsFit(Form), 'New Project rows fit at '+Languages[L]+' font '+IntToStr(devData.InterfaceFontSize));
        Check(TNewProjectForm(Form).lblPrjName.Top+TNewProjectForm(Form).lblPrjName.Height<
          TNewProjectForm(Form).edProjectName.Top, 'project name label is separate from its input');
       end;
       SaveFormImage(Form,Name);
       Rows.Add(Form.ClassName+#9+Languages[L]+#9+IntToStr(Theme)+#9+
         IntToStr(devData.InterfaceFontSize)+#9+IntToStr(Form.Width)+#9+IntToStr(Form.Height)+#9+
         BoolToStr(ControlsFit(Form),True)+#9+'pending');
      finally Form.Free end;
     end;
    end;
  if Folder<>'' then Rows.SaveToFile(IncludeTrailingPathDelimiter(Folder)+'interface-matrix.tsv');
  Check(Rows.Count=41,'interface matrix records five dialogs across two languages, themes and font sizes');
 finally
  devData.InterfaceFontSize:=OldSize; Lang.Open('English.lng');
  devDirs.Templates:=OldTemplates; devDirs.Icons:=OldIcons;
  ApplyApplicationPalette(False); SetDarkAppearance(False); Rows.Free;
 end;
end;

procedure DialogViewportTest;
var Form:TEditorOptForm; OldSize,WidthBefore,HeightBefore:Integer; Button:TControl; VisiblePoint:TPoint; Viewport:TScrollBox;
begin
 OldSize:=devData.InterfaceFontSize; devData.InterfaceFontSize:=14;
 Form:=TEditorOptForm.Create(MainForm);
 try
  Form.Show; Application.ProcessMessages;
  WidthBefore:=Form.Width; HeightBefore:=Form.Height; Form.Hide; Form.Show; Application.ProcessMessages;
  Check((Form.Width=WidthBefore) and (Form.Height=HeightBefore),'reopening a dialog does not accumulate font scaling');
  FitDialogToWorkArea(Form,Rect(0,0,640,480)); Application.ProcessMessages;
  Check((Form.Width<=640) and (Form.Height<=480),'large-font dialog stays inside a small work area');
  Viewport:=TScrollBox(Form.FindComponent('PenguinDialogViewport'));
  Check(Assigned(Viewport) and (Viewport.VertScrollBar.Range>Viewport.ClientHeight),
    'small work area retains a scrollable full dialog');
  Viewport.VertScrollBar.Position:=Viewport.VertScrollBar.Range;
  Viewport.HorzScrollBar.Position:=Viewport.HorzScrollBar.Range;
  Application.ProcessMessages; Button:=Form.btnOk;
  Viewport.ScrollInView(Button); Application.ProcessMessages;
  VisiblePoint:=Button.ClientToParent(Point(0,0),Form);
  WriteLn('Viewport position ',VisiblePoint.X,',',VisiblePoint.Y,' logical ',Button.Left,',',Button.Top,
    ' scroll ',Viewport.HorzScrollBar.Position,',',Viewport.VertScrollBar.Position);
  SaveFormImage(Form,'small-dialog-scrolled');
  Check((VisiblePoint.Y>=0) and (VisiblePoint.Y+Button.Height<=Form.ClientHeight) and
    (VisiblePoint.X>=0) and (VisiblePoint.X+Button.Width<=Form.ClientWidth),
    'scrolling reaches the confirmation button instead of clipping it');
  Viewport.VertScrollBar.Position:=0; Viewport.HorzScrollBar.Position:=0;
 finally Form.Free; devData.InterfaceFontSize:=OldSize end;
end;

procedure DebuggerDisconnectTest;
var Adapter,Source,OldDebugger,PidText:String; Edit:TEditor; Cpu:TCPUForm;
 UntilTime:QWord; Attempt,I,CheckedActions:Integer; First,Second:TCodeCompletion; Popup:TForm;
 Handler,CPUHandler:TNotifyEvent; Action:TAction;
begin
 First:=TCodeCompletion.Create(nil); Second:=TCodeCompletion.Create(nil);
 try
  Check((First.Components[0]<>Second.Components[0]),'completion instances own separate popup windows');
  Second.Free; Second:=nil;
  Popup:=TForm(First.Components[0]); Popup.Show; Application.ProcessMessages; Popup.Hide;
  Check(not First.Visible,'closing another completion instance preserves the surviving popup');
  Popup.Show; Application.ProcessMessages; First.Free; First:=nil;
  Check(True,'visible completion popup can be destroyed safely');
 finally Second.Free; First.Free end;
 Source:=Dir+'debug-ui.cpp'; Adapter:=Dir+'debug-ui-adapter';
 AtomicWriteFile(Source,'int main(){return 0;}');
 AtomicWriteFile(Adapter,'#!/usr/bin/env python3'+LineEnding+
  'import os,re,sys'+LineEnding+
  'open('+QuotedStr(Dir+'debug-ui.pid')+',"w").write(str(os.getpid()))'+LineEnding+
  'for line in sys.stdin:'+LineEnding+
  ' m=re.match(r"(\d+)(.*)",line.strip())'+LineEnding+
  ' if not m: continue'+LineEnding+
  ' token,cmd=m.groups()'+LineEnding+
  ' if cmd.startswith("-gdb-exit"): break'+LineEnding+
  ' answer="done"'+LineEnding+
  ' if cmd.startswith("-break-insert"): answer+=",bkpt={number=\"1\"}"'+LineEnding+
  ' if cmd.startswith("-data-evaluate-expression"): answer+=",value=\"7\""'+LineEnding+
  ' print(token+"^"+answer,flush=True)'+LineEnding+
  ' if cmd.startswith("-target-attach"):'+LineEnding+
  '  print('+QuotedStr('*stopped,reason="breakpoint-hit",frame={addr="0x1",func="main",file="debug-ui.cpp",fullname="'+Source+'",line="1"}')+',flush=True)'+LineEnding);
 fpChmod(Adapter,&755); Edit:=MainForm.EditorList.NewEditor(Source,False,False);
 OldDebugger:=devCompilerSets.CompilationSet.gdbName;
 try
  devCompilerSets.CompilationSet.gdbName:=Adapter;
  MainForm.Debugger.AddBreakPoint(1,Edit); MainForm.Debugger.AddWatchVar('value');
  for Attempt:=1 to 2 do begin
   Check(MainForm.Debugger.Attach(Source,123),'IDE starts the controllable debugger adapter');
   UntilTime:=GetTickCount64+5000;
   repeat Application.ProcessMessages; Sleep(10) until MainForm.Debugger.Paused or (GetTickCount64>UntilTime);
   Handler:=MainForm.actUpdateDebuggerRunning; CPUHandler:=MainForm.actUpdateDebuggerRunningCPU;
   UntilTime:=GetTickCount64+2000;
   while not PWatchVar(MainForm.Debugger.WatchVarList[0])^.Available and (GetTickCount64<UntilTime) do Application.ProcessMessages;
   Check(PWatchVar(MainForm.Debugger.WatchVarList[0])^.Available,'paused debugger shows the evaluated watch');
   MainForm.actUpdateDebuggerRunning(MainForm.actNextLine);
   Check(MainForm.Debugger.Paused and MainForm.actNextLine.Enabled,'paused debugger enables stepping controls');
   Cpu:=TCPUForm.Create(MainForm); CPUForm:=Cpu; Cpu.Show; Application.ProcessMessages;
   SaveFormImage(MainForm,'debugger-before-disconnect');
   PidText:=Trim(ReadText(Dir+'debug-ui.pid'));
   fpKill(StrToInt(PidText),SIGKILL);
   UntilTime:=GetTickCount64+5000;
   repeat Application.ProcessMessages; Sleep(10) until not MainForm.Debugger.Executing or (GetTickCount64>UntilTime);
   MainForm.actUpdateDebuggerRunning(MainForm.actNextLine);
   Check(not MainForm.Debugger.Executing and not MainForm.Debugger.Paused and
     not MainForm.actNextLine.Enabled,'adapter death disables stepping and clears paused state');
   Check((MainForm.Debugger.BreakPointFile='') and
     (PBreakPoint(MainForm.Debugger.BreakPointList[0])^.id=-1),
     'adapter death clears the active location and session breakpoint ids');
   Check(not Assigned(CPUForm),'adapter death closes the CPU window');
   Check(not PWatchVar(MainForm.Debugger.WatchVarList[0])^.Available and
    (Pos(Lang[ID_DEBUG_RUNTOEVALUATE],PWatchVar(MainForm.Debugger.WatchVarList[0])^.Node.Text)>0),
    'adapter death removes stale watch values');
   CheckedActions:=0;
   for I:=0 to MainForm.ComponentCount-1 do if MainForm.Components[I] is TAction then begin
    Action:=TAction(MainForm.Components[I]);
    if (TMethod(Action.OnUpdate).Code=TMethod(Handler).Code) or
      (TMethod(Action.OnUpdate).Code=TMethod(CPUHandler).Code) then begin
     Action.OnUpdate(Action); Inc(CheckedActions);
     Check(not Action.Enabled,'disconnected debug action disabled: '+Action.Name);
    end;
   end;
   Check(CheckedActions>=5,'all actions bound to debugger state were checked');
   SaveFormImage(MainForm,'debugger-after-disconnect');
  end;
 finally
  MainForm.Debugger.Stop; MainForm.Debugger.DeleteWatchVars(True);
  MainForm.Debugger.DeleteBreakPointsOf(Edit);
  devCompilerSets.CompilationSet.gdbName:=OldDebugger;
  MainForm.EditorList.ForceCloseEditor(Edit);
 end;
end;

procedure SearchDialogTest;
var Form,Previous:TFindForm; Edit:TEditor; Position:Integer;
begin
 Edit:=MainForm.EditorList.NewEditor(Dir+'search-dialog.cpp',False,False);
 Edit.Text.Text:='alpha beta alpha'; MainForm.Show;
 Previous:=FindForm; Form:=TFindForm.Create(MainForm); FindForm:=Form;
 try
  Form.Show; Form.cboFindText.Text:='alpha'; Form.cboReplaceText.Text:='omega';
  Form.cbPrompt.Checked:=False; Form.cbWholeWord.Checked:=True;
  Form.rbEntireScope.Checked:=True; Form.rbGlobal.Checked:=True;
  Form.rbForward.Checked:=True; Form.rbCurFile.Checked:=True;
  Form.FindMode.ItemIndex:=0; Form.FindModeChange(nil);
  Check(not Form.lblReplace.Visible,'find operation hides replacement input');
  Form.btnExecuteClick(nil);
  Check(Edit.Text.SelText='alpha','find operation selects matching text');
  Position:=Edit.Text.CaretX;
  MainForm.actSearchAgainExecute(nil);
  Check((Edit.Text.SelText='alpha') and (Edit.Text.CaretX>Position),
    'repeat search uses the current find operation');
  MainForm.actRevSearchAgainExecute(nil);
  Check((Edit.Text.SelText='alpha') and (Edit.Text.CaretX<=Position),
    'reverse repeat search uses the current find operation');
  Form.FindMode.ItemIndex:=1; Form.FindModeChange(nil); Form.btnExecuteClick(nil);
  Check(MainForm.FindOutput.Items.Count=2,'find in current file lists every match');
  Edit.Text.CaretXY:=Point(1,1); Form.rbEntireScope.Checked:=True;
  Form.rbForward.Checked:=True; Form.FindMode.ItemIndex:=2; Form.FindModeChange(nil);
  Form.btnExecuteClick(nil);
  Check(Form.lblReplace.Visible and (Trim(Edit.Text.Text)='omega beta alpha'),
    'replace operation changes one match and exposes replacement input');
  Form.FindMode.ItemIndex:=3; Form.FindModeChange(nil); Form.btnExecuteClick(nil);
  Check(Trim(Edit.Text.Text)='omega beta omega','replace in current file changes all remaining matches');
 finally
  FindForm:=Previous; Form.Free; MainForm.EditorList.ForceCloseEditor(Edit);
  MainForm.FindOutput.Clear;
 end;
end;

procedure TemplateRecoveryTests;
var Template:TTemplate; Proj:TProject; OldDir,Root,FileName,OldSaveName:String;
 I,EditorsBefore:Integer; OldSaveAccepted:Boolean;
begin
 OldDir:=GetCurrentDir; OldSaveName:=SaveName; OldSaveAccepted:=SaveAccepted;
 Root:=Dir+'template-project/'; ForceDirectories(Root+'src'); ForceDirectories(Dir+'template-caller');
 AtomicWriteFile(Dir+'template-body.txt','int template_value = 7;');
 AtomicWriteFile(Dir+'recovery.template','[Template]'+LineEnding+'Ver=2'+LineEnding+
   'Name=Recovery'+LineEnding+'[Project]'+LineEnding+'UnitCount=1'+LineEnding+
   '[Unit0]'+LineEnding+'CppName=src/main.cpp'+LineEnding+'CName=src/main.c'+LineEnding+
   'Cpp=template-body.txt'+LineEnding+'C=template-body.txt');
 Template:=TTemplate.Create;
 try
  Template.ReadTemplateFile(Dir+'recovery.template');
  SetCurrentDir(Dir+'template-caller');
  for I:=0 to 1 do begin
   Template.Options.UseGPP:=I=1;
   Proj:=TProject.Create(Root+'template.dev','Template'); MainForm.Project:=Proj;
   try
    Check(Proj.AssignTemplate(Proj.FileName,Template),'template creates a C/C++ project from another working directory');
    if I=1 then FileName:=Root+'src/main.cpp' else FileName:=Root+'src/main.c';
    Check((Proj.Units[0].FileName=FileName) and (Proj.Units[0].Editor.FileName=FileName),
      'template source and editor retain their absolute project path');
    SaveName:=FileName; SaveAccepted:=True;
    Check(Proj.SaveAll and (Trim(ReadText(FileName))='int template_value = 7;') and
      not FileExists(GetCurrentDir+'/src/'+ExtractFileName(FileName)),
      'saving a template writes its source inside the project');
   finally MainForm.Project:=nil; Proj.Free end;
  end;
  fpChmod(Dir+'template-body.txt',0); EditorsBefore:=MainForm.EditorList.PageCount;
  Proj:=TProject.Create(Root+'failed.dev','Failed'); MainForm.Project:=Proj;
  try
   Check(not Proj.AssignTemplate(Proj.FileName,Template),'unreadable template source reports failure');
  finally MainForm.Project:=nil; Proj.Free end;
  Check(MainForm.EditorList.PageCount=EditorsBefore,'failed template releases its editors exactly once');
 finally
  fpChmod(Dir+'template-body.txt',&644); Template.Free; SetCurrentDir(OldDir);
  SaveName:=OldSaveName; SaveAccepted:=OldSaveAccepted;
 end;
end;

procedure ProjectRecoveryTests;
var Proj:TProject; ParentFolder:TTreeNode; Edit:TEditor; Member:TProjUnit;
  Path,OldCompiler:String; Started:QWord;
begin
 Proj:=TProject.Create(Dir+'recovery.dev','Recovery'); MainForm.Project:=Proj;
 try
  Proj.AddFolder('Group/Nested'); ParentFolder:=MainForm.ProjectView.Selected.Parent;
  Path:=Dir+'recovery.cpp'; AtomicWriteFile(Path,'int recovery;');
  Member:=Proj.AddUnit(Path,MainForm.ProjectView.Selected,False);
  Edit:=Proj.OpenUnit(0); Edit.Text.Text:='unsaved recovery'; Edit.Text.Modified:=True;
  SetReply(mrCancel);
  Check(not Proj.RemoveFolder(ParentFolder),'cancel propagates out of nested folder removal');
  Check((Proj.Units.Count=1) and (Member.Node.Parent.Parent=ParentFolder) and
    (Member.Editor=Edit) and Edit.Text.Modified,'cancel retains ancestor folders, member and edits');
  SetReply(mrNo);
  Check(Proj.RemoveFolder(ParentFolder),'confirmed nested folder removal reports success');
  Check((Proj.Units.Count=0) and FileExists(Path),'removing project folder preserves source files on disk');
  Path:=Dir+'missing-recovery.cpp'; Proj.AddUnit(Path,Proj.Node,False);
  Check(not Proj.SaveAll,'missing closed source prevents project save');
  Check(not FileExists(Path) and not FileExists(Proj.FileName) and Proj.Modified,
    'missing source is not silently recreated or committed');
  AtomicWriteFile(Path,'int restored;');
  Check(Proj.SaveAll,'restoring the missing source allows saving the same project');
  Proj.NewUnit(False,Proj.Node,Dir+'new-recovery.cpp');
  Check(Proj.SaveUnits and FileExists(Dir+'new-recovery.cpp'),'genuinely new units can still be saved');
  DialogCount:=0; SetReply(mrNo);
  MainForm.OpenProject(Proj.FileName);
  MainForm.OpenProject(ExtractRelativePath(IncludeTrailingPathDelimiter(GetCurrentDir),Proj.FileName));
  Check((DialogCount=0) and (MainForm.Project=Proj),'reopening the open project neither asks nor closes it');
  Edit:=Proj.OpenUnit(0);
  OldCompiler:=devCompilerSets.CompilationSet.gppName;
  try
   AtomicWriteFile(Dir+'slow-compiler','#!/bin/sh'+LineEnding+'sleep 30'+LineEnding);
   fpChmod(Dir+'slow-compiler',&755);
   devCompilerSets.CompilationSet.gppName:=Dir+'slow-compiler';
   MainForm.actCompRunExecute(nil);
   MainForm.actCompileUpdate(MainForm.actCompile);
   Check(not MainForm.actCompile.Enabled,'F11 starts the slow project build');
   Started:=GetTickCount64; Proj.Modified:=False;
   MainForm.actCloseProjectExecute(nil);
   if MainForm.Project=nil then Proj:=nil;
   MainForm.actCompileUpdate(MainForm.actCompile);
   MainForm.actAbortCompilationUpdate(MainForm.actAbortCompilation);
   Check((MainForm.Project=nil) and not MainForm.actAbortCompilation.Enabled and not devExecutor.Running and
     (GetTickCount64-Started<Soon),'closing a project cancels F11 before releasing it and does not run');
   Proj:=nil;
   MainForm.actCloseProjectExecute(nil);
   Check(MainForm.Project=nil,'closing an already closed project is harmless');
  finally devCompilerSets.CompilationSet.gppName:=OldCompiler end;
 finally
  if Assigned(Proj) then begin MainForm.Project:=nil; Proj.Free end;
 end;
end;

var PrintProbeScript:String; PrintProbeCalls:Integer;
function PrintProbeRunner(const Exe:String; const Params:array of String;
 out Output:String; CLocale:Boolean):Integer;
begin
 Inc(PrintProbeCalls);
 Result:=RunPrintTool(PrintProbeScript,Params,Output,CLocale);
end;
procedure PrintCancellationTests;
var Timer:TTimer; Hook:TCallbacks; Error,DefaultPrinter:String; Printers:TStringList;
  Started:QWord;
begin
 Timer:=TTimer.Create(nil); Hook:=TCallbacks.Create; Printers:=TStringList.Create;
 try
  PrintProbeScript:=Dir+'print-probe';
  AtomicWriteFile(PrintProbeScript,'#!/bin/sh'+LineEnding+'trap "" TERM'+LineEnding+'sleep 30');
  fpChmod(PrintProbeScript,&755);
  Timer.Interval:=50; Timer.OnTimer:=Hook.CancelTool; Timer.Enabled:=True;
  Started:=GetTickCount64;
  Check(not PrintPDF('test.pdf','test-printer','Test',1,Error,@PrintProbeRunner) and
    (Error='') and (GetTickCount64-Started<Soon),'Cancel stops a stubborn print submission without an error dialog');
  PrintProbeCalls:=0; Printers.Add('stale'); Timer.Enabled:=True;
  GetPrinters(Printers,DefaultPrinter,@PrintProbeRunner);
  Check((PrintProbeCalls=1) and (Printers.Count=0) and (DefaultPrinter=''),
    'cancelling printer discovery skips the second command and stale destinations');
  AtomicWriteFile(PrintProbeScript,'#!/bin/sh'+LineEnding+'head -c 1100000 /dev/zero');
  Check(not PrintPDF('test.pdf','test-printer','Test',1,Error,@PrintProbeRunner) and
    (Error<>''),'truncated successful CUPS output is not reported as a sent print job');
  AtomicWriteFile(PrintProbeScript,'#!/bin/sh'+LineEnding+'exit 7');
  Check(not PrintPDF('test.pdf','test-printer','Test',1,Error,@PrintProbeRunner) and
    (Error<>''),'silent print failure is visible');
  AtomicWriteFile(PrintProbeScript,'#!/bin/sh'+LineEnding+'printf "request id is test-printer-1"');
  Check(PrintPDF('test.pdf','test-printer','Test',1,Error,@PrintProbeRunner),
    'printing can be retried after cancellation and failure');
 finally Timer.Free; Hook.Free; Printers.Free end;
end;

procedure ExternalToolTests;
var Outcome:TProcessResult; Output:String; Timer:TTimer; Hook:TCallbacks; Started:QWord;
begin
 Check(RunToolWithProgress('/bin/sh -c '+QuotedStr('printf tail'),'','Tool',Output,Outcome) and
   (Output='tail'), 'external tool returns complete output without an appended status');
 Check(not RunToolWithProgress('/bin/sh -c '+QuotedStr('exit 7'),'','Tool',Output,Outcome) and
   (Outcome.ExitCode=7) and (Output<>''), 'silent external tool failure remains visible');
 Check(not RunToolWithProgress('/bin/sh -c '+QuotedStr('head -c 1100000 /dev/zero'),'','Tool',Output,Outcome) and
   Outcome.OutputTruncated and (Length(Output)<1000), 'oversized tool output fails visibly instead of showing partial results');
 Started:=GetTickCount64;
 Check(not RunToolWithProgress('/bin/sh -c '+QuotedStr('sleep 30'),'','Tool',Output,Outcome,100) and
   Outcome.Cancelled and (Output<>'') and (GetTickCount64-Started<Soon),
   'external tool deadline stops the process and reports the timeout');
 Timer:=TTimer.Create(nil); Hook:=TCallbacks.Create;
 try
  Timer.Interval:=50; Timer.OnTimer:=Hook.CancelTool; Timer.Enabled:=True;
  Started:=GetTickCount64;
  Check(not RunToolWithProgress('/bin/sh -c '+QuotedStr('sleep 30'),'','Tool',Output,Outcome) and
    Outcome.Cancelled and (Output='') and (Hook.SetupTicks>0) and
    (GetTickCount64-Started<Soon), 'external tool remains responsive and Cancel stops it');
 finally Timer.Free; Hook.Free end;
end;

// File > Export > For another computer. With PENGUIN_EXPORT_DIR the .zip files stay there
procedure ProgramExportTests;
var Hook:TCallbacks; Timer:TTimer; Base,Home,OldExec,OutDir,Zip,Folder,Report,Guide:String; Proj:TProject; Code:Integer; Before:Integer;
 procedure Shell(const Command:String); begin RunCommandInDir(Dir,'/bin/sh',['-c',Command+' 2>&1'],Report,Code) end;
 function Export(System:Integer; const Name:String):Boolean;
 begin
  Hook.ExportForms:=0; Hook.ExportChoice:=System; Zip:=OutDir+Name+'.zip'; DeleteFile(Zip); ExportAnswer:=Zip; Before:=DialogCount;
  MainForm.actExportProgramExecute(MainForm.FindComponent('actExportProgram')); Result:=FileExists(Zip);
  Shell('rm -rf "'+Dir+'unzipped" && unzip -q -d "'+Dir+'unzipped" "'+Zip+'" && find "'+Dir+'unzipped" -type f | sed "s#.*unzipped/##" | sort');
 end;
begin
 Hook:=TCallbacks.Create; Timer:=TTimer.Create(nil); Timer.Interval:=40; Timer.OnTimer:=Hook.AnswerExport; Timer.Enabled:=True;
 OldExec:=devDirs.Exec; devDirs.Exec:=IncludeTrailingPathDelimiter(SourceRoot); SetReply(mrNo);
 OutDir:=IncludeTrailingPathDelimiter(GetEnvironmentVariable('PENGUIN_EXPORT_DIR')); if OutDir='/' then OutDir:=Dir;
 try
  Base:=Dir+'Mis cosas/'; Home:=Base+'proyecto ñ/'; ForceDirectories(Home+'datos'); ForceDirectories(Base+'comun');
  AtomicWriteFile(Home+'main.cpp','#include <fstream>'+LineEnding+'#include <iostream>'+LineEnding+'#include <string>'+LineEnding+
   '#include "../comun/suma.h"'+LineEnding+'#include "Cabecera.h"'+LineEnding+
   'int main(){std::ifstream f("datos/notas.txt");std::string s;std::getline(f,s);std::cout<<s<<suma(SEIS,1);return 4;}'+LineEnding);
  AtomicWriteFile(Home+{$IFDEF DARWIN}'cabecera.h'{$ELSE}'Cabecera.h'{$ENDIF},'#define SEIS 6'+LineEnding);
  AtomicWriteFile(Base+'comun/suma.h','#ifdef __cplusplus'+LineEnding+'extern "C"'+LineEnding+'#endif'+LineEnding+'int suma(int,int);'+LineEnding);
  AtomicWriteFile(Base+'comun/suma.c','#include "suma.h"'+LineEnding+'int suma(int a,int b){int new=a+b;return new;}'+LineEnding);
  AtomicWriteFile(Home+'datos/notas.txt','NOTA'+LineEnding); AtomicWriteFile(Home+'diario.txt','private'+LineEnding); AtomicWriteFile(Home+'.oculto','x');
  MainForm.actCloseAllExecute(nil);
  Proj:=TProject.Create(Home+'tarea.dev','Tarea'); MainForm.Project:=Proj;
  Proj.AddUnit(Home+'main.cpp',Proj.Node,False); Proj.AddUnit(Base+'comun/suma.c',Proj.Node,False); Proj.Units[0].CompileCpp:=True; Proj.Units[1].CompileCpp:=False;
  Proj.Options.typ:=dptCon; Proj.Options.useGPP:=True; Proj.Options.Includes.Add(Base+'comun'); Proj.Options.Includes.Add(GetUserDir+'private headers');
  Proj.Options.LinkerCmd:='-lbgi -lgdi32'; Proj.Options.HostApplication:=GetUserDir+'host'; Proj.SaveAll;
  Check(Export({$IFDEF DARWIN}0{$ELSE}2{$ENDIF},'tarea-host'),'a project is exported for this system');
  WriteLn(Hook.ExportReport); WriteLn(Hook.ExportNotes); WriteLn(Report);
  Check(DialogCount=Before+1,'exporting only says where it was saved');
  Check((Pos('+proyecto ñ/main.cpp (',Hook.ExportReport)>0) and (Pos('+comun/suma.h (',Hook.ExportReport)>0) and (Pos('+comun/suma.c (',Hook.ExportReport)>0),'sources and headers are required, also outside the project folder');
  Check((Pos('+proyecto ñ/datos/notas.txt',Hook.ExportReport)>0) and (Pos('-proyecto ñ/diario.txt',Hook.ExportReport)>0) and (Pos('oculto',Hook.ExportReport)=0),'only the data named by the code is ticked');
  {$IFDEF DARWIN}Check(Pos('cabecera.h',Hook.ExportNotes)>0,'a name with other capitals is reported');{$ENDIF}
  Check((Pos('datos/notas.txt',Report)>0) and (Pos('diario',Report)=0) and (Pos('.o'+LineEnding,Report)=0) and (Pos('README.txt',Report)>0),'the .zip has what was ticked and a guide');
  Folder:=Dir+'unzipped/tarea-'+TargetName(ptHost)+'/proyecto ñ/';
  Shell('cd "'+Folder+'" && ./tarea'); Check((Report='NOTA7') and (WEXITSTATUS(Code)=4),'the program of the .zip runs with its data');
  Shell('cd "'+Folder+'" && make clean && make && ./tarea'); Check((Pos('NOTA7',Report)>0) and (WEXITSTATUS(Code)=4),'its Makefile builds it again, C and C++ together');
  Shell('grep -rl -e "'+ExcludeTrailingPathDelimiter(GetUserDir)+'" -e "'+ExcludeTrailingPathDelimiter(Dir)+'" "'+Dir+'unzipped" --include="*.dev" --include=Makefile --include="*.txt"');
  Check(Trim(Report)='','no folder of this computer is in the project, the Makefile or the guide');
  Shell('cat "'+Folder+'tarea.dev" "'+Folder+'Makefile"'); Check((Pos('Includes=../comun',Report)>0) and (Pos('-lgdi32',Copy(Report,Pos('LIBS',Report),MaxInt))=0),'folders become relative and the libraries of WinBGIm are left out');
  Check(Export({$IFDEF DARWIN}2{$ELSE}0{$ENDIF},'tarea-other'),'the project is exported for the other system');
  Check((Pos('/tarea'+LineEnding,Report)=0) and (Pos('Makefile',Report)>0),'without a program for it');
  Proj.Options.Includes.Add(Base+'comun/otra carpeta'); Proj.SaveAll; AtomicWriteFile(Home+'main.cpp','int main(){return broken;}'+LineEnding);
  Proj.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.OpenProject(Home+'tarea.dev');
  Check((MainForm.Project.Options.Includes.Count=3) and (MainForm.Project.Options.Includes[0]=Base+'comun') and (MainForm.Project.Options.Includes[2]=Base+'comun/otra carpeta'),'include folders with spaces survive reopening the project');
  Check(not Export({$IFDEF DARWIN}0{$ELSE}2{$ENDIF},'tarea-broken') and (DialogCount=Before+1) and (Pos('broken',LastDialog)>0),'a program that does not compile is reported before saving');
  MainForm.Project.Modified:=False; MainForm.actCloseProjectExecute(nil);
  // One file with graphics.h and pause
  AtomicWriteFile(Home+'dibujo.cpp','#include <graphics.h>'+LineEnding+'#include <iostream>'+LineEnding+'#include <cstdlib>'+LineEnding+
   'int main(){int gd=DETECT,gm;initgraph(&gd,&gm,"");setcolor(RED);circle(100,100,50);outtextxy(5,5,"hola");std::cout<<graphresult()<<getpixel(150,100);closegraph();system("color 1E");return 6;}'+LineEnding);
  MainForm.OpenFile(Home+'dibujo.cpp');
  Check(Export(2,'dibujo-linux') and (Pos('graphics.h',Hook.ExportNotes)>0),'graphics.h is exported for Linux');
  Check((Pos('build-graphics.sh',Report)>0) and (Pos('graphics/bgi.c',Report)>0) and (Pos('LiberationMono',Report)>0) and (Pos('main.cpp',Report)=0) and (Pos('.a'+LineEnding,Report)=0),'with the sources it needs, and no other program');
  Shell('cat "'+Dir+'unzipped/dibujo-Linux/README.txt"; test -x "'+Dir+'unzipped/dibujo-Linux/penguin-libs/Compat/native/build-graphics.sh" && echo EXECUTABLE'); Guide:=Report;
  Check((Pos('libxrandr-dev',Guide)>0) and (Pos('make',Guide)>0) and (Pos('EXECUTABLE',Guide)>0),'and a guide with the packages to install');
  Check(Export(1,'dibujo-windows') and (Pos('penguin/bgi.h',Report)>0) and (Pos('Compat/windows/include/graphics.h',Report)>0) and (Pos('native',Report)=0),'and for Windows');
  {$IFDEF DARWIN}
  Check(Export(0,'dibujo-mac'),'and for macOS');
  Shell('cd "'+Dir+'unzipped/dibujo-macOS" && export SDL_VIDEODRIVER=dummy && ./dibujo && exit 9; ./dibujo; make clean >/dev/null; make >/dev/null && ./dibujo');
  Check((Pos('04',Report)>0) and (WEXITSTATUS(Code)=6),'where it runs and builds without downloading anything');
  {$ENDIF}
  Lang.Open('Spanish.lng'); Check(Export(2,'dibujo-guia') and (Pos('LEEME.txt',Report)>0),'the guide is in the language of the IDE'); Lang.Open('English.lng');
  AtomicWriteFile(Home+'simple.cpp','int main(){return 0;}'+LineEnding); MainForm.OpenFile(Home+'simple.cpp');
  Check(Export(2,'simple') and (Pos('simple.cpp',Hook.ExportNotes)>0) and (Pos('penguin-libs',Report)=0),'a simple program is told that its file is enough');
  Check(not DirectoryExists(GetPrivateTempDir+'export') and (FindAllDirectories(GetPrivateTempDir).Count=0),'nothing is left in the temporary folder');
  MainForm.actCloseAllExecute(nil);
 finally ExportAnswer:=''; devDirs.Exec:=OldExec; Timer.Free; Hook.Free end;
end;
{$I ../WorkflowTest/workflow.inc}
{$I classroom.inc}
procedure ProgramTargetTests;
var Hook:TCallbacks; Timer:TTimer; Selector:TComboBox; Plain,WindowsFile,Header,Report,OldExec:String; Ini:TIniFile; Proj:TProject; Config:TWindowsGameConfig; Code:Integer;
 procedure Settle; var Start:QWord; Tick:Integer; begin Start:=GetTickCount64; Tick:=Hook.TargetTicks; while (GetTickCount64-Start<400) or (Hook.TargetTicks<Tick+8) do begin Application.ProcessMessages; Sleep(10) end end;
 procedure Reopen(const Name:String); begin MainForm.actCloseAllExecute(nil); MainForm.OpenFile(Name); Settle end;
begin
 Hook:=TCallbacks.Create; Timer:=TTimer.Create(nil); Timer.Interval:=40; Timer.OnTimer:=Hook.AnswerTarget;
 AskProgramTarget:=True;
 try
  Selector:=MainForm.FindComponent('cmbTarget') as TComboBox;
  Plain:=Dir+'target-plain.cpp'; AtomicWriteFile(Plain,'int main(){return 0;}'+LineEnding);
  WindowsFile:=Dir+'target-windows.cpp'; AtomicWriteFile(WindowsFile,'#include <windows.h>'+LineEnding+'int main(){return 0;}'+LineEnding);
  Header:=Dir+'target.h'; AtomicWriteFile(Header,'int f();'+LineEnding);
  Timer.Enabled:=True; Hook.TargetChoice:=-1;
  Reopen(Header); Check(Hook.TargetForms=0,'a header does not ask for a target');
  Reopen(Plain); Check((Hook.TargetForms=1) and (Hook.TargetReport='1'),'opening a program asks once and suggests this system');
  Check((FileTarget(devData.Ini,Plain)=ptUndecided) and (Selector.ItemIndex=0),'deciding later leaves the program automatic');
  Reopen(Plain); Check(Hook.TargetForms=1,'a postponed question is not repeated when opening');
  MainForm.actCompileExecute(nil);
  Check((Hook.TargetForms=2) and not MainForm.Compiler.Compiling and not FileExists(Dir+'target-plain'),'compiling asks again, and cancelling does not compile');
  Hook.TargetChoice:=1; MainForm.actCompileExecute(nil); WaitMainCompile;
  Check((Hook.TargetForms=3) and (FileTarget(devData.Ini,Plain)=ptHost) and FileExists(Dir+'target-plain'),'the answer is saved and the program is built');
  Reopen(Plain); MainForm.actCompileExecute(nil); WaitMainCompile;
  Check((Hook.TargetForms=3) and (Selector.ItemIndex=1),'a known program is not asked again');
  Hook.TargetChoice:=2; Reopen(WindowsFile); Check((Hook.TargetForms=4) and (Hook.TargetReport='2'),'windows.h suggests Windows');
  Check((Selector.ItemIndex=2) and (FileTarget(devData.Ini,WindowsFile)=ptWindows),'the selector follows the program in view');
  // This system was chosen for a program with windows.h: one warning, answered "change"
  MainForm.actCloseAllExecute(nil); SetFileTarget(devData.Ini,WindowsFile,ptUndecided);
  DialogCount:=0; SetReply(mrYes); Hook.TargetChoice:=1; Reopen(WindowsFile);
  Check((DialogCount=1) and (FileTarget(devData.Ini,WindowsFile)=ptWindows),'a target without windows.h is warned and can be changed');
  Selector.ItemIndex:=3; Selector.OnChange(Selector);
  Check(FileTarget(devData.Ini,WindowsFile)=ptOther,'the selector changes the target of the file');
  Reopen(Plain); Check((Selector.ItemIndex=1) and (FileTarget(devData.Ini,WindowsFile)=ptOther),'targets are independent');
  // "Always" answers for the next new programs
  Plain:=Dir+'target-always.cpp'; AtomicWriteFile(Plain,'int main(){return 0;}'+LineEnding);
  Hook.TargetForms:=0; Hook.TargetAlways:=True; Hook.TargetChoice:=1; Reopen(Plain);
  Check((Hook.TargetForms=1) and (SessionTarget=ptHost) and (Pos('NewPrograms',ReadText(devData.INIFileName))=0),'the general answer lasts for this session and is not saved');
  Plain:=Dir+'target-next.cpp'; AtomicWriteFile(Plain,'int main(){return 0;}'+LineEnding); Reopen(Plain);
  Check((Hook.TargetForms=1) and (FileTarget(devData.Ini,Plain)=ptHost),'the next program takes it without asking');
  SessionTarget:=ptUndecided;
  // A file changed on disk while another question is open
  DialogCount:=0; SetReply(mrYes); Application.ModalStarted;
  AtomicWriteFile(Plain,'int main(){return 5;}'+LineEnding);
  MainForm.FileMonitorNotifyChange(nil,mctChanged,Plain); MainForm.FileMonitorNotifyChange(nil,mctChanged,Plain); Settle;
  Check(DialogCount=0,'a changed file waits for the open question');
  Application.ModalFinished; Settle;
  Check((DialogCount=1) and (Pos('return 5',MainForm.EditorList.FileIsOpen(Plain).Text.Text)>0),'then it is asked once and reloaded');
  Lang.Open('Spanish.lng'); Check((rsMbYes='&Sí') and (rsMbCancel='Cancelar') and (rsMtConfirmation='Confirmación'),'the buttons of messages follow the language');
  Lang.Open('English.lng'); Check((rsMbYes='&Yes') and (rsMbNo='&No'),'and return to English');
  // conio.h and pause, built for this system by the IDE, alone and in a project
  OldExec:=devDirs.Exec; devDirs.Exec:=IncludeTrailingPathDelimiter(SourceRoot);
  Check(NativeCompatibilityReady(wnConsole,devDirs.Exec),'the native console library is installed for this test');
  Plain:=Dir+'native console.cpp'; AtomicWriteFile(Plain,'#include <conio2.h>'+LineEnding+'#include <cstdlib>'+LineEnding+
   'int main(){textcolor(YELLOW); cputs("NATIVE"); return system("cls & exit 3") >> 8;}'+LineEnding);
  Hook.TargetForms:=0; Hook.TargetAlways:=False; Reopen(Plain);
  Check((Hook.TargetForms=1) and (FileTarget(devData.Ini,Plain)=ptHost),'conio2.h can be for this system');
  MainForm.actCompileExecute(nil); WaitMainCompile;
  Check(FileExists(Dir+'native console') and not FileExists(Dir+'native console.exe'),'conio2.h builds a native program');
  RunCommandInDir(Dir,Dir+'native console',[],Report,Code); Check((Report='NATIVE') and (WEXITSTATUS(Code)=3),'the native program uses Penguin''s conio and system');
  MainForm.actCloseAllExecute(nil);
  Proj:=TProject.Create(Dir+'native project.dev','Native'); MainForm.Project:=Proj;
  Proj.AddUnit(Plain,Proj.Node,False); Proj.Options.typ:=dptCon; Proj.Options.useGPP:=True;
  Config:=Proj.Options.WindowsGame; SetConfigTarget(Config,ptHost); Proj.Options.WindowsGame:=Config; Proj.SaveAll;
  MainForm.actRebuildExecute(nil); WaitMainCompile;
  RunCommandInDir(Dir,Proj.Executable,[],Report,Code); Check((Report='NATIVE') and (WEXITSTATUS(Code)=3),'a project links the native console');
  // graphics.h without Windows, with a simulated window
  MainForm.Project.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.actCloseAllExecute(nil);
  if NativeCompatibilityReady(wnGraphics,devDirs.Exec) then begin
   Plain:=Dir+'native graphics.cpp'; AtomicWriteFile(Plain,'#include <graphics.h>'+LineEnding+'#include <iostream>'+LineEnding+
    'int main(){int gd=DETECT,gm;initgraph(&gd,&gm,"");setcolor(RED);circle(100,100,50);std::cout<<graphresult()<<getpixel(150,100);closegraph();return 6;}'+LineEnding);
   Hook.TargetForms:=0; Hook.TargetChoice:=1; Reopen(Plain);
   Check((Hook.TargetForms=1) and (Hook.TargetReport='1') and (FileTarget(devData.Ini,Plain)=ptHost),'graphics.h suggests this system');
   MainForm.actCompileExecute(nil); WaitMainCompile;
   Check(FileExists(Dir+'native graphics') and not FileExists(Dir+'native graphics.exe'),'graphics.h builds a native program');
   RunCommandInDir(Dir,'/usr/bin/env',['SDL_VIDEODRIVER=dummy',Dir+'native graphics'],Report,Code);
   Check((Report='04') and (WEXITSTATUS(Code)=6),'the native program draws and returns its code');
   MainForm.actCloseAllExecute(nil);
  end else WriteLn('[SKIP] native graphics.h: run Compat/native/build-graphics.sh');
  devDirs.Exec:=OldExec;
  // Projects keep it in their own file; an earlier explicit mode is not asked
  Proj:=TProject.Create(Dir+'target.dev','Target'); MainForm.Project:=Proj; Proj.SaveAll; MainForm.actCloseProjectExecute(nil);
  Hook.TargetForms:=0; Hook.TargetAlways:=False; Hook.TargetChoice:=3; MainForm.OpenProject(Dir+'target.dev'); Settle;
  Check((Hook.TargetForms=1) and (ConfigTarget(MainForm.Project.Options.WindowsGame)=ptOther) and (Selector.ItemIndex=3),'a project asks and stores its target');
  MainForm.Project.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.OpenProject(Dir+'target.dev'); Settle;
  Check((Hook.TargetForms=1) and (Selector.ItemIndex=3),'a reopened project remembers it');
  MainForm.Project.Modified:=False; MainForm.actCloseProjectExecute(nil);
  Ini:=TIniFile.Create(Dir+'target.dev'); try Ini.DeleteKey('WindowsGame','ForOtherUnix'); Ini.WriteInteger('WindowsGame','Mode',2) finally Ini.Free end;
  MainForm.OpenProject(Dir+'target.dev'); Settle;
  Check((Hook.TargetForms=1) and (Selector.ItemIndex=2),'a project already fixed to Windows is not asked');
  MainForm.Project.Modified:=False; MainForm.actCloseProjectExecute(nil);
  Check(not Selector.Enabled,'without a program there is no target to choose');
 finally AskProgramTarget:=False; Timer.Free; Hook.Free end;
end;
// Resources of Windows programs: windres, its errors and what builds again
function TemplateIcon(Proj:TProject):String;
var F:TNewTemplateForm;
begin
 F:=TNewTemplateForm.Create(MainForm);
 try
  try
   F.TempProject:=Proj; F.Show; Application.ProcessMessages; Result:='';
   if F.HasIcon(0) then Result:='shown';
  except on E:Exception do Result:=E.Message end;
 finally Application.ProcessMessages; F.Free end;
end;
procedure ResourceTests;
var Folder,Report,Exe,Make,Driver,OldExec,OldText:String; Proj:TProject; Config,Saved:TWindowsGameConfig; Command:TStringList; Code:Integer; Args:array of String; Options:TProjectOptionsFrm; Tab:TWinControl; Hook:TCallbacks; Timer:TTimer; Out:String;
 procedure Wait; var Start:QWord; begin
  Start:=GetTickCount64;
  repeat CheckSynchronize(10); Application.ProcessMessages until not MainForm.Compiler.Compiling or (GetTickCount64-Start>90000);
 end;
 procedure Build; begin
  MainForm.actCompileExecute(nil); Wait;
  if not MainForm.Compiler.Succeeded then WriteLn(MainForm.LogOutput.Lines.Text,LineEnding,'dialog: ',LastDialog);
  Check(not MainForm.Compiler.Compiling,'the resource build ends');
 end;
 function Error(const FileName,Line,Text:String):Boolean; var K:Integer; begin
  Result:=False;
  for K:=0 to MainForm.CompilerOutput.Items.Count-1 do with MainForm.CompilerOutput.Items[K] do begin
   if (Caption=Line) and (Pos(FileName,SubItems.Text)>0) and ((Pos(Text,SubItems.Text)>0) or ((Text='expected') and (Pos('syntax error',SubItems.Text)>0))) then Result:=True;
  end;
  if not Result then for K:=0 to MainForm.CompilerOutput.Items.Count-1 do WriteLn(MainForm.CompilerOutput.Items[K].Caption,'|',StringReplace(MainForm.CompilerOutput.Items[K].SubItems.Text,LineEnding,'|',[rfReplaceAll]));
 end;
 procedure Change(const Name,Old,New:String); begin AtomicWriteFile(Folder+Name,StringReplace(ReadText(Folder+Name),Old,New,[])) end;
begin
 if GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN')='' then begin WriteLn('[SKIP] Windows resources: no test toolchain configured'); Exit end;
 Command:=TStringList.Create; OldExec:=devDirs.Exec; Saved:=MainForm.Compiler.StandaloneConfig;
 Hook:=TCallbacks.Create; Timer:=TTimer.Create(nil); Timer.Interval:=40; Timer.OnTimer:=Hook.AnswerExport; Timer.Enabled:=False;
 Out:=IncludeTrailingPathDelimiter(GetEnvironmentVariable('PENGUIN_EXPORT_DIR')); if Out='/' then Out:=Dir;
 try
  Folder:=Dir+'Mis recursos/'; ForceDirectories(Folder); AtomicWriteFile(Folder+'extra.rc','55 RCDATA { L"Extra" }'+LineEnding); MainForm.Show;
  RunCommand('/bin/sh',['-c','cp "'+SourceRoot+'/Manual/examples/windows-resources/"* "'+Folder+'"; touch -t 202601010000 "'+Folder+'"*'],Report);
  MainForm.actCloseAllExecute(nil); MainForm.OpenProject(Folder+'Recursos.dev'); Proj:=MainForm.Project;
  Report:=GetEnvironmentVariable('PENGUIN_RESOURCES_DATA'); if Report='' then Report:=Dir+'resources'; // what WindowsBuildTests installed
  DiscoverWindowsGameConfig(IncludeTrailingPathDelimiter(Report),Config); Config.Mode:=cmWindows; Config.Enabled:=True;
  Config.Toolchain:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN')); Config.Runner:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_RUNNER'));
  Proj.Options.WindowsGame:=Config; Exe:=Proj.Executable;
  Build; Check(FileExists(Exe),'a project with menu, dialog, icon, version and styles builds'); Make:=ReadText(Proj.MakeFileName);
  Check((Pos('penguin-resources.rc recursos.rc recursos.h penguin.ico',Make)>0),'the resources depend on their headers and icons');
  Driver:=Dir+'drive.exe';
  Check(RunCommand(Config.Toolchain+'/bin/x86_64-w64-mingw32-'+{$IFDEF DARWIN}'clang++'{$ELSE}'g++'{$ENDIF},['-std=c++17','-static','-w',SourceRoot+'/Source/Tests/WindowsCompatMatrix/cases/drive_resources.cpp','-lversion','-lgdi32','-o',Driver],Report),'the driver of the example builds');
  Check(WindowsGameCommand(Config,Driver,ExtractFileName(Exe),WindowsDefaultPrefix(GetUserDataDir),Command)=wgOK,'the example can be run');
  Report:=Command[0]; Command.Delete(0); Args:=Command.ToStringArray; OldText:=Report; RunCommandInDir(Folder,OldText,Args,Report,Code); WriteLn(Report);
  Check((Pos('CASE_DONE failures=0',Report)>0),'its menu opens the dialog, and the icon, version and styles are inside');
  // Only what changed
  Build; Check(Pos('windres',MainForm.LogOutput.Lines.Text)=0,'without changes no resource is compiled again');
  Change('recursos.rc','Saludar...','Presentarse...'); Build;
  Check((Pos('windres ',MainForm.LogOutput.Lines.Text)>0) and (Pos('-c ''saludo.cpp''',MainForm.LogOutput.Lines.Text)=0) and (Pos('P'#0'r'#0'e'#0's'#0'e'#0'n'#0't'#0'a'#0'r',ReadText(Exe))>0),'changing the .rc builds it again, and only that');
  RunCommand('/usr/bin/touch',[Folder+'penguin.ico'],Report); Build; Check(Pos('windres ',MainForm.LogOutput.Lines.Text)>0,'changing the icon builds its resource');
  Proj.Options.VersionInfo.Minor:=7; Build; Check(Pos('penguin-resources.rc'' -o',MainForm.LogOutput.Lines.Text)>0,'changing the version builds it');
  // Errors, with their line
  OldText:=ReadText(Folder+'recursos.rc');
  Change('recursos.rc','MENUITEM "Sa&lir", IDM_SALIR','MENUITEM "Sa&lir"'); Build;
  Check(not MainForm.Compiler.Succeeded and (MainForm.Compiler.ErrorCount=1) and Error('recursos.rc','14','expected'),'a syntax error shows its file and line');
  AtomicWriteFile(Folder+'recursos.rc',StringReplace(OldText,'"penguin.ico"','"otro.ico"',[])); Build;
  Check(not MainForm.Compiler.Succeeded and Error('recursos.rc','5','otro.ico'),'a missing icon too');
  AtomicWriteFile(Folder+'recursos.rc',StringReplace(OldText,'"recursos.h"','"numeros.h"',[])); Build;
  Check(not MainForm.Compiler.Succeeded and Error('recursos.rc','3','numeros.h'),'and a missing header');
  // The code page of old Windows, a .res, folders with spaces and native targets
  ForceDirectories(Folder+'mas recursos'); AtomicWriteFile(Folder+'mas recursos/viejo.rc','STRINGTABLE { 9 "A'#$F1'o" }'+LineEnding+'#include "id 9.h"'+LineEnding); AtomicWriteFile(Folder+'mas recursos/id 9.h',''+LineEnding);
  AtomicWriteFile(Folder+'recursos.rc',OldText); Proj.AddUnit(Folder+'mas recursos/viejo.rc',Proj.Node,False);
  RunCommandInDir(Folder,Config.Toolchain+'/bin/x86_64-w64-mingw32-windres',['-O','res','-i','mas recursos/viejo.rc','-o','otro.res','-c','1252'],Report,Code);
  Build; Check(MainForm.Compiler.Succeeded and (Pos('A'#0#$F1#0'o'#0,ReadText(Exe))>0),'a .rc saved in Windows-1252 keeps its letters, in a folder with spaces');
  AtomicWriteFile(Folder+'mas recursos/viejo.rc','STRINGTABLE { 9 "A'#$F1'o" }'+LineEnding+'#include "id 9.h"'+LineEnding+LineEnding+'8 MENU { MENUITEM "x" }'+LineEnding); Build;
  Check(not MainForm.Compiler.Succeeded and Error('viejo.rc','4','expected'),'its errors have their file and line too');
  Proj.Units[Proj.Units.Count-1].Compile:=False; Proj.Options.ObjFiles.Add('otro.res'); Build;
  Check(MainForm.Compiler.Succeeded and (Pos('A'#0#$F1#0'o'#0,ReadText(Exe))>0),'a compiled .res is linked');
  MainForm.Compiler.Target:=ctProject; MainForm.actCleanExecute(nil); Wait; Check(not FileExists(Exe) and not FileExists(Folder+'Recursos.exe.penguin-resources.rc.win.o'),'cleaning removes the program and its resources'); Build; Check(MainForm.Compiler.Succeeded,'cleaning and building again works');
  // For another computer: the resources go to Windows, and only there
  Proj.Units[Proj.Units.Count-1].Compile:=True; Proj.Options.ObjFiles.Clear; devDirs.Exec:=IncludeTrailingPathDelimiter(SourceRoot);
  AtomicWriteFile(Folder+'mas recursos/viejo.rc','STRINGTABLE { 9 "A'#$F1'o" }'+LineEnding+'#include "id 9.h"'+LineEnding); RunCommandInDir(Folder,Config.Toolchain+'/bin/x86_64-w64-mingw32-windres',['-O','res','-i','extra.rc','-o','otro.res'],Report,Code); Proj.Options.ObjFiles.Add('otro.res');
  Hook.ExportChoice:=1; Hook.ExportForms:=0; ExportAnswer:=Out+'recursos-windows.zip'; Timer.Enabled:=True; MainForm.actExportProgramExecute(MainForm.FindComponent('actExportProgram')); WriteLn(Hook.ExportReport,Hook.ExportNotes);
  RunCommand('/bin/sh',['-c','cd "'+Dir+'" && rm -rf res-zip && unzip -q -d res-zip "'+ExportAnswer+'" && cd res-zip && find . -type f && cat $(find . -name Makefile)'],Report); WriteLn(Report);
  Check((Pos('/Recursos.exe',Report)>0) and (Pos('/recursos.rc',Report)>0) and (Pos('/penguin.ico',Report)>0) and (Pos('/recursos.h',Report)>0) and (Pos('/viejo.rc',Report)>0) and (Pos('/otro.res',Report)>0) and (Pos('penguin-resources',Hook.ExportReport)=0) and (Pos('WINDRES',Report)>0),'a program with resources is exported for Windows');
  RunCommand('/bin/sh',['-c','cat "$(find "'+Dir+'res-zip" -name Recursos.exe)"'],OldText);
  Check((Pos('A'#0#$F1#0'o'#0,OldText)>0) and (Pos('E'#0'x'#0't'#0'r'#0'a'#0,OldText)>0) and (Pos('Common-Controls',OldText)>0),'and its .exe has all of them');
  Hook.ExportChoice:={$IFDEF DARWIN}2{$ELSE}0{$ENDIF}; Hook.ExportForms:=0; ExportAnswer:=Out+'recursos-other.zip'; MainForm.actExportProgramExecute(MainForm.FindComponent('actExportProgram')); Timer.Enabled:=False;
  RunCommand('/bin/sh',['-c','cd "'+Dir+'" && rm -rf res-zip && unzip -q -d res-zip "'+ExportAnswer+'" && cat $(find res-zip -name Makefile)'],Report);
  Check((Pos('saludo.cpp',Report)>0) and (LowerCase(Report)=StringReplace(LowerCase(Report),'windres','',[])) and (Pos('.rc',Report)=0),'the other systems do not get them');
  Config.Mode:=cmNative; Config.Enabled:=False; Proj.Options.WindowsGame:=Config; DialogCount:=0; SetReply(mrOk); MainForm.actCompileExecute(nil);
  Check((DialogCount=1) and (Pos('recursos.rc',LastDialog)>0),'a native target explains that resources are for Windows');
  // The icon of a project in a new template: PNG in its small images, and missing
  Proj.Options.Icon:='penguin.ico'; Check(TemplateIcon(Proj)='shown','a template shows the icon of its project');
  Proj.Options.Icon:='no-existe.ico'; Check(TemplateIcon(Proj)='','and opens without it when it is missing'); Proj.Options.Icon:='penguin.ico';
  // Project options
  Options:=TProjectOptionsFrm.Create(MainForm);
  try
   Options.SetInterface(Proj); Tab:=Options.FindComponent('tabWindows') as TWinControl; Options.PageControl.ActivePage:=TTabSheet(Tab); Options.Show; Application.ProcessMessages;
   SaveFormImage(Options,'project-windows');
   Check((TImage(Tab.FindComponent('imgWindowsIcon')).Picture.Width>0) and ControlsFit(Tab) and (Pos('penguin.ico',TLabel(Options.FindComponent('tabWindows').FindComponent('lblWindowsIcon')).Caption)>0) and (TSpinEdit(Tab.FindComponent('spnVersion1')).Value=7),'the options show the icon and the version');
   TEdit(Tab.FindComponent('edtVersion1')).Text:='Nuevo'; TButton(Tab.FindComponent('btnRemoveIcon')).Click; Options.GetInterface(Proj);
   Check(Proj.Options.Icon='','the icon can be removed'); devDirs.Icons:=SourceRoot+'/Icons'; Timer.OnTimer:=Hook.AnswerIcon; Timer.Enabled:=True;
   TButton(Tab.FindComponent('btnIconLibrary')).Click; Options.GetInterface(Proj); WriteLn('icon: ',Proj.Options.Icon);
   Check((Proj.Options.Icon<>'') and FileExists(Folder+Proj.Options.Icon) and (TImage(Tab.FindComponent('imgWindowsIcon')).Picture.Width>0),'the library copies its icon to the project');
   Check((Proj.Options.VersionInfo.ProductName='Nuevo'),'and change them');
  finally Application.ProcessMessages; Options.Free end; // Cocoa resizes later, and must find the form
  Proj.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.actCloseAllExecute(nil); Application.ProcessMessages;
 finally ExportAnswer:=''; Timer.Free; Hook.Free; Command.Free; devDirs.Exec:=OldExec; MainForm.Compiler.StandaloneConfig:=Saved end;
end;
procedure TRunner.Run(Data:PtrInt);
begin
 try
  if GetEnvironmentVariable('PENGUIN_GUI_AUDIT')='1' then begin
   RunGuiAudit(SourceRoot,Dir); Application.Terminate; Exit;
  end;
  if GetEnvironmentVariable('PENGUIN_PROFILE_ONLY')='1' then begin
    MainForm.Show; FileMonitorTest; NativeProfilerTest; NativeClosedWindowTest; MainForm.Close; Application.Terminate; Exit;
  end;
  if GetEnvironmentVariable('PENGUIN_ATTACH_ONLY')='1' then begin
   QuickAttachTest; MainForm.Close; Application.Terminate; Exit;
  end;
  if GetEnvironmentVariable('PENGUIN_TEMPLATES_ONLY')='1' then begin
   WindowsTemplateTests; MainForm.Close; Application.Terminate; Exit;
  end;
  if GetEnvironmentVariable('PENGUIN_CLASSROOM_ONLY')='1' then begin
   ClassroomTests; MainForm.Close; Application.Terminate; Exit;
  end;
  if GetEnvironmentVariable('PENGUIN_RESOURCES_ONLY')='1' then begin
   ResourceTests; MainForm.Close; Application.Terminate; Exit;
  end;
  if GetEnvironmentVariable('PENGUIN_WORKFLOW')<>'' then begin
   WorkflowTest; MainForm.Close; Application.Terminate; Exit;
  end;
  if GetEnvironmentVariable('PENGUIN_GUI_MATRIX_ONLY')='1' then begin
   MainForm.Show; InterfaceMatrix; Application.Terminate; Exit;
  end;
  C:=TProbeCompiler.Create; Hooks:=TCallbacks.Create;
  try
   C.OnCompSuccess:=Hooks.Success; C.OnCompEnd:=Hooks.Finish;
   NewAttempt; C.BeginCommand('/bin/sh -c '+QuotedStr('exit 7')); WaitCompile;
   Check((not C.Succeeded) and (C.ErrorCount=1) and (Hooks.Successes=0),'silent nonzero compile cannot trigger run');
   NewAttempt; C.BeginCommand(Dir+'missing-compiler'); WaitCompile;
   Check((not C.Succeeded) and (Hooks.Successes=0),'missing compiler cannot trigger run');
   NewAttempt; C.BeginCommand('/bin/sh -c '+QuotedStr('printf '+QuotedStr('x.cpp:1:1: error: broken')+'; exit 0')); WaitCompile;
   Check((not C.Succeeded) and (C.ErrorCount>0),'final diagnostic without newline prevents success');
   NewAttempt; C.BeginCommand('/bin/sh -c '+QuotedStr('sleep 30')); C.StopAndWait;
   Check((not C.Compiling) and (not C.Succeeded),'stopped compile cannot trigger run');
   NewAttempt; C.BeginCommand('/bin/sh -c '+QuotedStr('exit 0')); WaitCompile;
   Check(C.Succeeded and (Hooks.Successes=1) and (Hooks.Ends=5),'only successful attempt calls success');
  finally C.Free; Hooks.Free end;
  AtomicWriteFile(Dir+'empty.cpp','previous');
  E:=MainForm.EditorList.NewEditor(Dir+'empty.cpp',False,False);
  E.Text.Text:=''; E.Text.Modified:=True;
  SetReply(mrCancel); DialogCount:=0;
  Check(not MainForm.EditorList.CloseEditor(E),'cancel closing emptied existing buffer');
  Check((DialogCount=1) and E.Text.Modified,'empty modified buffer prompts and survives');
  fpChmod(Dir+'empty.cpp',&444); SetReply(mrNo);
  Check(not E.Save,'declining read-only override returns failure');
  Check(E.Text.Modified and (Trim(ReadText(Dir+'empty.cpp'))='previous'),'failed save preserves buffer and disk');
  fpChmod(Dir+'empty.cpp',&644); Check(E.Save,'save empty file');
  Check((not E.Text.Modified) and (ReadText(Dir+'empty.cpp')=''),'successful empty save commits');
  E.Text.Text:='pending Save As'; E.Text.Modified:=True;
  SaveAccepted:=False;
  Check(not E.SaveAs,'cancel Save As reports failure');
  Check((E.FileName=Dir+'empty.cpp') and E.Text.Modified,'cancel Save As preserves identity and changes');
  SaveName:=Dir+'no-folder/new.cpp'; SaveAccepted:=True;
  Check(not E.SaveAs,'failed Save As reports failure');
  Check((E.FileName=Dir+'empty.cpp') and E.Text.Modified,'failed Save As preserves identity and changes');
  SaveName:=Dir+'new.cpp'; Check(E.SaveAs,'successful Save As');
  Check((E.FileName=SaveName) and not E.Text.Modified,'successful Save As commits identity');
  MainForm.EditorList.ForceCloseEditor(E);
  P:=TProject.Create(Dir+'project.dev','Test'); MainForm.Project:=P;
  P.AddUnit(Dir+'empty.cpp',P.Node,False);
  MainForm.Show; Application.ProcessMessages;
  TestOpenEditorMembership(P);
  TestProjectUnitPaths(P);
  MainForm.OpenFile(Dir+'empty.cpp'); E:=MainForm.EditorList.GetEditor;
  Check(E.InProject and (MainForm.GetCompileTarget=ctProject),'File Open recognises a project member and builds the whole project');
  E.InProject:=False; E:=P.OpenUnit(0);
  Check(E.InProject,'project navigation reclaims an already-open standalone editor');
  OriginalCompile:=P.Units[0].Compile;
  SetLength(P.Options.CompilerOptions,1); P.Options.CompilerOptions[0]:=1;
  OptionsDialog:=TProjectOptionsFrm.Create(MainForm);
  try
   OptionsDialog.SetInterface(P);
   OptionsDialog.Show; OptionsDialog.PageControl.ActivePageIndex:=1;
   Application.ProcessMessages;
   {$IFDEF DARWIN}
   OptionsDialog.Canvas.Font.Assign(OptionsDialog.chkCompile.Font);
   Check(OptionsDialog.chkCompile.Width>=OptionsDialog.Canvas.TextWidth(
     StringReplace(OptionsDialog.chkCompile.Caption,'&','',[rfReplaceAll]))+32,
     'opening the files page leaves room for the full Cocoa compilation caption');
   {$ELSE}
   Check(OptionsDialog.chkCompile.Width>=OptionsDialog.chkCompileCpp.Width,
     'a spinner on the previous row does not truncate the compilation checkbox');
   {$ENDIF}
   OptionsDialog.PageControl.ActivePage:=OptionsDialog.tabFilesDir;
   Application.ProcessMessages;
   Check((OptionsDialog.SubTabs.ItemIndex=0) and (OptionsDialog.SubTabs.Text<>''),
     'project directory category is selected on opening');
   OptionsDialog.lstDirList.Items.Add('edited-library');
   OptionsDialog.SubTabs.ItemIndex:=1; OptionsDialog.SubTabsChange(nil);
   Check(OptionsDialog.fProjectCopy.Options.Libs.IndexOf('edited-library')>=0,
     'changing directory category preserves its pending list');
   OptionsDialog.SubTabs.ItemIndex:=0; OptionsDialog.SubTabsChange(nil);
   Check(OptionsDialog.lstDirList.Items.IndexOf('edited-library')>=0,
     'returning to a directory category restores its edited list');
   for Section:=0 to OptionsDialog.CompOptionsFrame1.tabs.Items.Count-1 do begin
    OptionsDialog.CompOptionsFrame1.vle.Row:=OptionsDialog.CompOptionsFrame1.vle.RowCount-1;
    OptionsDialog.CompOptionsFrame1.vle.EditorMode:=True;
    OptionsDialog.CompOptionsFrame1.tabs.ItemIndex:=Section;
    OptionsDialog.CompOptionsFrame1.tabsChange(nil); Application.ProcessMessages;
   end;
   Check(OptionsDialog.CompOptionsFrame1.vle.Strings.Count>0,
     'compiler flag sections can change while the old row editor is active');
   OptionsDialog.fProjectCopy.Units[0].Compile:=not OriginalCompile;
   OptionsDialog.fProjectCopy.Units[0].BuildCmd:='temporary build command';
   OptionsDialog.fProjectCopy.Options.Libs.Add('temporary-directory');
   OptionsDialog.fProjectCopy.Options.CompilerOptions[0]:=9;
   Check((P.Units[0].Compile=OriginalCompile) and (P.Options.CompilerOptions[0]=1),'project options edit a detached copy');
   OptionsDialog.btnCancelClick(nil);
  finally OptionsDialog.Free end;
  Check((P.Units[0].Compile=OriginalCompile) and (P.Units[0].BuildCmd='') and
    (P.Options.Libs.IndexOf('temporary-directory')<0),'Cancel keeps project unit and directory settings');
  Values:=Copy(devCompilerSets[0].INIOptions);
  OptionsDialog:=TProjectOptionsFrm.Create(MainForm);
  try
   OptionsDialog.SetInterface(P);
   OptionsDialog.fProjectCopy.Units[0].Compile:=not OriginalCompile;
   OptionsDialog.lstDirList.Items.Add('accepted-directory');
   OptionsDialog.GetInterface(P);
  finally OptionsDialog.Free end;
  Check((P.Units[0].Compile<>OriginalCompile) and (P.Options.Libs.IndexOf('accepted-directory')>=0),'Accept commits the project options copy');
  Check(devCompilerSets[0].INIOptions.ToString=Values.ToString,'project options restore global compiler options');
  P.Units[0].Compile:=OriginalCompile; P.Options.Libs.Clear;
  MainForm.ProjectView.Selected:=P.Units[0].Node;
  InputValue:='no-folder/renamed.cpp';
  MainForm.actUnitRenameExecute(nil);
  Check((P.Units[0].FileName=Dir+'empty.cpp') and FileExists(Dir+'empty.cpp'),'failed rename preserves source and project reference');
  AtomicWriteFile(Dir+'target.cpp','target'); P.AddUnit(Dir+'target.cpp',P.Node,False);
  MainForm.ProjectView.Selected:=P.Units[0].Node; InputValue:='target.cpp'; SetReply(mrYes);
  MainForm.actUnitRenameExecute(nil);
  Check((P.Units.Count=1) and (P.Units[0].FileName=Dir+'target.cpp') and not FileExists(Dir+'empty.cpp'),'rename replaces target and updates project after success');
  Check((P.Units[0].Editor=E) and (E.FileName=Dir+'target.cpp') and
    (MainForm.GetCompileTarget=ctProject), 'renamed member keeps the same tab and project build target');
  AtomicWriteFile(Dir+'empty.cpp','restored');

  E.Text.Text:='pending'; E.Text.Modified:=True; P.Modified:=True;
  fpChmod(E.FileName,&644); SetReply(mrYes);
  // A directory cannot be atomically replaced by the project file.
  ForceDirectories(Dir+'blocked.dev');
  Check(not P.SaveAll(Dir+'blocked.dev'),'project Save As reports write failure');
  Check((P.FileName=Dir+'project.dev') and P.Modified,'failed project Save As keeps identity and dirty state');
  ForceDirectories(Dir+'project.dev'); SetReply(mrYes);
  MainForm.actCloseProjectExecute(nil);
  Check(MainForm.Project=P,'failed save prevents project close');
  RemoveDir(Dir+'project.dev');
  E.Text.Text:='keep this edit'; E.Text.Modified:=True; SetReply(mrCancel);
  MainForm.actCloseProjectExecute(nil);
  Check((MainForm.Project=P) and E.Text.Modified,'cancel project close retains project');
  DialogReply:=idButtonHelp; MainForm.actCloseProjectExecute(nil);
  Check((MainForm.Project=P) and E.Text.Modified,'unavailable dialog cannot discard project');
  SetReply(mrNo); MainForm.actCloseProjectExecute(nil);
  Check(MainForm.Project=nil,'discard project closes without committing dirty project metadata');
  Check(not FileExists(Dir+'project.dev'),'discard does not autosave project in destructor');
  DialogViewportTest;
  DebuggerDisconnectTest;
  SearchDialogTest;
  ProgramTargetTests; ProgramExportTests; ClassroomTests; TemplateRecoveryTests;
  ProjectRecoveryTests;
  PrintCancellationTests;
  LegacyResourceTests;
  LegacyResourceMigrationTest;
  AtomicWriteFile(Dir+'attempt.cpp','int main() { return 0; }');
  AtomicWriteFile(Dir+'attempt','#!/bin/sh'+LineEnding+'touch "'+Dir+'stale-ran"'); fpChmod(Dir+'attempt',&755);
  AtomicWriteFile(Dir+'open','#!/bin/sh'+LineEnding+'touch "'+Dir+'run-attempted"; exit 1'); fpChmod(Dir+'open',&755);
  AtomicWriteFile(Dir+'fakecpp','#!/bin/sh'+LineEnding+'exit 7'); fpChmod(Dir+'fakecpp',&755);
  E:=MainForm.EditorList.NewEditor(Dir+'attempt.cpp',False,False);
  Check(Assigned(devCompilerSets.CompilationSet),'native compiler available for IDE regression');
  devCompilerSets.CompilationSet.gppName:=Dir+'fakecpp';
  devCompilerSets.CompilationSet.BinDir.Insert(0,Dir);
  MainForm.actCompRunExecute(nil); WaitMainCompile;
  Check((MainForm.CompilerOutput.Items.Count>0) and not devExecutor.Running and
   not FileExists(Dir+'run-attempted') and not FileExists(Dir+'stale-ran'),'F11 failure does not run old executable');
  AtomicWriteFile(Dir+'fakecpp','#!/bin/sh'+LineEnding+'exit 0'); fpChmod(Dir+'fakecpp',&755);
  MainForm.actCompileExecute(nil); WaitMainCompile;
  Check((MainForm.CompilerOutput.Items.Count=0) and not devExecutor.Running and
   not FileExists(Dir+'run-attempted'),'F9 after failed F11 does not inherit Run');
  MainForm.EditorList.ForceCloseEditor(E);
  C:=TProbeCompiler.Create;
  try
   C.CompilerSet:=devCompilerSets.CompilationSet; C.Target:=ctFile; C.SourceFile:=Dir+'attempt.cpp';
   AtomicWriteFile(Dir+'attempt','notes'); C.Clean;
   Check(FileExists(Dir+'attempt'),'Clean preserves non-program file');
   AtomicWriteFile(Dir+'attempt',#$CF#$FA#$ED#$FE); C.Clean;
   Check(not FileExists(Dir+'attempt'),'Clean recognizes Mach-O');
  finally C.Free end;

  WelcomeLayoutTest;
  InterfaceMatrix;
  ExternalToolTests;
  FileMonitorTest; NativeProfilerTest; NativeClosedWindowTest;
  IconLibraryTest;
  DialogRegressionTest;
  ReleaseLinksTest;
  CompatibilityLayoutTest;
  SetupErrorTest;
  WindowsBuildTests; ResourceTests; WindowsTemplateTests; MenuAttach;
 except
  on X:Exception do begin WriteLn(StdErr,X.ClassName,': ',X.Message); DumpExceptionBackTrace(StdErr); Halt(1) end;
 end;
 MainForm.Close;
 Application.Terminate;
end;
var Runner:TRunner; LegacySettings:TStringList;
begin
 AskProgramTarget:=False; // only its own tests answer it
 SourceRoot:=GetCurrentDir;
 Dir:=IncludeTrailingPathDelimiter(ExpandFileName(ParamStr(2))); ForceDirectories(Dir);
 LegacySettings:=TStringList.Create;
 try
  LegacySettings.Text:='[Options]'+LineEnding+'First=0'+LineEnding+
   'Language=""English.lng""'+LineEnding+'ShowTipsOnStart=0'+LineEnding+'ProjectWidth=9000'+LineEnding+
   '[Directories]'+LineEnding+'Lang=""'+ExpandFileName('Lang')+PathDelim+'""'+LineEnding+
   '[Editor.Font]'+LineEnding+'Name="""Courier New"""'+LineEnding+'Size=15'+LineEnding+
   '[Editor.Gutterfont]'+LineEnding+'Name="""Courier New"""'+LineEnding+'Size=15';
  LegacySettings.SaveToFile(Dir+'config.ini');
 finally LegacySettings.Free end;
 devData.INIFileName:=Dir+'config.ini'; devData.ReadSelf; CreateOptions;
 Check(devData.Language='English.lng','legacy quoted language preference resolves before GUI startup');
 Check(FileExists(devDirs.Lang+'English.lng'),'legacy quoted resource directory resolves before GUI startup');
 devData.First:=False;
 devData.ShowTipsOnStart:=False;
 Application.Initialize;
 InstallMacViewCompatibility;
 Application.ShowMainForm:=False;
 Application.CreateForm(TMainForm,MainForm);
 MainForm.OnShow:=nil;
 Check(Lang[80026]='About Penguin cpp','real GUI loads translated captions from a legacy configuration');
 AllLanguagesTest;
 EditorAppearanceTest;
 Runner:=TRunner.Create;
 Application.QueueAsyncCall(Runner.Run,0);
 Application.Run;
 Runner.Free;
end.
