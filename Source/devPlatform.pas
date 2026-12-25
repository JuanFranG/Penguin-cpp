{
    SPDX-License-Identifier: GPL-2.0-or-later
    Copyright (c) 2026 Juan Francisco Gonzalez - Penguin cpp

    This file is part of Penguin cpp, a port of Embarcadero Dev-C++.

    This program is free software; you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation; either version 2 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.
}

unit devPlatform;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

// Operating system services the IDE needs, kept free of GUI units so they can
// be compiled and tested on their own (see Source/Tests/PlatformTest).
// Under Free Pascal everything goes through the RTL/FCL and works on Linux
// and Windows alike; the Delphi branch keeps the original Windows calls.

interface

uses
  Classes, SysUtils{$IFDEF FPC}, Process{$ENDIF};

type
  TLineOutputFunc = procedure(const Line: String) of object;
  TCheckAbortFunc = procedure(var AbortThread: boolean) of object;
  TProcessResult = record
    Started, Cancelled, OutputTruncated: Boolean;
    ExitCode: Integer;
    ErrorText: String;
  end;
  PProcessResult = ^TProcessResult;
{$IFDEF FPC}
  TManagedProcess = class(TProcess)
  private
    procedure StartGroup(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure StopTree;
  end;
{$ENDIF}

{$IFDEF FPC}
var
  // PATH for the programs the IDE starts (compilers, gdb, the user's program).
  // Empty: they inherit the IDE's PATH. Changing the IDE's own environment
  // doesn't reliably reach TProcess, so it is applied per process instead.
  ChildPath: String = '';

// Gives P the IDE's environment with PATH replaced by ChildPath (if set).
// EnglishMessages: gcc, make and the linker speak English (LC_MESSAGES=C;
// LC_ALL and LANGUAGE would override it, so they are left out), because the
// IDE reads their messages. The character set (LC_CTYPE, LANG) is kept.
procedure PrepareProcessEnvironment(P: TProcess; EnglishMessages: Boolean = False);

// The full path of program Name, searched in the PATH the IDE gives the
// programs it starts (ChildPath); Name itself if it is not found there
function FindExecutable(const Name: String): String;

// A developer tool: in the PATH or, on macOS, where Xcode or its command line
// tools keep it (xcrun --find: lldb-dap is not in /usr/bin). '' if missing.
function FindDeveloperTool(const Name: String): String;

// macOS: whether Apple's command line tools (clang, make, lldb) are there.
// Without them /usr/bin/gcc and the others still exist, but only ask for
// the tools to be installed. Elsewhere always True.
function DeveloperToolsInstalled: Boolean;

// macOS: asks the system to install them (its own dialog, then a download)
procedure InstallDeveloperTools;

// Runs Cmd (a command line; quoted arguments may contain spaces) in WorkDir
// with stdout and stderr merged, and returns everything it printed. When
// ShowReturnValue is set, ' <exit code>' is appended. LineOutputFunc receives
// output as it arrives, in chunks that end at a line break. CheckAbortFunc is
// polled while the program runs and can stop it. EnglishMessages: see
// PrepareProcessEnvironment.
function RunAndGetOutput(const Cmd, WorkDir: String; LineOutputFunc: TLineOutputFunc;
  CheckAbortFunc: TCheckAbortFunc; ShowReturnValue: Boolean = True; EnglishMessages: Boolean = False; Outcome: PProcessResult = nil; Arguments: TStrings = nil; MaxOutputBytes: SizeInt = 0): String;

// Directory for the IDE's settings, with trailing delimiter, e.g.
// ~/.config/penguin-cpp/ ($XDG_CONFIG_HOME is honored). Not created here.
function GetConfigDir: String;

// Directory of the IDE's own files (Lang/, Templates/, Manual/...), with trailing
// delimiter. A build run where it was compiled has them next to it (ExeDir);
// the installed one, /usr/lib/penguin-cpp/penguin-cpp, in /usr/share/penguin-cpp/
function GetDataDir(const ExeDir: String): String;

// Directory for what the user adds to the IDE (their project templates), with
// trailing delimiter, e.g. ~/.local/share/penguin-cpp/ ($XDG_DATA_HOME is
// honored). Not created here.
function GetUserDataDir: String;

// The user's desktop folder, with trailing delimiter: XDG_DESKTOP_DIR from
// ~/.config/user-dirs.dirs (~/Escritorio on a Spanish desktop), else
// ~/Desktop when it exists, else the home folder
function GetDesktopDir: String;

// Creates Dir (and its parents) and makes Dir itself readable by the user
// alone (mode 0700): the settings list the projects the user trusts and the
// folders they work in. An existing Dir is made private too.
function ForcePrivateDirectory(const Dir: String): Boolean;

// Default directory for new projects (the user's home on Linux)
function GetDocumentsDir: String;

// Directory for the IDE's temporary files, with trailing delimiter, e.g.
// ~/.cache/penguin-cpp/tmp/ ($XDG_CACHE_HOME is honored). Unlike /tmp it
// belongs to the user alone (mode 0700), so nobody else can place a link
// where the IDE is about to write. Created if needed; '' if it can't be.
function GetPrivateTempDir: String;

// Running processes: Names receives each program name with its process ID
// stored in Objects[] (to attach the debugger). Reads /proc on Linux.
procedure ListProcesses(Names: TStrings);

// The command that opens a terminal window running Command (the program and
// its arguments, one per string) and waits until that window closes: Exe and
// its arguments, added to Args. With Pause, the window stays open when the
// program ends and shows its time and exit code (ExitFormat, with %s for the
// seconds and %d for the code, as for printf) until Enter (PausePrompt).
// False when no terminal is installed.
var
  BigTerminal: Boolean; // the console with big letters (class mode)

function BuildTerminalCommand(Command: TStrings; Pause: Boolean; const ExitFormat, PausePrompt: String;
  out Exe: String; Args: TStrings; const Preferred: String = ''): Boolean;

// The terminals BuildTerminalCommand knows, for the user to choose from
procedure GetTerminalNames(Names: TStrings);
{$ENDIF}

// Opens a file, directory or URL with the desktop's default application
function OpenDocument(const Path: String): Boolean;

// Starts a program without waiting for it. Anything that is not an executable
// is opened with OpenDocument instead.
function ExecuteFile(const FileName, Params, WorkDir: String): Boolean; overload;

// The same with each argument given apart, so a file name is never split or
// read as more arguments, whatever characters it has
function ExecuteFile(const FileName: String; const Args: array of String; const WorkDir: String): Boolean; overload;

implementation

uses
{$IFDEF FPC}
  {$IFDEF UNIX}BaseUnix{$ENDIF}{$IFDEF MSWINDOWS}Windows, ShellAPI{$ENDIF};
{$ELSE}
  Windows, ShellAPI;
{$ENDIF}

const
  AppDirName = 'penguin-cpp';

{$IFDEF FPC}

procedure PrepareProcessEnvironment(P: TProcess; EnglishMessages: Boolean = False);
var
  I: Integer;
  S: String;
begin
  if (ChildPath = '') and not EnglishMessages then
    Exit;
  P.Environment.Clear;
  for I := 1 to GetEnvironmentVariableCount do begin
    S := GetEnvironmentString(I);
    if (ChildPath <> '') and SameText(Copy(S, 1, 5), 'PATH=') then
      Continue;
    if EnglishMessages and ((Copy(S, 1, 7) = 'LC_ALL=') or (Copy(S, 1, 12) = 'LC_MESSAGES=') or
      (Copy(S, 1, 9) = 'LANGUAGE=')) then
      Continue;
    P.Environment.Add(S);
  end;
  if ChildPath <> '' then
    P.Environment.Add('PATH=' + ChildPath);
  if EnglishMessages then
    P.Environment.Add('LC_MESSAGES=C');
end;

function SearchPath: String;
begin
  if ChildPath <> '' then
    Result := ChildPath
  else
    Result := GetEnvironmentVariable('PATH');
end;

function FindExecutable(const Name: String): String;
begin
  Result := Name;
  if ExtractFilePath(Name) = '' then begin
    Result := ExeSearch(Name, SearchPath);
    if Result = '' then
      Result := Name; // let TProcess report the error
  end;
end;

function FindDeveloperTool(const Name: String): String;
{$IFDEF DARWIN}
var
  Output: String;
{$ENDIF}
begin
  Result := ExeSearch(Name, SearchPath);
{$IFDEF DARWIN}
  if (Result = '') and (Name <> '') and RunCommand('/usr/bin/xcrun', ['--find', Name], Output, [poNoConsole]) then begin
    Output := Trim(Output);
    if FileExists(Output) then
      Result := Output;
  end;
{$ENDIF}
end;

function DeveloperToolsInstalled: Boolean;
{$IFDEF DARWIN}
var
  Output: String;
begin
  Result := RunCommand('/usr/bin/xcode-select', ['-p'], Output, [poNoConsole]) and
    DirectoryExists(Trim(Output));
end;
{$ELSE}
begin
  Result := True;
end;
{$ENDIF}

procedure InstallDeveloperTools;
{$IFDEF DARWIN}
var
  Output: String;
begin
  RunCommand('/usr/bin/xcode-select', ['--install'], Output, [poNoConsole]);
end;
{$ELSE}
begin
end;
{$ENDIF}

function SetProcessGroup(PID, PGID: LongInt): LongInt; cdecl; external 'c' name 'setpgid';

constructor TManagedProcess.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  OnForkEvent := StartGroup;
end;

procedure TManagedProcess.StartGroup(Sender: TObject);
begin
  // Only async-signal-safe syscalls are allowed in the child after fork.
  if SetProcessGroup(0, 0) <> 0 then fpExit(127);
end;

procedure TManagedProcess.StopTree;
var Started: QWord;
begin
  if ProcessID <= 0 then Exit;
  // Execute may return before the child's fork callback creates its group.
  // setpgid in both parent and child closes that launch/stop race.
  SetProcessGroup(ProcessID, ProcessID);
  if fpKill(-ProcessID, SIGTERM) <> 0 then fpKill(ProcessID, SIGTERM);
  Started := GetTickCount64;
  while (fpKill(-ProcessID, 0) = 0) and (GetTickCount64-Started < 1000) do begin
    // Reap an exited leader while its group is still shutting down.
    if not Running and (fpKill(-ProcessID, 0) <> 0) then Break;
    Sleep(10);
  end;
  fpKill(-ProcessID, SIGKILL);
  if Running then fpKill(ProcessID, SIGKILL);
  WaitOnExit;
end;

function RunAndGetOutput(const Cmd, WorkDir: String; LineOutputFunc: TLineOutputFunc;
  CheckAbortFunc: TCheckAbortFunc; ShowReturnValue: Boolean; EnglishMessages: Boolean;
  Outcome: PProcessResult; Arguments: TStrings; MaxOutputBytes: SizeInt): String;
var
  P: TManagedProcess;
  Args: TStringList;
  Output, CurrentLine, Chunk, Line: String;
  Abort: Boolean;
  I, N, BreakAt, Batches, Code: Integer;
  Buffer: array[0..8191] of Byte;

  procedure ReadAvailable;
  begin
    Batches := 0;
    while (P.Output.NumBytesAvailable > 0) and (Batches < 16) do begin
      N := P.Output.Read(Buffer, SizeOf(Buffer));
      if N <= 0 then Break;
      Inc(Batches);
      SetString(Chunk, PChar(@Buffer[0]), N);
      if Assigned(Outcome) and (MaxOutputBytes > 0) and (Length(Output) + N > MaxOutputBytes) then
        Outcome^.OutputTruncated := True;
      if MaxOutputBytes = 0 then Output := Output + Chunk
      else if Length(Output) < MaxOutputBytes then
        Output := Output + Copy(Chunk, 1, MaxOutputBytes - Length(Output));
      if Assigned(LineOutputFunc) then begin
        CurrentLine := CurrentLine + Chunk;
        BreakAt := Pos(#10, CurrentLine);
        while BreakAt > 0 do begin
          Line := Copy(CurrentLine, 1, BreakAt-1);
          if (Line <> '') and (Line[Length(Line)] = #13) then Delete(Line, Length(Line), 1);
          LineOutputFunc(Line);
          Delete(CurrentLine, 1, BreakAt);
          BreakAt := Pos(#10, CurrentLine);
        end;
      end;
    end;
  end;

begin
  if Assigned(Outcome) then begin
    Outcome^.Started := False; Outcome^.Cancelled := False; Outcome^.OutputTruncated := False;
    Outcome^.ExitCode := -1; Outcome^.ErrorText := '';
  end;
  Output := ''; CurrentLine := ''; Code := -1;
  Args := TStringList.Create;
  P := TManagedProcess.Create(nil);
  try
    try
      if Assigned(Arguments) then Args.Assign(Arguments) else CommandToList(Cmd, Args);
      if Args.Count = 0 then raise EProcess.Create('empty command');
      P.Executable := FindExecutable(Args[0]);
      for I := 1 to Args.Count - 1 do P.Parameters.Add(Args[I]);
      if WorkDir <> '' then P.CurrentDirectory := WorkDir;
      P.Options := [poUsePipes, poStderrToOutPut];
      P.ShowWindow := swoHIDE;
      PrepareProcessEnvironment(P, EnglishMessages);
      P.Execute;
    except
      on E: Exception do begin
        Result := 'CreateProcess error: ' + E.Message;
        if Assigned(Outcome) then Outcome^.ErrorText := Result;
        if Assigned(LineOutputFunc) then LineOutputFunc(Result);
        Exit;
      end;
    end;
    if Assigned(Outcome) then Outcome^.Started := True;
    P.CloseInput;
    Abort := False;
    while True do begin
      if Assigned(CheckAbortFunc) then CheckAbortFunc(Abort);
      if Abort then begin
        if Assigned(Outcome) then Outcome^.Cancelled := True;
        P.StopTree;
        Break;
      end;
      ReadAvailable;
      if not P.Running and (P.Output.NumBytesAvailable = 0) then Break;
      Sleep(10);
    end;
    P.WaitOnExit;
    if Assigned(LineOutputFunc) and (CurrentLine <> '') then LineOutputFunc(CurrentLine);
    if WIFEXITED(P.ExitStatus) then Code := WEXITSTATUS(P.ExitStatus)
    else if WIFSIGNALED(P.ExitStatus) then Code := 128 + WTERMSIG(P.ExitStatus);
    if Assigned(Outcome) then Outcome^.ExitCode := Code;
    if ShowReturnValue then Result := Output + ' ' + IntToStr(Code)
    else Result := Output;
  finally
    if P.Running then P.StopTree;
    P.Free; Args.Free;
  end;
end;

// macOS keeps an app's settings and own files in ~/Library/Application Support
{$IFDEF DARWIN}
function MacSupportDir: String;
begin
  Result := IncludeTrailingPathDelimiter(GetUserDir) + 'Library' + PathDelim + 'Application Support' + PathDelim +
    AppDirName + PathDelim;
end;
{$ENDIF}

function GetConfigDir: String;
begin
{$IF DEFINED(DARWIN)}
  Result := MacSupportDir;
{$ELSEIF DEFINED(UNIX)}
  Result := GetEnvironmentVariable('XDG_CONFIG_HOME');
  if Result = '' then
    Result := IncludeTrailingPathDelimiter(GetUserDir) + '.config';
  Result := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(Result) + AppDirName);
{$ELSE}
  Result := IncludeTrailingPathDelimiter(
    ExtractFilePath(ExcludeTrailingPathDelimiter(GetAppConfigDir(False))) + AppDirName);
{$ENDIF}
end;

function GetDataDir(const ExeDir: String): String;
var
  Shared: String;
begin
  Result := IncludeTrailingPathDelimiter(ExeDir);
  if DirectoryExists(Result + 'Lang') then
    Exit;
{$IFDEF DARWIN}
  // Penguin cpp.app/Contents/MacOS/penguin-cpp -> Contents/Resources/
  Shared := ExpandFileName(Result + '..' + PathDelim + 'Resources');
  if DirectoryExists(Shared + PathDelim + 'Lang') then
    Exit(IncludeTrailingPathDelimiter(Shared));
{$ENDIF}
  // <prefix>/lib/penguin-cpp/ -> <prefix>/share/penguin-cpp/
  Shared := ExpandFileName(Result + '..' + PathDelim + '..' + PathDelim + 'share' + PathDelim + AppDirName);
  if DirectoryExists(Shared + PathDelim + 'Lang') then
    Result := IncludeTrailingPathDelimiter(Shared);
end;

function GetUserDataDir: String;
begin
{$IF DEFINED(DARWIN)}
  Result := MacSupportDir;
{$ELSEIF DEFINED(UNIX)}
  Result := GetEnvironmentVariable('XDG_DATA_HOME');
  if Result = '' then
    Result := IncludeTrailingPathDelimiter(GetUserDir) + '.local' + PathDelim + 'share';
  Result := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(Result) + AppDirName);
{$ELSE}
  Result := GetConfigDir;
{$ENDIF}
end;

function GetDesktopDir: String;
var
  Home, Config, Line, Value: String;
  Lines: TStringList;
  I: Integer;
begin
  Home := ExcludeTrailingPathDelimiter(GetUserDir);
  Result := '';
  Config := GetEnvironmentVariable('XDG_CONFIG_HOME');
  if Config = '' then
    Config := Home + PathDelim + '.config';
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(IncludeTrailingPathDelimiter(Config) + 'user-dirs.dirs');
    except
      Lines.Clear; // no such file: the defaults below
    end;
    // XDG_DESKTOP_DIR="$HOME/Escritorio" (a line of shell)
    for I := 0 to Lines.Count - 1 do begin
      Line := Trim(Lines[I]);
      if Pos('XDG_DESKTOP_DIR=', Line) = 1 then begin
        Value := AnsiDequotedStr(Copy(Line, Length('XDG_DESKTOP_DIR=') + 1, MaxInt), '"');
        Value := StringReplace(Value, '$HOME', Home, []);
        if (Value <> '') and (Value[1] = PathDelim) and DirectoryExists(Value) then
          Result := Value;
      end;
    end;
  finally
    Lines.Free;
  end;
  if (Result = '') and DirectoryExists(Home + PathDelim + 'Desktop') then
    Result := Home + PathDelim + 'Desktop';
  if Result = '' then
    Result := Home;
  Result := IncludeTrailingPathDelimiter(Result);
end;

function ForcePrivateDirectory(const Dir: String): Boolean;
begin
  Result := ForceDirectories(Dir);
{$IFDEF UNIX}
  if Result then
    FpChmod(ExcludeTrailingPathDelimiter(Dir), &700);
{$ENDIF}
end;

function GetDocumentsDir: String;
begin
  Result := IncludeTrailingPathDelimiter(GetUserDir);
end;

function GetPrivateTempDir: String;
begin
{$IFDEF UNIX}
{$IFDEF DARWIN}
  Result := IncludeTrailingPathDelimiter(GetUserDir) + 'Library' + PathDelim + 'Caches';
{$ELSE}
  Result := GetEnvironmentVariable('XDG_CACHE_HOME');
  if Result = '' then
    Result := IncludeTrailingPathDelimiter(GetUserDir) + '.cache';
{$ENDIF}
  Result := IncludeTrailingPathDelimiter(Result) + AppDirName + PathDelim + 'tmp' + PathDelim;
  if not ForceDirectories(Result) or (FpChmod(Result, &700) <> 0) then
    Result := '';
{$ELSE}
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) + AppDirName + PathDelim;
  if not ForceDirectories(Result) then
    Result := '';
{$ENDIF}
end;

procedure ListProcesses(Names: TStrings);
{$IF DEFINED(LINUX)}
var
  Rec: TSearchRec;
  PID: Integer;
  Comm: TStringList;
begin
  Comm := TStringList.Create;
  try
    if FindFirst('/proc/*', faDirectory, Rec) = 0 then
      try
        repeat
          if TryStrToInt(Rec.Name, PID) then
            try
              Comm.LoadFromFile('/proc/' + Rec.Name + '/comm');
              if Comm.Count > 0 then
                Names.AddObject(Comm[0], TObject(PtrInt(PID)));
            except
              // the process ended or is not readable; skip it
            end;
        until FindNext(Rec) <> 0;
      finally
        FindClose(Rec);
      end;
  finally
    Comm.Free;
  end;
end;
{$ELSEIF DEFINED(DARWIN)}
// No /proc on macOS: ps lists them, "  PID /path/of/program" a line
var
  Output, Line: String;
  Lines: TStringList;
  I, Space, PID: Integer;
begin
  if not RunCommand('/bin/ps', ['-axo', 'pid=,comm='], Output, [poNoConsole]) then
    Exit;
  Lines := TStringList.Create;
  try
    Lines.Text := Output;
    for I := 0 to Lines.Count - 1 do begin
      Line := Trim(Lines[I]);
      Space := Pos(' ', Line);
      if (Space > 1) and TryStrToInt(Copy(Line, 1, Space - 1), PID) then
        Names.AddObject(ExtractFileName(Trim(Copy(Line, Space + 1, MaxInt))), TObject(PtrInt(PID)));
    end;
  finally
    Lines.Free;
  end;
end;
{$ELSE}
begin
  // Not implemented here: other systems have no /proc with process names
end;
{$ENDIF}

{$IFDEF UNIX}
type
  TTerminal = record
    Exe: String;
    Options: array[0..1] of String; // before the command; '' for none
    Big: array[0..3] of String; // for BigTerminal, before Options
  end;

const
  // Each with the option that makes it wait for its window: without it some
  // (gnome-terminal, mate-terminal, xfce4-terminal) hand the window to a
  // terminal server and return at once
  Terminals: array[0..5] of TTerminal = (
    (Exe: 'gnome-terminal'; Options: ('--wait', '--');
      Big: ('--zoom=1.8', '', '', '')),
    (Exe: 'mate-terminal'; Options: ('--disable-factory', '-x');
      Big: ('--zoom=1.8', '', '', '')),
    (Exe: 'xfce4-terminal'; Options: ('--disable-server', '-x');
      Big: ('--font=Monospace 22', '', '', '')),
    (Exe: 'konsole'; Options: ('--nofork', '-e');
      Big: ('-p', 'Font=Monospace,22', '', '')),
    (Exe: 'x-terminal-emulator'; Options: ('-e', '');
      Big: ('', '', '', '')), // Debian's choice of terminal
    (Exe: 'xterm'; Options: ('-e', '');
      Big: ('-fa', 'Monospace', '-fs', '22'))
  );

  // Runs "$@", then reports like Dev-C++'s ConsolePauser and waits for Enter.
  // The program and its arguments arrive as separate arguments of sh, so
  // nothing in them is read as shell code. date +%s%N is GNU (nanoseconds).
  PauseScript =
    'fmt=$1; prompt=$2; shift 2; ' +
    'start=$(date +%s%N); "$@"; code=$?; finish=$(date +%s%N); ' +
    'ms=$(( (finish - start) / 1000000 )); ' +
    'printf ''\n--------------------------------\n''; ' +
    'printf "$fmt\n" "$((ms / 1000)).$(printf %03d $((ms % 1000)))" "$code"; ' +
    'printf ''%s'' "$prompt"; read dummy';

{$IFDEF DARWIN}
  // macOS: Terminal.app runs a .command file it is given, without asking for
  // permission to be controlled (AppleScript would). This script (zsh, run
  // by the IDE) writes one into a private temporary folder: it goes to the
  // working directory, runs the program, with its arguments quoted one by
  // one, and pauses like PauseScript, timing with zsh's own clock (macOS'
  // date has no %N). The IDE waits for it, as for a Linux terminal: the
  // script leaves a "done" file when it ends, its window is closed too; and
  // stopping the IDE's wait ends the program. However it ends, the script
  // closes its own window, found by the title it gave it (Terminal keeps
  // finished windows open by default; the program may have changed it); Terminal closing its own window needs
  // no permission. A stopped program shows no exit code and no pause: the
  // code would be the one of the kill. Control-C ends the program only.
  // Arguments: pause (1/0), the exit format, the prompt, the command.
  MacClock = '  print -r -- ''zmodload zsh/datetime; start=$EPOCHREALTIME''' + #10;
  // Only this window, not the user's profile: 80 x 24 like the console of Windows
  MacBigLetters = '  print -r -- ''sleep 0.2; osascript -e "on run {n}" -e "tell application \"Terminal\"" ' +
    '-e "set t to selected tab of (first window whose name contains n)" -e "set font size of t to 22" ' +
    '-e "set number of columns of t to 80" -e "set number of rows of t to 24" -e "end tell" -e "end run" "$name" >/dev/null 2>&1''' + #10;
  MacRunScript =
    'pause=$1; fmt=$2; prompt=$3; shift 3' + #10 +
    'dir=$(mktemp -d "${TMPDIR:-/tmp}/penguin-cpp-run.XXXXXX") || exit 1' + #10 +
    'print -r -- "$fmt" > $dir/fmt' + #10 +
    'print -rn -- "$prompt" > $dir/prompt' + #10 +
    '{' + #10 +
    '  print -r -- ''#!/bin/zsh -f''' + #10 +
    '  print -r -- "dir=${(qq)dir}"' + #10 +
    '  print -r -- ''name=${dir:t}; print -n "\e]0;$name\a"''' + #10 +
    '  print -r -- ''finish() { print -n "\e]0;$name\a"; touch $dir/done; (trap "" HUP; sleep 0.3; osascript -e "on run {n}" -e "tell application \"Terminal\" to close (every window whose name contains n)" -e "end run" "$name") >/dev/null 2>&1 &! }''' + #10 +
    '  print -r -- ''trap "exit 129" HUP TERM; trap : INT; trap finish EXIT; print $$ > $dir/pid || exit 129; [[ -d $dir && ! -e $dir/cancel ]] || exit 129''' + #10 +
    '  print -r -- "cd ${(qq)PWD}"' + #10 +
    MacClock +
    '  print -r -- "${(j: :)${(qq)@}}"' + #10 +
    '  print -r -- ''code=$?; [[ -e $dir/cancel ]] && exit 129''' + #10 +
    '  if [[ $pause == 1 ]]; then' + #10 +
    '    print -r -- ''elapsed=$(( EPOCHREALTIME - start )); print; print -- --------------------------------''' + #10 +
    '    print -r -- ''printf "$(<$dir/fmt)\n" "$(printf %.3f $elapsed)" $code; printf %s "$(<$dir/prompt)"; read dummy''' + #10 +
    '  fi' + #10 +
    '} > $dir/run.command' + #10 +
    'chmod 700 $dir/run.command' + #10 +
    'stop_tree() { local p=$1 c; for c in $(pgrep -P $p); do stop_tree $c; done; kill -TERM $p 2>/dev/null; kill -KILL $p 2>/dev/null; }' + #10 +
    'stop_run() { local p c i; touch $dir/cancel; p=$(<$dir/pid); [[ $p == <-> ]] || return; for c in $(pgrep -P $p); do stop_tree $c; done; ' +
    'kill -TERM $p; for i in {1..12}; do [[ -e $dir/done ]] && return; sleep 0.05; done; kill -KILL $p }' + #10 +
    'trap ''stop_run 2>/dev/null; rm -rf $dir; exit 143'' TERM INT' + #10 +
    'open -a Terminal $dir/run.command || { rm -rf $dir; exit 1 }' + #10 +
    'while [[ ! -e $dir/done ]]; do sleep 0.3; done' + #10 +
    'rm -rf $dir';
{$ENDIF}

procedure GetTerminalNames(Names: TStrings);
{$IFDEF DARWIN}
begin
  Names.Add('Terminal');
end;
{$ELSE}
var
  I: Integer;
begin
  for I := Low(Terminals) to High(Terminals) do
    Names.Add(Terminals[I].Exe);
end;
{$ENDIF}

// The one the user chose, if installed; else the desktop's own terminal
// (XDG_CURRENT_DESKTOP: X-Cinnamon, MATE, XFCE, KDE...), then the others in order
function FindTerminal(out Terminal: TTerminal; const Chosen: String): Boolean;
var
  Desktop, Preferred: String;
  I: Integer;
begin
  Desktop := UpperCase(GetEnvironmentVariable('XDG_CURRENT_DESKTOP'));
  Preferred := '';
  if Chosen <> '' then
    Preferred := Chosen
  else if Pos('MATE', Desktop) > 0 then
    Preferred := 'mate-terminal'
  else if Pos('XFCE', Desktop) > 0 then
    Preferred := 'xfce4-terminal'
  else if Pos('KDE', Desktop) > 0 then
    Preferred := 'konsole';
  for I := Low(Terminals) to High(Terminals) do
    if (Terminals[I].Exe = Preferred) and (ExeSearch(Terminals[I].Exe, SearchPath) <> '') then begin
      Terminal := Terminals[I];
      Exit(True);
    end;
  for I := Low(Terminals) to High(Terminals) do
    if ExeSearch(Terminals[I].Exe, SearchPath) <> '' then begin
      Terminal := Terminals[I];
      Exit(True);
    end;
  Result := False;
end;

function BuildTerminalCommand(Command: TStrings; Pause: Boolean; const ExitFormat, PausePrompt: String;
  out Exe: String; Args: TStrings; const Preferred: String = ''): Boolean;
var
  Terminal: TTerminal;
  I: Integer;
begin
{$IFDEF DARWIN}
  Exe := '/bin/zsh';
  Args.Add('-f');
  Args.Add('-c');
  if BigTerminal then
    Args.Add(StringReplace(MacRunScript, MacClock, MacBigLetters + MacClock, []))
  else
    Args.Add(MacRunScript);
  Args.Add('penguin-cpp'); // $0
  if Pause then
    Args.Add('1')
  else
    Args.Add('0');
  // TProcess drops empty arguments, and the script counts them: a space
  // stands for none (the debugger's terminal has no pause)
  if ExitFormat = '' then
    Args.Add(' ')
  else
    Args.Add(ExitFormat);
  if PausePrompt = '' then
    Args.Add(' ')
  else
    Args.Add(PausePrompt);
  Args.AddStrings(Command);
  Exit(True);
{$ENDIF}
  Exe := '';
  Result := FindTerminal(Terminal, Preferred);
  if not Result then
    Exit;
  Exe := ExeSearch(Terminal.Exe, SearchPath);
  if BigTerminal then
    for I := Low(Terminal.Big) to High(Terminal.Big) do
      if Terminal.Big[I] <> '' then
        Args.Add(Terminal.Big[I]);
  for I := Low(Terminal.Options) to High(Terminal.Options) do
    if Terminal.Options[I] <> '' then
      Args.Add(Terminal.Options[I]);
  if Pause then begin
    Args.Add('/bin/sh');
    Args.Add('-c');
    Args.Add(PauseScript);
    Args.Add('penguin-cpp'); // $0
    Args.Add(ExitFormat);
    Args.Add(PausePrompt);
  end;
  Args.AddStrings(Command);
end;

function StartDetached(const Exe: String; const Params: array of String; const WorkDir: String): Boolean;
var
  P: TProcess;
  I: Integer;
begin
  P := TProcess.Create(nil);
  try
    P.Executable := FindExecutable(Exe);
    for I := 0 to High(Params) do
      P.Parameters.Add(Params[I]);
    if WorkDir <> '' then
      P.CurrentDirectory := WorkDir;
    P.InheritHandles := False;
    PrepareProcessEnvironment(P);
    try
      P.Execute; // don't wait; freeing TProcess does not stop the child
      Result := True;
    except
      Result := False;
    end;
  finally
    P.Free;
  end;
end;

function OpenDocument(const Path: String): Boolean;
begin
{$IFDEF DARWIN}
  Result := StartDetached('open', [Path], '');
{$ELSE}
  Result := StartDetached('xdg-open', [Path], '');
{$ENDIF}
end;

function ExecuteFile(const FileName, Params, WorkDir: String): Boolean;
var
  Args: TStringList;
  ArgArray: array of String;
  I: Integer;
begin
  Args := TStringList.Create;
  try
    CommandToList(Params, Args);
    SetLength(ArgArray, Args.Count);
    for I := 0 to Args.Count - 1 do
      ArgArray[I] := Args[I];
    Result := ExecuteFile(FileName, ArgArray, WorkDir);
  finally
    Args.Free;
  end;
end;

function ExecuteFile(const FileName: String; const Args: array of String; const WorkDir: String): Boolean;
var
  Exe: String;
begin
  Exe := FindExecutable(FileName);
  if DirectoryExists(Exe) or (FpAccess(Exe, X_OK) <> 0) then
    Exit(OpenDocument(FileName));
  Result := StartDetached(Exe, Args, WorkDir);
end;
{$ENDIF UNIX}

{$IFNDEF UNIX}
function BuildTerminalCommand(Command: TStrings; Pause: Boolean; const ExitFormat, PausePrompt: String;
  out Exe: String; Args: TStrings; const Preferred: String = ''): Boolean;
begin
  Exe := '';
  Result := False; // not implemented here
end;

procedure GetTerminalNames(Names: TStrings);
begin
end;
{$ENDIF}

{$ENDIF FPC}

{$IFDEF MSWINDOWS}
function OpenDocument(const Path: String): Boolean;
begin
  Result := ShellExecute(0, 'open', PChar(Path), nil, nil, SW_SHOWNORMAL) > 32;
end;

function ExecuteFile(const FileName, Params, WorkDir: String): Boolean;
begin
  Result := ShellExecute(0, nil, PChar(FileName), PChar(Params), PChar(WorkDir), SW_SHOWNORMAL) > 32;
end;

function ExecuteFile(const FileName: String; const Args: array of String; const WorkDir: String): Boolean;
var
  Params: String;
  I: Integer;
begin
  Params := '';
  for I := 0 to High(Args) do
    Params := Params + ' "' + Args[I] + '"';
  Result := ExecuteFile(FileName, Trim(Params), WorkDir);
end;
{$ENDIF}

{$IFDEF UNIX}
// Writing to a pipe whose reader has gone (gdb or the formatter crashed)
// raises SIGPIPE, which by default ends the IDE on the spot. With a handler
// that does nothing the write just fails (an exception the callers catch).
// Not SIG_IGN: an ignored signal stays ignored in the programs the IDE
// starts, a handler goes back to the default there.
procedure SigPipeHandler(Signal: cint); cdecl;
begin
end;

procedure IgnoreBrokenPipes;
var
  Action: SigActionRec;
begin
  FillChar(Action, SizeOf(Action), 0);
  Action.sa_handler := SigActionHandler(@SigPipeHandler);
  FpSigAction(SIGPIPE, @Action, nil);
end;

initialization
  IgnoreBrokenPipes;
{$ENDIF}

end.
