{
    SPDX-License-Identifier: GPL-2.0-or-later
    Copyright (c) 2026 Juan Francisco Gonzalez - Penguin cpp

    This file is part of Penguin cpp, a port of Embarcadero Dev-C++.

    The resources of a Windows program: its .rc files (menus, dialogs, icons)
    and the icon, version and visual styles of the project options, which
    become one more .rc. windres compiles them (see Compiler).
}
unit WindowsResources;

{$mode objfpc}{$H+}

interface

uses
  Classes, ProjectTypes;

// One .rc with everything: the .rc files of the program and what the project
// options ask for; '' when there is nothing. One, because windres numbers the
// icons of each file from 1 and two files with icons cannot be linked. Files and
// IconName are relative to Folder, where windres runs
function ResourceScript(Options: TProjOptions; const ProgramName, IconName, Folder: String; Files: TStrings): String;

// The other files that FileName needs: icons, bitmaps, headers... Full paths.
// Dirs: where windres also looks
procedure CollectResourceFiles(const FileName: String; Dirs, Files: TStrings);

// Saved as UTF-8, or in the code page of old Windows
function ResourceCodePage(const FileName: String): String;

// LLVM does not say where an error is. The line is found by compiling the
// beginning of the file: Message appears as soon as it reaches that line.
// Args: the options of windres. 0 when it cannot tell
function LocateResourceError(const Windres, FileName, Message, Directory: String; const Args: array of String): Integer;

implementation

uses
  SysUtils, StrUtils, Math, Process, LazUTF8, LConvEncoding;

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

function Quoted(const S: String): String;
begin
  Result := StringReplace(StringReplace(S, '\', '\\', [rfReplaceAll]), '"', '""', [rfReplaceAll]);
  Result := '"' + StringReplace(StringReplace(Result, #13, ' ', [rfReplaceAll]), #10, ' ', [rfReplaceAll]) + '"';
end;

function ResourceScript(Options: TProjOptions; const ProgramName, IconName, Folder: String; Files: TStrings): String;
var
  Lines: TStringList;
  Number, Text: String;
  I: Integer;

  procedure Value(const Name, Text: String);
  begin
    if Text <> '' then
      Lines.Add('      VALUE "' + Name + '", ' + Quoted(Text));
  end;

begin
  Result := '';
  if (Files.Count = 0) and (IconName = '') and not Options.IncludeVersionInfo and not Options.SupportXPThemes then
    Exit;
  Lines := TStringList.Create;
  try
    Lines.TextLineBreakStyle := tlbsLF;
    Lines.Add('/* Written by Penguin cpp from the project options: changes here are lost */');
    for I := 0 to Files.Count - 1 do
      if ResourceCodePage(IncludeTrailingPathDelimiter(Folder) + Files[I]) = '65001' then
        Lines.Add('#include "' + Files[I] + '"')
      else begin // this file is in UTF-8, and a .rc has one code page
        Text := CP1252ToUTF8(ReadAll(IncludeTrailingPathDelimiter(Folder) + Files[I]));
        Lines.Add('#line 1 "' + Files[I] + '"');
        Lines.Add(StringReplace(Text, #13#10, #10, [rfReplaceAll]));
      end;
    // Explorer shows the first icon, and names come before numbers
    if IconName <> '' then
      Lines.Add('A ICON ' + Quoted(IconName));
    if Options.SupportXPThemes then begin
      Lines.Add('1 24');
      Lines.Add('{');
      Lines.Add('  "<?xml version=""1.0"" encoding=""UTF-8"" standalone=""yes""?>"');
      Lines.Add('  "<assembly xmlns=""urn:schemas-microsoft-com:asm.v1"" manifestVersion=""1.0"">"');
      Lines.Add('  "<dependency><dependentAssembly><assemblyIdentity type=""win32"" name=""Microsoft.Windows.Common-Controls"" "');
      Lines.Add('  "version=""6.0.0.0"" processorArchitecture=""*"" publicKeyToken=""6595b64144ccf1df"" language=""*""/>"');
      Lines.Add('  "</dependentAssembly></dependency></assembly>"');
      Lines.Add('}');
    end;
    if Options.IncludeVersionInfo then
      with Options.VersionInfo do begin
        Number := Format('%d.%d.%d.%d', [Major, Minor, Release, Build]);
        Lines.Add('1 VERSIONINFO');
        Lines.Add('FILEVERSION ' + StringReplace(Number, '.', ',', [rfReplaceAll]));
        Lines.Add('PRODUCTVERSION ' + StringReplace(Number, '.', ',', [rfReplaceAll]));
        Lines.Add('FILEOS 0x40004');
        if Options.typ = dptDyn then
          Lines.Add('FILETYPE 2')
        else
          Lines.Add('FILETYPE 1');
        Lines.Add('{');
        Lines.Add('  BLOCK "StringFileInfo"');
        Lines.Add('  {');
        Lines.Add('    BLOCK "' + IntToHex(LanguageID, 4) + IntToHex(CharsetID, 4) + '"');
        Lines.Add('    {');
        Value('CompanyName', CompanyName);
        if FileDescription <> '' then // Windows shows it as the name of the program
          Value('FileDescription', FileDescription)
        else
          Value('FileDescription', ProgramName);
        if FileVersion <> '' then
          Value('FileVersion', FileVersion)
        else
          Value('FileVersion', Number);
        Value('InternalName', InternalName);
        Value('LegalCopyright', LegalCopyright);
        Value('LegalTrademarks', LegalTrademarks);
        Value('OriginalFilename', OriginalFilename);
        Value('ProductName', ProductName);
        if ProductVersion <> '' then
          Value('ProductVersion', ProductVersion)
        else
          Value('ProductVersion', Number);
        Lines.Add('    }');
        Lines.Add('  }');
        Lines.Add('  BLOCK "VarFileInfo"');
        Lines.Add('  {');
        Lines.Add('    VALUE "Translation", 0x' + IntToHex(LanguageID, 4) + ', 0x' + IntToHex(CharsetID, 4));
        Lines.Add('  }');
        Lines.Add('}');
      end;
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure CollectResourceFiles(const FileName: String; Dirs, Files: TStrings);

  procedure Scan(const Name: String);
  var
    Text, Word, Found: String;
    Lines: TStringList;
    L, P, D: Integer;
    Include: Boolean;
  begin
    Lines := TStringList.Create;
    try
      Lines.Text := ReadAll(Name);
      for L := 0 to Lines.Count - 1 do begin
        Text := Trim(Lines[L]);
        Include := (Text <> '') and (Text[1] = '#') and (Pos('include', Text) > 0);
        // The file is the last word: ID ICON "app.ico", ID BITMAP photo.bmp, #include <ids.h>
        P := Pos('//', Text);
        if P > 0 then
          Text := TrimRight(Copy(Text, 1, P - 1));
        if Text = '' then
          Continue;
        case Text[Length(Text)] of
          '"': begin
              P := RPosEx('"', Text, Length(Text) - 1);
              Word := Copy(Text, P + 1, Length(Text) - P - 1);
            end;
          '>': Word := Copy(Text, RPos('<', Text) + 1, Length(Text) - RPos('<', Text) - 1);
        else
          Word := Copy(Text, Max(RPos(' ', Text), RPos(#9, Text)) + 1, MaxInt);
        end;
        Word := StringReplace(StringReplace(Word, '\\', '/', [rfReplaceAll]), '\', '/', [rfReplaceAll]);
        if (Word = '') or (Pos('.', Word) = 0) then
          Continue;
        Found := ExpandFileName(ExtractFilePath(Name) + Word);
        D := 0;
        while (not FileExists(Found) or DirectoryExists(Found)) and (D < Dirs.Count) do begin
          Found := ExpandFileName(IncludeTrailingPathDelimiter(Dirs[D]) + Word);
          Inc(D);
        end;
        if not FileExists(Found) or DirectoryExists(Found) or (Files.IndexOf(Found) >= 0) or (Found = FileName) then
          Continue;
        Files.Add(Found);
        if Include then
          Scan(Found);
      end;
    finally
      Lines.Free;
    end;
  end;

begin
  if not SameText(ExtractFileExt(FileName), '.res') then
    Scan(FileName);
end;

function ResourceCodePage(const FileName: String): String;
var
  Text: String;
begin
  Text := ReadAll(FileName);
  if FindInvalidUTF8Codepoint(PChar(Text), Length(Text)) < 0 then
    Result := '65001'
  else
    Result := '1252';
end;

function LocateResourceError(const Windres, FileName, Message, Directory: String; const Args: array of String): Integer;
var
  Lines: TStringList;
  Part, Object_: String;

  // The first Count lines, with the #if that they leave open closed
  function Fails(Count: Integer): Boolean;
  var
    P: TProcess;
    Text: TStringList;
    I, Open: Integer;
    S, Output: String;
    N: LongInt;
  begin
    Text := TStringList.Create;
    P := TProcess.Create(nil);
    try
      Open := 0;
      for I := 0 to Count - 1 do begin
        Text.Add(Lines[I]);
        S := StringReplace(StringReplace(Lines[I], ' ', '', [rfReplaceAll]), #9, '', [rfReplaceAll]);
        if StartsStr('#if', S) then
          Inc(Open)
        else if StartsStr('#endif', S) then
          Dec(Open);
      end;
      for I := 1 to Open do
        Text.Add('#endif');
      Text.SaveToFile(Part);
      P.Executable := Windres;
      P.CurrentDirectory := Directory;
      for I := Low(Args) to High(Args) do
        P.Parameters.Add(Args[I]);
      P.Parameters.AddStrings(['-i', Part, '-o', Object_]);
      P.Options := [poUsePipes, poStderrToOutPut];
      P.Execute;
      P.CloseInput;
      Output := '';
      SetLength(S, 4096);
      repeat
        N := P.Output.Read(S[1], Length(S));
        if N > 0 then
          Output := Output + Copy(S, 1, N);
      until N <= 0;
      P.WaitOnExit;
      Result := (P.ExitStatus <> 0) and (Pos(Message, Output) > 0);
    finally
      P.Free;
      Text.Free;
    end;
  end;

var
  Low_, High_, Middle: Integer;
begin
  Result := 0;
  if Message = '' then
    Exit;
  Lines := TStringList.Create;
  Part := GetTempFileName('', 'penguin-rc') + '.rc';
  Object_ := ChangeFileExt(Part, '.o');
  try
    Lines.Text := ReadAll(FileName);
    try
      if (Lines.Count = 0) or not Fails(Lines.Count) then
        Exit;
      Low_ := 1;
      High_ := Lines.Count;
      while Low_ < High_ do begin
        Middle := (Low_ + High_) div 2;
        if Fails(Middle) then
          High_ := Middle
        else
          Low_ := Middle + 1;
      end;
      Result := Low_;
    except
      on EProcess do Result := 0;
      on EStreamError do Result := 0;
    end;
  finally
    DeleteFile(Part);
    DeleteFile(Object_);
    DeleteFile(ChangeFileExt(Part, ''));
    Lines.Free;
  end;
end;

end.
