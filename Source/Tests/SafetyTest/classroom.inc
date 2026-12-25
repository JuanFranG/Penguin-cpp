// What a class needs to work the same in every system: the C++ standard, the
// functions of Windows that courses use, its templates and the big letters
procedure ClassroomTests;
var Hook:TCallbacks; Timer:TTimer; Selector,Target:TComboBox; Plain,OldExec,Folder,Text:String; Code,I,Size,Gutter,Panel,Old,Row:Integer;
 Proj:TProject; Config:TWindowsGameConfig; Args:TStringList; CompilerSet:TdevCompilerSet;
 procedure Open(const FileName,Source:String); begin
  MainForm.actCloseAllExecute(nil); AtomicWriteFile(FileName,Source); SetFileTarget(devData.Ini,FileName,ptHost); MainForm.OpenFile(FileName); Application.ProcessMessages
 end;
 procedure WaitList(Count:Integer); var Start:QWord; begin Start:=GetTickCount64; repeat Application.ProcessMessages; Sleep(10) until (MainForm.cmbMembers.Items.Count=Count) or (GetTickCount64-Start>4000) end;
 function RowHeight:Integer; begin Application.ProcessMessages; with MainForm.CompilerOutput.Items[0].DisplayRect(drBounds) do Result:=Bottom-Top end;
 function Build:Boolean; begin MainForm.actCompileExecute(nil); WaitMainCompile; Result:=MainForm.Compiler.Succeeded; if not Result or (GetEnvironmentVariable('PENGUIN_CLASSROOM_ONLY')='1') then WriteLn(MainForm.LogOutput.Lines.Text,LastDialog) end;
 function Output(const Program_:String):String; begin Result:=''; RunCommandInDir(Dir,Program_,[],Result,Code); WriteLn(Program_,' -> ',Result,' (',Code,')') end;
 procedure Pick(const Standard:String); begin Selector.ItemIndex:=Selector.Items.IndexOf(Standard); Check(Selector.ItemIndex>=0,Standard+' can be chosen'); Selector.OnChange(Selector) end;
const Show='#include <cstdio>'+LineEnding+'int main(){std::printf("%ld",__cplusplus);}'+LineEnding;
begin
 Hook:=TCallbacks.Create; Timer:=TTimer.Create(nil); Timer.Interval:=40; Timer.OnTimer:=Hook.AnswerExport; Timer.Enabled:=False;
 OldExec:=devDirs.Exec; devDirs.Exec:=IncludeTrailingPathDelimiter(SourceRoot); MainForm.Show;
 Selector:=MainForm.FindComponent('cmbStandard') as TComboBox;
 try
  // Lists of the toolbars: apart, with the same right edge, and each says what it is
  Application.ProcessMessages; Sleep(50); Application.ProcessMessages;
  Target:=MainForm.FindComponent('cmbTarget') as TComboBox;
  with MainForm do begin
   Check((Target.Left-cmbCompilers.Left-cmbCompilers.Width>=4) and (Selector.Left-Target.Left-Target.Width>=4) and (cmbMembers.Left-cmbClasses.Left-cmbClasses.Width>=4),'the lists of the toolbars do not touch');
   Check(tbCompilers.Left+Selector.Left+Selector.Width=tbClasses.Left+cmbMembers.Left+cmbMembers.Width,'and end together');
   Check((cmbCompilers.Hint<>'') and (Target.Hint<>'') and (Selector.Hint<>'') and (cmbClasses.Hint<>'') and (cmbMembers.Hint<>'') and cmbMembers.ShowHint,'every list says what it is for');
  end;
  // A big window: everything goes with it, also while the IDE has no time to be idle
  for I:=0 to 2 do begin
   MainForm.WindowState:=wsNormal;
   case I of 0:MainForm.SetBounds(0,0,1900,1000); 1:MainForm.SetBounds(0,0,900,640) else MainForm.SetBounds(0,0,1280,720) end;
   Application.ProcessMessages; Old:=0;
   for Row:=0 to MainForm.ComponentCount-1 do if MainForm.Components[Row] is TPageTabStrip then with TPageTabStrip(MainForm.Components[Row]) do
    if (Pages.Width>0) and ((Left<>Pages.Left) or (Width<>Pages.Width) or (Top+Height<>Pages.Top)) then begin Inc(Old); WriteLn('strip of ',Pages.Name,' ',Left,',',Top,' ',Width,' pages ',Pages.Left,',',Pages.Top,' ',Pages.Width) end;
   Check(Old=0,'the tabs go with their pages at '+IntToStr(MainForm.Width)+' points');
   for Old:=1 to 12 do begin Application.ProcessMessages; Sleep(20) end; Application.Idle(False);
   Check((MainForm.tbClasses.Left+MainForm.cmbMembers.Left+MainForm.cmbMembers.Width<=MainForm.ToolbarDock.ClientWidth),'and the toolbars fit in '+IntToStr(MainForm.ToolbarDock.ClientWidth));
   MainForm.MainPanel.Visible:=True; MainForm.FormResize(nil); for Old:=1 to 8 do begin Application.ProcessMessages; Sleep(20) end; SaveFormImage(MainForm,'size-welcome-'+IntToStr(I)); MainForm.MainPanel.Visible:=False;
   Open(Dir+'grande.cpp','#include <iostream>'+LineEnding+'int main(){return 0;}'+LineEnding); for Old:=1 to 12 do begin Application.ProcessMessages; Sleep(20) end; Application.Idle(False);
   SaveFormImage(MainForm,'size-editor-'+IntToStr(I)); MainForm.actCloseAllExecute(nil);
  end;
  // A new installation: the compilers it finds, by name and each with its own C++
  for I:=0 to devCompilerSets.Count-1 do with devCompilerSets[I] do
   Check((ExtractFilePath(gccName)='') and (ExtractFilePath(gppName)='') and ((Pos('clang',gccName)>0)=(Pos('clang',gppName)>0)) and FileExists(CppCompilerPath),'the found compiler '+Name+' is right');
  // The functions of the file, also outside a project
  Open(Dir+'funciones.cpp','#include <iostream>'+LineEnding+'class Caja{public: Caja(){} int abrir(){return 1;}};'+LineEnding+'int suma(int a,int b){return a+b;}'+LineEnding+'void saluda(){}'+LineEnding+'int main(){return suma(1,2);}'+LineEnding);
  WaitList(4);
  Check((MainForm.cmbMembers.Text=Lang[80337]) and (MainForm.cmbMembers.Items.Count=4) and (Pos('suma',MainForm.cmbMembers.Items.Text)>0) and (MainForm.cmbClasses.Items.IndexOf('Caja')=1),'the lists have the classes and functions of a single file, and say what they are');
  SaveFormImage(MainForm,'functions');
  for I:=1 to 3 do if Pos('suma',MainForm.cmbMembers.Items[I])>0 then MainForm.cmbMembers.ItemIndex:=I;
  MainForm.cmbMembers.OnChange(MainForm.cmbMembers); Check(MainForm.EditorList.GetEditor.Text.CaretY=3,'choosing one goes to it');
  MainForm.cmbClasses.ItemIndex:=1; MainForm.cmbClasses.OnChange(MainForm.cmbClasses);
  Check((MainForm.cmbMembers.Items.Count=3) and (Pos('abrir',MainForm.cmbMembers.Items.Text)>0),'a class has its own ones');
  MainForm.cmbMembers.ItemIndex:=0; MainForm.cmbMembers.OnChange(MainForm.cmbMembers); Check(MainForm.EditorList.GetEditor.Text.CaretY=3,'and the text that explains it goes nowhere');
  AtomicWriteFile(Dir+'otra.cpp','int unica(){return 1;}'+LineEnding); SetFileTarget(devData.Ini,Dir+'otra.cpp',ptHost); MainForm.OpenFile(Dir+'otra.cpp'); WaitList(2);
  Check((MainForm.cmbMembers.Items.Count=2) and (Pos('unica',MainForm.cmbMembers.Items.Text)>0),'another file brings its own');
  MainForm.EditorList.FileIsOpen(Dir+'funciones.cpp').Activate; WaitList(4); Check(Pos('suma',MainForm.cmbMembers.Items.Text)>0,'and returning, those of the first');
  Open(Dir+'vacio.cpp','int nada;'+LineEnding); WaitList(1); Check(MainForm.cmbMembers.Text=Lang[80338],'without functions it says so');
  // The standard: the same one if nobody chooses, and only those of the compiler
  CompilerSet:=devCompilerSets.CompilationSet;
  Plain:=Dir+'standard.cpp'; Open(Plain,Show);
  Check(Selector.Enabled and (Selector.Text='C++17'),'a program starts in C++17');
  Check(Build and (Output(Dir+'standard')='201703'),'and is built with it, whatever the compiler prefers');
  for I:=Low(CppStandards) to High(CppStandards) do
   Check((Selector.Items.IndexOf(CppStandards[I].Name)>=0)=AcceptsCppStandard(CompilerSet.CppCompilerPath,CppStandards[I].Value),CppStandards[I].Name+' is in the list if the compiler has it');
  Check(not AcceptsCppStandard(CompilerSet.CppCompilerPath,'gnu++99') and not AcceptsCppStandard(Dir+'no-compiler','gnu++17'),'a standard or a compiler that do not exist are refused');
  Pick('C++11'); Check(Build and (Output(Dir+'standard')='201103'),'another standard is used at once');
  for I:=0 to devCompilerSets.Count-1 do Check(devCompilerSets[I].StandardValue(devCompilerSets[I].GetOption(STD_OPTION))='gnu++11','also in '+devCompilerSets[I].Name);
  Check(Pos('gnu++11',CompilerSet.StandardValue(CompilerSet.StandardChoice('gnu++11')))=1,'choices and values correspond');
  Open(Dir+'plain.c','int main(void){int new=3;return new;}'+LineEnding);
  Check(not Selector.Enabled and (Selector.Text='C') and Build,'a C program has no C++ standard, in the list or in its command');
  CompilerSet.AddtoComp:=True; Text:=CompilerSet.CompOpts; CompilerSet.CompOpts:='-DX -std=c++14';
  MainForm.OpenFile(Plain); MainForm.UpdateTargetSelector;
  Check(not Selector.Enabled and (Selector.Text='c++14') and Build and (Output(Dir+'standard')='201402'),'one written in the options wins, and is the one shown');
  CompilerSet.CompOpts:=Text; CompilerSet.AddtoComp:=False; MainForm.UpdateTargetSelector; Pick('C++17');
  MainForm.actCloseAllExecute(nil);

  // In a project: saved in it, with a C file, and every file built again
  Folder:=Dir+'clase estandar/'; ForceDirectories(Folder);
  AtomicWriteFile(Folder+'main.cpp','#include <cstdio>'+LineEnding+'extern "C" int tres(void); int main(){std::printf("%ld %d",__cplusplus,tres());}'+LineEnding);
  AtomicWriteFile(Folder+'tres.c','int tres(void){int class=3;return class;}'+LineEnding);
  Proj:=TProject.Create(Folder+'clase.dev','Clase'); MainForm.Project:=Proj;
  Proj.AddUnit(Folder+'main.cpp',Proj.Node,False); Proj.AddUnit(Folder+'tres.c',Proj.Node,False); Proj.Units[0].CompileCpp:=True; Proj.Units[1].CompileCpp:=False;
  Proj.Options.typ:=dptCon; Proj.Options.useGPP:=True; Config:=Proj.Options.WindowsGame; SetConfigTarget(Config,ptHost); Proj.Options.WindowsGame:=Config; Proj.SaveAll; MainForm.UpdateTargetSelector;
  Check((Selector.Text='C++17') and Build and (Output(Proj.Executable)='201703 3'),'a project mixes C and C++17');
  Pick('C++14'); Check(Build and (Output(Proj.Executable)='201402 3'),'changing it builds the files again');
  MainForm.Project.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.OpenProject(Folder+'clase.dev');
  Check(Selector.Text='C++14','the project keeps its own'); Proj:=MainForm.Project;
  Proj.Options.CompilerOptions[0]:=0; Proj.SetCompilerOption(STD_OPTION,3); MainForm.UpdateTargetSelector; // ISO C++98, from Embarcadero
  Check(Selector.Text='c++98','an old choice of a project is respected and shown');
  Proj.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.actCloseAllExecute(nil);

  // itoa, strrev... only where they are missing
  Text:='#include <cstdio>'+LineEnding+'#include <cstdlib>'+LineEnding+'#include <cstring>'+LineEnding;
  Open(Dir+'clasicas.cpp',Text+'int main(){char a[40]="Hola",b[40];itoa(-25,b,10);printf("%s ",b);_itoa(5,b,2);printf("%s ",b);printf("%s ",strrev(a));printf("%s ",strupr(a));printf("%s %d",strlwr(a),stricmp("Si","sI"));}'+LineEnding);
  Check(Build and (Output(Dir+'clasicas')='-25 101 aloH ALOH aloh 0'),'the string functions of Windows work here');
  Open(Dir+'clasicas.c','#include <stdio.h>'+LineEnding+'#include <string.h>'+LineEnding+'#include <stdlib.h>'+LineEnding+'int main(void){char a[9]="abc";char n[20];puts(strrev(a));puts(itoa(255,n,16));return strcmpi("A","a");}'+LineEnding);
  Check(Build and (Output(Dir+'clasicas')='cba'+LineEnding+'ff'+LineEnding) and (Code=0),'and in C');
  Open(Dir+'propias.cpp',Text+'#include <string>'+LineEnding+'using namespace std;'+LineEnding+'void strrev(char s[]){s[0]=''*'';}'+LineEnding+'string strupr(string s){return s+"!";}'+LineEnding+'struct T{int itoa(int x){return x;}};'+LineEnding+
   'int main(){char a[]="x";strrev(a);T t;/* stricmp( */ printf("%s%s%d%s",a,strupr("y").c_str(),t.itoa(4),"strlwr(");}'+LineEnding);
  Check(Build and (Output(Dir+'propias')='*y!4strlwr(') and (Pos('penguin_',MainForm.LogOutput.Lines.Text)=0),'a program with its own ones is left alone');
  AtomicWriteFile(Folder+'main.cpp','#include <cstdio>'+LineEnding+'#include <cstdlib>'+LineEnding+'#include "texto.h"'+LineEnding+'int main(){char a[]="ab";strrev(a);char n[9];itoa(7,n,10);std::printf("%s%s",a,n);}'+LineEnding);
  AtomicWriteFile(Folder+'texto.h','void strrev(char*);'+LineEnding); AtomicWriteFile(Folder+'texto.cpp','#include "texto.h"'+LineEnding+'void strrev(char*s){s[1]=''#'';}'+LineEnding);
  MainForm.actCloseAllExecute(nil); DeleteFile(Folder+'clase.dev'); Proj:=TProject.Create(Folder+'clase.dev','Clase'); MainForm.Project:=Proj;
  Proj.AddUnit(Folder+'main.cpp',Proj.Node,False); Proj.AddUnit(Folder+'texto.cpp',Proj.Node,False); Proj.Units[0].CompileCpp:=True; Proj.Units[1].CompileCpp:=True;
  Proj.Options.typ:=dptCon; Proj.Options.useGPP:=True; Proj.Options.WindowsGame:=Config; Proj.SaveAll;
  Check(Build and (Output(Proj.Executable)='a#7'),'a project can have one of them and use another');
  // For another computer
  SetReply(mrNo); Timer.Enabled:=True;
  for I:=0 to 2 do begin
   Hook.ExportForms:=0; Hook.ExportChoice:=I; ExportAnswer:=Dir+'clasicas-'+IntToStr(I)+'.zip'; DeleteFile(ExportAnswer);
   MainForm.actExportProgramExecute(MainForm.FindComponent('actExportProgram'));
   RunCommandInDir(Dir,'/bin/sh',['-c','rm -rf "'+Dir+'cz" && unzip -q -d "'+Dir+'cz" "'+ExportAnswer+'" && cat $(find "'+Dir+'cz" -name Makefile | tr " " "?")'],Text,Code);
   Check((Pos('penguin/classic.h -Ditoa=penguin_itoa',Text)>0)=(I<>1),'the exported program takes them where they are missing: '+IntToStr(I));
   Check(Pos('-std=gnu++17',Text)>0,'and its standard');
   if I={$IFDEF DARWIN}0{$ELSE}2{$ENDIF} then begin
    RunCommandInDir(Dir,'/bin/sh',['-c','cd "$(dirname "$(find "'+Dir+'cz" -name Makefile)")" && make clean >/dev/null; make 2>&1 && ./clase'],Text,Code);
    Check(Pos('a#7',Text)>0,'the exported program is built from its folder');
   end;
  end;
  Timer.Enabled:=False; Proj.Modified:=False; MainForm.actCloseProjectExecute(nil); MainForm.actCloseAllExecute(nil);

  // Big letters, and back
  Open(Plain,StringReplace(Show,'__cpl','falta,__cpl',[])); if not Build then; Size:=devEditor.Font.Size; Gutter:=devEditor.GutterFont.Size; Panel:=MainForm.CompilerOutput.Font.Height; MainForm.MessageControl.ActivePage:=MainForm.CompSheet; Application.ProcessMessages; Row:=RowHeight;
  MainForm.OpenCloseMessageSheet(True); Application.ProcessMessages; for Old:=1 downto 0 do begin
   devData.Style:=Old; MainForm.LoadIcons; Application.ProcessMessages; SaveFormImage(MainForm,'icons-'+IntToStr(Old));
   Check((dmMain.SVGImageListMenuStyle.Count=85) and (dmMain.SVGImageListProjectStyle.Count=6) and (dmMain.SVGImageListClassStyle.Count=12) and (dmMain.SVGIconImageWelcomeScreen.Count=7),'each set of icons is complete');
  end;
  SaveFormImage(MainForm,'class-mode-off');
  
  for I:=0 to MainForm.ActionList.ActionCount-1 do if MainForm.ActionList.Actions[I] is TAction then
   Check(TAction(MainForm.ActionList.Actions[I]).ImageIndex<MainForm.ActionList.Images.Count,'the icon exists: '+MainForm.ActionList.Actions[I].Name);
  MainForm.actClassModeExecute(nil); MainForm.OpenCloseMessageSheet(True); Application.ProcessMessages;
  Check((devEditor.Font.Size=22) and (MainForm.EditorList.GetEditor.Text.Font.Size=22) and (MainForm.CompilerOutput.Font.Size=16) and MainForm.actClassMode.Checked,'the class mode has big letters');
  MainForm.MessageControl.ActivePage:=MainForm.CompSheet; WriteLn('rows: ',Row,' ',RowHeight); Check(RowHeight>Row+3,'the rows of the messages grow with them'); SaveFormImage(MainForm,'class-mode-on');
  ApplyApplicationPalette(True); SetDarkAppearance(True); Application.ProcessMessages; SaveFormImage(MainForm,'class-mode-dark'); ApplyApplicationPalette(False); SetDarkAppearance(False);
  Args:=TStringList.Create;
  try
   Args.Add('/bin/true'); Text:=''; BuildTerminalCommand(Args,True,'%s %d','Enter',Text,Args,'xterm');
   {$IFNDEF DARWIN}if ExeSearch('xterm',GetEnvironmentVariable('PATH'))='' then WriteLn('[SKIP] big letters in the console: xterm is not installed') else{$ENDIF}
   Check({$IFDEF DARWIN}Pos('set font size of t to 22',Args.Text)>0{$ELSE}(Args.IndexOf('-fs')>0) and (Args.IndexOf('-fs')<Args.IndexOf('-e')){$ENDIF},'also in the console');
   MainForm.ZoomEditors(240); devEditor.SaveSettings;
   Check(devEditor.Font.Size=24,'saving the settings does not change what is seen');
   with TIniFile.Create(devData.INIFileName) do try Text:=ReadString('Editor','Font.Size','')+ReadString('Editor','Font_Size','') finally Free end; WriteLn('saved size: ',Text);
   Check(devEditor.PaperSize=Size,'exported code keeps the normal size');
   MainForm.actClassModeExecute(nil); Args.Clear; Args.Add('/bin/true'); BuildTerminalCommand(Args,True,'%s %d','Enter',Text,Args,'xterm');
   Check((devEditor.Font.Size=Size) and (devEditor.GutterFont.Size=Gutter) and (MainForm.EditorList.GetEditor.Text.Font.Size=Size) and (MainForm.CompilerOutput.Font.Height=Panel) and (RowHeight=Row) and (Pos('set font size',Args.Text)=0) and (Args.IndexOf('-fs')<0),'another click returns every size');
  finally Args.Free end;
  MainForm.actClassModeExecute(nil); Old:=devEditor.Font.Size; devEditor.SaveSettings; devEditor.LoadSettings;
  Check((Old=22) and (devEditor.Font.Size=Size),'if the IDE ends in class mode, the next start is normal'); MainForm.actClassModeExecute(nil);
  MainForm.actCloseAllExecute(nil);
 finally ExportAnswer:=''; devDirs.Exec:=OldExec; Timer.Free; Hook.Free end;
end;
// The templates of Windows programs, in C and C++. After ResourceTests, which uses the same environment
procedure WindowsTemplateTests;
var Template:TTemplate; Proj:TProject; Config:TWindowsGameConfig; Name,Folder,Report,Data,Out,OldExec:String; I,Old:Integer; HasWindows:Boolean; Selector:TComboBox; Start:QWord;
begin
 OldExec:=devDirs.Exec; devDirs.Exec:=IncludeTrailingPathDelimiter(SourceRoot); MainForm.Show; Selector:=MainForm.FindComponent('cmbStandard') as TComboBox;
 Data:=GetEnvironmentVariable('PENGUIN_RESOURCES_DATA'); if Data='' then Data:=Dir+'resources';
 try
  HasWindows:=GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN')<>'';
  for Name in TStringArray.Create('WinApp','WinAnim','FileEditor','MDIEditor') do for I:=0 to 1 do begin
   Template:=TTemplate.Create;
   try
    Template.ReadTemplateFile(SourceRoot+'/Templates/'+Name+'.template'); Template.Options.useGPP:=I=1;
    Check(FileExists(SourceRoot+'/Icons/'+Template.Icon),Name+' has its icon');
    Folder:=Dir+'plantillas/'+Name+IntToStr(I)+'/'; ForceDirectories(Folder);
    Proj:=TProject.Create(Folder+Name+'.dev',Name); MainForm.Project:=Proj;
    Check(Proj.AssignTemplate(Proj.FileName,Template),Name+' creates its project');
    Check((Name<>'WinAnim') or FileExists(Folder+'ball.bmp'),Name+' brings its other files');
    Check(ConfigTarget(Proj.Options.WindowsGame)=ptWindows,Name+' is for Windows from the start');
    if HasWindows then begin
     DiscoverWindowsGameConfig(IncludeTrailingPathDelimiter(Data),Config); Config.Mode:=cmWindows; Config.Enabled:=True;
     Config.Toolchain:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_TOOLCHAIN')); Config.Runner:=ExpandFileName(GetEnvironmentVariable('PENGUIN_TEST_WINDOWS_RUNNER'));
     Proj.Options.WindowsGame:=Config;
     for Old:=0 to Proj.Units.Count-1 do begin SaveName:=Proj.Units[Old].FileName; SaveAccepted:=True; Proj.Units[Old].Editor.Save end; Proj.SaveOptions;
     MainForm.UpdateTargetSelector;
     MainForm.actCompileExecute(nil); Start:=GetTickCount64;
     repeat CheckSynchronize(10); Application.ProcessMessages until not MainForm.Compiler.Compiling or (GetTickCount64-Start>60000);
     if not MainForm.Compiler.Succeeded then WriteLn(MainForm.LogOutput.Lines.Text,LastDialog);
     Check(MainForm.Compiler.Succeeded and FileExists(Proj.Executable),Name+' is built');
     Check((I=0) or (Selector.Items.IndexOf('C++20')>=0),'the Windows compiler has its own list');
     Out:=GetEnvironmentVariable('PENGUIN_TEMPLATES_OUT'); if Out<>'' then RunCommand('/bin/cp',[Proj.Executable,Out+'/'+Name+IntToStr(I)+'.exe'],Report);
    end;
    Proj.Modified:=False;
   finally Template.Free end;
   MainForm.actCloseAllExecute(nil); SetReply(mrNo); MainForm.actCloseProjectExecute(nil);
  end;
  if not HasWindows then WriteLn('[SKIP] building the Windows templates: no test toolchain configured');
 finally devDirs.Exec:=OldExec end;
end;
