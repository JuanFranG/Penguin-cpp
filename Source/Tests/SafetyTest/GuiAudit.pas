{ SPDX-License-Identifier: GPL-2.0-or-later }
unit GuiAudit;
{$mode objfpc}{$H+}
interface
procedure RunGuiAudit(const SourceRoot, WorkDir: String);
implementation
uses Classes, SysUtils, Process, Forms, Controls, Buttons, StdCtrls, ComCtrls, ExtCtrls, Graphics,
 Types, Math, DialogLayout, main, Project, Editor, devCFG, MultiLangSupport, FileTransactions,
 PenguinTheme, PenguinPalette, devPlatform, MacSupport, AboutFrm, NewProjectFrm,
 ProjectOptionsFrm, EditorOptFrm, EnviroFrm, CompOptionsFrm, FindFrm, GotoLineFrm,
 FilePropertiesFrm, ParamsFrm, CPUFrm, ToolFrm, ToolEditFrm, WindowListFrm,
 AddToDoFrm, ViewToDoFrm, NewTemplateFrm, NewClassFrm, NewFunctionFrm, NewVarFrm,
 FunctionSearchFrm, RemoveUnitFrm, PrintFrm, IconFrm, IncrementalFrm,
 TipOfTheDayFrm, AStyleFormatterOptionsFrm, ClangFormatterOptionsFrm,
 ProcessListFrm, LangFrm, ProfileAnalysisFrm, CodeCompletionForm, CodeCompletion, devShortcutsEditorForm;
{$IFDEF DARWIN}
function objc_autoreleasePoolPush:Pointer; cdecl; external name 'objc_autoreleasePoolPush';
procedure objc_autoreleasePoolPop(Pool:Pointer); cdecl; external name 'objc_autoreleasePoolPop';
function objc_getClass(Name:PChar):Pointer; cdecl; external name 'objc_getClass';
function sel_registerName(Name:PChar):Pointer; cdecl; external name 'sel_registerName';
procedure objc_msgSend; cdecl; external name 'objc_msgSend';
type TNativeBool=function(Obj,Selector,Arg:Pointer):Boolean; cdecl;
 TNativeObject=function(Obj,Selector:Pointer):Pointer; cdecl;
 TNativeInteger=function(Obj,Selector:Pointer):PtrInt; cdecl;
{$ENDIF}
const FormClasses: array[0..32] of TFormClass = (
 TAboutForm,TNewProjectForm,TProjectOptionsFrm,TEditorOptForm,TEnviroForm,
 TCompOptForm,TFindForm,TGotoLineForm,TFilePropertiesForm,TParamsForm,TCPUForm,
 TToolForm,TToolEditForm,TWindowListForm,TAddToDoForm,TViewToDoForm,
 TNewTemplateForm,TNewClassForm,TNewFunctionForm,TNewVarForm,TFunctionSearchForm,
 TRemoveUnitForm,TPrintForm,TIconForm,TIncrementalForm,TTipOfTheDayForm,
 TAStyleFormatterOptionsForm,TClangFormatterOptionsForm,TProcessListForm,
 TLangForm,TProfileAnalysisForm,TCodeComplForm,TfrmShortcutsEditor);
type
 TScrollAccess=class(TScrollingWinControl)
 public property AutoScroll; end;
 TAudit=class
 private
  Rows,Issues:TStringList;
  Folder,Language,ViewName,Variant:String;
  Dark:Boolean;
  FontSize:Integer;
  procedure Inspect(Parent:TWinControl);
  procedure RecordView(Form:TForm;const Page:String);
  procedure VisitPages(Form:TForm);
  procedure VisitSelectors(Form:TForm; Owner:TComponent);
 public
  constructor Create;
  destructor Destroy; override;
  procedure Run(const SourceRoot,WorkDir:String);
 end;
constructor TAudit.Create;
begin
 Rows:=TStringList.Create; Issues:=TStringList.Create;
 Folder:=GetEnvironmentVariable('PENGUIN_GUI_SCREENSHOTS')+'/audit/'; ForceDirectories(Folder);
 Rows.Add('variant'+#9+'form'+#9+'page'+#9+'width'+#9+'height'+#9+'issues');
 Issues.Add('variant'+#9+'view'+#9+'control'+#9+'problem');
end;
destructor TAudit.Destroy;
begin Rows.Free; Issues.Free; inherited end;
procedure TAudit.Inspect(Parent:TWinControl);
var I,J:Integer; Item,Other:TControl; Rect:TRect; Path:String;
 function Auditable(Control:TControl):Boolean;
 begin Result:=(Control.Name<>'') or ((Parent is TRadioGroup) and (Control is TRadioButton)) end;
 function Field(Control:TControl):Boolean;
 begin
  Result:=(Control.Name<>'') and ((Control is TCustomComboBox) or (Control is TCustomEdit) or (Control is TCustomButton) or (Control is TCustomListBox) or (Control is TCustomListView) or (Control is TCustomTreeView))
    and (Control.Align=alNone);
 end;
 procedure Problem(const Detail:String);
 begin Issues.Add(Variant+#9+ViewName+#9+Path+#9+Detail) end;
begin
 for I:=0 to Parent.ControlCount-1 do begin
  Item:=Parent.Controls[I]; if not Item.IsVisible then Continue;
  Path:=Parent.Name+'/'+Item.Name;
  if Item.Name='' then Path:=Path+'item['+IntToStr(I)+']';
  if Auditable(Item) and ((Item.Left<0) or (Item.Top<0) or (Item.Left+Item.Width>Parent.ClientWidth+1) or
    (Item.Top+Item.Height>Parent.ClientHeight+1)) and not
    ((Parent is TScrollingWinControl) and TScrollAccess(Parent).AutoScroll and
     (Item.Left>=0) and (Item.Top>=0) and
     (Item.Left+Item.Width<=Max(Parent.ClientWidth,TScrollingWinControl(Parent).HorzScrollBar.Range)+1) and
     (Item.Top+Item.Height<=Max(Parent.ClientHeight,TScrollingWinControl(Parent).VertScrollBar.Range)+1)) then
   Problem(Format('outside %dx%d: %d,%d %dx%d',[Parent.ClientWidth,Parent.ClientHeight,
     Item.Left,Item.Top,Item.Width,Item.Height]));
  if (Item is TSpeedButton) and (TSpeedButton(Item).Caption='') and ((Item.Hint='') or not Item.ShowHint) then Problem('no hint');
  for J:=0 to I-1 do begin
   Other:=Parent.Controls[J];
   if Other.IsVisible and Auditable(Item) and Auditable(Other) and not (Item is TSplitter) and not (Other is TSplitter) and
     not (Item is TBevel) and not (Other is TBevel) and
     IntersectRect(Rect,Item.BoundsRect,Other.BoundsRect) then
    Problem('overlap '+Other.Name)
   // Fields and buttons of one row that touch, and edges that almost agree
   else if Item.IsVisible and Other.IsVisible and Field(Item) and Field(Other) then begin
    if (Min(Item.Top+Item.Height,Other.Top+Other.Height)-Max(Item.Top,Other.Top)>8) and
      (Max(Item.Left,Other.Left)-Min(Item.Left+Item.Width,Other.Left+Other.Width)<4) then Problem('touches '+Other.Name)
    else if (Min(Item.Left+Item.Width,Other.Left+Other.Width)-Max(Item.Left,Other.Left)>40) and
      (Max(Item.Top,Other.Top)-Min(Item.Top+Item.Height,Other.Top+Other.Height)<30) then begin
     if (Abs(Item.Left-Other.Left) in [2..6]) then Problem('left edge '+Other.Name+' '+IntToStr(Item.Left-Other.Left));
     if (Abs(Item.Left+Item.Width-Other.Left-Other.Width) in [2..6]) then Problem('right edge '+Other.Name+' '+IntToStr(Item.Left+Item.Width-Other.Left-Other.Width));
     if Max(Item.Top,Other.Top)-Min(Item.Top+Item.Height,Other.Top+Other.Height)<2 then Problem('stuck under '+Other.Name);
    end;
   end;
  end;
  if Item is TWinControl then Inspect(TWinControl(Item));
 end;
end;
procedure TAudit.RecordView(Form:TForm;const Page:String);
var Before:Integer; Bitmap:TBitmap; Png:TPortableNetworkGraphic;
{$IFDEF DARWIN} Window:Pointer; Number:PtrInt; Output:String; {$ENDIF}
begin
 Application.ProcessMessages; ViewName:=Form.ClassName+'/'+Page;
 Before:=Issues.Count; Inspect(Form);
 Rows.Add(Variant+#9+Form.ClassName+#9+Page+#9+IntToStr(Form.Width)+#9+
   IntToStr(Form.Height)+#9+IntToStr(Issues.Count-Before));
 if GetEnvironmentVariable('PENGUIN_GUI_AUDIT_IMAGES')='1' then begin
{$IFDEF DARWIN}
  if GetEnvironmentVariable('PENGUIN_NATIVE_CAPTURE')='1' then begin
   Form.BringToFront; Application.ProcessMessages;
   Window:=Pointer(Form.Handle);
   if not TNativeBool(@objc_msgSend)(Window,sel_registerName('isKindOfClass:'),objc_getClass('NSWindow')) then
    Window:=TNativeObject(@objc_msgSend)(Window,sel_registerName('window'));
   Number:=TNativeInteger(@objc_msgSend)(Window,sel_registerName('windowNumber'));
   if not RunCommand('/usr/sbin/screencapture',['-x','-o','-l',IntToStr(Number),
    Folder+Variant+'-'+Form.ClassName+'-'+Page+'.png'],Output) then
    raise Exception.Create('Native capture failed: '+Output);
  end else
{$ENDIF}
  begin
  Bitmap:=Form.GetFormImage; Png:=TPortableNetworkGraphic.Create;
  try Png.Assign(Bitmap); Png.SaveToFile(Folder+Variant+'-'+Form.ClassName+'-'+Page+'.png');
  finally Png.Free; Bitmap.Free end;
  end;
 end;
end;
procedure TAudit.VisitPages(Form:TForm);
var I,J:Integer; Pages:TPageControl; Parent:TControl;
begin
 RecordView(Form,'default');
 for I:=0 to Form.ComponentCount-1 do
  if Form.Components[I] is TPageControl then begin
   Pages:=TPageControl(Form.Components[I]);
   Parent:=Pages.Parent;
   while Assigned(Parent) do begin
    if Parent is TTabSheet then TTabSheet(Parent).PageControl.ActivePage:=TTabSheet(Parent);
    Parent:=Parent.Parent;
   end;
   for J:=0 to Pages.PageCount-1 do if Pages.Pages[J].TabVisible then begin
    Pages.ActivePageIndex:=J;
    RecordView(Form,Pages.Name+'-'+IntToStr(J));
   end;
  end;
end;
procedure TAudit.VisitSelectors(Form:TForm; Owner:TComponent);
var I,J:Integer; Targets:TList; Combo:TComboBox; Tabs:TTabControl; Parent:TControl;
 procedure Activate(Child:TControl);
 begin
  Parent:=Child.Parent;
  while Assigned(Parent) do begin
   if Parent is TTabSheet then TTabSheet(Parent).PageControl.ActivePage:=TTabSheet(Parent);
   Parent:=Parent.Parent;
  end;
 end;
begin
 Targets:=TList.Create;
 try
 for I:=0 to Owner.ComponentCount-1 do
  if (Owner.Components[I] is TFrame) or (Owner.Components[I] is TTabControl) or
    (Owner.Components[I] is TComboBox) then Targets.Add(Owner.Components[I]);
 for I:=0 to Targets.Count-1 do begin
  if TObject(Targets[I]) is TFrame then VisitSelectors(Form,TComponent(Targets[I]));
  if TObject(Targets[I]) is TTabControl then begin
   Tabs:=TTabControl(Targets[I]); Activate(Tabs);
   for J:=0 to Tabs.Tabs.Count-1 do begin
    Tabs.TabIndex:=J; if Assigned(Tabs.OnChange) then Tabs.OnChange(Tabs);
    RecordView(Form,Tabs.Name+'-'+IntToStr(J));
   end;
  end;
  if not (TObject(Targets[I]) is TComboBox) then Continue;
  Combo:=TComboBox(Targets[I]);
  if not ((Combo.Name='tabs') or (Combo.Name='SubTabs') or (Combo.Name='DirTabs') or
    (Combo.Name='CategorySelector') or (Combo.Name='FindMode')) then Continue;
  Activate(Combo);
  for J:=0 to Combo.Items.Count-1 do begin
   Combo.ItemIndex:=J; if Assigned(Combo.OnChange) then Combo.OnChange(Combo);
   RecordView(Form,Owner.Name+'-'+Combo.Name+'-'+IntToStr(J));
  end;
 end;
 finally Targets.Free end;
end;
procedure TAudit.Run(const SourceRoot,WorkDir:String);
var Languages:TStringList; Search:TSearchRec; I,L,Theme,Size,OldSize:Integer;
 Form:TForm; Controller:TToolController; Completion:TCodeCompletion; Proj:TProject; OldTemplates,OldIcons:String;
 {$IFDEF DARWIN} Pool:Pointer; {$ENDIF}
begin
 Languages:=TStringList.Create; OldSize:=devData.InterfaceFontSize;
 OldTemplates:=devDirs.Templates; OldIcons:=devDirs.Icons;
 devDirs.Templates:=SourceRoot+'/Templates/'; devDirs.Icons:=SourceRoot+'/Icons/';
 if GetEnvironmentVariable('PENGUIN_GUI_AUDIT_ALL_LANGUAGES')='1' then begin
  if FindFirst(devDirs.Lang+'*.lng',faAnyFile,Search)=0 then begin
   repeat Languages.Add(Search.Name) until FindNext(Search)<>0; FindClose(Search);
  end;
 end else Languages.Add('English.lng');
 if GetEnvironmentVariable('PENGUIN_GUI_AUDIT_LANGUAGES')<>'' then
  for I:=Languages.Count-1 downto 0 do
   if Pos(','+Languages[I]+',',','+GetEnvironmentVariable('PENGUIN_GUI_AUDIT_LANGUAGES')+',')=0 then Languages.Delete(I);
 if Languages.Count=0 then raise Exception.Create('GUI audit language selection is empty');
 Languages.Sort;
 AtomicWriteFile(WorkDir+'audit-main.cpp','int main(){return 0;}');
 Proj:=TProject.Create(WorkDir+'audit.dev','GUI audit'); MainForm.Project:=Proj;
 Proj.AddUnit(WorkDir+'audit-main.cpp',Proj.Node,False); Proj.OpenUnit(0);
 MainForm.Show;
 if GetEnvironmentVariable('PENGUIN_GUI_AUDIT_FLAT')='1' then begin devData.Style:=1; MainForm.LoadIcons end;
 try
  for L:=0 to Languages.Count-1 do begin
   Language:=Languages[L]; Lang.Open(Language);
   for Theme:=0 to 1 do for Size:=0 to 1 do begin
    Dark:=Theme=1; FontSize:=10+4*Size;
    if (GetEnvironmentVariable('PENGUIN_GUI_AUDIT_BASELINE')='1') and ((Theme<>0) or (Size<>0)) then Continue;
    devData.InterfaceFontSize:=FontSize;
    ApplyApplicationPalette(Dark); SetDarkAppearance(Dark);
    Variant:=ChangeFileExt(Language,'')+'-'+IntToStr(Theme)+'-'+IntToStr(FontSize);
    for I:=0 to High(FormClasses) do begin
     if (GetEnvironmentVariable('PENGUIN_GUI_AUDIT_FORMS')<>'') and
      (Pos(','+FormClasses[I].ClassName+',',','+GetEnvironmentVariable('PENGUIN_GUI_AUDIT_FORMS')+',')=0) then Continue;
     Form:=nil; Controller:=nil; Completion:=nil;
     // A matrix runs in one LCL event; drain Cocoa temporaries between windows.
     {$IFDEF DARWIN} Pool:=objc_autoreleasePoolPush; {$ENDIF}
     try
     try
      if FormClasses[I]=TCodeComplForm then begin
       Completion:=TCodeCompletion.Create(nil); Form:=TForm(Completion.Components[0]);
      end else Form:=FormClasses[I].Create(MainForm);
      if Form is TProjectOptionsFrm then TProjectOptionsFrm(Form).SetInterface(Proj);
      if Form is TFilePropertiesForm then TFilePropertiesForm(Form).SetFile(WorkDir+'audit-main.cpp');
      if Form is TNewTemplateForm then TNewTemplateForm(Form).TempProject:=Proj;
      if Form is TRemoveUnitForm then TRemoveUnitForm(Form).UnitList.Items.Add(WorkDir+'audit-main.cpp');
      if Form is TToolForm then begin Controller:=TToolController.Create; TToolForm(Form).Controller:=Controller end;
      if Form is TIncrementalForm then TIncrementalForm(Form).Editor:=MainForm.EditorList.GetEditor.Text;
      Form.Show;
      if GetEnvironmentVariable('PENGUIN_GUI_AUDIT_SMALL_SCREEN')='1' then
       FitDialogToWorkArea(Form,Rect(0,0,1024,768));
      VisitPages(Form); VisitSelectors(Form,Form); Form.Hide;
     except on E:Exception do begin
      Issues.Add(Variant+#9+FormClasses[I].ClassName+#9+'create/show'+#9+E.ClassName+': '+E.Message);
      WriteLn('AUDIT ERROR ',FormClasses[I].ClassName,': ',E.Message); DumpExceptionBackTrace(StdErr);
      Issues.SaveToFile(Folder+'issues.tsv');
     end end;
     if Form is TCPUForm then MainForm.Debugger.CancelHandlers(Form);
     if Assigned(Completion) then Completion.Free else Form.Free;
     Controller.Free;
     finally
      {$IFDEF DARWIN} objc_autoreleasePoolPop(Pool); {$ENDIF}
     end;
    end;
    Rows.SaveToFile(Folder+'views.tsv'); Issues.SaveToFile(Folder+'issues.tsv');
    WriteLn('[AUDIT] ',Variant,': ',Rows.Count-1,' views, ',Issues.Count-1,' issues'); Flush(Output);
   end;
  end;
  WriteLn('[AUDIT] ',Rows.Count-1,' views, ',Issues.Count-1,' geometry issues; ',Folder);
  if (Issues.Count>1) and (GetEnvironmentVariable('PENGUIN_GUI_AUDIT_REPORT_ONLY')<>'1') then
   raise Exception.CreateFmt('GUI audit failed: %d issues; see %sissues.tsv',[Issues.Count-1,Folder]);
 finally
  MainForm.Project:=nil; Proj.Free; Languages.Free;
  devData.InterfaceFontSize:=OldSize; Lang.Open('English.lng');
  ApplyApplicationPalette(False); SetDarkAppearance(False);
  devDirs.Templates:=OldTemplates; devDirs.Icons:=OldIcons;
 end;
end;
procedure RunGuiAudit(const SourceRoot,WorkDir:String);
var Audit:TAudit;
begin Audit:=TAudit.Create; try Audit.Run(SourceRoot,WorkDir) finally Audit.Free end end;
end.
