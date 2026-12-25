{
    SPDX-License-Identifier: GPL-2.0-or-later
    Copyright (c) 2026 Juan Francisco Gonzalez - Penguin cpp

    This file is part of Penguin cpp, a port of Embarcadero Dev-C++.

    A program as a .zip that can be compiled on another computer: its sources,
    the headers they include, the data files the user picks, the parts of
    Penguin it needs, a Makefile and a short guide. No windows here: see
    ProgramExportFrm.
}
unit ProgramExport;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TExportSystem = (esMac, esWindows, esLinux);
  TExportKind = (ekConsole, ekWindow, ekStatic, ekShared);

  TExportUnit = record
    FileName, Command: String; // Command: the project's own way to build it
    Cpp, Link: Boolean;
    Resource: Boolean; // a .rc or .res, only for Windows
  end;

  // Full paths, except in the flags
  TExportProgram = record
    Name: String; // of the executable, without extension
    MainFile: String; // the .dev or the only source; its folder is the program's
    Kind: TExportKind;
    LinkCpp: Boolean;
    Units: array of TExportUnit;
    OtherFiles, IncludeDirs: array of String;
    CFlags, CppFlags, Libs: String;
    ResourceDirs: array of String;
    Script: String; // the .rc that joins the others and the options (see WindowsResources)
    OwnMakefile: Boolean; // the project has its own: none is written
  end;

  TExportFile = record
    FileName: String;
    Required, Mentioned: Boolean; // Mentioned: the code names this data file
  end;
  TExportFiles = array of TExportFile;

  // What the code uses that is not in every system
  TExportNeeds = record
    Console, Graphics, StdCpp: Boolean;
    Classic: String; // options for itoa, strrev... where they do not exist
    WindowsHeader: String;
  end;

  TExportText = function(ID: Integer): String;

const
  SystemNames: array[TExportSystem] of String = ('macOS', 'Windows', 'Linux');
  HostSystem = {$IFDEF DARWIN}esMac{$ELSE}esLinux{$ENDIF};
  OtherUnix = {$IFDEF DARWIN}esLinux{$ELSE}esMac{$ENDIF};

// The files of the program: first the required ones, then the data of its folder
procedure CollectExport(const Prog: TExportProgram; out Files: TExportFiles; out Needs: TExportNeeds; Warnings: TStrings;
  Text: TExportText);
// Where each file goes, relative to the folder of the .zip
function ExportName(const Prog: TExportProgram; const Files: TExportFiles; const FileName: String): String;
// Writes everything in Folder, which must be new. Returns the folder of the Makefile
function StageExport(const Prog: TExportProgram; const Files: TExportFiles; const Needs: TExportNeeds; System: TExportSystem;
  const Folder, DataDirectory: String; Text: TExportText): String;
function ExportBinary(const Prog: TExportProgram; System: TExportSystem): String;
procedure RemoveExportObjects(const Folder: String);
procedure RemoveLinuxLibraries(const MakeFolder: String);
procedure WriteExportGuide(const Prog: TExportProgram; const Needs: TExportNeeds; System: TExportSystem;
  const Folder, MakeFolder: String; HasBinary, HasLibraries: Boolean; Text: TExportText);
procedure ZipFolder(const Folder, ZipName: String);
// Old projects link the libraries that WinBGIm needed: Penguin's graphics.h does not
function WithoutBgiLibraries(const Flags: String; ForWindows: Boolean): String;

implementation

uses
  BaseUnix, StrUtils, FileUtil, IniFiles, Zipper, MakeNames, Version, WindowsGameCore, WindowsResources;

const
  LibraryFolder = 'penguin-libs';
  ScriptName = 'penguin-options.rc';
  NativeFolder = LibraryFolder + '/Compat/native';
  SharedExtensions: array[TExportSystem] of String = ('.dylib', '.dll', '.so');
  MaxData = 200; // more would be another folder, not the program's data

function ReadAll(const FileName: String): String;
var
  F: TFileStream;
begin
  Result := '';
  try
    F := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      if F.Size > 8 * 1024 * 1024 then
        Exit;
      SetLength(Result, F.Size);
      if Result <> '' then
        F.ReadBuffer(Result[1], Length(Result));
    finally
      F.Free;
    end;
  except
    Result := '';
  end;
end;

procedure WriteAll(const FileName, Text: String);
var
  F: TFileStream;
begin
  ForceDirectories(ExtractFileDir(FileName));
  F := TFileStream.Create(FileName, fmCreate);
  try
    if Text <> '' then
      F.WriteBuffer(Text[1], Length(Text));
  finally
    F.Free;
  end;
end;

function IndexOfFile(const Files: TExportFiles; const FileName: String): Integer;
begin
  for Result := 0 to High(Files) do
    if Files[Result].FileName = FileName then
      Exit;
  Result := -1;
end;

procedure AddFile(var Files: TExportFiles; const FileName: String; Required, Mentioned: Boolean);
begin
  if (IndexOfFile(Files, FileName) >= 0) or not FileExists(FileName) or DirectoryExists(FileName) then
    Exit;
  SetLength(Files, Length(Files) + 1);
  Files[High(Files)].FileName := FileName;
  Files[High(Files)].Required := Required;
  Files[High(Files)].Mentioned := Mentioned;
end;

// The deepest folder that holds every required file; '' when that is too much
// of the disk to look like a program
function BaseFolder(const Prog: TExportProgram; const Files: TExportFiles): String;
var
  I: Integer;
begin
  Result := ExtractFilePath(Prog.MainFile);
  for I := 0 to High(Files) do
    if Files[I].Required then
      while (Result <> '/') and not StartsStr(Result, Files[I].FileName) do
        Result := ExtractFilePath(ExcludeTrailingPathDelimiter(Result));
end;

function InsideReach(const Folder, FileName: String): Boolean;
var
  Base, Home: String;
begin
  Base := Folder;
  Home := IncludeTrailingPathDelimiter(GetUserDir);
  while not StartsStr(Base, FileName) do begin
    Base := ExtractFilePath(ExcludeTrailingPathDelimiter(Base));
    // The home folder, or above it, would give away how the disk is organized
    if (Length(Base) < 3) or StartsStr(Base, Home) then
      Exit(False);
  end;
  Result := True;
end;

function ExportName(const Prog: TExportProgram; const Files: TExportFiles; const FileName: String): String;
var
  Base: String;
begin
  Base := BaseFolder(Prog, Files);
  if StartsStr(Base, FileName) then
    Result := Copy(FileName, Length(Base) + 1, MaxInt)
  else // picked by the user anywhere: next to the program, where it is read
    Result := ExtractRelativePath(Base, ExtractFilePath(Prog.MainFile)) + ExtractFileName(FileName);
end;

// The name as the disk has it, when the code spells it with other capitals
function RealName(const FileName: String): String;
var
  Search: TSearchRec;
begin
  Result := ExtractFileName(FileName);
  if FindFirst(ExtractFilePath(FileName) + '*', faAnyFile, Search) = 0 then begin
    repeat
      if Search.Name = Result then
        Break;
      if SameText(Search.Name, Result) then
        Result := Search.Name;
    until FindNext(Search) <> 0;
    FindClose(Search);
  end;
end;

procedure CollectExport(const Prog: TExportProgram; out Files: TExportFiles; out Needs: TExportNeeds; Warnings: TStrings;
  Text: TExportText);
var
  Folder, Code: String;
  Dirs: TStringList;
  I: Integer;

  procedure Warn(const S: String);
  begin
    if Warnings.IndexOf(S) < 0 then
      Warnings.Add(S);
  end;

  procedure AddRequired(const FileName: String);
  begin
    if InsideReach(Folder, FileName) then
      AddFile(Files, FileName, True, False)
    else
      Warn(Format(Text(80274), [ExtractFileName(FileName)]));
  end;

  // Every #include of FileName, also in the branches for other systems
  procedure Scan(const FileName: String);
  var
    Lines: TStringList;
    L, P, D: Integer;
    Line, Name, Found, Real: String;
    Quote: Char;
  begin
    Lines := TStringList.Create;
    try
      Lines.Text := ReadAll(FileName);
      Code := Code + Lines.Text;
      for L := 0 to Lines.Count - 1 do begin
        Line := TrimLeft(Lines[L]);
        if (Line = '') or (Line[1] <> '#') then
          Continue;
        Line := TrimLeft(Copy(Line, 2, MaxInt));
        if not StartsStr('include', Line) then
          Continue;
        Line := TrimLeft(Copy(Line, 8, MaxInt));
        if (Line = '') or not (Line[1] in ['"', '<']) then
          Continue;
        Quote := '"';
        if Line[1] = '<' then
          Quote := '>';
        P := PosEx(Quote, Line, 2);
        if P = 0 then
          Continue;
        Name := StringReplace(Copy(Line, 2, P - 2), '\', '/', [rfReplaceAll]);
        Found := '';
        if Quote = '"' then
          Found := ExpandFileName(ExtractFilePath(FileName) + Name);
        D := 0;
        while ((Found = '') or not FileExists(Found)) and (D < Dirs.Count) do begin
          Found := ExpandFileName(IncludeTrailingPathDelimiter(Dirs[D]) + Name);
          Inc(D);
        end;
        if (Found <> '') and FileExists(Found) then begin
          Real := RealName(Found);
          if Real <> ExtractFileName(Found) then begin
            Warn(Format(Text(80273), [Name, Real]));
            Found := ExtractFilePath(Found) + Real;
          end;
          if IndexOfFile(Files, Found) < 0 then begin
            AddRequired(Found);
            if IndexOfFile(Files, Found) >= 0 then
              Scan(Found);
          end;
          Continue;
        end;
        case LowerCase(Name) of
          'conio.h', 'conio2.h': Needs.Console := True;
          'graphics.h', 'winbgim.h': Needs.Graphics := True;
          'bits/stdc++.h': Needs.StdCpp := True;
        end;
      end;
    finally
      Lines.Free;
    end;
  end;

  // Data the program may read. Never sources, build products or hidden files
  procedure FindData(const Directory: String; Depth: Integer);
  var
    Search: TSearchRec;
    Full, Ext: String;
  begin
    if (Depth > 4) or (FindFirst(Directory + '*', faAnyFile, Search) <> 0) then
      Exit;
    try
      repeat
        if (Search.Name[1] = '.') or (Length(Files) > MaxData) then
          Continue;
        Full := Directory + Search.Name;
        if (Search.Attr and faDirectory) <> 0 then begin
          if fpReadLink(Full) = '' then
            FindData(Full + '/', Depth + 1);
          Continue;
        end;
        Ext := LowerCase(ExtractFileExt(Search.Name));
        case Ext of
          '.c', '.cc', '.cpp', '.cxx', '.c++', '.h', '.hh', '.hpp', '.hxx', '.o', '.a', '.so', '.dylib', '.exe', '.dll',
          '.dev', '.layout', '.bak', '.zip', '.log', '.profraw', '.profdata', '.out', '.win', TIMES_EXT:
            Continue;
        end;
        if StartsText('makefile', Search.Name) or ((Ext = '') and (fpAccess(Full, X_OK) = 0))
          or EndsText('.penguin-resources.rc', Search.Name) then
          Continue;
        AddFile(Files, Full, False, (Pos(Search.Name + '"', Code) > 0) or (Pos(Search.Name + '''', Code) > 0));
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
  end;

var
  Need: TWindowsNeed;
  Reason: String;
  Resources, Needed, Classic: TStringList;
  K: Integer;
begin
  Files := nil;
  FillChar(Needs, SizeOf(Needs), 0);
  Needs.WindowsHeader := '';
  Code := '';
  Folder := ExtractFilePath(Prog.MainFile);
  Dirs := TStringList.Create;
  Classic := TStringList.Create;
  try
    for I := 0 to High(Prog.IncludeDirs) do
      Dirs.Add(Prog.IncludeDirs[I]);
    AddFile(Files, Prog.MainFile, True, False);
    for I := 0 to High(Prog.Units) do begin
      AddRequired(Prog.Units[I].FileName);
      if Prog.Units[I].Resource then begin
        if Needs.WindowsHeader = '' then
          Needs.WindowsHeader := ExtractFileName(Prog.Units[I].FileName);
        Resources := TStringList.Create;
        try
          for K := 0 to High(Prog.ResourceDirs) do
            Resources.Add(Prog.ResourceDirs[K]);
          Resources.AddStrings(Dirs);
          Needed := TStringList.Create;
          try
            CollectResourceFiles(Prog.Units[I].FileName, Resources, Needed);
            for K := 0 to Needed.Count - 1 do
              AddRequired(Needed[K]);
          finally
            Needed.Free;
          end;
        finally
          Resources.Free;
        end;
        Continue;
      end;
      Scan(Prog.Units[I].FileName);
      Need := WindowsNeed(Prog.Units[I].FileName, Dirs, True, Reason, Classic);
      if Need = wnConsole then
        Needs.Console := True // system("pause") and others
      else if (Need = wnOnly) and (Needs.WindowsHeader = '') then
        Needs.WindowsHeader := Reason;
    end;
    for I := 0 to High(Prog.OtherFiles) do
      if FileExists(Prog.OtherFiles[I]) then begin
        AddRequired(Prog.OtherFiles[I]);
        if StartsText('.h', ExtractFileExt(Prog.OtherFiles[I])) then
          Scan(Prog.OtherFiles[I]);
      end;
    Needs.Classic := ClassicOptions(Classic);
    FindData(Folder, 0);
  finally
    Classic.Free;
    Dirs.Free;
  end;
end;

function ExportBinary(const Prog: TExportProgram; System: TExportSystem): String;
begin
  Result := Prog.Name;
  if (System = esWindows) and (Prog.Kind in [ekConsole, ekWindow]) then
    Result := Result + '.exe'
  else if Prog.Kind = ekShared then
    Result := ChangeFileExt(Result, SharedExtensions[System]);
end;

function WithoutBgiLibraries(const Flags: String; ForWindows: Boolean): String;
var
  Words: TStringList;
  I: Integer;
begin
  if Pos('-l', Flags) = 0 then
    if ForWindows or (Pos('-mwindows', Flags) = 0) then
      Exit(Flags);
  Words := TStringList.Create;
  try
    Words.Delimiter := ' ';
    Words.StrictDelimiter := True; // quotes stay where they are
    Words.QuoteChar := #0;
    Words.DelimitedText := Flags;
    for I := Words.Count - 1 downto 0 do
      case Words[I] of
        '-lbgi': Words.Delete(I);
        '-lgdi32', '-lcomdlg32', '-luuid', '-loleaut32', '-lole32', '-luser32', '-lwinmm', '-lws2_32', '-mwindows':
          if not ForWindows then
            Words.Delete(I);
      end;
    Result := '';
    for I := 0 to Words.Count - 1 do
      if Words[I] <> '' then
        Result := Trim(Result + ' ' + Words[I]);
  finally
    Words.Free;
  end;
end;

// Options that only make sense in this IDE or in this computer
function PortableFlags(const Flags: String; System: TExportSystem): String;
begin
  Result := WithoutBgiLibraries(' ' + Flags + ' ', System = esWindows);
  Result := StringReplace(' ' + Result + ' ', ' ' + PROFILE_OPTION + ' ', ' ', [rfReplaceAll]);
  Result := Trim(Result);
  if System = esMac then
    Result := Trim(Result + ' -mmacosx-version-min=26.0');
end;

procedure WriteMakefile(const Whole: TExportProgram; const Files: TExportFiles; const Needs: TExportNeeds; System: TExportSystem;
  const FileName: String);
var
  M: TStringList;
  I: Integer;
  Prog: TExportProgram;
  Folder, Includes, Objects, Libs, Libraries, Source, Dir, Driver, Clean, Resources: String;

  // cmd.exe only knows double quotes
  function Arg(const S: String): String;
  begin
    if System = esWindows then
      Result := '"' + StringReplace(S, '$', '$$', [rfReplaceAll]) + '"'
    else
      Result := MakeShellArg(S);
  end;

  function Checked(const S: String): String;
  begin
    if MakeUnsafe(S) then
      raise Exception.CreateFmt('make: %s', [S]);
    Result := S;
  end;

begin
  Prog := Whole;
  // Other systems have no resources, and in Windows the script includes every .rc
  SetLength(Prog.Units, 0);
  for I := 0 to High(Whole.Units) do
    if not Whole.Units[I].Resource or ((System = esWindows) and SameText(ExtractFileExt(Whole.Units[I].FileName), '.res')) then begin
      SetLength(Prog.Units, Length(Prog.Units) + 1);
      Prog.Units[High(Prog.Units)] := Whole.Units[I];
    end;
  if (System = esWindows) and (Prog.Script <> '') then begin
    WriteAll(ExtractFilePath(FileName) + ScriptName, Prog.Script);
    SetLength(Prog.Units, Length(Prog.Units) + 1);
    Prog.Units[High(Prog.Units)].FileName := ExtractFilePath(Prog.MainFile) + ScriptName;
    Prog.Units[High(Prog.Units)].Link := True;
    Prog.Units[High(Prog.Units)].Resource := True;
  end;
  Folder := ExtractFilePath(Prog.MainFile);
  Resources := ' -I .';
  for I := 0 to High(Whole.Units) do
    if Whole.Units[I].Resource and (Pos('/', ExtractRelativePath(Folder, Whole.Units[I].FileName)) > 0) then
      Resources := Resources + ' -I ' + Arg(ExtractFileDir(ExtractRelativePath(Folder, Whole.Units[I].FileName)));
  for I := 0 to High(Prog.ResourceDirs) do
    if StartsStr(BaseFolder(Prog, Files), IncludeTrailingPathDelimiter(Prog.ResourceDirs[I])) then
      Resources := Resources + ' -I ' + Arg(ExcludeTrailingPathDelimiter(ExtractRelativePath(Folder, IncludeTrailingPathDelimiter(Prog.ResourceDirs[I]))));
  Includes := '';
  for I := 0 to High(Prog.IncludeDirs) do begin
    Dir := ExtractRelativePath(Folder, IncludeTrailingPathDelimiter(Prog.IncludeDirs[I]));
    if Dir = '' then
      Dir := '.';
    if StartsStr(BaseFolder(Prog, Files), IncludeTrailingPathDelimiter(Prog.IncludeDirs[I])) then
      Includes := Includes + ' -I' + Arg(ExcludeTrailingPathDelimiter(Dir));
  end;
  Libs := PortableFlags(Prog.Libs, System);
  Libraries := '';
  if Needs.Graphics or Needs.Console then
    if System = esWindows then
      Includes := Includes + ' -I' + LibraryFolder + '/Compat/windows/include'
    else begin
      Includes := Includes + ' -I' + NativeFolder + '/include';
      if Needs.Graphics then
        Libraries := NativeFolder + '/lib/libpenguin-graphics.a ';
      Libraries := Libraries + NativeFolder + '/lib/libpenguin-native.a';
      Libs := Trim(Libraries + ' -lpthread ' + Libs);
      if Needs.Graphics then
        if System = esMac then
          Libs := Libs + ' -Wl,-e,_penguin_entry'
        else
          Libs := Libs + ' -lm -ldl';
    end;
  if (System <> esWindows) and (Needs.Classic <> '') then
    Includes := Includes + ' -include ' + LibraryFolder + '/' + CLASSIC_HEADER + Needs.Classic;
  if Needs.StdCpp then
    Includes := Includes + ' -I' + LibraryFolder + '/Compat/common/include';
  if System = esWindows then begin
    Libs := Trim('-static ' + Libs + ' -lgdi32 -lwinmm -lws2_32');
    if Prog.Kind = ekWindow then
      Libs := Libs + ' -mwindows';
  end;

  M := TStringList.Create;
  try
    M.TextLineBreakStyle := tlbsLF;
    M.Add('# ' + StringReplace(Prog.Name, #10, ' ', [rfReplaceAll]) + ', ' + SystemNames[System] + ' - ' + DEVCPP + ' ' + DEVCPP_VERSION);
    if System = esMac then begin
      M.Add('CC = clang');
      M.Add('CXX = clang++');
    end else begin
      M.Add('CC = gcc');
      M.Add('CXX = g++');
      if System = esWindows then
        M.Add('WINDRES = windres');
      if System = esWindows then
        M.Add('.SUFFIXES:'); // or make thinks that x.res comes from x.res.o
    end;
    Source := '';
    if Prog.Kind = ekShared then
      Source := ' -fPIC';
    M.Add('CFLAGS = ' + Trim(PortableFlags(Prog.CFlags, System) + Source + Includes));
    M.Add('CXXFLAGS = ' + Trim(PortableFlags(Prog.CppFlags, System) + Source + Includes));
    M.Add('LIBS = ' + Libs);
    M.Add('');
    Objects := '';
    Clean := '';
    for I := 0 to High(Prog.Units) do begin
      Source := Checked(ExtractRelativePath(Folder, Prog.Units[I].FileName));
      if Prog.Units[I].Link then
        Objects := Objects + ' ' + Arg(Source + '.o');
      if System = esWindows then
        Clean := Clean + ' ' + Arg(StringReplace(Source, '/', '\', [rfReplaceAll]) + '.o')
      else
        Clean := Clean + ' ' + Arg(Source + '.o');
    end;
    Dir := Checked(ExportBinary(Prog, System));
    M.Add('.PHONY: all clean');
    M.Add('all: ' + MakeRuleName(Dir));
    M.Add('');
    Source := MakeRuleName(Dir) + ':';
    for I := 0 to High(Prog.Units) do
      Source := Source + ' ' + MakeRuleName(ExtractRelativePath(Folder, Prog.Units[I].FileName) + '.o');
    M.Add(Source + ' ' + Libraries);
    Driver := '$(CC)';
    if Prog.LinkCpp then
      Driver := '$(CXX)';
    if Prog.Kind = ekStatic then
      M.Add(#9 + 'ar rcs ' + Arg(Dir) + Objects)
    else begin
      if Prog.Kind = ekShared then
        Driver := Driver + ' -shared';
      M.Add(#9 + Driver + Objects + ' -o ' + Arg(Dir) + ' $(LIBS)');
    end;
    for I := 0 to High(Prog.Units) do begin
      Source := ExtractRelativePath(Folder, Prog.Units[I].FileName);
      M.Add('');
      M.Add(MakeRuleName(Source + '.o') + ': ' + MakeRuleName(Source));
      if Prog.Units[I].Resource then begin
        if SameText(ExtractFileExt(Source), '.res') then
          M.Add(#9 + '$(WINDRES) -J res -O coff -i ' + Arg(Source) + ' -o ' + Arg(Source + '.o'))
        else
          M.Add(#9 + '$(WINDRES) -O coff -c 65001' + Resources + ' -i ' + Arg(Source) + ' -o ' +
            Arg(Source + '.o'));
      end else if Prog.Units[I].Command <> '' then
        M.Add(#9 + StringReplace(Prog.Units[I].Command, '<CRTAB>', #10#9, [rfReplaceAll]))
      else if Prog.Units[I].Cpp then
        M.Add(#9 + '$(CXX) $(CXXFLAGS) -c ' + Arg(Source) + ' -o ' + Arg(Source + '.o'))
      else
        M.Add(#9 + '$(CC) $(CFLAGS) -c ' + Arg(Source) + ' -o ' + Arg(Source + '.o'));
    end;
    if Libraries <> '' then begin
      M.Add('');
      M.Add('# conio.h and system(), and graphics.h: compiled the first time');
      M.Add(NativeFolder + '/lib/libpenguin-native.a:');
      M.Add(#9 + 'sh ' + NativeFolder + '/build-library.sh');
      M.Add(NativeFolder + '/lib/libpenguin-graphics.a:');
      M.Add(#9 + 'sh ' + NativeFolder + '/build-graphics.sh');
    end;
    M.Add('');
    M.Add('clean:');
    if System = esWindows then
      M.Add(#9 + '-del /Q' + Clean + ' ' + Arg(Dir))
    else
      M.Add(#9 + 'rm -f' + Clean + ' ' + Arg(Dir));
    WriteAll(FileName, M.Text);
  finally
    M.Free;
  end;
end;

// Without the folders of this computer, and for the chosen system
procedure CopyProject(const Prog: TExportProgram; const Files: TExportFiles; System: TExportSystem; const Target: String);
var
  Ini: TMemIniFile;
  Sections, Keys: TStringList;
  S, K: Integer;
  Value: String;

  function Portable(const V: String): String;
  var
    Items: TStringList;
    I: Integer;
    Item, Folder: String;
  begin
    Folder := ExtractFilePath(Prog.MainFile);
    if Pos('/', V) = 0 then
      Exit(V);
    Items := TStringList.Create;
    try
      Items.Delimiter := ';';
      Items.StrictDelimiter := True;
      Items.DelimitedText := V;
      for I := Items.Count - 1 downto 0 do begin
        Item := AnsiDequotedStr(Items[I], '"');
        if (Item <> '') and (Item[1] = '/') then
          if StartsStr(BaseFolder(Prog, Files), Item) then
            Items[I] := ExtractRelativePath(Folder, Item)
          else
            Items.Delete(I)
        else if Pos(ExcludeTrailingPathDelimiter(GetUserDir), Item) > 0 then
          Items.Delete(I);
      end;
      Result := Items.DelimitedText;
    finally
      Items.Free;
    end;
  end;

begin
  ForceDirectories(ExtractFileDir(Target));
  Sections := TStringList.Create;
  Keys := TStringList.Create;
  Ini := TMemIniFile.Create(Prog.MainFile);
  try
    Ini.EraseSection('WindowsGame');
    if System = esWindows then
      Ini.WriteInteger('WindowsGame', 'Mode', Ord(cmWindows))
    else
      Ini.WriteInteger('WindowsGame', 'Mode', Ord(cmNative));
    Ini.WriteString('Project', 'HostApplication', '');
    Ini.ReadSections(Sections);
    for S := 0 to Sections.Count - 1 do begin
      Ini.ReadSection(Sections[S], Keys);
      for K := 0 to Keys.Count - 1 do begin
        Value := Ini.ReadString(Sections[S], Keys[K], '');
        if Portable(Value) <> Value then
          Ini.WriteString(Sections[S], Keys[K], Portable(Value));
      end;
    end;
    Ini.Rename(Target, False);
    Ini.UpdateFile;
  finally
    Ini.Free;
    Keys.Free;
    Sections.Free;
  end;
end;

procedure CopyTree(const Source, Target: String);
var
  Search: TSearchRec;
begin
  ForceDirectories(Target);
  if FindFirst(Source + '/*', faAnyFile, Search) = 0 then
    try
      repeat
        if Search.Name[1] = '.' then
          Continue;
        if (Search.Attr and faDirectory) <> 0 then
          CopyTree(Source + '/' + Search.Name, Target + '/' + Search.Name)
        else if not CopyFile(Source + '/' + Search.Name, Target + '/' + Search.Name, [cffOverwriteFile, cffPreserveTime]) then
          raise EInOutError.Create(Source + '/' + Search.Name);
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
end;

function StageExport(const Prog: TExportProgram; const Files: TExportFiles; const Needs: TExportNeeds; System: TExportSystem;
  const Folder, DataDirectory: String; Text: TExportText): String;
var
  I: Integer;
  Data, Libs, Target: String;

  procedure CopyOne(const Name: String);
  begin
    ForceDirectories(ExtractFileDir(Libs + Name));
    if not CopyFile(Data + Name, Libs + Name, [cffOverwriteFile, cffPreserveTime]) then
      raise EInOutError.Create(Data + Name);
    if EndsStr('.sh', Name) then
      fpChmod(Libs + Name, &755);
  end;

begin
  Result := IncludeTrailingPathDelimiter(Folder) + ExtractFilePath(ExportName(Prog, Files, Prog.MainFile));
  for I := 0 to High(Files) do begin
    Target := IncludeTrailingPathDelimiter(Folder) + ExportName(Prog, Files, Files[I].FileName);
    if FileExists(Target) then
      raise EInOutError.Create(ExtractFileName(Target)); // two files with one name
    ForceDirectories(ExtractFileDir(Target));
    if SameText(ExtractFileExt(Files[I].FileName), '.dev') and (Files[I].FileName = Prog.MainFile) then
      CopyProject(Prog, Files, System, Target)
    else if not CopyFile(Files[I].FileName, Target, [cffPreserveTime]) then
      raise EInOutError.Create(Files[I].FileName);
  end;
  if not Prog.OwnMakefile then
    WriteMakefile(Prog, Files, Needs, System, Result + 'Makefile');

  Data := IncludeTrailingPathDelimiter(DataDirectory);
  Libs := Result + LibraryFolder + '/';
  if not (Needs.Console or Needs.Graphics or Needs.StdCpp or ((System <> esWindows) and (Needs.Classic <> ''))) then
    Exit;
  CopyTree(Data + 'Compat/common', Libs + 'Compat/common');
  if not (Needs.Console or Needs.Graphics) then
    Exit;
  if System = esWindows then begin
    CopyTree(Data + 'Compat/windows/include', Libs + 'Compat/windows/include');
    Exit;
  end;
  for I := 0 to 1 do
    CopyTree(Data + 'Compat/native/' + BoolToStr(I = 0, 'include', 'src'), Libs + 'Compat/native/' + BoolToStr(I = 0, 'include', 'src'));
  CopyOne('Compat/native/LICENSE');
  CopyOne('Compat/native/build-library.sh');
  if Needs.Graphics then begin
    CopyTree(Data + 'Compat/native/graphics', Libs + 'Compat/native/graphics');
    CopyOne('Compat/native/build-graphics.sh');
    CopyOne('Fonts/Liberation/LICENSE');
    CopyOne('Fonts/Liberation/LiberationMono-Regular.ttf');
    CopyOne('Fonts/Liberation/LiberationSans-Regular.ttf');
    CopyOne('Fonts/Liberation/LiberationSerif-Regular.ttf');
  end;
  // Ready for the same system: nothing to download or to compile
  if System = HostSystem then begin
    CopyOne('Compat/native/lib/libpenguin-native.a');
    if Needs.Graphics then
      CopyTree(Data + 'Compat/native/lib', Libs + 'Compat/native/lib');
  end;
end;

// Only the libraries of a Mac work in any other one: those of Linux depend on the
// distribution. There they were for the test, and are compiled again
procedure RemoveLinuxLibraries(const MakeFolder: String);
begin
  if DirectoryExists(IncludeTrailingPathDelimiter(MakeFolder) + NativeFolder + '/lib') then
    DeleteDirectory(IncludeTrailingPathDelimiter(MakeFolder) + NativeFolder + '/lib', False);
end;

procedure RemoveExportObjects(const Folder: String);
var
  Objects: TStringList;
  I: Integer;
begin
  Objects := FindAllFiles(Folder, '*.o', True);
  try
    for I := 0 to Objects.Count - 1 do
      DeleteFile(Objects[I]);
  finally
    Objects.Free;
  end;
end;

procedure WriteExportGuide(const Prog: TExportProgram; const Needs: TExportNeeds; System: TExportSystem;
  const Folder, MakeFolder: String; HasBinary, HasLibraries: Boolean; Text: TExportText);
var
  G: String;
  Inside, Binary, Packages: String;

  procedure Add(const S: String);
  begin
    G := G + StringReplace(S, #13#10, #10, [rfReplaceAll]) + #10#10;
  end;

begin
  G := '';
  Binary := ExportBinary(Prog, System);
  Inside := ExcludeTrailingPathDelimiter(ExtractRelativePath(IncludeTrailingPathDelimiter(Folder), IncludeTrailingPathDelimiter(MakeFolder)));
  Add(Prog.Name + ' - ' + SystemNames[System] + #10 + StringOfChar('=', Length(Prog.Name + SystemNames[System]) + 3));
  if HasBinary then begin
    Add(Format(Text(80281), [Binary]));
    if System = esMac then
      Add(Text(80282));
  end;
  Add(Format(Text(80283), [ExtractFileName(Prog.MainFile)]));
  Add(Text(80284));
  if Inside <> '' then
    Add('   cd "' + Inside + '"');
  case System of
    esMac: Add(Text(80285) + #10 + '   xcode-select --install');
    esLinux: begin
        Packages := 'build-essential';
        if Needs.Graphics then
          Packages := Packages + ' curl xz-utils libx11-dev libxext-dev libxrandr-dev';
        Add(Text(80286) + #10 + '   sudo apt install ' + Packages);
      end;
    esWindows: Add(Text(80287));
  end;
  if System = esWindows then
    Add(Text(80288) + #10 + '   mingw32-make')
  else
    Add(Text(80288) + #10 + '   make');
  if (System <> esWindows) and Needs.Graphics and not HasLibraries then
    Add(Text(80289));
  if Prog.Kind in [ekConsole, ekWindow] then
    if System = esWindows then
      Add(Text(80290) + #10 + '   "' + Binary + '"')
    else
      Add(Text(80290) + #10 + '   "./' + Binary + '"');
  if Needs.Graphics and (System <> esWindows) then
    Add(Text(80291));
  if System = esWindows then // Notepad, and a mark so that it reads UTF-8
    G := #$EF#$BB#$BF + StringReplace(G, #10, #13#10, [rfReplaceAll]);
  WriteAll(IncludeTrailingPathDelimiter(Folder) + Text(80280), G);
end;

{$IFDEF DARWIN}
// TZipper signs its entries as "OS X" there, and unzip then ignores the
// permissions: programs and scripts could not be run. As Unix, it keeps them.
procedure MarkAsUnix(const ZipName: String);
var
  F: TFileStream;
  Tail, Entry: String;
  P, Count: Integer;
begin
  F := TFileStream.Create(ZipName, fmOpenReadWrite);
  try
    SetLength(Tail, 22); // the end record: no comment is written
    F.Position := F.Size - 22;
    F.ReadBuffer(Tail[1], 22);
    if Copy(Tail, 1, 4) <> 'PK'#5#6 then
      raise EInOutError.Create(ZipName);
    Count := Ord(Tail[11]) + Ord(Tail[12]) shl 8;
    F.Position := LEtoN(PCardinal(@Tail[17])^);
    for P := 1 to Count do begin
      SetLength(Entry, 46);
      F.ReadBuffer(Entry[1], 46);
      if Copy(Entry, 1, 4) <> 'PK'#1#2 then
        raise EInOutError.Create(ZipName);
      Entry[6] := #3;
      F.Seek(-46, soFromCurrent);
      F.WriteBuffer(Entry[1], 46);
      F.Seek(Ord(Entry[29]) + Ord(Entry[30]) shl 8 + Ord(Entry[31]) + Ord(Entry[32]) shl 8 + Ord(Entry[33]) + Ord(Entry[34]) shl 8,
        soFromCurrent);
    end;
  finally
    F.Free;
  end;
end;
{$ELSE}
procedure MarkAsUnix(const ZipName: String);
begin
end;
{$ENDIF}

procedure ZipFolder(const Folder, ZipName: String);
var
  Zip: TZipper;
  All: TStringList;
  I: Integer;
  Root: String;
begin
  Root := ExtractFilePath(ExcludeTrailingPathDelimiter(ExpandFileName(Folder)));
  Zip := TZipper.Create;
  All := FindAllFiles(ExpandFileName(Folder), '*', True);
  try
    All.Sort;
    Zip.FileName := ZipName;
    Zip.UseLanguageEncoding := True; // names in UTF-8
    for I := 0 to All.Count - 1 do
      Zip.Entries.AddFileEntry(All[I], Copy(All[I], Length(Root) + 1, MaxInt));
    Zip.ZipAllFiles;
    MarkAsUnix(ZipName);
  finally
    All.Free;
    Zip.Free;
  end;
end;

end.
