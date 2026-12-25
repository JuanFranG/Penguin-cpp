program windowsgametest;
{$mode objfpc}{$H+}
uses Classes, SysUtils, Process, IniFiles, BaseUnix, WindowsGameCore, ProgramTarget;
var Config, CopyConfig: TWindowsGameConfig; Ini: TMemIniFile; Args: TStringList;
  Temp, PEFile, C, Cpp, Managed, Backup: String; F: TFileStream; B: array[0..127] of Byte;
procedure Check(Condition: Boolean; const Name: String);
begin
  if not Condition then begin WriteLn('FAIL: ', Name); Halt(1) end;
  WriteLn('OK: ', Name);
end;
procedure Needs(const Source: String; Expected: Boolean; const Name: String; Environment: Boolean = True);
begin
  with TStringList.Create do try Text := Source; SaveToFile(Temp + 'native.cpp') finally Free end;
  Check(FileNeedsWindows(Temp + 'native.cpp', nil, Environment) = Expected, Name);
end;
procedure Kind(const Source: String; Expected: TWindowsNeed; const ExpectedReason, Name: String);
var Reason: String;
begin
  with TStringList.Create do try Text := Source; SaveToFile(Temp + 'kind.cpp') finally Free end;
  Check((WindowsNeed(Temp + 'kind.cpp', nil, True, Reason) = Expected) and (Reason = ExpectedReason), Name);
end;
procedure Classic(const Source, Expected, Name: String);
var Reason: String; Found: TStringList;
begin
  Found := TStringList.Create;
  try
    with TStringList.Create do try Text := Source; SaveToFile(Temp + 'classic.cpp') finally Free end;
    WindowsNeed(Temp + 'classic.cpp', nil, True, Reason, Found);
    if Trim(ClassicOptions(Found)) <> Expected then WriteLn(ClassicOptions(Found));
    Check(Trim(ClassicOptions(Found)) = Expected, Name);
  finally Found.Free end;
end;
procedure ClassicTests;
begin
  Classic('int main(){char a[9];strrev(a);return _itoa (5,a,10)[0];}','-D_itoa=penguin_itoa -Dstrrev=penguin_strrev','missing functions are given');
  Classic('char *strrev(char *s);'#10'int main(){char a[9];strrev(a);strupr(a);}','-Dstrupr=penguin_strupr','not the ones it declares');
  Classic('#define itoa(a,b,c) sprintf(b,"%d",a)'#10'int main(){char b[9];itoa(1,b,10);}','','nor its macros');
  Classic('int main(){T t;t.itoa(1);p->strrev(2);U::strupr(3);/* itoa(1) */char*s="itoa(1)";int strlwr=1;__itoa(2);}','','members, comments, strings and other names are not calls');
  Classic('int main(){long n=1''000''000;char b[9];n?ltoa(n,b,10):b;auto r=u8R"(itoa("())";stricmp(b,b);}','-Dltoa=penguin_ltoa -Dstricmp=penguin_stricmp','separators in numbers and raw strings do not hide calls');
  Classic('#ifdef _WIN32'#10'int f(char*b){itoa(1,b,2);}'#10'#endif','','code for Windows does not count here');
end;
procedure TargetTests;
var Spool: String; Ini: TMemIniFile; Config: TWindowsGameConfig; T: TProgramTarget; I: Integer;
begin
  ClassicTests;
  Kind('#include <iostream>',wnNone,'','standard code needs nothing');
  Kind('#include <graphics.h>',wnGraphics,'graphics.h','graphics.h can be native');
  Kind('int main(){system("PAUSE");}',wnConsole,'system("pause")','pause can be native');
  Kind('#include <conio.h>'#10'#include <windows.h>',wnOnly,'windows.h','windows.h after conio.h decides');
  Kind('int main(){system("cls");}'#10'#include <winsock2.h>',wnOnly,'winsock2.h','a header after a command decides');
  Kind('int main(){system("mode con cols=80");}',wnOnly,'system("mode con cols=80")','console size is Windows only');
  Check(SuggestedTarget(wnNone,Temp)=ptHost,'standard code suggests this system');
  Check(SuggestedTarget(wnGraphics,Temp)=ptWindows,'graphics.h suggests Windows without the native library');
  Check(TargetLacks(ptHost,wnOnly,'windows.h',Temp) and TargetLacks(ptOther,wnGraphics,'graphics.h',Temp),'missing headers are reported');
  Check(not TargetLacks(ptWindows,wnOnly,'windows.h',Temp) and not TargetLacks(ptHost,wnConsole,'system("pause")',Temp),'Windows and shell commands are not');
  Kind('#include <conio.h>'#10'#include <graphics.h>',wnGraphics,'graphics.h','graphics.h asks for more than conio.h');
  ForceDirectories(Temp+'Compat/native/lib'); FileClose(FileCreate(Temp+'Compat/native/lib/libpenguin-native.a'));
  ForceDirectories(Temp+'Compat/native/include'); FileClose(FileCreate(Temp+'Compat/native/include/conio.h'));
  Check((SuggestedTarget(wnConsole,Temp)=ptHost) and (SuggestedTarget(wnGraphics,Temp)=ptWindows) and (SuggestedTarget(wnOnly,Temp)=ptWindows),'the native library changes only what it has');
  Check(FileNeedsWindows(Temp+'kind.cpp',nil,True,Temp),'graphics.h still goes to Windows');
  Kind('#include <conio.h>',wnConsole,'conio.h','conio.h alone');
  Check(not FileNeedsWindows(Temp+'kind.cpp',nil,True,Temp) and FileNeedsWindows(Temp+'kind.cpp'),'conio.h is native only where the library is');
  FileClose(FileCreate(Temp+'Compat/native/include/graphics.h'));
  Check(SuggestedTarget(wnGraphics,Temp)=ptWindows,'graphics.h needs its library too');
  FileClose(FileCreate(Temp+'Compat/native/lib/libpenguin-graphics.a'));
  Check(SuggestedTarget(wnGraphics,Temp)=ptHost,'graphics.h becomes native with its header and library');
  DeleteFile(Temp+'Compat/native/lib/libpenguin-graphics.a');
  DeleteFile(Temp+'Compat/native/include/graphics.h'); DeleteFile(Temp+'Compat/native/include/conio.h');
  DeleteFile(Temp+'Compat/native/lib/libpenguin-native.a');
  ShareWindowsPrinterDriver(Temp+'prefix'); Check(not DirectoryExists(Temp+'prefix'),'a prefix that does not exist is left alone');
  Spool := Temp+'prefix/drive_c/windows/system32/spool/'; ForceDirectories(Spool+'drivers/arm64/3');
  FileClose(FileCreate(Spool+'drivers/arm64/3/wineps.drv')); ShareWindowsPrinterDriver(Temp+'prefix');
  Check(FileExists(Spool+'drivers/x64/3/wineps.drv') and not FileExists(Spool+'drivers/x64/3/wineps.drv.part'),'x64 programs find the printer driver of Wine for ARM64');
  RunCommand('/bin/rm',['-r',Temp+'prefix'],Spool);
  Ini := TMemIniFile.Create(Temp + 'targets.ini');
  try
    DiscoverWindowsGameConfig(Temp, Config);
    Check(ConfigTarget(Config)=ptUndecided,'a new program has no target');
    for T := Low(T) to High(T) do begin
      SetConfigTarget(Config,T); WriteWindowsGameConfig(Ini,Config);
      DiscoverWindowsGameConfig(Temp,Config); ReadWindowsGameConfig(Ini,Config);
      Check(ConfigTarget(Config)=T,'project target persists: '+IntToStr(Ord(T)));
    end;
    Ini.WriteInteger('WindowsGame','Mode',Ord(cmAutomatic)); ReadWindowsGameConfig(Ini,Config);
    Check(FileTarget(Ini,Temp+'a.cpp')=ptUndecided,'an unknown file has no target');
    SetFileTarget(Ini,Temp+'a|b=c.cpp',ptOther); SetFileTarget(Ini,Temp+'a.cpp',ptWindows);
    Check((FileTarget(Ini,Temp+'a|b=c.cpp')=ptOther) and (FileTarget(Ini,Temp+'./a.cpp')=ptWindows),'each file keeps its target');
    Check((FileConfig(Ini,Temp+'a.cpp',Config).Mode=cmWindows) and (FileConfig(Ini,Temp+'z.cpp',Config).Mode=cmAutomatic),'only that file changes mode');
    SetFileTarget(Ini,Temp+'a.cpp',ptUndecided);
    Check((FileTarget(Ini,Temp+'a.cpp')=ptUndecided) and (FileTarget(Ini,Temp+'a|b=c.cpp')=ptOther),'forgetting a file keeps the others');
    for I := 1 to 520 do SetFileTarget(Ini,Temp+IntToStr(I)+'.cpp',ptHost);
    Check((FileTarget(Ini,Temp+'520.cpp')=ptHost) and (FileTarget(Ini,Temp+'1.cpp')=ptUndecided),'the list of files is bounded');
  finally Ini.Free end;
end;
begin
  Temp := GetTempDir(False) + 'penguin-game-test-' + IntToStr(GetProcessID) + '/';
  ForceDirectories(Temp);
  TargetTests;
  Ini := TMemIniFile.Create(Temp + 'test.ini'); Args := TStringList.Create;
  try
    DiscoverWindowsGameConfig(Temp, Config);
    Check(not RequiresIncludedWindowsEnvironment(Temp), 'native/source copy does not require a bundled environment');
    with TStringList.Create do try
      Text := 'Complete included Windows environment'; SaveToFile(Temp + 'PKG-CONTENT.txt');
      Check(RequiresIncludedWindowsEnvironment(Temp), 'complete package requires setup even if its manifest is missing');
      Check(not HasIncludedWindowsEnvironment(Temp), 'receipt alone cannot claim installed tools');
      Text := 'Native IDE only; Windows tools are not bundled'; SaveToFile(Temp + 'PKG-CONTENT.txt');
      Check(not RequiresIncludedWindowsEnvironment(Temp), 'explicit native-only package remains native');
      DeleteFile(Temp + 'PKG-CONTENT.txt');
    finally Free end;
    Check(Config.ConsoleProfile=wcUTF8,'new console defaults to UTF-8');
    Config.ConsoleProfile:=wcOEM437;
    Config.Mode := cmWindows; Config.Enabled := True; Config.UsesGPTK := False;
    Config.Toolchain := '/tool chain'; Config.Runner := '/runtime path/wine'; Config.Prefix := '/prefix path';
    WriteWindowsGameConfig(Ini, Config); Ini.UpdateFile;
    DiscoverWindowsGameConfig(Temp, CopyConfig); ReadWindowsGameConfig(Ini, CopyConfig);
    Check(CopyConfig.ConsoleProfile=wcOEM437,'console profile persists');
    Check(CopyConfig.Enabled and (CopyConfig.Toolchain = Config.Toolchain) and
      (CopyConfig.Runner = Config.Runner) and (CopyConfig.Prefix = Config.Prefix), 'configuration persists');
    Ini.WriteString('WindowsGame','Mode','0');
    ReadWindowsGameConfig(Ini, CopyConfig);
    Check(CopyConfig.Mode = cmAutomatic, 'automatic mode persists');
    Ini.DeleteKey('WindowsGame','Mode'); Ini.WriteBool('WindowsGame','Enabled',False);
    ReadWindowsGameConfig(Ini, CopyConfig);
    Check(CopyConfig.Mode = cmNative, 'legacy native setting is preserved');
    Ini.WriteBool('WindowsGame','Enabled',True); ReadWindowsGameConfig(Ini, CopyConfig);
    Check(CopyConfig.Mode = cmWindows, 'legacy Windows setting is preserved');
    with TStringList.Create do try
      Text := '// #include <windows.h>' + #10 +
        'const char *s = "#include <conio.h>";' + #10 +
        'const char *raw = R"end(' + #10 + '#include <windows.h>' + #10 + ')end";' + #10 +
        '#include <math.h>' + #10 + '#include <stdlib.h>';
      SaveToFile(Temp + 'native.cpp');
      Check(not FileNeedsWindows(Temp + 'native.cpp'), 'portable code, comments and strings remain native');
      Text := '#include <windows.h>'; SaveToFile(Temp + 'platform.h');
      Text := '#include "platform.h"'; SaveToFile(Temp + 'windows.cpp');
      Check(FileNeedsWindows(Temp + 'windows.cpp'), 'Windows dependency found through a local header');
      Text := '#include "cycle.h"'; SaveToFile(Temp + 'cycle.h');
      Check(not FileNeedsWindows(Temp + 'cycle.h'), 'cyclic includes terminate');
      Text := '#include <conio.h>'; SaveToFile(Temp + 'conio.c');
      Check(FileNeedsWindows(Temp + 'conio.c'), 'conio selects Windows');
      Text := '#include <conio2.h>'; SaveToFile(Temp + 'conio.c');
      Check(FileNeedsWindows(Temp + 'conio.c'), 'opt-in Borland conio2 selects Windows');
      Text := '#/**/include /* platform API */ <windows.h>'; SaveToFile(Temp + 'conio.c');
      Check(FileNeedsWindows(Temp + 'conio.c'), 'comments between include tokens still select Windows');
      Text := '#include <bits/stdc++.h>'; SaveToFile(Temp + 'native.cpp');
      Check(not FileNeedsWindows(Temp + 'native.cpp'), 'portable convenience header does not force Windows');
      Needs('#ifdef _WIN32'#10'#include <windows.h>'#10'#else'#10'#include <unistd.h>'#10'#endif', False, 'guarded windows.h is portable code');
      Needs('#if defined(_WIN32) || defined(_WIN64) // Windows'#10'#include <windows.h>'#10'#endif', False, 'guard with || is portable code');
      Needs('#ifndef _WIN32'#10'#include <unistd.h>'#10'#else'#10'#include <windows.h>'#10'#endif', False, 'inverted guard is portable code');
      Needs('#if !defined(_WIN32) && !defined _WIN64'#10'#else'#10'#include <windows.h>'#10'#endif', False, 'negated guard is portable code');
      Needs('#if !(defined(_WIN32))'#10'#include <conio.h>'#10'#endif', True, 'branch active on this host is still read');
      Needs('#if defined(__linux__)'#10'#elif defined(__APPLE__)'#10'#else'#10'#include <windows.h>'#10'#endif', False, 'host branch wins over the Windows fallback');
      Needs('#ifdef _WIN32'#10'#endif'#10'#include <windows.h>', True, 'include after a closed guard still selects Windows');
      Needs('#ifdef _WIN32'#10'#include <windows.h>'#10'#else'#10'#error "Windows only"'#10'#endif', True, 'explicit Windows-only error selects Windows');
      Needs('#if 0'#10'don''t'#10'#endif'#10'#include <conio.h>', True, 'apostrophe in a directive does not hide later lines');
      Needs('#ifdef USE_WINDOWS'#10'#include <windows.h>'#10'#endif', True, 'unknown conditions keep selecting Windows');
      Needs('#if _WIN32_WINNT >= 0x0600'#10'#include <windows.h>'#10'#endif', True, 'unsupported expressions stay unknown');
      Needs('#if 0'#10'#include <windows.h>'#10'#endif', False, 'disabled code is ignored');
      Needs('int main() { std::system ("PAUSE > nul"); }', True, 'system pause selects Windows');
      Needs('int main() { system("cls"); }', True, 'system cls selects Windows');
      Needs('int main() { system("cls"); }', False, 'without an environment, system cls stays native', False);
      Needs('int main() { system("cls || clear"); system("clear"); }', False, 'portable clear idiom stays native');
      Needs('#ifdef _WIN32'#10'void c() { system("cls"); }'#10'#endif'#10'// system("cls")', False, 'guarded or commented command stays native');
      Needs('void ecosystem(const char *); void f() { ecosystem("cls"); puts("system(\"cls\")"); }', False, 'only system calls count');
      DeleteFile(Temp + 'native.cpp'); DeleteFile(Temp + 'platform.h'); DeleteFile(Temp + 'windows.cpp');
      DeleteFile(Temp + 'cycle.h'); DeleteFile(Temp + 'conio.c');
    finally Free end;
    Check(ResolveWindowsCompilers(Config, C, Cpp) = wgToolchainMissing, 'missing toolchain rejected');
    Check(not HasArm64MachO(ParamStr(0) + '.missing'), 'missing host rejected');
    Check(WindowsPEMachine(ParamStr(0)) = 0, 'host binary cannot be a Windows executable');
    PEFile := Temp + 'program with spaces.exe';
    FillChar(B, SizeOf(B), 0); B[0] := $4D; B[1] := $5A; B[60] := 64;
    B[64] := $50; B[65] := $45; B[68] := $64; B[69] := $86;
    F := TFileStream.Create(PEFile, fmCreate); try F.WriteBuffer(B, SizeOf(B)) finally F.Free end;
    Check(WindowsPEMachine(PEFile) = $8664, 'Windows x64 header detected');
    Config.Runner := ParamStr(0); Config.Prefix := Temp + 'new prefix';
{$IFDEF DARWIN}
    Check(HasArm64MachO(Config.Runner), 'test host is ARM64');
{$ENDIF}
    Check(WindowsGameCommand(Config, PEFile, '"hello world" "$(touch injected)"', '', Args) = wgOK, 'runtime command assembled');
    Check((Args.Count = 9) and (Args[0] = '/usr/bin/env') and
      (Args[1] = 'WINEPREFIX=' + Config.Prefix) and (Args[4] = 'PENGUIN_MANAGED_RUN=1') and (Args[5] = ParamStr(0)) and
      (Args[6] = PEFile) and (Args[7] = 'hello world') and (Args[8] = '$(touch injected)'),
      'spaces and shell syntax remain literal arguments');
    Config.Prefix := GetUserDir;
    Check(WindowsGameCommand(Config, PEFile, '', '', Args) = wgPrefixInvalid, 'home is not a runtime prefix');
    Config.Prefix := '/';
    Check(WindowsGameCommand(Config, PEFile, '', '', Args) = wgPrefixInvalid, 'root is not a runtime prefix');
    Config.Prefix := 'relative';
    Check(WindowsGameCommand(Config, PEFile, '', '', Args) = wgPrefixInvalid, 'relative prefix rejected');
    Config.Prefix := Temp;
    Check(WindowsGameCommand(Config, PEFile, '', '', Args) = wgPrefixInvalid, 'nonempty foreign folder rejected');
    Managed:=PrepareManagedWindowsPrefix(Temp, Backup);
    Check((Backup='') and DirectoryExists(Managed),'managed prefix can be prepared from scratch');
    Check(not WindowsPrefixIsReady(Managed),'empty prefix is not ready');
    with TStringList.Create do try
      Text:='preserve user data'; SaveToFile(Managed+'/partial');
      Managed:=PrepareManagedWindowsPrefix(Temp, Backup);
      Check((Backup<>'') and FileExists(Backup+'/partial') and not FileExists(Managed+'/partial'),'partial managed prefix is preserved in a backup');
      DeleteFile(Backup+'/partial'); RemoveDir(Backup);
      Text:='valid'; SaveToFile(Managed+'/system.reg'); ForceDirectories(Managed+'/drive_c');
      PrepareManagedWindowsPrefix(Temp, Backup);
      Check((Backup='') and FileExists(Managed+'/system.reg'),'complete prefix is reused');
      Check(WindowsPrefixIsReady(Managed),'ready requires registry and drive directory');
      DeleteFile(Managed+'/system.reg'); RemoveDir(Managed+'/drive_c'); RemoveDir(Managed);
      fpSymlink(PChar(Temp),PChar(Managed));
      try
        try PrepareManagedWindowsPrefix(Temp, Backup); Check(False,'symlink must be rejected')
        except on E:EInOutError do Check(True,'managed prefix never follows a custom symlink') end;
      finally DeleteFile(Managed) end;
      RemoveDir(ExtractFileDir(Managed)); RemoveDir(ExtractFileDir(ExtractFileDir(Managed)));
    finally Free end;
    Config.Runner := Temp + 'missing';
    Check(WindowsGameCommand(Config, PEFile, '', '', Args) = wgRunnerMissing, 'missing runtime rejected');
  finally
    Args.Free; Ini.Free; DeleteFile(PEFile); DeleteFile(Temp + 'test.ini'); RemoveDir(Temp);
  end;
end.
