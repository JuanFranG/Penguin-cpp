{ SPDX-License-Identifier: GPL-2.0-or-later }
unit WindowsGameCore;
{$mode objfpc}{$H+}
interface
uses Classes, SysUtils, IniFiles;
type
  TCompatibilityMode = (cmAutomatic, cmNative, cmWindows);
  TWindowsConsoleProfile = (wcUTF8, wcOEM437, wcANSI1252, wcProgram);
  TWindowsGameConfig = record
    ConsoleProfile: TWindowsConsoleProfile;
    Mode: TCompatibilityMode;
    DataDirectory: String;
    Enabled, UsesGPTK: Boolean;
    ForOtherUnix: Boolean; // native here, but the program is for the other Unix (ProgramTarget)
    Toolchain, Runner, Prefix: String;
  end;
  TWindowsGameError = (wgOK, wgToolchainMissing, wgToolchainNotNative,
    wgRunnerMissing, wgRunnerNotNative, wgPrefixInvalid, wgInvalidPE, wgGPTKPlatform);
function RequiresIncludedWindowsEnvironment(const DataDirectory: String): Boolean;
function HasIncludedWindowsEnvironment(const DataDirectory: String): Boolean;
procedure DiscoverWindowsGameConfig(const DataDirectory: String; out Config: TWindowsGameConfig);
procedure ReadWindowsGameConfig(Ini: TCustomIniFile; var Config: TWindowsGameConfig);
procedure WriteWindowsGameConfig(Ini: TCustomIniFile; const Config: TWindowsGameConfig);
// What a program needs: nothing from Windows; something that Penguin's native
// library can also give (conio.h and system("pause"), or graphics.h); or Windows
// itself. Reason is the header or command found.
type TWindowsNeed = (wnNone, wnConsole, wnGraphics, wnOnly);
function WindowsNeed(const FileName: String; IncludeDirs: TStrings; ShellCommands: Boolean; out Reason: String; Classic: TStrings = nil): TWindowsNeed;
// itoa, strrev, strupr... are in the C library of Windows and not in the others.
// Classic (above) gets the ones a program calls, and with a "!" the ones it has
// itself. The options give it the rest: '' when it needs none
const CLASSIC_HEADER = 'Compat/common/include/penguin/classic.h';
function ClassicOptions(Classic: TStrings): String;
// The native library is installed and has what Need asks for
function NativeCompatibilityReady(Need: TWindowsNeed; const DataDirectory: String): Boolean;
function NativeCompatibilityLibrary(Need: TWindowsNeed; const DataDirectory: String): String;
// Nothing here can replace Windows for that program
function WindowsRequired(Need: TWindowsNeed; const DataDirectory: String): Boolean;
// ShellCommands: system("pause"), "cls"... also need Windows. Pass False when there is no Windows environment to run them.
function FileNeedsWindows(const FileName: String; IncludeDirs: TStrings = nil; ShellCommands: Boolean = False; const DataDirectory: String = ''): Boolean;
function WindowsMakeProgram(const Config: TWindowsGameConfig): String;
function WindowsDefaultPrefix(const UserDataDirectory: String): String;
function WindowsPrefixIsReady(const Prefix: String): Boolean;
function WindowsPrefixNeedsRecovery(const Prefix: String): Boolean;
function PrepareManagedWindowsPrefix(const UserDataDirectory: String; out Backup: String): String;
// Wine for ARM64 installs its printer driver only for ARM64 programs. The same
// files work for the x64 ones, which look for them in their own folder.
procedure ShareWindowsPrinterDriver(const Prefix: String);
function WindowsRuntimeCommand(const Config: TWindowsGameConfig; const Prefix: String;
  Command: TStrings): TWindowsGameError;
procedure WrapWindowsConsoleCommand(Command: TStrings);
function WindowsGameErrorText(Error: TWindowsGameError): String;
function HasArm64MachO(const FileName: String): Boolean;
function WindowsPEMachine(const FileName: String): Word;
function ResolveWindowsCompilers(const Config: TWindowsGameConfig;
  out CCompiler, CppCompiler: String): TWindowsGameError;
function WindowsGameCommand(const Config: TWindowsGameConfig; const ProgramFile,
  Parameters, DefaultPrefix: String; Command: TStrings; DebugPort: Integer = 0; const DebugKey: String = ''): TWindowsGameError;
implementation
uses BaseUnix, Process, StrUtils, Math;
const Section = 'WindowsGame';
const Unknown = 0; Yes = 1; No = -1;
{ Value of a preprocessor condition for this host when it only asks about the
  system (#ifdef _WIN32, #if defined(__linux__) || ...); Unknown otherwise. }
function HostCondition(const Text: String): Integer;
var P: Integer; Bad: Boolean;
  function Accept(const Token: String): Boolean;
  begin
    while (P <= Length(Text)) and (Text[P] in [' ',#9]) do Inc(P);
    Result := Copy(Text,P,Length(Token)) = Token;
    if Result then Inc(P,Length(Token));
  end;
  function Word: String;
  var Start: Integer;
  begin
    Accept(''); Start := P;
    while (P <= Length(Text)) and (Text[P] in ['A'..'Z','a'..'z','0'..'9','_']) do Inc(P);
    Result := Copy(Text,Start,P-Start);
  end;
  function Macro(const Name: String): Integer;
  begin
    case Name of
      '_WIN32','WIN32','__WIN32','__WIN32__','_WIN64','WIN64','__WIN64','__WIN64__','_WINDOWS',
      '__MINGW32__','__MINGW64__','_MSC_VER','0': Result := No;
      '1': Result := Yes;
      '__linux__','__linux','linux','__gnu_linux__','__unix__','__unix','unix':
        Result := {$IFDEF DARWIN}No{$ELSE}Yes{$ENDIF};
      '__APPLE__','__MACH__': Result := {$IFDEF DARWIN}Yes{$ELSE}No{$ENDIF};
    else Result := Unknown end;
  end;
  function AnyOf: Integer; forward;
  function Term: Integer;
  var Name: String; Paren: Boolean;
  begin
    if Accept('!') then Exit(-Term());
    if Accept('(') then begin
      Result := AnyOf; if not Accept(')') then Bad := True; Exit;
    end;
    Name := Word; if Name = '' then Bad := True;
    if Name = 'defined' then begin
      Paren := Accept('('); Name := Word;
      if Paren and not Accept(')') then Bad := True;
    end;
    Result := Macro(Name);
  end;
  function AllOf: Integer;
  begin
    Result := Term;
    while not Bad and Accept('&&') do Result := Min(Result,Term);
  end;
  function AnyOf: Integer;
  begin
    Result := AllOf;
    while not Bad and Accept('||') do Result := Max(Result,AllOf);
  end;
begin
  P := 1; Bad := False; Result := AnyOf; Accept('');
  if Bad or (P <= Length(Text)) then Result := Unknown;
end;
function NativeCompatibilityLibrary(Need: TWindowsNeed; const DataDirectory: String): String;
const Names: array[wnConsole..wnGraphics] of String = ('native','graphics');
begin
  Result := IncludeTrailingPathDelimiter(DataDirectory) + 'Compat/native/lib/libpenguin-' + Names[Need] + '.a';
end;
function NativeCompatibilityReady(Need: TWindowsNeed; const DataDirectory: String): Boolean;
const Headers: array[wnConsole..wnGraphics] of String = ('conio.h','graphics.h');
begin
  Result := (Need in [wnConsole,wnGraphics]) and FileExists(NativeCompatibilityLibrary(wnConsole,DataDirectory)) and
    FileExists(NativeCompatibilityLibrary(Need,DataDirectory)) and
    FileExists(IncludeTrailingPathDelimiter(DataDirectory) + 'Compat/native/include/' + Headers[Need]);
end;
function WindowsRequired(Need: TWindowsNeed; const DataDirectory: String): Boolean;
begin
  Result := (Need <> wnNone) and not NativeCompatibilityReady(Need,DataDirectory);
end;
function FileNeedsWindows(const FileName: String; IncludeDirs: TStrings; ShellCommands: Boolean; const DataDirectory: String): Boolean;
var Reason: String;
begin
  Result := WindowsRequired(WindowsNeed(FileName,IncludeDirs,ShellCommands,Reason),DataDirectory);
end;
const ClassicNames: array[0..8] of String = ('itoa','ltoa','ultoa','strrev','strupr','strlwr','stricmp','strcmpi','strnicmp');
function ClassicOptions(Classic: TStrings): String;
var Name, Dash: String;
begin
  Result := '';
  for Name in ClassicNames do for Dash in TStringArray.Create('','_') do
    if (Classic.IndexOf(Dash+Name) >= 0) and (Classic.IndexOf('!'+Dash+Name) < 0) then
      Result := Result + ' -D' + Dash + Name + '=penguin_' + Name;
end;
function WindowsNeed(const FileName: String; IncludeDirs: TStrings; ShellCommands: Boolean; out Reason: String; Classic: TStrings): TWindowsNeed;
var Seen: TStringList; Need: TWindowsNeed; Found: String;
  // Keeps looking after conio.h or graphics.h: windows.h may come later
  function Needs(Value: TWindowsNeed; const What: String): Boolean;
  begin
    if Value > Need then begin Need := Value; Found := What end;
    Result := Need = wnOnly;
  end;
  function Scan(const Name: String; Depth: Integer): Boolean;
  var F: TFileStream; Text, Header, Delimiter, FullName, Candidate, Before, Previous: String;
    I, J, K, Finish, Dir: Integer; StartOfLine, Active: Boolean; Quote: Char; ShellNeed: TWindowsNeed;
    // One entry per open #if: Branch is No in a branch this host never compiles.
    Blocks: array of record Branch: Integer; Taken, Host: Boolean end;
    // A preprocessing comment is whitespace, including between # and include.
    procedure SkipDirectiveSpace(var Position: Integer);
    begin
      while Position <= Length(Text) do begin
        if Text[Position] in [' ',#9] then Inc(Position)
        else if Copy(Text,Position,2) = '/*' then begin
          Inc(Position,2);
          while (Position <= Length(Text)) and (Copy(Text,Position,2) <> '*/') do Inc(Position);
          Inc(Position,2);
        end else Break;
      end;
    end;
    procedure Conditional(const Directive: String; Position: Integer);
    var Condition: String; Value, B: Integer;
    begin
      Condition := '';
      if (Directive <> 'else') and (Directive <> 'endif') then
        while Position <= Length(Text) do begin
          if Copy(Text,Position,2) = '/*' then begin SkipDirectiveSpace(Position); Condition := Condition + ' '; Continue end;
          if (Text[Position] in [#10,#13]) or (Copy(Text,Position,2) = '//') then Break;
          Condition := Condition + Text[Position]; Inc(Position);
        end;
      Value := HostCondition(Condition);
      if Directive = 'ifndef' then Value := -Value;
      B := High(Blocks);
      if Copy(Directive,1,2) = 'if' then begin
        Inc(B); SetLength(Blocks,B+1);
        Blocks[B].Branch := Value; Blocks[B].Taken := Value = Yes; Blocks[B].Host := Value <> Unknown;
      end else if B >= 0 then begin
        if Directive = 'endif' then SetLength(Blocks,B)
        else if Blocks[B].Taken then Blocks[B].Branch := No
        else if Directive = 'else' then Blocks[B].Branch := Unknown
        else begin
          Blocks[B].Branch := Value; Blocks[B].Taken := Value = Yes;
          Blocks[B].Host := Blocks[B].Host or (Value <> Unknown);
        end;
      end;
      Active := True;
      for B := 0 to High(Blocks) do if Blocks[B].Branch = No then Active := False;
    end;
    // The word at I, a call or a declaration of one of ClassicNames
    procedure CheckClassic(const Word, Before, Previous: String; Position: Integer);
    begin
      SkipDirectiveSpace(Position);
      if (Copy(Text,Position,1) <> '(') or (Before = '.') or ((Before = '>') and (Previous = '-')) or
        ((Before = ':') and (Previous = ':')) then Exit;
      if ((Before[1] in ['A'..'Z','a'..'z','0'..'9','_']) and not AnsiMatchStr(Before,['return','else','do','case','throw','and','or','not'])) or
        ((Before = '*') and AnsiMatchStr(Previous,['char','CHAR','const'])) then
        Classic.Add('!'+Word)
      else Classic.Add(Word);
    end;
    // system("pause") and other cmd.exe-only commands; "cls || clear" is portable.
    function WindowsShellCall(Position: Integer; out Need: TWindowsNeed; out What: String): Boolean;
    var Command: String; Start: Integer;
    begin
      Result := False;
      if (Copy(Text,Position,6) <> 'system') or
        ((Position > 1) and (Text[Position-1] in ['A'..'Z','a'..'z','0'..'9','_'])) then Exit;
      Inc(Position,6); SkipDirectiveSpace(Position);
      if Copy(Text,Position,1) <> '(' then Exit;
      Inc(Position); SkipDirectiveSpace(Position);
      if Copy(Text,Position,1) <> '"' then Exit;
      Inc(Position); Start := Position;
      while (Position <= Length(Text)) and not (Text[Position] in ['"',#10,#13]) do Inc(Position);
      Command := LowerCase(Copy(Text,Start,Position-Start));
      if Pos('clear',Command) > 0 then Exit;
      case ExtractWord(1,Command,[' ','@','>','&','|']) of
        'pause','cls','color','title','chcp': begin Result := True; Need := wnConsole end;
        'mode': begin Result := True; Need := wnOnly end;
      end;
      What := 'system("' + Command + '")';
    end;
  begin
    Blocks := nil; Active := True;
    Result := False; FullName := ExpandFileName(Name);
    if (Depth > 64) or (Seen.IndexOf(FullName) >= 0) or not FileExists(FullName) then Exit;
    Seen.Add(FullName);
    if SameText(ExtractFileExt(Name), '.rc') or SameText(ExtractFileExt(Name), '.res') then Exit(Needs(wnOnly,ExtractFileName(Name)));
    try
      F := TFileStream.Create(FullName, fmOpenRead or fmShareDenyNone);
      try
        if F.Size > 8 * 1024 * 1024 then Exit;
        SetLength(Text, F.Size); if Text <> '' then F.ReadBuffer(Text[1], Length(Text));
      finally F.Free end;
    except Exit end;
    Text := StringReplace(Text, '\' + #13#10, ' ', [rfReplaceAll]);
    Text := StringReplace(Text, '\' + #10, ' ', [rfReplaceAll]);
    I := 1; StartOfLine := True; Before := ' '; Previous := ' ';
    while I <= Length(Text) do begin
      if Text[I] in [#10,#13] then begin StartOfLine := True; Inc(I); Continue end;
      if Text[I] in [' ',#9] then begin Inc(I); Continue end;
      if Copy(Text,I,2) = '//' then begin
        while (I <= Length(Text)) and not (Text[I] in [#10,#13]) do Inc(I);
        Continue;
      end;
      if Copy(Text,I,2) = '/*' then begin
        Inc(I,2);
        while (I <= Length(Text)) and (Copy(Text,I,2) <> '*/') do begin
          if Text[I] in [#10,#13] then StartOfLine := True; Inc(I);
        end;
        Inc(I,2); Continue;
      end;
      if StartOfLine and (Text[I] = '#') then begin
        J := I + 1; SkipDirectiveSpace(J); K := J;
        while (J <= Length(Text)) and (Text[J] in ['a'..'z']) do Inc(J);
        Header := Copy(Text,K,J-K);
        case Header of
          'if','ifdef','ifndef','elif','else','endif': Conditional(Header,J);
          // "#else #error Windows only": the program itself asks for Windows.
          'error': if Active and (Length(Blocks) > 0) and Blocks[High(Blocks)].Host then Exit(Needs(wnOnly,'#error'));
        end;
        J := K;
        if Active and (Copy(Text,J,7) = 'include') then begin
          Inc(J,7); SkipDirectiveSpace(J);
          if (J <= Length(Text)) and (Text[J] in ['<','"']) then begin
            Quote := Text[J]; Inc(J); K := J;
            while (J <= Length(Text)) and not (Text[J] in ['>', '"',#10,#13]) do Inc(J);
            Header := Copy(Text,K,J-K);
            case LowerCase(Header) of
              'conio.h','conio2.h': Needs(wnConsole,Header);
              'graphics.h','winbgim.h': Needs(wnGraphics,Header);
              'windows.h','winsock.h','winsock2.h',
              'ws2tcpip.h','tchar.h','direct.h','io.h','process.h','dos.h','winuser.h',
              'd3d9.h','d3d11.h','d3d12.h','shellapi.h','mmsystem.h': Exit(Needs(wnOnly,Header));
            end;
            if Quote = '"' then begin
              Candidate := ExtractFilePath(FullName) + Header;
              if Scan(Candidate,Depth+1) then Exit(True);
            end;
            if Assigned(IncludeDirs) then for Dir := 0 to IncludeDirs.Count-1 do begin
              Candidate := IncludeTrailingPathDelimiter(IncludeDirs[Dir]) + Header;
              if Scan(Candidate,Depth+1) then Exit(True);
            end;
          end;
        end;
      end;
      StartOfLine := False;
      if ShellCommands and Active and WindowsShellCall(I,ShellNeed,Header) and Needs(ShellNeed,Header) then Exit(True);
      // Raw C++ strings can span lines containing text that looks like a directive.
      if Copy(Text,I,2) = 'R"' then begin
        J := I+2; while (J <= Length(Text)) and (J-I <= 18) and (Text[J] <> '(') do Inc(J);
        if (J <= Length(Text)) and (Text[J] = '(') then begin
          Delimiter := ')' + Copy(Text,I+2,J-I-2) + '"'; Finish := PosEx(Delimiter,Text,J+1);
          if Finish = 0 then Exit;
          I := Finish + Length(Delimiter); Continue;
        end;
      end;
      if Assigned(Classic) then begin
        J := I;
        while (J <= Length(Text)) and (Text[J] in ['A'..'Z','a'..'z','0'..'9','_']) do Inc(J);
        // A prefix of a raw string: the R is for the check above
        if (J > I+1) and (Copy(Text,J-1,2) = 'R"') then Dec(J);
        Header := Copy(Text,I,Max(1,J-I));
        if Active and AnsiMatchStr(TrimLeftSet(Header,['_']),ClassicNames) and (Header[2] <> '_') then
          CheckClassic(Header,Before,Previous,J);
        Previous := Before; Before := Header;
        // 1'000 is a number, not a character
        if J > I then begin I := J; if (Copy(Text,I,1) = #39) and (Header[1] in ['0'..'9']) then Inc(I); Continue end;
      end;
      if Text[I] in ['"',#39] then begin
        Quote := Text[I]; Inc(I);
        while I <= Length(Text) do begin
          if Text[I] in [#10,#13] then Break // An apostrophe in #error text opens nothing.
          else if Text[I] = '\' then Inc(I,2)
          else if Text[I] = Quote then begin Inc(I); Break end
          else Inc(I);
        end;
      end else Inc(I);
    end;
  end;
begin
  Need := wnNone; Found := '';
  Seen := TStringList.Create;
  try Seen.Sorted := True; Scan(FileName,0) finally Seen.Free end;
  Result := Need; Reason := Found;
end;
procedure DiscoverWindowsGameConfig(const DataDirectory: String; out Config: TWindowsGameConfig);
var Root: String;
{$IFNDEF DARWIN} C: String; {$ENDIF}
begin
  Config.Mode := cmAutomatic; Config.DataDirectory := IncludeTrailingPathDelimiter(DataDirectory);
  Config.ConsoleProfile := wcUTF8;
  Config.Enabled := False; Config.UsesGPTK := False; Config.ForOtherUnix := False;
  Config.Toolchain := ''; Config.Runner := ''; Config.Prefix := '';
  Root := IncludeTrailingPathDelimiter(DataDirectory) + 'Compat/windows/';
  if DirectoryExists(Root + 'toolchain') then Config.Toolchain := Root + 'toolchain';
  if FileExists(Root + 'runtime/bin/wine') then Config.Runner := Root + 'runtime/bin/wine';
{$IFNDEF DARWIN}
  if Config.Toolchain = '' then begin
    C := ExeSearch('x86_64-w64-mingw32-g++', GetEnvironmentVariable('PATH'));
    if C <> '' then Config.Toolchain := ExtractFileDir(C);
  end;
  if Config.Runner = '' then Config.Runner := ExeSearch('wine', GetEnvironmentVariable('PATH'));
{$ENDIF}
  // Auto selects a target from source dependencies when compiling.
  Config.Enabled := False;
end;
function RequiresIncludedWindowsEnvironment(const DataDirectory: String): Boolean;
var Text: TStringList; Receipt: String;
begin
  Result := FileExists(IncludeTrailingPathDelimiter(DataDirectory) + 'Compat/windows/environment.json');
  if Result then Exit;
  Receipt := IncludeTrailingPathDelimiter(DataDirectory) + 'PKG-CONTENT.txt';
  if not FileExists(Receipt) then Exit;
  Text := TStringList.Create;
  try
    try
      Text.LoadFromFile(Receipt);
      Result := Pos('Complete included Windows environment',Text.Text) > 0;
    except Result := True end; // A damaged receipt must not silently skip setup.
  finally Text.Free end;
end;
function HasIncludedWindowsEnvironment(const DataDirectory: String): Boolean;
var Config: TWindowsGameConfig; Root, C, Cpp: String;
begin
  Root := IncludeTrailingPathDelimiter(DataDirectory) + 'Compat/windows/';
  DiscoverWindowsGameConfig(DataDirectory,Config);
  Result := FileExists(Root + 'environment.json') and
    (Config.Toolchain = Root + 'toolchain') and
    (Config.Runner = Root + 'runtime/bin/wine') and
    (ResolveWindowsCompilers(Config,C,Cpp) = wgOK) and
    FileExists(Root + 'tools/bin/make');
{$IFDEF DARWIN}
  Result := Result and HasArm64MachO(Config.Runner);
{$ENDIF}
end;
procedure ReadWindowsGameConfig(Ini: TCustomIniFile; var Config: TWindowsGameConfig);
begin
  if Ini.ValueExists(Section, 'Mode') then
    Config.Mode := TCompatibilityMode(EnsureRange(Ini.ReadInteger(Section, 'Mode', 0), 0, 2))
  else if Ini.ValueExists(Section, 'Enabled') then begin
    if Ini.ReadBool(Section, 'Enabled', False) then Config.Mode := cmWindows
    else Config.Mode := cmNative;
  end;
  Config.Enabled := Config.Mode = cmWindows;
  Config.ForOtherUnix := (Config.Mode = cmNative) and Ini.ReadBool(Section, 'ForOtherUnix', False);
  Config.UsesGPTK := Ini.ReadBool(Section, 'UsesGPTK', Config.UsesGPTK);
  if Ini.ReadString(Section, 'Toolchain', '') <> '' then
    Config.Toolchain := Ini.ReadString(Section, 'Toolchain', Config.Toolchain);
  if Ini.ReadString(Section, 'Runner', '') <> '' then
    Config.Runner := Ini.ReadString(Section, 'Runner', Config.Runner);
  Config.Prefix := Ini.ReadString(Section, 'Prefix', Config.Prefix);
  Config.ConsoleProfile := TWindowsConsoleProfile(EnsureRange(Ini.ReadInteger(Section, 'ConsoleProfile', Ord(Config.ConsoleProfile)), Ord(Low(TWindowsConsoleProfile)), Ord(High(TWindowsConsoleProfile))));
end;
procedure WriteWindowsGameConfig(Ini: TCustomIniFile; const Config: TWindowsGameConfig);
begin
  Ini.WriteInteger(Section, 'Mode', Ord(Config.Mode));
  Ini.DeleteKey(Section, 'Enabled');
  if Config.ForOtherUnix and (Config.Mode = cmNative) then Ini.WriteBool(Section, 'ForOtherUnix', True)
  else Ini.DeleteKey(Section, 'ForOtherUnix');
  Ini.WriteBool(Section, 'UsesGPTK', Config.UsesGPTK);
  if Config.Toolchain = Config.DataDirectory + 'Compat/windows/toolchain' then
    Ini.DeleteKey(Section, 'Toolchain')
  else Ini.WriteString(Section, 'Toolchain', Config.Toolchain);
  if Config.Runner = Config.DataDirectory + 'Compat/windows/runtime/bin/wine' then
    Ini.DeleteKey(Section, 'Runner')
  else Ini.WriteString(Section, 'Runner', Config.Runner);
  Ini.WriteString(Section, 'Prefix', Config.Prefix);
  Ini.WriteInteger(Section, 'ConsoleProfile', Ord(Config.ConsoleProfile));
end;
procedure WrapWindowsConsoleCommand(Command: TStrings);
const Script =
  'saved=$(stty -g 2>/dev/null) || saved=; ' +
  'restore() { printf "\033[0m"; if [ -n "$saved" ]; then stty "$saved" 2>/dev/null; fi; }; ' +
  'trap restore EXIT; trap ''exit 130'' INT; trap ''exit 143'' TERM; ' +
  'if [ -n "$saved" ]; then stty raw -echo 2>/dev/null || exit 1; fi; ' +
  '"$@"; code=$?; exit "$code"';
begin
  Command.Insert(0, 'penguin-windows-console'); Command.Insert(0, Script);
  Command.Insert(0, '-c'); Command.Insert(0, '/bin/sh');
end;

function WindowsGameErrorText(Error: TWindowsGameError): String;
const Messages: array[TWindowsGameError] of String = (
  '', 'Select an installed LLVM-MinGW or MinGW-w64 toolchain.',
  'The compiler must run natively on ARM64 macOS; Intel-only tools require Rosetta.',
  'Select an installed Windows runtime executable (Wine).',
  'The runtime and wineserver must run natively on ARM64 macOS; Intel-only runtimes require Rosetta.',
  'Select an absolute, dedicated runtime folder: empty, new, or an existing Wine prefix.',
  'The output is not a supported Windows executable (PE).',
  'Apple GPTK is available only on macOS.');
begin Result := Messages[Error] end;
function HasArm64MachO(const FileName: String): Boolean;
var F: TFileStream; B: array[0..4095] of Byte; N, I, Count, Step, Offset: Integer;
  function U32(P: Integer; Big: Boolean): LongWord;
  begin
    if Big then Result := LongWord(B[P]) shl 24 or LongWord(B[P+1]) shl 16 or LongWord(B[P+2]) shl 8 or B[P+3]
    else Result := LongWord(B[P+3]) shl 24 or LongWord(B[P+2]) shl 16 or LongWord(B[P+1]) shl 8 or B[P];
  end;
begin
  Result := False;
  try
    F := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try N := F.Read(B, SizeOf(B)) finally F.Free end;
  except Exit end;
  if N < 32 then Exit;
  if U32(0, False) = $FEEDFACF then
    Exit((U32(4, False) = $0100000C) and (U32(12, False) = 2));
  if (U32(0, True) <> $CAFEBABE) and (U32(0, True) <> $CAFEBABF) then Exit;
  Count := U32(4, True); Step := 20;
  if U32(0, True) = $CAFEBABF then Step := 32;
  if (Count < 1) or (Count > 64) or (8 + Count * Step > N) then Exit;
  for I := 0 to Count - 1 do begin
    Offset := 8 + I * Step;
    if U32(Offset, True) = $0100000C then Exit(True);
  end;
end;
function WindowsPEMachine(const FileName: String): Word;
var F: TFileStream; Header: array[0..63] of Byte; PE: array[0..5] of Byte; Offset: LongWord;
begin
  Result := 0;
  try
    F := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      if (F.Read(Header, SizeOf(Header)) <> SizeOf(Header)) or (Header[0] <> $4D) or (Header[1] <> $5A) then Exit;
      Offset := LongWord(Header[60]) or LongWord(Header[61]) shl 8 or LongWord(Header[62]) shl 16 or LongWord(Header[63]) shl 24;
      if (Offset < 64) or (Int64(Offset) + 6 > F.Size) then Exit;
      F.Position := Offset;
      if (F.Read(PE, SizeOf(PE)) <> SizeOf(PE)) or (PE[0] <> $50) or (PE[1] <> $45) or (PE[2] <> 0) or (PE[3] <> 0) then Exit;
      Result := Word(PE[4]) or Word(PE[5]) shl 8;
      if (Result <> $014C) and (Result <> $8664) and (Result <> $AA64) then Result := 0;
    finally F.Free end;
  except Result := 0 end;
end;
function Executable(const S: String): Boolean;
begin Result := FileExists(S) and (FpAccess(S, X_OK) = 0) end;
function ResolveWindowsCompilers(const Config: TWindowsGameConfig;
  out CCompiler, CppCompiler: String): TWindowsGameError;
var Bin: String;
begin
  CCompiler := ''; CppCompiler := '';
{$IFNDEF DARWIN}
  if Config.UsesGPTK then Exit(wgGPTKPlatform);
{$ENDIF}
  if Trim(Config.Toolchain) = '' then Exit(wgToolchainMissing);
  Bin := IncludeTrailingPathDelimiter(ExpandFileName(Config.Toolchain));
  if DirectoryExists(Bin + 'bin') then Bin := Bin + 'bin' + PathDelim;
  if Executable(Bin + 'x86_64-w64-mingw32-clang') and Executable(Bin + 'x86_64-w64-mingw32-clang++') then begin
    CCompiler := Bin + 'x86_64-w64-mingw32-clang'; CppCompiler := Bin + 'x86_64-w64-mingw32-clang++';
{$IFDEF DARWIN}
    // LLVM-MinGW's named drivers are scripts; their sibling clang is the host binary.
    if not HasArm64MachO(Bin + 'clang') then Exit(wgToolchainNotNative);
{$ENDIF}
  end else if Executable(Bin + 'x86_64-w64-mingw32-gcc') and Executable(Bin + 'x86_64-w64-mingw32-g++') then begin
    CCompiler := Bin + 'x86_64-w64-mingw32-gcc'; CppCompiler := Bin + 'x86_64-w64-mingw32-g++';
{$IFDEF DARWIN}
    if not HasArm64MachO(CCompiler) or not HasArm64MachO(CppCompiler) then Exit(wgToolchainNotNative);
{$ENDIF}
  end else Exit(wgToolchainMissing);
  Result := wgOK;
end;
function EmptyDirectory(const Dir: String): Boolean;
var R: TSearchRec;
begin
  Result := True;
  if not DirectoryExists(Dir) then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(Dir) + '*', faAnyFile, R) = 0 then begin
    repeat
      if (R.Name <> '.') and (R.Name <> '..') then begin Result := False; Break end;
    until FindNext(R) <> 0;
    FindClose(R);
  end;
end;
function WindowsMakeProgram(const Config: TWindowsGameConfig): String;
begin
  Result := Config.DataDirectory + 'Compat/windows/tools/bin/make';
  if not Executable(Result) then Result := '';
{$IFNDEF DARWIN}
  if Result = '' then Result := ExeSearch('make',GetEnvironmentVariable('PATH'));
{$ENDIF}
end;
function WindowsDefaultPrefix(const UserDataDirectory: String): String;
begin Result := IncludeTrailingPathDelimiter(UserDataDirectory) + 'Compatibility/windows/prefix' end;

function WindowsPrefixIsReady(const Prefix: String): Boolean;
begin Result := FileExists(Prefix + '/system.reg') and DirectoryExists(Prefix + '/drive_c') end;

function WindowsPrefixNeedsRecovery(const Prefix: String): Boolean;
var Info: Stat;
begin
  if (fpLStat(Prefix, Info) = 0) and not fpS_ISDIR(Info.st_mode) then
    raise EInOutError.Create('Managed runtime folder is not a directory: ' + Prefix);
  Result := DirectoryExists(Prefix) and not EmptyDirectory(Prefix) and not WindowsPrefixIsReady(Prefix);
end;

function PrepareManagedWindowsPrefix(const UserDataDirectory: String; out Backup: String): String;
var ID: TGUID;
begin
  Result := WindowsDefaultPrefix(UserDataDirectory); Backup := '';
  // Only the app's default private prefix is managed. Never follow a custom link.
  if WindowsPrefixNeedsRecovery(Result) then begin
    if CreateGUID(ID) <> 0 then raise EInOutError.Create('Cannot reserve recovery folder');
    Backup := Result + '.incomplete-' + GUIDToString(ID);
    if not RenameFile(Result, Backup) then RaiseLastOSError;
  end;
  if not ForceDirectories(Result) then RaiseLastOSError;
  if fpChmod(Result, &700) <> 0 then RaiseLastOSError;
end;
procedure ShareWindowsPrinterDriver(const Prefix: String);
const Files: array[0..2] of String = ('drivers/%s/3/wineps.drv','prtprocs/%s/winprint.dll','prtprocs/%s/wineps.drv');
var Name, Source, Target, Spool: String; Input, Output: TFileStream;
begin
  Spool := IncludeTrailingPathDelimiter(Prefix) + 'drive_c/windows/system32/spool/';
  for Name in Files do begin
    Source := Spool + Format(Name,['arm64']); Target := Spool + Format(Name,['x64']);
    if not FileExists(Source) or FileExists(Target) then Continue;
    try
      ForceDirectories(ExtractFileDir(Target));
      Input := TFileStream.Create(Source, fmOpenRead or fmShareDenyNone);
      try
        Output := TFileStream.Create(Target + '.part', fmCreate);
        try Output.CopyFrom(Input,0) finally Output.Free end;
      finally Input.Free end;
      RenameFile(Target + '.part', Target);
    except
      on EStreamError do ; // without it only printing is missing
    end;
  end;
end;
function WindowsRuntimeCommand(const Config: TWindowsGameConfig; const Prefix: String;
  Command: TStrings): TWindowsGameError;
var P: String;
begin
  Command.Clear;
{$IFNDEF DARWIN}
  if Config.UsesGPTK then Exit(wgGPTKPlatform);
{$ENDIF}
  if not Executable(Config.Runner) then Exit(wgRunnerMissing);
{$IFDEF DARWIN}
  if not HasArm64MachO(Config.Runner) then Exit(wgRunnerNotNative);
  if FileExists(ExtractFilePath(Config.Runner) + 'wineserver') and
    not HasArm64MachO(ExtractFilePath(Config.Runner) + 'wineserver') then Exit(wgRunnerNotNative);
{$ENDIF}
  if Prefix = '' then Exit(wgPrefixInvalid);
  if Prefix[1] <> PathDelim then Exit(wgPrefixInvalid);
  P := ExcludeTrailingPathDelimiter(ExpandFileName(Prefix));
  if (P = '') or (P = PathDelim) or (P = ExcludeTrailingPathDelimiter(GetUserDir)) then Exit(wgPrefixInvalid);
  if not EmptyDirectory(P) and not WindowsPrefixIsReady(P) then Exit(wgPrefixInvalid);
  ShareWindowsPrinterDriver(P);
  Command.Add('/usr/bin/env'); Command.Add('WINEPREFIX=' + P);
  Command.Add('WINEDEBUG=-all'); Command.Add('WINEDLLOVERRIDES=mscoree,mshtml=');
  Command.Add(Config.Runner);
  Result := wgOK;
end;
function WindowsGameCommand(const Config: TWindowsGameConfig; const ProgramFile,
  Parameters, DefaultPrefix: String; Command: TStrings; DebugPort: Integer; const DebugKey: String): TWindowsGameError;
var Prefix: String;
begin
  Prefix := Config.Prefix;
  if Prefix = '' then Prefix := DefaultPrefix;
  Result := WindowsRuntimeCommand(Config, Prefix, Command);
  if Result <> wgOK then Exit;
  if WindowsPEMachine(ProgramFile) = 0 then begin Command.Clear; Exit(wgInvalidPE) end;
  // Opt in only target programs, not setup/runtime administration commands.
  Command.Insert(Command.Count - 1, 'PENGUIN_MANAGED_RUN=1');
  // Compat/windows/debug-server.c waits there for LLDB.
  if DebugPort > 0 then
    Command.Insert(Command.Count - 1, 'PENGUIN_DEBUG_PORT=' + IntToStr(DebugPort) + IfThen(DebugKey <> '', ':' + DebugKey));
  // No shell: project arguments remain individual strings.
  Command.Add(ExpandFileName(ProgramFile)); CommandToList(Parameters, Command);
end;
end.
