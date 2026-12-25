{
    SPDX-License-Identifier: GPL-2.0-or-later
    Copyright (c) 2026 Juan Francisco Gonzalez - Penguin cpp

    This file is part of Penguin cpp, a port of Embarcadero Dev-C++.

    The computer a program is for. It is stored as the compatibility mode: in
    the .dev file of a project or, for a file on its own, in the preferences.
    "Other" is the other Unix system (Linux on a Mac, macOS on Linux): the
    program is built and tested here, and its code is compiled again there.
}
unit ProgramTarget;

{$mode objfpc}{$H+}

interface

uses
  IniFiles, WindowsGameCore;

type
  TProgramTarget = (ptUndecided, ptHost, ptWindows, ptOther);

function TargetName(Target: TProgramTarget): String;
function ConfigTarget(const Config: TWindowsGameConfig): TProgramTarget;
procedure SetConfigTarget(var Config: TWindowsGameConfig; Target: TProgramTarget);

// What the code asks for: this system, unless it needs the Windows environment
function SuggestedTarget(Need: TWindowsNeed; const DataDirectory: String): TProgramTarget;

// The code uses a header that Target does not have
function TargetLacks(Target: TProgramTarget; Need: TWindowsNeed; const Reason, DataDirectory: String): Boolean;

// The target chosen for a file without a project; ptUndecided if none
function FileTarget(Ini: TCustomIniFile; const FileName: String): TProgramTarget;
procedure SetFileTarget(Ini: TCustomIniFile; const FileName: String; Target: TProgramTarget);

// Config with the target of that file, if it has its own
function FileConfig(Ini: TCustomIniFile; const FileName: String; const Config: TWindowsGameConfig): TWindowsGameConfig;

var
  // The answer for every new program, until Penguin closes. Not saved.
  SessionTarget: TProgramTarget = ptUndecided;

implementation

uses
  SysUtils, Classes, Math;

const
  FilesSection = 'ProgramTargets';
  MaxFiles = 500; // the oldest are forgotten, and asked again
  Keys: array[TProgramTarget] of String = ('', 'host', 'windows', 'other');

function TargetName(Target: TProgramTarget): String;
begin
  case Target of
    ptWindows: Result := 'Windows';
    ptHost: Result := {$IFDEF DARWIN}'macOS'{$ELSE}'Linux'{$ENDIF};
    ptOther: Result := {$IFDEF DARWIN}'Linux'{$ELSE}'macOS'{$ENDIF};
  else
    Result := '';
  end;
end;

function KeyTarget(const Key: String): TProgramTarget;
begin
  for Result := ptHost to High(TProgramTarget) do
    if Keys[Result] = Key then
      Exit;
  Result := ptUndecided;
end;

function ConfigTarget(const Config: TWindowsGameConfig): TProgramTarget;
begin
  case Config.Mode of
    cmWindows: Result := ptWindows;
    cmNative: if Config.ForOtherUnix then Result := ptOther else Result := ptHost;
  else
    Result := ptUndecided;
  end;
end;

procedure SetConfigTarget(var Config: TWindowsGameConfig; Target: TProgramTarget);
begin
  case Target of
    ptUndecided: Config.Mode := cmAutomatic;
    ptWindows: Config.Mode := cmWindows;
  else
    Config.Mode := cmNative;
  end;
  Config.ForOtherUnix := Target = ptOther;
  Config.Enabled := Config.Mode = cmWindows;
end;

function SuggestedTarget(Need: TWindowsNeed; const DataDirectory: String): TProgramTarget;
begin
  if WindowsRequired(Need, DataDirectory) then
    Result := ptWindows
  else
    Result := ptHost;
end;

function TargetLacks(Target: TProgramTarget; Need: TWindowsNeed; const Reason, DataDirectory: String): Boolean;
begin
  // A command such as system("pause") only prints an error: not worth a question
  Result := (Target in [ptHost, ptOther]) and (ExtractFileExt(Reason) <> '') and
    (SuggestedTarget(Need, DataDirectory) = ptWindows);
end;

// Each entry is "target|full path", the last one used first
function FindFile(List: TStrings; const FileName: String): Integer;
var
  Path, Line: String;
begin
  Path := ExpandFileName(FileName);
  for Result := 0 to List.Count - 1 do begin
    Line := List[Result];
    if Copy(Line, Pos('|', Line) + 1, MaxInt) = Path then
      Exit;
  end;
  Result := -1;
end;

procedure ReadFiles(Ini: TCustomIniFile; List: TStrings);
var
  I: Integer;
  Line: String;
begin
  for I := 0 to MaxFiles - 1 do begin
    Line := Ini.ReadString(FilesSection, IntToStr(I), '');
    if Line = '' then
      Break;
    List.Add(Line);
  end;
end;

function FileTarget(Ini: TCustomIniFile; const FileName: String): TProgramTarget;
var
  List: TStringList;
  I: Integer;
begin
  Result := ptUndecided;
  List := TStringList.Create;
  try
    ReadFiles(Ini, List);
    I := FindFile(List, FileName);
    if I >= 0 then
      Result := KeyTarget(Copy(List[I], 1, Pos('|', List[I]) - 1));
  finally
    List.Free;
  end;
end;

procedure SetFileTarget(Ini: TCustomIniFile; const FileName: String; Target: TProgramTarget);
var
  List: TStringList;
  I: Integer;
begin
  List := TStringList.Create;
  try
    ReadFiles(Ini, List);
    I := FindFile(List, FileName);
    if I >= 0 then
      List.Delete(I);
    if Target <> ptUndecided then
      List.Insert(0, Keys[Target] + '|' + ExpandFileName(FileName));
    Ini.EraseSection(FilesSection);
    for I := 0 to Min(List.Count, MaxFiles) - 1 do
      Ini.WriteString(FilesSection, IntToStr(I), List[I]);
  finally
    List.Free;
  end;
end;

function FileConfig(Ini: TCustomIniFile; const FileName: String; const Config: TWindowsGameConfig): TWindowsGameConfig;
var
  Target: TProgramTarget;
begin
  Result := Config;
  Target := FileTarget(Ini, FileName);
  if Target <> ptUndecided then
    SetConfigTarget(Result, Target);
end;

end.
