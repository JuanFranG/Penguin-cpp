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

unit Compiler;

interface

uses
  LCLIntf, LCLType, SysUtils, Dialogs, StdCtrls, Controls, ComCtrls, Forms, devRun, Version,
  Project, Utils, ProjectTypes, Classes, Graphics, devCFG, MakeNames, WindowsGameCore;

type
  TLogEntryEvent = procedure(const Msg: String) of object;
  TOutputEvent = procedure(const _Line, _Col, _Unit, _Message: String) of object;
  TCompEndEvent = procedure of object;
  TCompSuccessEvent = procedure of object;
  TRunEndEvent = procedure of object;

  // Quotes one argument (a folder with -I or -L) for where it goes: a command
  // split by Process.CommandToList, or a Makefile recipe run by /bin/sh
  TArgQuote = function(const Arg: String): String;

  TTarget = (ctInvalid, ctNone, ctFile, ctProject);

  TCompiler = class
  private
    fOnLogEntry: TLogEntryEvent;
    fOnOutput: TOutputEvent;
    fOnCompEnd: TCompEndEvent;
    fOnCompSuccess: TCompSuccessEvent;
    fOnRunEnd: TRunEndEvent;
    fProject: TProject;
    fSourceFile: String;
    fRunParams: String;
    fMakefile: String;
    fTarget: TTarget;
    fErrCount: integer;
    fCheckSyntax: Boolean;
    fWarnCount: integer;
    fStartTime: QWord; // GetTickCount64: a cardinal overflows after 49.7 days of uptime
    fShowOutputInfo: boolean;
    fCompilerSet: TdevCompilerSet;
    fGameCompilerSet: TdevCompilerSet;
    fStandaloneConfig, fActiveConfig: TWindowsGameConfig;
    fWindowsActive: Boolean;
    fSucceeded: Boolean;
    function HasConsoleSupport: Boolean;
    function HasDebugServer: Boolean;
    function ConsoleDefines: String;
    function ConsoleObject(ForMake: Boolean = False): String;
    function ConsoleSource: String;
    function ConsoleCodePage: String;
    function ConsoleCompileCommand(const Command: String): String;
    procedure SetCompilerSet(Value: TdevCompilerSet);
    function ConfigureWindowsGameCompiler: Boolean;
    function CheckResources: Boolean;
    procedure DoLogEntry(const msg: String);
    procedure DoOutput(const s1, s2, s3, s4: String);
    function GetMakeFile: String;
    function GetCompiling: Boolean;
    procedure RunTerminate(Sender: TObject);
    procedure RunConsoleProgram(const FileToRun, Params, Dir: String);
    procedure InitProgressForm;
    procedure ProcessProgressForm(const Line: String);
    procedure EndProgressForm;
  public
    constructor Create;
    function SelectCompatibility: Boolean;
    property WindowsActive: Boolean read fWindowsActive;
    // DebugPort: the program waits there for LLDB before main (0: a plain run)
    procedure RunWindowsGame(DebugPort: Integer = 0);
    function SourceExecutable: String;
    // A program of the Windows compiler's folder (lldb-dap, llvm-profdata); '' when it has none
    function WindowsTool(const Name: String): String;
    property StandaloneConfig: TWindowsGameConfig read fStandaloneConfig write fStandaloneConfig;
    destructor Destroy; override;
    procedure BuildMakeFile(ForClean: Boolean = False);
    procedure CheckSyntax;
    function Compile: Boolean;
    procedure Run;
    procedure Clean;
    function RebuildAll: Boolean;
    property Compiling: Boolean read GetCompiling;
    property Succeeded: Boolean read fSucceeded;
    property Project: TProject read fProject write fProject;
    property OnLogEntry: TLogEntryEvent read fOnLogEntry write fOnLogEntry;
    property OnOutput: TOutputEvent read fOnOutput write fOnOutput;
    property OnCompEnd: TCompEndEvent read fOnCompEnd write fOnCompEnd;
    property OnCompSuccess: TCompSuccessEvent read fOnCompSuccess write fOnCompSuccess;
    property OnRunEnd: TRunEndEvent read fOnRunEnd write fOnRunEnd;
    property SourceFile: String read fSourceFile write fSourceFile;
    property CompilerSet: TdevCompilerSet read fCompilerSet write SetCompilerSet;
    property RunParams: String read fRunParams write fRunParams; // only for nonproject compilations
    property MakeFile: String read GetMakeFile;
    property Target: TTarget read fTarget write fTarget;
    property WarningCount: integer read fWarnCount;
    property ErrorCount: integer read fErrCount;
    procedure AbortThread;
    procedure StopAndWait; // before the IDE closes
  protected
    fCompileParams: String;
    fCppCompileParams: String;
    fMakeParams: String;
    fLibrariesParams: String;
    fIncludesParams: String;
    fCppIncludesParams: String;
    fBinDirs: String;
    fDevRun: TDevRun;
    fAbortThread: boolean;
    procedure WriteLinkRule(var F: TextFile);
    procedure GetCompileParams;
    procedure GetLibrariesParams(Quote: TArgQuote = nil);
    procedure GetIncludesParams(Quote: TArgQuote = nil);
    function CheckMakeNames: Boolean;
    procedure LaunchThread(const s, dir: String);
    procedure ThreadCheckAbort(var AbortThread: boolean);
    procedure OnCompilationTerminated(Sender: TObject);
    procedure OnLineOutput(Sender: TObject; const Line: String);
    procedure ProcessOutput(const line: String);
    procedure WriteMakeHeader(var F: TextFile); // append commented header
    procedure WriteMakeDefines(var F: TextFile); // append definitions
    procedure WriteMakeTarget(var F: TextFile); // append target definitions (PHONY, all)
    procedure WriteMakeIncludes(var F: TextFile); // append list of includes
    procedure WriteMakeClean(var F: TextFile); // append cleaning rules
    procedure WriteMakeObjFilesRules(var F: TextFile); // append linkage rules
  end;

implementation

uses
  MultiLangSupport, Macros, devExec, main, StrUtils, Process, devPlatform, SHA1, IniFiles, WindowsSetupFrm;

constructor TCompiler.Create;
var Ini: TMemIniFile;
begin
  inherited Create;
  DiscoverWindowsGameConfig(devDirs.Exec, fStandaloneConfig);
  Ini := TMemIniFile.Create(devData.INIFileName);
  try ReadWindowsGameConfig(Ini, fStandaloneConfig) finally Ini.Free end;
end;

function TCompiler.SourceExecutable: String;
begin
  if fWindowsActive then Result := ChangeFileExt(fSourceFile, '.exe')
  else Result := ChangeFileExt(fSourceFile, EXE_EXT);
end;

function TCompiler.HasConsoleSupport: Boolean;
begin
  Result := fWindowsActive and not fCheckSyntax and
    (((fTarget = ctFile) and (GetFileTyp(fSourceFile) in [utcSrc, utcppSrc])) or
     ((fTarget = ctProject) and Assigned(fProject) and (fProject.Options.typ in [dptCon, dptGUI]))) and
    ((ConsoleCodePage <> '0') or HasDebugServer);
end;

// Builds with debug information answer LLDB themselves (Compat/windows/debug-server.c)
function TCompiler.HasDebugServer: Boolean;
begin
  if (fTarget = ctProject) and Assigned(fProject) then Result := fProject.GetCompilerOption('-g3') <> 0
  else Result := Assigned(fCompilerSet) and (fCompilerSet.GetOption('-g3') <> 0);
end;

function TCompiler.ConsoleDefines: String;
begin
  Result := ' -DPENGUIN_CONSOLE_CP=' + ConsoleCodePage;
  if HasDebugServer then Result := Result + ' -DPENGUIN_DEBUG';
end;

function TCompiler.WindowsTool(const Name: String): String;
var C, Cpp: String;
begin
  Result := '';
  if ResolveWindowsCompilers(fActiveConfig, C, Cpp) = wgOK then Result := ExtractFilePath(C) + Name;
  if not FileExists(Result) then Result := '';
end;

function TCompiler.ConsoleSource: String;
begin Result := fActiveConfig.DataDirectory + 'Compat/windows/console-startup.c' end;

function TCompiler.ConsoleObject(ForMake: Boolean): String;
begin
  if Assigned(fProject) then Result := fProject.Executable else Result := SourceExecutable;
  Result := Result + '.penguin-console.win.o';
  if ForMake then Result := ExtractRelativePath(fProject.FileName, Result);
end;

function TCompiler.ConsoleCodePage: String;
begin
  // 0: the program manages its console, or is a window application
  if (fTarget = ctProject) and Assigned(fProject) and (fProject.Options.typ = dptGUI) then Exit('0');
  case fActiveConfig.ConsoleProfile of
    wcOEM437: Result := '437';
    wcANSI1252: Result := '1252';
    wcProgram: Result := '0';
  else Result := '65001' end;
end;

function ShellArgument(const Value: String): String;
begin
  // A standalone shell has no make dollar expansion.
  Result := StringReplace(MakeShellArg(Value), '$$', '$', [rfReplaceAll]);
end;

function TCompiler.ConsoleCompileCommand(const Command: String): String;
var Args: TStringList; I: Integer; C, Cpp, Build, Link: String;
begin
  if ResolveWindowsCompilers(fActiveConfig, C, Cpp) <> wgOK then
    raise EInOutError.Create('Windows console compiler unavailable');
  Args := TStringList.Create;
  try
    CommandToList(Command, Args); Link := '';
    for I := 0 to Args.Count-1 do Link := Link + ' ' + ShellArgument(Args[I]);
    Build := ShellArgument(C) + ' -std=c11 -c ' + ShellArgument(ConsoleSource) +
      ConsoleDefines + ' -o ' + ShellArgument(ConsoleObject);
    Result := Build + ' &&' + Link;
  finally Args.Free end;
end;

function TCompiler.SelectCompatibility: Boolean;
begin
  Result := False;
  fWindowsActive := False;
  if (fTarget = ctProject) and Assigned(fProject) then begin
    fProject.ResolveCompatibility;
    fActiveConfig := fProject.Options.WindowsGame;
    fWindowsActive := fActiveConfig.Enabled;
  end else if fTarget = ctFile then begin
    fActiveConfig := fStandaloneConfig;
    case fActiveConfig.Mode of
      cmWindows: fWindowsActive := True;
      cmAutomatic: fWindowsActive := FileNeedsWindows(fSourceFile, nil,
          (fActiveConfig.Toolchain <> '') and (fActiveConfig.Runner <> '')) or
        (Assigned(fCompilerSet) and (Pos('w64-mingw32', fCompilerSet.gccName) > 0));
    end;
    fActiveConfig.Enabled := fWindowsActive;
  end;
  if not fWindowsActive and Assigned(fCompilerSet) and
    (Pos('w64-mingw32', fCompilerSet.gccName) > 0) then begin
    MessageDlg('Native compilation requires the Apple developer tools or a native compiler. Select Automatic or Windows to use the included environment.', mtInformation, [mbOK], 0);
    Exit;
  end;
  Result := True;
end;

destructor TCompiler.Destroy;
begin
  StopAndWait;
  fGameCompilerSet.Free;
  inherited Destroy;
end;

procedure TCompiler.SetCompilerSet(Value: TdevCompilerSet);
begin
  if Value = fGameCompilerSet then Exit;
  FreeAndNil(fGameCompilerSet);
  fCompilerSet := Value;
  fWindowsActive := False;
end;

function TCompiler.ConfigureWindowsGameCompiler: Boolean;
var C, Cpp, MakeProgram: String; Error: TWindowsGameError;
begin
  Result := True;
  if not fWindowsActive then Exit;
  Result := False;
  if Assigned(fProject) and (not (fProject.Options.typ in [dptCon, dptGUI]) or fProject.Options.UseCustomMakefile) then begin
    MessageDlg('Windows game mode requires an executable project with a generated Makefile.', mtError, [mbOK], 0);
    Exit;
  end;
  if not EnsureWindowsEnvironment(fActiveConfig, GetUserDataDir) then Exit;
  Error := ResolveWindowsCompilers(fActiveConfig, C, Cpp);
  if Error <> wgOK then begin
    MessageDlg(WindowsGameErrorText(Error), mtError, [mbOK], 0); Exit;
  end;
  if not Assigned(fGameCompilerSet) then begin
    MakeProgram := WindowsMakeProgram(fActiveConfig);
    if MakeProgram = '' then MakeProgram := fCompilerSet.makeName;
    if not FileExists(MakeProgram) and (fCompilerSet.BinDir.Count > 0) and
      FileExists(IncludeTrailingPathDelimiter(fCompilerSet.BinDir[0]) + MakeProgram) then
      MakeProgram := IncludeTrailingPathDelimiter(fCompilerSet.BinDir[0]) + MakeProgram;
    fGameCompilerSet := TdevCompilerSet.Create;
    fGameCompilerSet.Assign(fCompilerSet);
    fGameCompilerSet.makeName := MakeProgram;
    fGameCompilerSet.BinDir.Clear;
    fGameCompilerSet.BinDir.Add(ExtractFileDir(C));
    fGameCompilerSet.CDir.Clear; fGameCompilerSet.CppDir.Clear; fGameCompilerSet.LibDir.Clear;
    {$IFNDEF DARWIN}
    // <Windows.h> works on Windows and macOS; Linux file names are case-sensitive.
    fGameCompilerSet.CDir.Add(IncludeTrailingPathDelimiter(fActiveConfig.DataDirectory) + 'Compat/windows/include-case');
    fGameCompilerSet.CppDir.Add(IncludeTrailingPathDelimiter(fActiveConfig.DataDirectory) + 'Compat/windows/include-case');
    {$ENDIF}
    fGameCompilerSet.CDir.Add(IncludeTrailingPathDelimiter(fActiveConfig.DataDirectory) + 'Compat/windows/include');
    fGameCompilerSet.CppDir.Add(IncludeTrailingPathDelimiter(fActiveConfig.DataDirectory) + 'Compat/windows/include');
    fGameCompilerSet.CppDir.Add(IncludeTrailingPathDelimiter(fActiveConfig.DataDirectory) + 'Compat/common/include');
    fGameCompilerSet.gccName := ExtractFileName(C);
    fGameCompilerSet.gppName := ExtractFileName(Cpp);
    // Native SDK flags must not leak into the Windows target.
    fGameCompilerSet.AddtoComp := False;
    fGameCompilerSet.AddtoLink := True;
    // Standard Windows import libraries also support standalone programs.
    fGameCompilerSet.LinkOpts := '-static -lgdi32 -lwinmm -lws2_32';
    if Assigned(fProject) and (fProject.Options.typ = dptGUI) then
      fGameCompilerSet.LinkOpts := fGameCompilerSet.LinkOpts + ' -mwindows';
    fGameCompilerSet.Name := 'Windows x64 (MinGW-w64)';
    fCompilerSet := fGameCompilerSet;
  end;
  SetPath(ExtractFileDir(C) + PathSeparator + ExtractFileDir(fCompilerSet.makeName));
  Result := True;
end;

procedure TCompiler.RunWindowsGame(DebugPort: Integer);
var Command, Args: TStringList; Error: TWindowsGameError; ProgramName, Terminal, Prefix, FileName, Params: String; GUI: Boolean;
begin
  Command := TStringList.Create; Args := TStringList.Create;
  try
    Prefix := WindowsDefaultPrefix(GetUserDataDir);
    GUI := Assigned(fProject) and (fProject.Options.typ = dptGUI);
    if Assigned(fProject) then begin FileName := fProject.Executable; Params := fProject.Options.CmdLineArgs end
    else begin FileName := SourceExecutable; Params := fRunParams end;
    Error := WindowsGameCommand(fActiveConfig, FileName, Params, Prefix, Command, DebugPort);
    if Error <> wgOK then begin
      MessageDlg(WindowsGameErrorText(Error), mtError, [mbOK], 0); Exit;
    end;
    if not GUI then begin
      WrapWindowsConsoleCommand(Command);
      if not BuildTerminalCommand(Command, devData.ConsolePause, Lang[ID_RUN_EXITED],
        Lang[ID_RUN_PRESSENTER], Terminal, Args, devData.TerminalProgram) then begin
        MessageDlg(Lang[ID_RUN_NOTERMINAL], mtError, [mbOK], 0); Exit;
      end;
      devExecutor.ExecuteAndWatch(Terminal, Args, ExtractFileDir(FileName), RunTerminate);
    end else begin
      ProgramName := Command[0]; Command.Delete(0);
      devExecutor.ExecuteAndWatch(ProgramName, Command, ExtractFileDir(FileName), RunTerminate);
    end;
    MainForm.UpdateAppTitle;
  finally Args.Free; Command.Free end;
end;

procedure TCompiler.DoLogEntry(const msg: String);
begin
  if Assigned(fOnLogEntry) then
    fOnLogEntry(msg);
end;

procedure TCompiler.DoOutput(const s1, s2, s3, s4: String);
begin
  if Assigned(fOnOutput) then
    fOnOutput(s1, s2, s3, s4);
end;

function TCompiler.GetMakeFile: String;
begin
  if not FileExists(fMakeFile) then
    BuildMakeFile;
  result := fMakefile;
end;

function TCompiler.CheckResources: Boolean;
var
  Input, MessageText: String;
  I: Integer;
begin
  Result := True;
  Input := '';
  if (fTarget = ctFile) and (GetFileTyp(fSourceFile) = utResSrc) then
    Input := fSourceFile
  else if (fTarget = ctProject) and Assigned(fProject) then begin
    // A native custom Makefile owns resource compilation and linking itself.
    if fProject.Options.UseCustomMakefile and not fWindowsActive then Exit;
    for I := 0 to fProject.Units.Count - 1 do
      if (GetFileTyp(fProject.Units[I].FileName) = utResSrc) and
        (fProject.Units[I].Compile or
         (SameText(ExtractFileExt(fProject.Units[I].FileName), RES_EXT) and fProject.Units[I].Link)) then begin
        Input := fProject.Units[I].FileName;
        Break;
      end;
    if Input = '' then
      for I := 0 to fProject.Options.ObjFiles.Count - 1 do
        if GetFileTyp(fProject.Options.ObjFiles[I]) = utResSrc then begin
          Input := fProject.Options.ObjFiles[I]; Break;
        end;
    if fWindowsActive and (Input = '') then
      with fProject.Options do begin
        if PrivateResource <> '' then Input := PrivateResource
        else if Icon <> '' then Input := Icon
        else if IncludeVersionInfo or SupportXPThemes then Input := fProject.FileName;
      end;
  end;
  if Input = '' then Exit;
  Result := False;
  fSucceeded := False;
  fErrCount := 1;
  MessageText := Format(Lang[ID_ERR_UNSUPPORTEDRESOURCES], [Input]);
  DoLogEntry('[Error] ' + MessageText);
  MessageDlg(MessageText, mtError, [mbOK], 0);
end;

procedure TCompiler.BuildMakeFile(ForClean: Boolean);
var
  F: TextFile;
  MessageText: String;

  procedure EnsureOutputDirectory(const Directory: String);
  var
    Path: String;
  begin
    if Directory = '' then Exit;
    Path := fProject.ResolvePath(Directory);
    if not ForceDirectories(Path) then
      raise EInOutError.Create(Path);
  end;

begin
  if not SelectCompatibility then begin fMakeFile := ''; Exit end;
  if not ForClean and not CheckResources then begin fMakeFile := ''; Exit end;
  if not Assigned(fProject) then begin
    fMakeFile := '';
    Exit;
  end else if fProject.Options.UseCustomMakefile and not fProject.Options.WindowsGame.Enabled then begin
    fMakefile := fProject.MakeFileName;
    Exit;
  end;

  if not ConfigureWindowsGameCompiler then begin
    fMakeFile := ''; Exit;
  end;

  // Names make cannot hold: no Makefile, and Compile stops (fMakefile = '')
  if not CheckMakeNames then begin
    fMakefile := '';
    Exit;
  end;

  fMakefile := fProject.MakeFileName;
  DoLogEntry(Lang[ID_LOG_BUILDINGMAKEFILE]);
  DoLogEntry('--------');
  DoLogEntry(Format(Lang[ID_LOG_MAKEFILENAME], [fMakefile]));
  try
    EnsureOutputDirectory(fProject.Options.ObjectOutput);
    EnsureOutputDirectory(fProject.Options.ExeOutput);
    AssignFile(F, fMakefile);
    Rewrite(F);
    try
      WriteMakeHeader(F);
      WriteMakeDefines(F);
      WriteMakeTarget(F);
      WriteMakeIncludes(F);
      WriteMakeClean(F);
      WriteLinkRule(F);
      WriteMakeObjFilesRules(F);
    finally
      CloseFile(F);
    end;
  except
    on E: EInOutError do begin
      MessageText := Format(Lang[ID_ERR_SAVEFILE], [fMakefile]) + LineEnding + E.Message;
      fMakefile := '';
      DoLogEntry(MessageText);
      MessageDlg(MessageText, mtError, [mbOK], 0);
      Exit;
    end;
  end;

  if FileExists(fMakeFile) then
    FileSetDate(fMakefile, DateTimeToFileDate(Now)); // fix the "Clock skew detected" warning ;)
end;

{ Makefiles: file names are written with MakeNames (MakeRuleName in rules,
  MakeShellArg in recipes) }

// An argument of a command split by Process.CommandToList (see Compile)
function CommandArg(const S: String): String;
begin
  Result := '"' + S + '"';
end;

// Source of unit I relative to the project (the Makefile's folder)
function UnitSource(Project: TProject; I: integer): String;
begin
  Result := MakeSourceName(Project.FileName, Project.ResolvePath(Project.Units[I].FileName));
end;

// Its object file: next to it, or in the project's object folder
function UnitObject(Project: TProject; I: integer): String;
begin
  if Project.Options.WindowsGame.Enabled then
    Result := MakeObjectName(Project.FileName, Project.ResolvePath(Project.Units[I].FileName), Project.Options.ObjectOutput, '.win.o')
  else
    Result := MakeObjectName(Project.FileName, Project.ResolvePath(Project.Units[I].FileName), Project.Options.ObjectOutput, OBJ_EXT);
end;

// Units that are compiled into objects: C and C++ sources (headers are not,
// and resource scripts are for Windows)
function UnitIsBuilt(Project: TProject; I: integer): Boolean;
begin
  Result := Project.Units[I].Compile and (GetFileTyp(Project.Units[I].FileName) in [utcSrc, utcppSrc]);
end;

// The object files to link, and the program, quoted for a recipe
function LinkObjects(Project: TProject): String;
var
  I: integer;
begin
  Result := '';
  for I := 0 to Project.Units.Count - 1 do
    if UnitIsBuilt(Project, I) and Project.Units[I].Link then
      Result := Result + ' ' + MakeShellArg(UnitObject(Project, I));
end;

// A program name that ends in ")" (Tarea (1)) is an archive member to make
// (archive(member)): it never sees the file and links it on every build.
// The result is right, so such names are not refused.
function ProgramArg(Project: TProject): String;
begin
  Result := MakeShellArg(ExtractRelativePath(Project.FileName, Project.Executable));
end;

function TCompiler.CheckMakeNames: Boolean;

  function Check(const Name: String): Boolean;
  begin
    Result := not MakeUnsafe(Name);
    if not Result then begin
      DoLogEntry(Format(Lang[ID_ERR_MAKEUNSAFENAME], [Name]));
      MessageDlg(Format(Lang[ID_ERR_MAKEUNSAFENAME], [Name]), mtError, [mbOK], 0);
    end;
  end;

var
  I: integer;
begin
  Result := False;
  if not Check(ExtractRelativePath(fProject.FileName, fProject.Executable)) then
    Exit;
  for I := 0 to fProject.Units.Count - 1 do
    if UnitIsBuilt(fProject, I) then
      if not Check(UnitSource(fProject, I)) or not Check(UnitObject(fProject, I)) then
        Exit;
  if HasConsoleSupport and (not Check(ConsoleSource) or not Check(ConsoleObject(True))) then Exit;
  for I := 0 to fProject.Options.MakeIncludes.Count - 1 do
    if not Check(fProject.Options.MakeIncludes[I]) then
      Exit;
  Result := True;
end;

procedure TCompiler.WriteMakeHeader(var F: TextFile);
begin
  // The name comes from the .dev file: one line, whatever it holds
  Writeln(F, '# Project: ' + StringReplace(StringReplace(fProject.Name, #13, ' ', [rfReplaceAll]), #10, ' ',
    [rfReplaceAll]));
  Writeln(F, '# Makefile created by ' + DEVCPP + ' ' + DEVCPP_VERSION);
  Writeln(F);
  if fCheckSyntax then begin
    Writeln(F, '# This Makefile is written for syntax check!');
    Writeln(F, '# Regenerate it if you want to use this Makefile to build.');
    Writeln(F);
  end;
end;

procedure TCompiler.WriteMakeDefines(var F: TextFile);
var
  Objects: String;
  I: integer;
begin
  // Object files, for the rules
  Objects := '';
  for I := 0 to fProject.Units.Count - 1 do
    if UnitIsBuilt(fProject, I) then
      Objects := Objects + ' ' + MakeRuleName(UnitObject(fProject, I));

  if HasConsoleSupport then Objects := Objects + ' ' + MakeRuleName(ConsoleObject(True));

  // Flags, with the folders quoted for /bin/sh
  GetCompileParams;
  GetLibrariesParams(MakeShellArg);
  GetIncludesParams(MakeShellArg);
  if fProject.Options.typ = dptDyn then begin // shared library: position independent code
    fCompileParams := fCompileParams + ' -fPIC';
    fCppCompileParams := fCppCompileParams + ' -fPIC';
  end;

  if (Pos(' -g3', fCompileParams) > 0) or (Pos('-g3', fCompileParams) = 1) then begin
    Writeln(F, 'CPP      = ' + fCompilerSet.gppName + ' -D__DEBUG__');
    Writeln(F, 'CC       = ' + fCompilerSet.gccName + ' -D__DEBUG__');
  end else begin
    Writeln(F, 'CPP      = ' + fCompilerSet.gppName);
    Writeln(F, 'CC       = ' + fCompilerSet.gccName);
  end;
  Writeln(F, 'OBJ      =' + Objects);
  Writeln(F, 'BIN      = ' + MakeRuleName(ExtractRelativePath(fProject.FileName, fProject.Executable)));
  Writeln(F, 'LIBS     = ' + fLibrariesParams);
  Writeln(F, 'INCS     = ' + fIncludesParams);
  Writeln(F, 'CXXINCS  = ' + fCppIncludesParams);
  Writeln(F, 'CXXFLAGS = $(CXXINCS) ' + fCppCompileParams);
  Writeln(F, 'CFLAGS   = $(INCS) ' + fCompileParams);
  Writeln(F);
end;

procedure TCompiler.WriteMakeTarget(var F: TextFile);
begin
  if fCheckSyntax then
    Writeln(F, '.PHONY: all all-before all-after clean clean-custom $(OBJ) $(BIN)')
  else
    Writeln(F, '.PHONY: all all-before all-after clean clean-custom');
  Writeln(F);
  Writeln(F, 'all: all-before $(BIN) all-after');
  Writeln(F);
end;

procedure TCompiler.WriteMakeIncludes(var F: TextFile);
var
  I: integer;
begin
  for I := 0 to fProject.Options.MakeIncludes.Count - 1 do
    Writeln(F, 'include ' + MakeRuleName(fProject.Options.MakeIncludes[I]));
  if fProject.Options.MakeIncludes.Count > 0 then
    Writeln(F);
end;

procedure TCompiler.WriteMakeObjFilesRules(var F: TextFile);
var
  I: integer;
  Source, ObjFile, BuildCmd: String;
begin
  if HasConsoleSupport then begin
    Writeln(F);
    Writeln(F, MakeRuleName(ConsoleObject(True)) + ': ' + MakeRuleName(ConsoleSource) + ' $(MAKEFILE_LIST)');
    Writeln(F, #9 + '$(CC) -std=c11 -c ' + MakeShellArg(ConsoleSource) +
      ConsoleDefines + ' -o ' + MakeShellArg(ConsoleObject(True)));
  end;
  for I := 0 to fProject.Units.Count - 1 do begin
    if not UnitIsBuilt(fProject, I) then
      Continue;
    Source := UnitSource(fProject, I);
    ObjFile := UnitObject(fProject, I);

    // objectfile: sourcefile
    Writeln(F);
    Writeln(F, MakeRuleName(ObjFile) + ': ' + MakeRuleName(Source));

    // Write custom build command
    if fProject.Units[I].OverrideBuildCmd and (fProject.Units[I].BuildCmd <> '') then begin
      BuildCmd := fProject.Units[I].BuildCmd;
      BuildCmd := StringReplace(BuildCmd, '<CRTAB>', #10#9, [rfReplaceAll]);
      Writeln(F, #9 + BuildCmd);

      // Or roll our own
    end else if fCheckSyntax then begin
      if fProject.Units[I].CompileCpp then
        Writeln(F, #9 + '$(CPP) -c ' + MakeShellArg(Source) + ' $(CXXFLAGS)')
      else
        Writeln(F, #9 + '$(CC) -c ' + MakeShellArg(Source) + ' $(CFLAGS)');
    end else begin
      if fProject.Units[I].CompileCpp then
        Writeln(F, #9 + '$(CPP) -c ' + MakeShellArg(Source) + ' -o ' + MakeShellArg(ObjFile) + ' $(CXXFLAGS)')
      else
        Writeln(F, #9 + '$(CC) -c ' + MakeShellArg(Source) + ' -o ' + MakeShellArg(ObjFile) + ' $(CFLAGS)');
    end;
  end;
  Writeln(F);
end;

procedure TCompiler.WriteMakeClean(var F: TextFile);
var
  I: integer;
  Files: String;
begin
  // rm -f with each name; Dev-C++ ran the IDE itself (INTERNAL_DEL) on $(OBJ)
  Files := '';
  for I := 0 to fProject.Units.Count - 1 do
    if UnitIsBuilt(fProject, I) then
      Files := Files + ' ' + MakeShellArg(UnitObject(fProject, I));
  if fWindowsActive and (fProject.Options.typ = dptCon) then
    Files := Files + ' ' + MakeShellArg(ConsoleObject(True));
  Writeln(F, 'clean: clean-custom');
  Writeln(F, #9 + CLEAN_PROGRAM + Files + ' ' + ProgramArg(fProject));
  Writeln(F);
end;

procedure TCompiler.WriteLinkRule(var F: TextFile);
var
  Driver: String;
begin
  if fWindowsActive then Writeln(F, '$(BIN): $(OBJ) $(MAKEFILE_LIST)')
  else Writeln(F, '$(BIN): $(OBJ)');
  if fCheckSyntax then Exit;

  if fProject.Options.typ = dptStat then begin
    Writeln(F, #9 + 'ar r ' + ProgramArg(fProject) + LinkObjects(fProject));
    Writeln(F, #9 + 'ranlib ' + ProgramArg(fProject));
    Exit;
  end;

  if fProject.Options.useGPP then Driver := '$(CPP)'
  else Driver := '$(CC)';
  if fProject.Options.typ = dptDyn then Driver := Driver + ' -shared';
  Writeln(F, #9 + Driver + LinkObjects(fProject) + ' -o ' + ProgramArg(fProject) + ' $(LIBS)');
end;

procedure TCompiler.GetCompileParams;
var
  I, val: integer;
  option: TCompilerOption;
begin
  // Force syntax checking when we have to
  if fCheckSyntax then begin
    fCompileParams := '-fsyntax-only';
    fCppCompileParams := '-fsyntax-only';
    fMakeParams := '';
  end else begin
    fCompileParams := '';
    fCppCompileParams := '';
    fMakeParams := '';
  end;

  // Walk all options
  for I := 0 to fCompilerSet.Options.Count - 1 do begin
    option := PCompilerOption(fCompilerSet.Options[I])^;

    // consider project specific options for the compiler, else global compiler options
    if (Assigned(fProject) and (I < Length(fProject.Options.CompilerOptions))) or (not Assigned(fProject) and
      (option.Value > 0)) then begin
      if option.IsC then begin
        if Assigned(option.Choices) then begin
          if Assigned(fProject) then
            val := fProject.Options.CompilerOptions[I]
          else
            val := option.Value;
          if (val > 0) and (val < option.Choices.Count) then
            fCompileParams := fCompileParams + ' ' + option.Setting +
              option.Choices.Values[option.Choices.Names[val]];
        end else if (Assigned(fProject) and (fProject.Options.CompilerOptions[I] = 1)) or (not
          Assigned(fProject)) then begin
          fCompileParams := fCompileParams + ' ' + option.Setting;
        end;
      end;
      if option.IsCpp then begin
        if Assigned(option.Choices) then begin
          if Assigned(fProject) then
            val := fProject.Options.CompilerOptions[I]
          else
            val := option.Value;
          if (val > 0) and (val < option.Choices.Count) then
            fCppCompileParams := fCppCompileParams + ' ' + option.Setting +
              option.Choices.Values[option.Choices.Names[val]];
        end else if (Assigned(fProject) and (fProject.Options.CompilerOptions[I] = 1)) or (not
          Assigned(fProject)) then begin
          fCppCompileParams := fCppCompileParams + ' ' + option.Setting;
        end;
      end;
       if (not option.IsC) AND (not option.IsCpp) AND (not option.IsLinker) then begin
        if option.Setting='-j' then
        begin
          if Assigned(option.Choices) then begin
            if Assigned(fProject) then
              val := fProject.Options.CompilerOptions[I]
            else
              val := option.Value;
            if (val > 0) and (val < option.Choices.Count) then
              fMakeParams := fMakeParams + ' ' + option.Setting +
                option.Choices.Values[option.Choices.Names[val]];
          end else if (Assigned(fProject) and (fProject.Options.CompilerOptions[I] = 1)) or (not
            Assigned(fProject)) then begin
            fMakeParams := fMakeParams + ' ' + option.Setting + option.Choices.Values[option.Choices.Names[val]];
          end;
        end;
      end;

    end;
  end;

  // Add custom commands inherited from Tools >> Compiler Options
  with fCompilerSet do begin
    if (Length(CompOpts) > 0) and AddtoComp then begin
      fCompileParams := fCompileParams + ' ' + CompOpts;
      fCppCompileParams := fCppCompileParams + ' ' + CompOpts;
    end;
  end;

  // Add custom commands at the end so the advanced user can control everything
  if Assigned(fProject) and (fTarget = ctProject) then begin
    if Length(fProject.Options.CompilerCmd) > 0 then
      fCompileParams := fCompileParams + ' ' + Trim(StringReplace(fProject.Options.CompilerCmd, '_@@_', ' ',
        [rfReplaceAll]));
    if Length(fProject.Options.CppCompilerCmd) > 0 then
      fCppCompileParams := fCppCompileParams + ' ' + Trim(StringReplace(fProject.Options.CppCompilerCmd, '_@@_', ' ',
        [rfReplaceAll]));
  end;

  // gprof cannot read a Windows program; clang's own counters work there.
  if fWindowsActive and (PROFILE_OPTION <> WINDOWS_PROFILE_OPTION) then begin
    fCompileParams := StringReplace(fCompileParams + ' ', ' ' + PROFILE_OPTION + ' ', ' ' + WINDOWS_PROFILE_OPTION + ' ', []);
    fCppCompileParams := StringReplace(fCppCompileParams + ' ', ' ' + PROFILE_OPTION + ' ', ' ' + WINDOWS_PROFILE_OPTION + ' ', []);
  end;

  fCompileParams := Trim(ParseMacros(fCompileParams));
  fCppCompileParams := Trim(ParseMacros(fCppCompileParams));
  fMakeParams := Trim(ParseMacros(fMakeParams));
end;

procedure TCompiler.CheckSyntax;
begin
  fCheckSyntax := True;
  try
    Compile;
  finally
    fCheckSyntax := False;
  end;
end;

function TCompiler.Compile: Boolean;
const
  // gcc, input, compileparams, includeparams, librariesparams
  cSyntaxCmdLine = '%s "%s" %s %s %s';
  // gcc, input, compileparams, includeparams, librariesparams
  cHeaderCmdLine = '%s "%s" %s %s %s';
  // gcc, input, output, compileparams, includeparams, librariesparams
  cSourceCmdLine = '%s "%s" -o "%s" %s %s %s';
  // make, makefile
  cMakeLine = '%s %s -f "%s" all';
var
  cmdline: String;
  s: String;
begin
  Result := False;
  fSucceeded := False;
  if not SelectCompatibility then Exit;
  if not CheckResources then Exit;
  if not ConfigureWindowsGameCompiler then Exit;
  case Target of
    ctFile: begin
        // The commands are split into arguments at spaces outside quotes
        // (Process.CommandToList), so a " in the name would end the quoted
        // file name and turn the rest of it into options for gcc
        if Pos('"', fSourceFile) > 0 then begin
          MessageDlg(Format(Lang[ID_ERR_QUOTEDFILENAME], [fSourceFile]), mtError, [mbOK], 0);
          Exit;
        end;

        InitProgressForm;

        DoLogEntry(Lang[ID_LOG_COMPILINGFILE]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_SOURCEFILE], [fSourceFile]));
        DoLogEntry(Format(Lang[ID_LOG_COMPILERNAME], [fCompilerSet.Name]));
        DoLogEntry('');

        // Gather commands to pass to gcc/g++
        GetCompileParams;
        GetLibrariesParams;
        GetIncludesParams;

        // Determine command line to execute
        case GetFileTyp(fSourceFile) of
          utcSrc: begin
              s := fCompilerSet.gccName;
              if fCheckSyntax then
                cmdline := Format(cSyntaxCmdLine, [s, fSourceFile, fCompileParams, fIncludesParams, fLibrariesParams])
              else
                cmdline := Format(cSourceCmdLine, [s, fSourceFile, SourceExecutable, fCompileParams,
                  fIncludesParams, fLibrariesParams]);

              DoLogEntry(Lang[ID_LOG_PROCESSINGCSRC]);
              DoLogEntry('--------');
              DoLogEntry(Format(Lang[ID_LOG_GCCNAME],
                [IncludeTrailingPathDelimiter(fCompilerSet.BinDir[0]) + s]));
              DoLogEntry(Format(Lang[ID_LOG_COMMAND], [cmdLine]));
            end;
          utCppSrc: begin
              s := fCompilerSet.gppName;
              if fCheckSyntax then
                cmdline := Format(cSyntaxCmdLine, [s, fSourceFile, fCppCompileParams, fCppIncludesParams,
                  fLibrariesParams])
              else
                cmdline := Format(cSourceCmdLine, [s, fSourceFile, SourceExecutable,
                  fCppCompileParams, fCppIncludesParams, fLibrariesParams]);

              DoLogEntry(Lang[ID_LOG_PROCESSINGCPPSRC]);
              DoLogEntry('--------');
              DoLogEntry(Format(Lang[ID_LOG_GPPNAME],
                [IncludeTrailingPathDelimiter(fCompilerSet.BinDir[0]) + s]));
              DoLogEntry(Format(Lang[ID_LOG_COMMAND], [cmdLine]));
            end;
          utcHead, utcppHead: begin // any header files
              s := fCompilerSet.gppName;
              if fCheckSyntax then
                cmdline := Format(cSyntaxCmdLine, [s, fSourceFile, fCppCompileParams, fCppIncludesParams,
                  fLibrariesParams])
              else
                cmdline := Format(cHeaderCmdLine, [s, fSourceFile, fCompileParams, fIncludesParams,
                  fLibrariesParams]);

              DoLogEntry(Lang[ID_LOG_PROCESSINGHEADER]);
              DoLogEntry('--------');
              DoLogEntry(Format(Lang[ID_LOG_GCCNAME],
                [IncludeTrailingPathDelimiter(fCompilerSet.BinDir[0]) + s]));
              DoLogEntry(Format(Lang[ID_LOG_COMMAND], [cmdLine]));
            end;
        else begin
            s := fCompilerSet.gppName;
            if fCheckSyntax then
              cmdline := Format(cSyntaxCmdLine, [s, fSourceFile, fCppCompileParams, fCppIncludesParams,
                fLibrariesParams])
            else
              cmdline := Format(cHeaderCmdLine, [s, fSourceFile, fCompileParams, fIncludesParams, fLibrariesParams]);

            DoLogEntry(Lang[ID_LOG_PROCESSINGUNKNOWN]);
            DoLogEntry('--------');
            DoLogEntry(Format(Lang[ID_LOG_GCCNAME],
              [IncludeTrailingPathDelimiter(fCompilerSet.BinDir[0]) + s]));
            DoLogEntry(Format(Lang[ID_LOG_COMMAND], [cmdLine]));
          end;
        end;

        // Execute it
        LaunchThread(cmdline, ExtractFilePath(fSourceFile));
      end;
    ctProject: begin
        if not ConfigureWindowsGameCompiler then Exit;
        InitProgressForm;

        DoLogEntry(Lang[ID_LOG_PROJECTCOMPILE]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_PROJECTFILE], [fProject.FileName]));
        if not fWindowsActive and not fProject.Options.UseCustomMakefile and
          ((fProject.Options.PrivateResource <> '') or (fProject.Options.Icon <> '') or
           fProject.Options.IncludeVersionInfo or fProject.Options.SupportXPThemes) then
          DoLogEntry('[Warning] ' + Lang[ID_LOG_PRESERVEDRESOURCES]);
        DoLogEntry(Format(Lang[ID_LOG_COMPILERNAME], [fCompilerSet.Name]));
        DoLogEntry('');

        // The path of the Makefile goes in double quotes (see the ctFile case)
        if Pos('"', fProject.FileName) > 0 then begin
          MessageDlg(Format(Lang[ID_ERR_QUOTEDFILENAME], [fProject.FileName]), mtError, [mbOK], 0);
          EndProgressForm;
          Exit;
        end;
        BuildMakeFile;
        if fMakeFile = '' then begin // a name make cannot take (CheckMakeNames)
          EndProgressForm;
          Exit;
        end;
        cmdline := Format(cMakeLine, [CommandArg(fCompilerSet.makeName), fMakeParams, fMakeFile]);

        DoLogEntry(Lang[ID_LOG_PROCESSINGMAKE]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_MAKEFILEPROC], [fCompilerSet.MakeName]));
        DoLogEntry(Format(Lang[ID_LOG_COMMAND], [cmdLine]));
        DoLogEntry('');

        // Execute it
        LaunchThread(cmdline, ExtractFilePath(Project.FileName));
      end;
  end;
  Result := Assigned(fDevRun);
end;

procedure TCompiler.RunTerminate(Sender: TObject);
begin
  Application.Restore;

  if Assigned(fOnRunEnd) then fOnRunEnd;

  MainForm.UpdateAppTitle;
end;

// Console programs run in a terminal window: on Linux nothing shows their
// output otherwise. Dev-C++'s ConsolePauser (Windows only) is a sh script
// here (devPlatform.BuildTerminalCommand). Without a terminal the program
// still runs, unseen, and the user is told.
procedure TCompiler.RunConsoleProgram(const FileToRun, Params, Dir: String);
var
  Command, Args: TStringList;
  Terminal: String;
begin
  Command := TStringList.Create;
  Args := TStringList.Create;
  try
    Command.Add(FileToRun);
    CommandToList(Params, Command); // appends the program's arguments
    if BuildTerminalCommand(Command, devData.ConsolePause, Lang[ID_RUN_EXITED], Lang[ID_RUN_PRESSENTER],
      Terminal, Args, devData.TerminalProgram) then
      devExecutor.ExecuteAndWatch(Terminal, Args, Dir, RunTerminate)
    else begin
      MessageDlg(Lang[ID_RUN_NOTERMINAL], mtWarning, [mbOK], 0);
      devExecutor.ExecuteAndWatch(FileToRun, Params, Dir, True, INFINITE, RunTerminate);
    end;
  finally
    Args.Free;
    Command.Free;
  end;
end;

procedure TCompiler.Run;
var
  FileToRun: String;
begin
  if not SelectCompatibility then Exit;
  case fTarget of
    ctNone:
      Exit;
    ctFile: begin
        // Determine file to execute
        case GetFileTyp(fSourceFile) of
          utcSrc, utcppSrc: begin
              FileToRun := SourceExecutable;
            end;
          //else begin
          //    Exit; // nothing to run...
          //  end;
        end;

        // Check if it exists
        if not FileExists(FileToRun) then begin
          if MainForm.actCompRun.Enabled then begin // suggest a compile
            if MessageDlg(Lang[ID_ERR_SRCNOTCOMPILEDSUGGEST], mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
              MainForm.actCompRunExecute(nil);
            end;
          end else
            MessageDlg(Lang[ID_ERR_SRCNOTCOMPILED], mtWarning, [mbOK], 0);
        end else begin

          if devData.MinOnRun then
            Application.Minimize;
          if fWindowsActive then RunWindowsGame
          else RunConsoleProgram(FileToRun, fRunParams, ExtractFilePath(fSourceFile));
          MainForm.UpdateAppTitle;
        end;
      end;
    ctProject: begin
        if fProject.Options.typ = dptStat then
          MessageDlg(Lang[ID_ERR_NOTEXECUTABLE], mtError, [mbOK], 0)
        else if not FileExists(fProject.Executable) then begin
          if MainForm.actCompRun.Enabled then begin // suggest a compile
            if MessageDlg(Lang[ID_ERR_PROJECTNOTCOMPILEDSUGGEST], mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
              MainForm.actCompRunExecute(nil); // move this to mainform?
            end;
          end else
            MessageDlg(Lang[ID_ERR_SRCNOTCOMPILED], mtWarning, [mbOK], 0);
        end else if fProject.Options.typ = dptDyn then begin
          if fProject.Options.HostApplication = '' then
            MessageDlg(Lang[ID_ERR_HOSTMISSING], mtWarning, [mbOK], 0)
          else if not FileExists(fProject.Options.HostApplication) then
            MessageDlg(Lang[ID_ERR_HOSTNOTEXIST], mtWarning, [mbOK], 0)
          else begin // execute DLL's host application
            if devData.MinOnRun then
              Application.Minimize;
            devExecutor.ExecuteAndWatch(fProject.Options.HostApplication, fRunParams,
              ExtractFileDir(fProject.Options.HostApplication), True, INFINITE, RunTerminate);
            MainForm.UpdateAppTitle;
          end;
        end else if fProject.Options.WindowsGame.Enabled then
          RunWindowsGame
        else begin // execute normally
          if devData.MinOnRun then
            Application.Minimize;
          if fProject.Options.typ = dptGUI then // has its own windows
            devExecutor.ExecuteAndWatch(fProject.Executable, fProject.Options.CmdLineArgs,
              ExtractFileDir(fProject.Executable), True, INFINITE, RunTerminate)
          else
            RunConsoleProgram(fProject.Executable, fProject.Options.CmdLineArgs, ExtractFileDir(fProject.Executable));
          MainForm.UpdateAppTitle;
        end;
      end;
  end;
end;

// Recognize native ELF and Mach-O programs, including universal binaries.
function IsProgramFile(const FileName: String): Boolean;
var
  F: TFileStream;
  Magic: LongWord;
begin
  Result := False;
  try
    F := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      Result := (F.Read(Magic, SizeOf(Magic)) = SizeOf(Magic)) and
        ((Magic = $464C457F) or (Magic = $FEEDFACE) or (Magic = $CEFAEDFE) or
         (Magic = $FEEDFACF) or (Magic = $CFFAEDFE) or (Magic = $CAFEBABE) or
         (Magic = $BEBAFECA) or (Magic = $CAFEBABF) or (Magic = $BFBAFECA));
    finally
      F.Free;
    end;
  except
    // unreadable: leave it alone
  end;
end;

procedure TCompiler.Clean;
const
  cCleanLine = '%s clean -f "%s"';
  cmsg = 'make clean';
var
  cmdLine: String;
  FileName: String;
begin
  if not SelectCompatibility then Exit;
  case fTarget of
    ctFile: begin
        InitProgressForm;

        DoLogEntry(Lang[ID_LOG_CLEANINGFILE]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_SOURCEFILE], [fSourceFile]));
        DoLogEntry(Format(Lang[ID_LOG_COMPILERNAME], [fCompilerSet.Name]));
        DoLogEntry('');

        FileName := '';
        case GetFileTyp(fSourceFile) of
          utresSrc: begin
              FileName := ChangeFileExt(fSourceFile, OBJ_EXT);
            end;
          utcSrc: begin
              FileName := SourceExecutable;
            end;
          utcppSrc: begin
              FileName := SourceExecutable;
            end;
        else begin
            FileName := fSourceFile + GCH_EXT;
          end;
        end;
        // Programs have no extension on Linux: main.cpp builds main. Only
        // delete a recognized program by that name, not an ordinary user file.
        if FileExists(FileName) and (not (GetFileTyp(fSourceFile) in [utcSrc, utcppSrc]) or IsProgramFile(FileName) or (WindowsPEMachine(FileName) <> 0))
        then begin
          DoLogEntry(Format(Lang[ID_LOG_CLEANEDFILE], [FileName]));
          DeleteFile(FileName);
        end else
          DoLogEntry(Lang[ID_LOG_NOCLEANFILE]);
        if fWindowsActive then DeleteFile(ConsoleObject);
      end;
    ctProject: begin
        InitProgressForm;

        DoLogEntry(Lang[ID_LOG_CLEANINGPROJECT]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_PROJECTFILE], [fProject.FileName]));
        DoLogEntry(Format(Lang[ID_LOG_COMPILERNAME], [fCompilerSet.Name]));
        DoLogEntry('');

        // Try to create a makefile that cleans for the whole project...
        BuildMakeFile(True);
        if not FileExists(fMakefile) then begin
          DoLogEntry(Lang[ID_ERR_NOMAKEFILE]);
          DoLogEntry(Lang[ID_ERR_CLEANFAILED]);
          Application.MessageBox(PChar(Lang[ID_ERR_NOMAKEFILE]), PChar(Lang[ID_ERROR]), MB_OK or
            MB_ICONERROR);
          Exit;
        end;

        cmdLine := Format(cCleanLine, [CommandArg(fCompilerSet.makeName), fMakeFile]);

        DoLogEntry(Lang[ID_LOG_PROCESSINGMAKE]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_MAKEFILEPROC], [IncludeTrailingPathDelimiter(fCompilerSet.BinDir[0]) +
          fCompilerSet.MakeName]));
        DoLogEntry(Format(Lang[ID_LOG_COMMAND], [cmdLine]));
        DoLogEntry('');

        // Let make parse the makefile
        LaunchThread(cmdLine, fProject.Directory);
      end;
  end;
end;

function TCompiler.RebuildAll: Boolean; // TODO: unite with TCompiler.Clean?
const
  cCleanLine = '%s -f "%s" clean all';
var
  cmdLine: String;
begin
  Result := False;
  fSucceeded := False;
  if not SelectCompatibility then Exit;
  if not CheckResources then Exit;
  case Target of
    ctFile: begin
        Result := Compile;
      end;
    ctProject: begin
        InitProgressForm;

        DoLogEntry(Lang[ID_LOG_REBUILDINGPROJECT]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_PROJECTFILE], [fProject.FileName]));
        DoLogEntry(Format(Lang[ID_LOG_COMPILERNAME], [fCompilerSet.Name]));
        DoLogEntry('');

        // Try to create a makefile for the whole project...
        BuildMakeFile;
        if not FileExists(fMakefile) then begin
          DoLogEntry(Lang[ID_ERR_NOMAKEFILE]);
          DoLogEntry(Lang[ID_ERR_CLEANFAILED]);
          Application.MessageBox(PChar(Lang[ID_ERR_NOMAKEFILE]), PChar(Lang[ID_ERROR]), MB_OK or
            MB_ICONERROR);
          Exit;
        end;

        cmdLine := Format(cCleanLine, [CommandArg(fCompilerSet.makeName), fMakeFile]);

        DoLogEntry(Lang[ID_LOG_PROCESSINGMAKE]);
        DoLogEntry('--------');
        DoLogEntry(Format(Lang[ID_LOG_MAKEFILEPROC],
          [FindExecutable(fCompilerSet.MakeName)]));
        DoLogEntry(Format(Lang[ID_LOG_COMMAND], [cmdLine]));
        DoLogEntry('');

        // Let make parse the makefile
        LaunchThread(cmdLine, fProject.Directory);
        Result := Assigned(fDevRun);
      end;
  end;
end;

procedure TCompiler.LaunchThread(const s, dir: String);
begin
  if Assigned(fDevRun) then
    MessageDlg(Lang[ID_MSG_ALREADYCOMP], mtInformation, [mbOK], 0)
  else begin
    fAbortThread := False;
    fDevRun := TDevRun.Create(true);
    try
      fDevRun.Command := s;
      if (fTarget = ctFile) and HasConsoleSupport then begin
        fDevRun.CommandArgs := TStringList.Create;
        fDevRun.CommandArgs.Add('/bin/sh'); fDevRun.CommandArgs.Add('-c');
        fDevRun.CommandArgs.Add(ConsoleCompileCommand(s));
      end;
      fDevRun.Directory := dir;
      fDevRun.OnTerminate := OnCompilationTerminated;
      fDevRun.OnLineOutput := OnLineOutput;
      fDevRun.OnCheckAbort := ThreadCheckAbort;
      fDevRun.FreeOnTerminate := True;
      fDevRun.Start;
    except
      fDevRun.OnTerminate := nil;
      FreeAndNil(fDevRun);
      raise;
    end;

    MainForm.UpdateAppTitle;
  end;
end;

procedure TCompiler.ThreadCheckAbort(var AbortThread: boolean);
begin
  AbortThread := fAbortThread;
end;

// The compile thread calls back into this object (Synchronize, OnTerminate):
// stop it and let those calls run before the IDE frees it
procedure TCompiler.StopAndWait;
begin
  if not Assigned(fDevRun) then Exit;
  AbortThread;
  while Assigned(fDevRun) do CheckSynchronize(20);
end;

procedure TCompiler.AbortThread;
begin
  if not Assigned(fDevRun) then
    Exit;
  fAbortThread := True;
end;

procedure TCompiler.OnCompilationTerminated(Sender: TObject);
var Worker: TDevRun;
begin
  if Sender <> fDevRun then Exit;
  Worker := TDevRun(Sender);
  fSucceeded := Worker.RunResult.Started and not Worker.RunResult.Cancelled and
    (Worker.RunResult.ExitCode = 0) and (fErrCount = 0) and not fAbortThread;
  if not fSucceeded and not fAbortThread and (fErrCount = 0) then begin
    Inc(fErrCount);
    DoOutput('', '', '', '[Error] Compiler process failed (exit ' +
      IntToStr(Worker.RunResult.ExitCode) + '). ' + Worker.RunResult.ErrorText);
  end;
  fDevRun := nil;
  if Assigned(fOnCompEnd) then fOnCompEnd;
  MainForm.UpdateAppTitle;
  EndProgressForm;
  if fSucceeded and Assigned(fOnCompSuccess) then fOnCompSuccess;
end;

procedure TCompiler.OnLineOutput(Sender: TObject; const Line: String);
var
  List: TStringList;
  I: integer;
begin
  DoLogEntry(Line);

  List := TStringList.Create;
  List.Text := Line;
  for I := 0 to List.Count - 1 do begin
    ProcessOutput(List.Strings[I]);
    ProcessProgressForm(List.Strings[I]);
  end;
  List.Free;
end;

procedure TCompiler.ProcessOutput(const line: String);
var
  OLine, OCol, OFile, OMsg, S: String;
  delim: integer;

  procedure GetFileName; // obtain delimiter AFTER (full) filename
  begin
    OMsg := Trim(OMsg);
    if (Length(OMsg) > 2) and (OMsg[2] = ':') then begin // full file path at start, ignore this one
      delim := FPos(':', OMsg, 3);
    end else begin // find first
      delim := FPos(':', OMsg, 1);
    end;

    if delim > 0 then begin
      OFile := Copy(OMsg, 1, delim - 1);
      Delete(OMsg, 1, delim);
    end;
  end;

  procedure GetLineNumber;
  begin
    OMsg := Trim(OMsg);
    delim := FPos(':', OMsg, 1);
    if delim = 0 then
      delim := FPos(',', OMsg, 1);
    if delim > 0 then begin
      OLine := Copy(OMsg, 1, delim - 1);
      if StrToIntDef(OLine, -1) = -1 then // don't accept
        OLine := ''
      else
        Delete(OMsg, 1, delim);
    end;
  end;

  procedure GetColNumber;
  begin
    OMsg := Trim(OMsg);
    delim := FPos(':', OMsg, 1);
    if delim = 0 then
      delim := FPos(',', OMsg, 1);
    if delim > 0 then begin
      OCol := Copy(OMsg, 1, delim - 1);
      if StrToIntDef(OCol, -1) = -1 then // don't accept
        OCol := ''
      else
        Delete(OMsg, 1, delim);
    end;
  end;

  procedure GetMessageType;
  begin
    OMsg := Trim(OMsg);
    delim := FPos(':', OMsg, 1);
    if delim > 0 then begin
      S := Copy(OMsg, 1, delim - 1);
      // gcc in English, or in Spanish when its translations are installed
      if SameStr(S, 'error') or SameStr(S, 'fatal error') or SameStr(S, 'error fatal') then begin
        Inc(fErrCount);
        Delete(OMsg, 1, delim + 1);
        OMsg := '[Error] ' + Trim(OMsg);
      end else if SameStr(S, 'warning') or SameStr(S, 'aviso') then begin
        Inc(fWarnCount);
        Delete(OMsg, 1, delim + 1);
        OMsg := '[Warning] ' + Trim(OMsg);
      end else if SameStr(S, 'info') then begin
        //Inc(fInfoCount);
        Delete(OMsg, 1, delim + 1);
        OMsg := '[Info] ' + Trim(OMsg);
      end else if SameStr(S, 'note') or SameStr(S, 'nota') then begin
        //Inc(fInfoCount);
        Delete(OMsg, 1, delim + 1);
        OMsg := '[Note] ' + Trim(OMsg);
      end;
    end;
  end;
begin
  OLine := '';
  OCol := '';
  OFile := '';
  OMsg := Trim(Line);

  // Ignore generic 'we are starting program x' messages
  if (Pos(fCompilerSet.gccName + ' ', Line) = 1) or
    (Pos(fCompilerSet.gppName + ' ', Line) = 1) or
    (Pos(fCompilerSet.makeName, Line) = 1) or // ignore all make errors for now
  (Pos(CLEAN_PROGRAM + ' ', Line) = 1) then
    Exit;

  // Direction strings
  if StartsStr('In file included from ', OMsg) then begin
    Delete(OMsg, 1, Length('In file included from '));

    GetFileName;
    GetLineNumber;
    GetColNumber;

    OMsg := 'In file included from ' + OFile;
    DoOutput(OLine, OCol, OFile, OMsg);
    Exit;
  end else if StartsStr('from ', OMsg) then begin
    Delete(OMsg, 1, Length('from '));

    GetFileName;
    GetLineNumber;
    GetColNumber;

    OMsg := '                 from ' + OFile;
    DoOutput(OLine, OCol, OFile, OMsg);
    Exit;
  end;

  // Ignore code snippets that GCC 4.8 produces
  if (Length(line) > 0) and (Line[1] = ' ') then // they always start with a space
    Exit;

  GetFileName; // assume regular main.cpp:line:col: message

  GetLineNumber;
  GetColNumber;
  GetMessageType;

  DoOutput(OLine, OCol, OFile, OMsg);
end;

// Quote: CommandArg for a command (the default), MakeShellArg for a Makefile.
// The whole argument in quotes: -L"dir" would reach gcc with its quotes
// (Process.CommandToList only strips quotes around a whole word).
procedure TCompiler.GetLibrariesParams(Quote: TArgQuote = nil);
var
  i, val: integer;
  option: TCompilerOption;
begin
  if not Assigned(Quote) then
    Quote := CommandArg;

  // Add libraries
  fLibrariesParams := '';
  for i := 0 to fCompilerSet.LibDir.Count - 1 do
    fLibrariesParams := fLibrariesParams + ' ' + Quote('-L' + fCompilerSet.LibDir[i]);

  // Add global compiler linker extras
  if fCompilerSet.AddtoLink and (Length(fCompilerSet.LinkOpts) > 0) then
    fLibrariesParams := fLibrariesParams + ' ' + fCompilerSet.LinkOpts;

  // Add libs added via project
  if (fTarget = ctProject) and assigned(fProject) then begin
    for i := 0 to pred(fProject.Options.Libs.Count) do
      fLibrariesParams := fLibrariesParams + ' ' + Quote('-L' + fProject.Options.Libs[i]);

    // Add project compiler linker extras
    if Length(fProject.Options.LinkerCmd) > 0 then
      fLibrariesParams := fLibrariesParams + ' ' + StringReplace(fProject.Options.LinkerCmd, '_@@_', ' ', [rfReplaceAll])
  end;

  fLibrariesParams := Trim(fLibrariesParams);

  // Add project settings that need to be passed to the linker
  for I := 0 to fCompilerSet.Options.Count - 1 do begin
    option := PCompilerOption(fCompilerSet.Options[I])^;
    if (Assigned(fProject) and (I < Length(fProject.Options.CompilerOptions))) or (not Assigned(fProject) and
      (option.Value > 0)) then begin
      if option.IsLinker then
        if Assigned(option.Choices) then begin
          if Assigned(fProject) then
            val := fProject.Options.CompilerOptions[I]
          else
            val := option.Value;
          if (val > 0) and (val < option.Choices.Count) then
            fLibrariesParams := fLibrariesParams + ' ' + option.Setting +
              option.Choices.Values[option.Choices.Names[val]];
        end else if (Assigned(fProject) and (fProject.Options.CompilerOptions[I] = 1)) or (not
          Assigned(fProject)) then
          fLibrariesParams := fLibrariesParams + ' ' + option.Setting;
    end;
  end;

  if fWindowsActive and (PROFILE_OPTION <> WINDOWS_PROFILE_OPTION) then
    fLibrariesParams := StringReplace(fLibrariesParams + ' ', ' ' + PROFILE_OPTION + ' ', ' ' + WINDOWS_PROFILE_OPTION + ' ', []);
  fLibrariesParams := Trim(fLibrariesParams);
  if HasConsoleSupport then
    fLibrariesParams := fLibrariesParams + ' ' + Quote(ConsoleObject(Assigned(fProject)));
  // The debug server learns the exit code from this wrapper.
  if HasConsoleSupport and HasDebugServer then fLibrariesParams := fLibrariesParams + ' -Wl,--wrap=exit';
end;

procedure TCompiler.GetIncludesParams(Quote: TArgQuote = nil); // see GetLibrariesParams
var
  i: integer;
begin
  if not Assigned(Quote) then
    Quote := CommandArg;
  fIncludesParams := '';
  for i := 0 to fCompilerSet.CDir.Count - 1 do
    fIncludesParams := fIncludesParams + ' ' + Quote('-I' + fCompilerSet.CDir[i]);
  fCppIncludesParams := '';
  if not Assigned(fGameCompilerSet) and FileExists(devDirs.Exec + 'Compat/common/include/bits/stdc++.h') then
    fCppIncludesParams := ' ' + Quote('-I' + devDirs.Exec + 'Compat/common/include');
  for i := 0 to fCompilerSet.CppDir.Count - 1 do
    fCppIncludesParams := fCppIncludesParams + ' ' + Quote('-I' + fCompilerSet.CppDir[i]);

  if (fTarget = ctProject) and assigned(fProject) then
    for i := 0 to pred(fProject.Options.Includes.Count) do
      if DirectoryExists(fProject.ResolvePath(fProject.Options.Includes[i])) then begin
        fIncludesParams := fIncludesParams + ' ' + Quote('-I' + fProject.Options.Includes[i]);
        fCppIncludesParams := fCppIncludesParams + ' ' + Quote('-I' + fProject.Options.Includes[i]);
      end;

  fIncludesParams := Trim(fIncludesParams);
  fCppIncludesParams := Trim(fCppIncludesParams);
end;

function TCompiler.GetCompiling: Boolean;
begin
  Result := fDevRun <> nil;
end;

procedure TCompiler.InitProgressForm;
var
  numsourcefiles, I: integer;
begin
  // Count file types
  if Assigned(fProject) then begin
    numsourcefiles := 0;
    for I := 0 to fProject.Units.Count - 1 do
      if GetFileTyp(fProject.Units[I].FileName) in [utcSrc, utcppSrc] then
        Inc(numsourcefiles);

    MainForm.pbCompilation.Min := 0;
    MainForm.pbCompilation.Max := numsourcefiles + 3; // cleaning + all project units + linking output + private resource
    MainForm.pbCompilation.Position := 0;
  end else
    MainForm.pbCompilation.Max := 1; // just fSourceFile

  // Initialize counters
  fStartTime := GetTickCount64;
  fWarnCount := 0;
  fErrCount := 0;

  // Set some preferences
  fShowOutputInfo := not fCheckSyntax;
end;

procedure TCompiler.ProcessProgressForm(const Line: String);
var
  filename: String;
  I: integer;
  Done: boolean;
begin
  Done := false;

  // The compiler started to compile a new file
  if StartsStr(fCompilerSet.gppName + ' ', Line) or StartsStr(fCompilerSet.gccName + ' ', Line) then begin
    filename := '';
    if Assigned(fProject) then begin
      for I := 0 to fProject.Units.Count - 1 do begin
        filename := ExtractFilename(fProject.Units[I].FileName);
        if Pos(filename, Line) > 0 then begin
          MainForm.pbCompilation.StepIt;
          Done := true;
          break;
        end;
      end;
    end else if Pos(fSourceFile, Line) > 0 then begin
      MainForm.pbCompilation.StepIt;
      Done := true;
    end;

    if not Done then begin // might be the linker
      if Assigned(fProject) then
        filename := ExtractFileName(fProject.Executable)
      else
        filename := fSourceFile;

      if ContainsStr(Line, filename) then begin
        MainForm.pbCompilation.StepIt;
      end;
    end;
  end else if StartsStr(CLEAN_PROGRAM + ' ', Line) then begin // Cleaning obj files
    MainForm.pbCompilation.StepIt;
  end;
end;

procedure TCompiler.EndProgressForm;
var
  CompileTime: Extended; // fp
  FileName: String;
begin
  MainForm.pbCompilation.Position := 0;

  CompileTime := (GetTickCount64 - fStartTime) / 1000;

  DoLogEntry('');
  DoLogEntry(Lang[ID_LOG_COMPILERESULTS]);
  DoLogEntry('--------');
  DoLogEntry(Format(Lang[ID_LOG_ERRORS], [fErrCount]));
  DoLogEntry(Format(Lang[ID_LOG_WARNINGS], [fWarnCount]));

  // Check if the output file has been created
  if Assigned(fProject) then
    FileName := ExpandFileto(fProject.Executable, fProject.Directory)
  else begin
    case GetFileTyp(fSourceFile) of
      utresSrc: begin
          FileName := ChangeFileExt(fSourceFile, OBJ_EXT);
        end;
      utcSrc: begin
          FileName := SourceExecutable;
        end;
      utcppSrc: begin
          FileName := SourceExecutable;
        end;
      utcHead, utcppHead: begin
          FileName := fSourceFile + GCH_EXT;
        end;
    else begin
        FileName := fSourceFile;
      end;
    end;
  end;

  // Only show information if we managed to create the file and if it was the result of the current compilation
  if fShowOutputInfo and FileExists(FileName) then begin
    DoLogEntry(Format(Lang[ID_LOG_OUTPUTFILE], [FileName]));
    DoLogEntry(Format(Lang[ID_LOG_OUTPUTSIZE], [FormatFileSize(GetFileSize(FileName))]));
  end;
  DoLogEntry(Format(Lang[ID_LOG_COMPILETIME], [CompileTime]));

  if Assigned(fProject) then
    fProject.SaveToLog;
end;

end.

