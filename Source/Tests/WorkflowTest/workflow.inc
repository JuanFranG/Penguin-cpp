{ One exercise from beginning to end, with the actions of the IDE and the files
  that a package installs: see run.sh. Part of integrationtest.lpr. }
procedure WorkflowTest;
var
  Hook:TCallbacks; Timer:TTimer; OutDir,Home,Report,Exe,Zip:String; Code,I,Line:Integer; Started:QWord; Found:Boolean;
  Edit:TEditor; Config:TWindowsGameConfig; Command:TStringList; Selector:TComboBox; Options:TEditorPrintOptions; Profile:TProfileAnalysisForm;
 procedure Step(const S:String); begin WriteLn; WriteLn('== ',S) end;
 procedure Shell(const Script:String); begin RunCommandInDir(Home,'/bin/sh',['-c',Script+' 2>&1'],Report,Code); Code:=WEXITSTATUS(Code) end;
 procedure Settle; var Tick:Integer; begin Tick:=Hook.TargetTicks; Started:=GetTickCount64; while (GetTickCount64-Started<400) or (Hook.TargetTicks<Tick+8) do begin Application.ProcessMessages; Sleep(10) end end;
 procedure Build; begin
  Started:=GetTickCount64;
  repeat CheckSynchronize(10); Application.ProcessMessages until not MainForm.Compiler.Compiling or (GetTickCount64-Started>120000);
  if not MainForm.Compiler.Succeeded then WriteLn(MainForm.LogOutput.Lines.Text,LineEnding,'dialogos: ',DialogCount,' ',LastDialog);
  Check(not MainForm.Compiler.Compiling,'la compilacion termina');
 end;
 procedure WaitDebugger(Paused:Boolean; const S:String); begin
  Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10)
  until (Paused and MainForm.Debugger.Paused and (Edit.Text.CaretY=Line)) or not MainForm.Debugger.Executing or (GetTickCount64-Started>60000);
  Check((Paused and MainForm.Debugger.Paused and (Edit.Text.CaretY=Line)) or (not Paused and not MainForm.Debugger.Executing),S);
 end;
 function Export(System:Integer; const Name:String):Boolean; begin
  Hook.ExportForms:=0; Hook.ExportChoice:=System; Zip:=OutDir+Name+'.zip'; ExportAnswer:=Zip;
  MainForm.actExportProgramExecute(MainForm.FindComponent('actExportProgram')); ExportAnswer:=''; Result:=FileExists(Zip);
  Shell('rm -rf "'+OutDir+Name+'" && mkdir "'+OutDir+Name+'" && cd "'+OutDir+Name+'" && unzip -q "'+Zip+'" && find . -type f | sort');
 end;
begin
 OutDir:=IncludeTrailingPathDelimiter(GetEnvironmentVariable('PENGUIN_WORKFLOW')); Home:=OutDir+'Mis tareas/Figuras/';
 devDirs.Exec:=IncludeTrailingPathDelimiter(GetEnvironmentVariable('PENGUIN_WORKFLOW_DATA'));
 DiscoverWindowsGameConfig(devDirs.Exec,Config); MainForm.Compiler.StandaloneConfig:=Config;
 ForceDirectories(Home+'datos'); Command:=TStringList.Create;
 Hook:=TCallbacks.Create; Timer:=TTimer.Create(nil); Timer.Interval:=40; Timer.OnTimer:=Hook.AnswerWorkflow; Timer.Enabled:=True;
 AskProgramTarget:=True; Selector:=MainForm.FindComponent('cmbTarget') as TComboBox;
 Lang.Open('Spanish.lng'); MainForm.Show; Application.ProcessMessages;
 try
  Step('1. Un ejercicio de consola nuevo');
  AtomicWriteFile(Home+'saludo.cpp','#include <conio2.h>'+LineEnding+'#include <cstdlib>'+LineEnding+'#include <iostream>'+LineEnding+'using namespace std;'+LineEnding+LineEnding+
   'int main() {'+LineEnding+'    string nombre;'+LineEnding+'    cin >> nombre;'+LineEnding+'    textcolor(YELLOW);'+LineEnding+'    cprintf("Hola, %s\r\n", nombre.c_str());'+LineEnding+
   '    system("pause")'+LineEnding+'    return 0;'+LineEnding+'}'+LineEnding);
  Hook.TargetChoice:=1; Hook.TargetAlways:=True; SetReply(mrYes); MainForm.OpenFile(Home+'saludo.cpp'); Settle;
  Check((Hook.TargetForms=1) and (Hook.TargetReport='1') and (Selector.ItemIndex=1),'al abrirlo pregunta para que equipo es y recomienda este');
  MainForm.actCompileExecute(nil); Build;
  Check(not FileExists(Home+'saludo') and (MainForm.CompilerOutput.Items.Count>0),'el punto y coma que falta sale en la lista de errores');
  Edit:=MainForm.EditorList.GetEditor; Edit.Text.Lines[10]:='    system("pause");'; Edit.Text.Modified:=True;
  MainForm.actCompileExecute(nil); Build; Check(FileExists(Home+'saludo'),'corregido, compila para este equipo');
  Shell('echo Ana | ./saludo'); Check((Pos('Hola, Ana',Report)>0) and (Code=0),'saluda y hace la pausa sin Windows');

  Step('2. Un proyecto con graphics.h, dos archivos y datos');
  AtomicWriteFile(Home+'figuras.h','void dibujarFigura(int numero);'+LineEnding);
  AtomicWriteFile(Home+'figuras.cpp','#include <graphics.h>'+LineEnding+'#include "figuras.h"'+LineEnding+LineEnding+'void dibujarFigura(int numero) {'+LineEnding+
   '    int x = 80 + numero * 110;'+LineEnding+'    setcolor(numero + 9);'+LineEnding+'    setfillstyle(numero + 1, numero + 1);'+LineEnding+
   '    fillellipse(x, 200, 45, 60);'+LineEnding+'    bar3d(x - 30, 320, x + 30, 400, 12, 1);'+LineEnding+'}'+LineEnding);
  AtomicWriteFile(Home+'main.cpp','#include <graphics.h>'+LineEnding+'#include <conio.h>'+LineEnding+'#include <cstdlib>'+LineEnding+'#include <fstream>'+LineEnding+'#include "figuras.h"'+LineEnding+
   'using namespace std;'+LineEnding+LineEnding+'int main() {'+LineEnding+'    int cantidad = 0;'+LineEnding+'    ifstream archivo("datos/cantidad.txt");'+LineEnding+'    archivo >> cantidad;'+LineEnding+
   '    int gd = DETECT, gm;'+LineEnding+'    initgraph(&gd, &gm, "");'+LineEnding+'    for (int i = 0; i < cantidad; i++)'+LineEnding+'        dibujarFigura(i);'+LineEnding+
   '    writeimagefile("figuras.bmp");'+LineEnding+'#ifndef _WIN32'+LineEnding+'    printimage("Figuras");'+LineEnding+'#endif'+LineEnding+'    closegraph();'+LineEnding+
   '    cprintf("Figuras: %d\r\n", cantidad);'+LineEnding+'    system("pause");'+LineEnding+'    return cantidad;'+LineEnding+'}'+LineEnding);
  AtomicWriteFile(Home+'datos/cantidad.txt','5'+LineEnding); AtomicWriteFile(Home+'notas personales.txt','no compartir'+LineEnding);
  MainForm.actCloseAllExecute(nil);
  MainForm.Project:=TProject.Create(Home+'figuras.dev','Figuras');
  with MainForm.Project do begin
   Options.typ:=dptCon; Options.useGPP:=True; AddUnit(Home+'main.cpp',Node,False); AddUnit(Home+'figuras.cpp',Node,False);
   Units[0].CompileCpp:=True; Units[1].CompileCpp:=True; SaveAll;
  end;
  MainForm.actCloseProjectExecute(nil); MainForm.OpenProject(Home+'figuras.dev'); Settle;
  Check((Hook.TargetForms=1) and (Selector.ItemIndex=1),'usa la respuesta fijada para esta sesion, sin preguntar otra vez');
  MainForm.actRebuildExecute(nil); Build; Exe:=MainForm.Project.Executable; Check(FileExists(Exe) and (ExtractFileExt(Exe)<>'.exe'),'el proyecto compila para este equipo');
  Shell('"'+Exe+'" < /dev/null'); WriteLn(Report);
  Check((Code=5) and (Pos('Figuras: 5',Report)>0),'lee sus datos, dibuja y termina con su codigo');
  RenameFile(Home+'figuras.bmp',OutDir+'dibujo-nativo.bmp'); Check(FileExists(OutDir+'printimage.pdf'),'printimage deja una pagina en PDF');

  Step('3. El mismo proyecto para Windows');
  if Config.Runner='' then WriteLn('[SKIP] sin entorno Windows') else begin
   Selector.ItemIndex:=2; Selector.OnChange(Selector); MainForm.actRebuildExecute(nil); Build; Exe:=MainForm.Project.Executable;
   Check(FileExists(Exe) and (ExtractFileExt(Exe)='.exe'),'cambiar el selector crea un .exe');
   Check(WindowsGameCommand(MainForm.Project.Options.WindowsGame,Exe,'',WindowsDefaultPrefix(GetUserDataDir),Command)=wgOK,'Penguin sabe ejecutarlo');
   Command.Insert(0,'sh'); Command.Insert(0,'exec "$@" < /dev/null'); Command.Insert(0,'-c');
   RunCommandInDir(Home,'/bin/sh',Command.ToStringArray,Report,Code); Check(FileExists(Home+'figuras.bmp'),'el .exe se ejecuta y dibuja');
   RenameFile(Home+'figuras.bmp',OutDir+'dibujo-windows.bmp');
   Check(ReadText(OutDir+'dibujo-windows.bmp')=ReadText(OutDir+'dibujo-nativo.bmp'),'el dibujo es identico, pixel a pixel, al nativo');
   Selector.ItemIndex:=1; Selector.OnChange(Selector);
  end;

  Step('4. Depurar');
  DeleteFile(Home+'figuras.bmp'); Edit:=MainForm.Project.OpenUnit(1); Line:=8; MainForm.Debugger.AddBreakPoint(Line,Edit); MainForm.Debugger.AddWatchVar('numero');
  SetReply(mrYes); MainForm.actDebugExecute(nil); Build; Started:=GetTickCount64;
  repeat Application.ProcessMessages; CheckSynchronize(10) until MainForm.Debugger.Paused or (GetTickCount64-Started>60000);
  Check(MainForm.Debugger.Paused,'se detiene al empezar main'); MainForm.Debugger.Continue; WaitDebugger(True,'y despues dentro de dibujarFigura');
  Started:=GetTickCount64; while not PWatchVar(MainForm.Debugger.WatchVarList[0])^.Available and (GetTickCount64-Started<15000) do begin Application.ProcessMessages; CheckSynchronize(10) end;
  Check(Pos('0',PWatchVar(MainForm.Debugger.WatchVarList[0])^.Node.Text)>0,'muestra el valor de numero');
  MainForm.Debugger.DeleteBreakPointsOf(Edit); MainForm.Debugger.DeleteWatchVars(True); MainForm.Debugger.Continue; Started:=GetTickCount64;
  // Its output and keys are in a Terminal window of its own: the drawing shows that it went on
  repeat Application.ProcessMessages; CheckSynchronize(10) until FileExists(Home+'figuras.bmp') or not MainForm.Debugger.Executing or (GetTickCount64-Started>20000);
  Check(FileExists(Home+'figuras.bmp'),'sigue y termina el dibujo'); MainForm.Debugger.Stop; WaitDebugger(False,'y se puede detener en la pausa final');

  Step('5. Perfilar');
  MainForm.Project.SetCompilerOption(PROFILE_OPTION,1); MainForm.actRebuildExecute(nil); Build;
  Shell('"'+MainForm.Project.Executable+'" < /dev/null'); Profile:=TProfileAnalysisForm.Create(MainForm);
  try
   Profile.Show; Application.ProcessMessages; Found:=False;
   for I:=0 to Profile.lvFlat.Items.Count-1 do if Pos('dibujarFigura',Profile.lvFlat.Items[I].Caption)>0 then Found:=Trim(Profile.lvFlat.Items[I].SubItems[3])='5';
   Check(Found,'cuenta las 5 llamadas a dibujarFigura');
  finally Profile.Free end;
  MainForm.Project.SetCompilerOption(PROFILE_OPTION,0); DeleteFile(Home+'figuras.bmp'); DeleteFile(MainForm.ProfileDataFile(MainForm.Project.Executable));

  Step('6. Lo propio de Windows: Borland, icono, tiempos y un bucle');
  if Config.Runner='' then WriteLn('[SKIP] sin entorno Windows') else begin
   Selector.ItemIndex:=2; Selector.OnChange(Selector);
   Check(CopyFile(SourceRoot+'/Manual/examples/windows-resources/penguin.ico',Home+'penguin.ico'),'un icono para el programa');
   MainForm.Project.Options.Icon:='penguin.ico'; MainForm.Project.Options.IncludeVersionInfo:=True; MainForm.Project.Options.VersionInfo.ProductName:='Figuras de clase';
   MainForm.Project.SetCompilerOption(PROFILE_OPTION,1); MainForm.actRebuildExecute(nil); Build; Exe:=MainForm.Project.Executable;
   Check(FileExists(Exe) and (Pos('F'#0'i'#0'g'#0'u'#0'r'#0'a'#0's'#0' '#0'd'#0'e'#0' '#0'c'#0'l'#0'a'#0's'#0'e',ReadText(Exe))>0),'el .exe lleva su icono y su version');
   Check(WindowsGameCommand(MainForm.Project.Options.WindowsGame,Exe,'',WindowsDefaultPrefix(GetUserDataDir),Command)=wgOK,'y se ejecuta');
   Command.Insert(0,'sh'); Command.Insert(0,'exec "$@" < /dev/null'); Command.Insert(0,'-c'); RunCommandInDir(Home,'/bin/sh',Command.ToStringArray,Report,Code);
   Profile:=TProfileAnalysisForm.Create(MainForm);
   try
    Profile.Show; Application.ProcessMessages; Found:=False;
    for I:=0 to Profile.lvFlat.Items.Count-1 do if Pos('dibujarFigura',Profile.lvFlat.Items[I].Caption)>0 then
     Found:=(Trim(Profile.lvFlat.Items[I].SubItems[3])='5') and (Pos('0',Profile.lvFlat.Items[I].SubItems[1])>0);
    Check(Found,'el perfil da el tiempo y las 5 llamadas de dibujarFigura');
   finally Profile.Free end;
   DeleteFile(MainForm.ProfileDataFile(Exe)); DeleteFile(Home+'figuras.bmp');
   MainForm.Project.SetCompilerOption(PROFILE_OPTION,0); MainForm.Project.Options.Icon:=''; MainForm.Project.Options.IncludeVersionInfo:=False; Selector.ItemIndex:=1; Selector.OnChange(Selector);
   MainForm.Project.SaveAll; MainForm.actCloseProjectExecute(nil);
   // The same screen program, for this system and for Windows
   AtomicWriteFile(Home+'pantalla.cpp','#include <conio2.h>'+LineEnding+'#include <cstdio>'+LineEnding+'int main() {'+LineEnding+'    char celdas[2 * 12];'+LineEnding+'    clrscr();'+LineEnding+'    window(10, 5, 40, 10);'+LineEnding+
    '    gotoxy(3, 2);'+LineEnding+'    textcolor(YELLOW);'+LineEnding+'    cputs("Menu del dia");'+LineEnding+'    gettext(12, 6, 23, 6, celdas);'+LineEnding+'    FILE *archivo = fopen("pantalla.txt", "w");'+LineEnding+
    '    for (int i = 0; i < 12; i++) fputc(celdas[2 * i], archivo);'+LineEnding+'    fprintf(archivo, " %d %d", wherex(), wherey());'+LineEnding+'    fclose(archivo);'+LineEnding+'    return 0;'+LineEnding+'}'+LineEnding);
   MainForm.OpenFile(Home+'pantalla.cpp'); Settle; MainForm.actCompileExecute(nil); Build; Shell('script -q /dev/null ./pantalla < /dev/null > /dev/null || script -qc ./pantalla /dev/null < /dev/null > /dev/null'); Zip:=ReadText(Home+'pantalla.txt'); DeleteFile(Home+'pantalla.txt');
   Selector.ItemIndex:=2; Selector.OnChange(Selector); MainForm.actCompileExecute(nil); Build;
   Check(WindowsGameCommand(MainForm.Compiler.StandaloneConfig,Home+'pantalla.exe','',WindowsDefaultPrefix(GetUserDataDir),Command)=wgOK,'pantalla.exe');
   I:=Command.Count; Report:=''; for Code:=0 to I-1 do Report:=Report+' '''+Command[Code]+'''';
   AtomicWriteFile(Home+'correr.sh','exec'+Report+LineEnding); Shell('script -q /dev/null sh correr.sh < /dev/null > /dev/null || script -qc "sh correr.sh" /dev/null < /dev/null > /dev/null'); DeleteFile(Home+'correr.sh');
   WriteLn('pantalla: ',Zip,' | ',ReadText(Home+'pantalla.txt')); Check((Pos('Menu del dia',Zip)=1) and (ReadText(Home+'pantalla.txt')=Zip),'window, gettext y wherex dan lo mismo en los dos');
   MainForm.actCloseAllExecute(nil);
   if FileExists(ExtractFilePath(ExpandFileName(Config.Toolchain)+'/bin/')+'lldb-dap') and (GetEnvironmentVariable('PENGUIN_TEST_NO_DEBUGGER')='') then WindowsAttachMenuTest(Config) else WriteLn('[SKIP] sin depurador de Windows');
   MainForm.OpenProject(Home+'figuras.dev'); Settle;
  end;

  Step('7. Otro programa cambia un archivo');
  DialogCount:=0; SetReply(mrYes); Edit:=MainForm.Project.OpenUnit(0);
  AtomicWriteFile(Home+'main.cpp','// Revisado'+LineEnding+ReadText(Home+'main.cpp')); MainForm.FileMonitorNotifyChange(nil,mctChanged,Home+'main.cpp'); Settle;
  Check((DialogCount>=1) and (Edit.Text.Lines[0]='// Revisado'),'avisa y lo vuelve a cargar'); Check(rsMbYes='&Sí','con los botones en espanol');

  Step('8. Imprimir el codigo como PDF');
  FillChar(Options,SizeOf(Options),0); Options.Colors:=True; Options.Highlight:=True; Options.LineNumbers:=True; Options.WordWrap:=True;
  Check(PrintEditorToPDF(Edit.Text,Options,OutDir+'codigo.pdf')>=1,'el codigo se imprime en un PDF');

  Step('9. Exportar para otro equipo');
  Check(Export(0,'para-macOS') and (Pos('datos/cantidad.txt',Report)>0) and (Pos('notas personales',Report)=0),'macOS: van sus datos y no las notas personales');
  WriteLn(Hook.ExportReport); WriteLn(Hook.ExportNotes);
  {$IFDEF DARWIN}Shell('cd "'+OutDir+'para-macOS/"*/ && ./figuras < /dev/null; echo "[$?]"; make clean > /dev/null; make > /dev/null && ./figuras < /dev/null; echo "[$?]"');
  Check((Pos('[5]',Report)>0) and (Pos('[5]',Report)<>RPos('[5]',Report)),'el programa del .zip funciona, y su Makefile lo vuelve a crear');{$ENDIF}
  Check(Export(1,'para-Windows'),'Windows'); if Config.Toolchain<>'' then Check(Pos('/figuras.exe',Report)>0,'con el .exe dentro');
  Check(Export(2,'para-Linux') and (Pos('LEEME.txt',Report)>0),'Linux, con su guia');

  Step('10. Cerrar y volver a abrir');
  MainForm.Project.SaveAll; MainForm.actCloseProjectExecute(nil); Hook.TargetForms:=0; SessionTarget:=ptUndecided; MainForm.OpenProject(Home+'figuras.dev'); Settle;
  Check((Hook.TargetForms=0) and (Selector.ItemIndex=1) and (MainForm.Project.Units.Count=2),'el proyecto recuerda su destino');
  MainForm.Project.Modified:=False; MainForm.actCloseProjectExecute(nil);
  AtomicWriteFile(Home+'nuevo.cpp','int main() { return 0; }'+LineEnding); Hook.TargetChoice:=-1; MainForm.OpenFile(Home+'nuevo.cpp'); Settle;
  Check(Hook.TargetForms=1,'en una sesion nueva vuelve a preguntar por los programas nuevos');
  MainForm.actCloseAllExecute(nil);
 finally Timer.Free; Hook.Free; Command.Free end;
end;
