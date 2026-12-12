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

unit devRun;

interface

uses
  Classes, LCLIntf, LCLType, Dialogs, Utils, devPlatform, SysUtils;

type
  TLineOutputEvent = procedure(Sender: TObject; const Line: String) of object;

  TDevRun = class(TThread)
  private
    fCurrentLine: String;
    fLineOutput: TLineOutputEvent;
    fCheckAbort: TCheckAbortFunc;
  protected
    procedure CallLineOutputEvent;
    procedure Execute; override;
    procedure LineOutput(const Line: String);
  public
    Command: String;
    Directory: String;
    Output: String;
    PlainOutput, UseUserLocale: Boolean;
    MaxOutputBytes: SizeInt;
    CommandArgs: TStringList;
    RunResult: TProcessResult;
    property Terminated;
    destructor Destroy; override;
    property OnLineOutput: TLineOutputEvent read FLineOutput write FLineOutput;
    property OnCheckAbort: TCheckAbortFunc read FCheckAbort write FCheckAbort;
  end;

implementation

procedure TDevRun.CallLineOutputEvent;
begin
  fLineOutput(Self, fCurrentLine);
end;

procedure TDevRun.LineOutput(const Line: String);
begin
  fCurrentLine := Line;
  if Assigned(fLineOutput) then
    Synchronize(CallLineOutputEvent);
end;

destructor TDevRun.Destroy;
begin CommandArgs.Free; inherited Destroy end;

procedure TDevRun.Execute;
begin
  // The compiler, make and the linker speak English: their messages are parsed
  try
    if Assigned(fLineOutput) then
      Output := devPlatform.RunAndGetOutput(Command, Directory, LineOutput, FCheckAbort, not PlainOutput, not UseUserLocale, @RunResult, CommandArgs, MaxOutputBytes)
    else
      Output := devPlatform.RunAndGetOutput(Command, Directory, nil, FCheckAbort, not PlainOutput, not UseUserLocale, @RunResult, CommandArgs, MaxOutputBytes);
  except
    on E: Exception do begin
      RunResult.ExitCode := -1; RunResult.ErrorText := E.Message;
      LineOutput(E.Message);
    end;
  end;
end;

end.

