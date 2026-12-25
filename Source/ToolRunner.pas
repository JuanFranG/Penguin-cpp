{ SPDX-License-Identifier: GPL-2.0-or-later }
unit ToolRunner;
{$mode objfpc}{$H+}
interface
uses Classes, devPlatform;
function RunToolWithProgress(const Command, Directory, Title: String;
  out Output: String; out Outcome: TProcessResult; TimeoutMS: QWord = 30000;
  Arguments: TStrings = nil; EnglishMessages: Boolean = True; MaxOutput: Integer = 1024 * 1024): Boolean;
function RunPrintTool(const Exe: String; const Params: array of String;
  out Output: String; CLocale: Boolean): Integer;
implementation
uses SysUtils, Forms, Controls, StdCtrls, ExtCtrls, ComCtrls, devRun,
  MultiLangSupport;
type
  TToolDialog = class(TForm)
  private
    Worker: TDevRun;
    Timer: TTimer;
    Started, Timeout: QWord;
    TimedOut: Boolean;
    procedure BeginRun(Sender: TObject);
    procedure Poll(Sender: TObject);
    procedure Cancel(Sender: TObject);
    procedure Closing(Sender: TObject; var CanClose: Boolean);
    procedure CheckAbort(var Abort: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

constructor TToolDialog.Create(AOwner: TComponent);
var
  Message: TLabel;
  CancelButton: TButton;
  Progress: TProgressBar;
begin
  inherited CreateNew(AOwner);
  if Assigned(Application.MainForm) then Font.Assign(Application.MainForm.Font);
  AutoScroll := False;
  Position := poMainFormCenter;
  BorderStyle := bsDialog;
  ClientWidth := 420;
  ClientHeight := 220;
  Message := TLabel.Create(Self);
  Message.Parent := Self;
  Canvas.Font.Assign(Font);
  Message.SetBounds(16, 16, 388, Canvas.TextHeight('Ag') * 3 + 8);
  Message.AutoSize := False;
  Message.WordWrap := True;
  Message.Caption := Lang[80300];
  Progress := TProgressBar.Create(Self);
  Progress.Parent := Self;
  Progress.SetBounds(16, Message.Top + Message.Height + 12, 388, 16);
  Progress.Style := pbstMarquee;
  CancelButton := TButton.Create(Self);
  CancelButton.Name := 'CancelTool';
  CancelButton.Parent := Self;
  CancelButton.AutoSize := True;
  CancelButton.Caption := Lang[ID_BTN_CANCEL];
  CancelButton.SetBounds(280, Progress.Top + Progress.Height + 16, 124, 30);
  ClientHeight := CancelButton.Top + CancelButton.Height + 16;
  CancelButton.Cancel := True;
  CancelButton.OnClick := @Cancel;
  Timer := TTimer.Create(Self);
  Timer.Enabled := False;
  Timer.Interval := 25;
  Timer.OnTimer := @Poll;
  OnCloseQuery := @Closing;
end;

destructor TToolDialog.Destroy;
begin
  Timer.Enabled := False;
  if Assigned(Worker) then begin
    Worker.Terminate;
    Worker.WaitFor;
    Worker.Free;
  end;
  inherited Destroy;
end;

procedure TToolDialog.BeginRun(Sender: TObject);
begin
  Started := GetTickCount64;
  Worker.Start;
  Timer.Enabled := True;
end;

procedure TToolDialog.CheckAbort(var Abort: Boolean);
begin
  TimedOut := (Timeout > 0) and (GetTickCount64 - Started >= Timeout);
  Abort := Worker.Terminated or TimedOut;
end;

procedure TToolDialog.Poll(Sender: TObject);
begin
  if Worker.Finished then begin
    Timer.Enabled := False;
    ModalResult := mrOK;
  end;
end;

procedure TToolDialog.Cancel(Sender: TObject);
begin
  Worker.Terminate;
end;

procedure TToolDialog.Closing(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := Worker.Finished;
  if not CanClose then Worker.Terminate;
end;

function RunToolWithProgress(const Command, Directory, Title: String;
  out Output: String; out Outcome: TProcessResult; TimeoutMS: QWord;
  Arguments: TStrings; EnglishMessages: Boolean; MaxOutput: Integer): Boolean;
var
  Dialog: TToolDialog;
begin
  Dialog := TToolDialog.Create(Application);
  try
    Dialog.Caption := Title;
    Dialog.Timeout := TimeoutMS;
    Dialog.Worker := TDevRun.Create(True);
    Dialog.Worker.FreeOnTerminate := False;
    Dialog.Worker.PlainOutput := True;
    Dialog.Worker.UseUserLocale := not EnglishMessages;
    Dialog.Worker.MaxOutputBytes := MaxOutput;
    Dialog.Worker.Command := Command;
    Dialog.Worker.Directory := Directory;
    if Assigned(Arguments) then begin
      Dialog.Worker.CommandArgs := TStringList.Create;
      Dialog.Worker.CommandArgs.Assign(Arguments);
    end;
    Dialog.Worker.OnCheckAbort := @Dialog.CheckAbort;
    Dialog.BeginRun(nil);
    Dialog.ShowModal;
    Dialog.Worker.WaitFor;
    Outcome := Dialog.Worker.RunResult;
    Output := Dialog.Worker.Output;
    if Outcome.Cancelled then Output := '';
    if Dialog.TimedOut then Output := Lang[80301];
    if not Outcome.Started then Output := Outcome.ErrorText;
    Result := Outcome.Started and not Outcome.Cancelled and not Outcome.OutputTruncated and (Outcome.ExitCode = 0);
    if Outcome.OutputTruncated and not Outcome.Cancelled then Output := Lang[80303];
    if not Result and not Outcome.Cancelled and (Output = '') then
      Output := Format(Lang[80302], [Outcome.ExitCode]);
  finally
    Dialog.Free;
  end;
end;

function RunPrintTool(const Exe: String; const Params: array of String;
  out Output: String; CLocale: Boolean): Integer;
var
  Args: TStringList;
  Outcome: TProcessResult;
begin
  Args := TStringList.Create;
  try
    Args.Add(Exe);
    Args.AddStrings(Params);
    if RunToolWithProgress(Exe, '', Lang[ID_PRT], Output, Outcome, 10000, Args, CLocale) then
      Result := 0
    else if Outcome.Cancelled then Result := -3
    else if Outcome.ExitCode <> 0 then Result := Outcome.ExitCode
    else Result := -2;
  finally
    Args.Free;
  end;
end;
end.
