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

unit CompOptionsFrame;

interface

uses
  LCLIntf, LCLType, LMessages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, Grids,
  ValEdit, ComCtrls, ExtCtrls, CompOptionsList, Project, Utils, ProjectTypes, StdCtrls;

type
  TCompOptionsFrame = class(TFrame)
    tabs: TComboBox;
    vle: TCompOptionsList;
    procedure tabsChange(Sender: TObject);
    procedure vleSetEditText(Sender: TObject; ACol, ARow: Integer; const Value: string);
  public
    fCurrentIndex: integer;
    procedure FillOptions;
  end;

implementation

uses
  devCFG, MultiLangSupport;

{$R *.lfm}

{ TCompOptionsFrame }

procedure TCompOptionsFrame.FillOptions;
var
  I: integer;
  CompilerSet: TdevCompilerSet;
begin
  if (fCurrentIndex >= devCompilerSets.Count) or (fCurrentIndex < 0) then
    Exit;

  CompilerSet := devCompilerSets[fCurrentIndex];
  for I := 0 to CompilerSet.Options.Count - 1 do
    if tabs.Items.IndexOf(Lang[PCompilerOption(CompilerSet.Options[I])^.Section]) = -1 then
      tabs.Items.Add(Lang[PCompilerOption(CompilerSet.Options[I])^.Section]);

  if (tabs.ItemIndex < 0) and (tabs.Items.Count > 0) then tabs.ItemIndex := 0;
  tabsChange(nil);
end;

procedure TCompOptionsFrame.tabsChange(Sender: TObject);
var
  I, J, idx: integer;
  currenttab: String;
  option: TCompilerOption;
  CompilerSet: TdevCompilerSet;
begin
  if (fCurrentIndex >= devCompilerSets.Count) or (fCurrentIndex < 0) then
    Exit;

  vle.OnSetEditText := nil;

  CompilerSet := devCompilerSets[fCurrentIndex];
  vle.Strings.BeginUpdate;
  try
    vle.Strings.Clear;
    if tabs.ItemIndex < 0 then
      Exit;
    currenttab := tabs.Items[tabs.ItemIndex];

    for I := 0 to CompilerSet.Options.Count - 1 do begin
      option := PCompilerOption(CompilerSet.Options[I])^;
      if SameStr(Lang[option.Section], currenttab) then begin
        if Assigned(option.Choices) and (option.Value >= 0) and (option.Value < option.Choices.Count) then
          idx := vle.InsertRow(Lang[option.Name], option.Choices.Names[option.Value], True) // a,b,c,d
        else
          idx := vle.InsertRow(Lang[option.Name], BoolValYesNo[option.Value > 0], True); // No Yes
        vle.Strings.Objects[idx] := Pointer(PtrInt(I));
      end;
    end;
  finally
    vle.Strings.EndUpdate;
  end;

  // The LCL's ItemProps returns nil while Strings is updating (Delphi's did
  // not), so the drop-down lists are set up afterwards
  for idx := 0 to vle.Strings.Count - 1 do begin
    option := PCompilerOption(CompilerSet.Options[PtrInt(vle.Strings.Objects[idx])])^;
    with vle.ItemProps[idx] do begin
      EditStyle := esPickList;
      ReadOnly := true;
      if Assigned(option.Choices) then begin
        for J := 0 to option.Choices.Count - 1 do
          if (option.Setting <> STD_OPTION) or (J = option.Value) or (Pos('++', option.Choices.ValueFromIndex[J]) = 0) or
            AcceptsCppStandard(CompilerSet.CppCompilerPath, option.Choices.ValueFromIndex[J]) then
            PickList.Add(option.Choices.Names[J]);
      end else begin
        PickList.Add(BoolValYesNo[False]);
        PickList.Add(BoolValYesNo[True]);
      end;
    end;
  end;
  vle.ColWidths[0] := vle.ClientWidth - 90;
  vle.ColWidths[1] := 90;
  vle.OnSetEditText := vleSetEditText;
end;

procedure TCompOptionsFrame.vleSetEditText(Sender: TObject; ACol, ARow: Integer; const Value: string);
var
  option: PCompilerOption;
  I: integer;
  CompilerSet: TdevCompilerSet;
begin
  if (fCurrentIndex >= devCompilerSets.Count) or (fCurrentIndex < 0) then
    Exit;

  CompilerSet := devCompilerSets[fCurrentIndex];

  if (ARow < 0) or (ARow >= vle.Strings.Count) then
    Exit;
  option := PCompilerOption(CompilerSet.Options[PtrInt(vle.Strings.Objects[ARow])]);

  if SameStr(Value, 'Yes') then
    option^.Value := 1
  else if SameStr(Value, 'No') then
    option^.Value := 0
  else if Assigned(option^.Choices) then begin
    for i := 0 to option^.Choices.Count - 1 do
      if SameStr(Value, option^.Choices.Names[i]) then begin
        option^.Value := i;
        break;
      end;
  end;

  // update string too
  CompilerSet.SetOption(option, option^.Value);
end;

end.

