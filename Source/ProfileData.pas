{ SPDX-License-Identifier: GPL-2.0-or-later }
// Reads what Compat/common/profile/profile.h writes: the times of a program's functions
unit ProfileData;
{$mode objfpc}{$H+}
interface

type
  TProfileRow = record
    Name: String; // as the compiler writes it: c++filt gives the C++ one
    IsStatic: Boolean;
    Calls: Int64;
    Own, Total: Double; // seconds
  end;
  TProfileRows = array of TProfileRow;

// Symbols: what nm says of the program. The longest own time first. False when
// they are not of the same program
function ReadProfile(const Profile, Symbols: String; out Rows: TProfileRows): Boolean;

implementation

uses Classes, SysUtils, StrUtils;

const
  REFERENCE = 'penguin_profile_write'; // its address is in both

type
  TNode = record
    Item, Parent: Integer;
  end;

// The functions of the C++ library and the inner ones of graphics.h and conio.h
// are compiled into the program too. Their mangled names: _ZSt4sort...,
// _ZNSt6vector..., _ZNKSt3__1..., _ZN9__gnu_cxx..., _ZL16penguin_bgi_plot...
function IsLibrary(const Name: String): Boolean;
var
  P: Integer;
begin
  if not StartsStr('_Z', Name) then
    Exit(StartsStr('__', Name) or StartsStr('_GLOBAL__', Name) or StartsStr('penguin_', Name)); // or start-up code
  P := 3;
  if Copy(Name, P, 1) = 'L' then Inc(P); // static
  while (P <= Length(Name)) and (Name[P] in ['0'..'9']) do Inc(P);
  if Copy(Name, P, 8) = 'penguin_' then Exit(True);
  P := 3;
  if Copy(Name, P, 1) = 'Z' then Inc(P); // something inside a function
  if Copy(Name, P, 1) = 'N' then Inc(P);
  while (P <= Length(Name)) and (Name[P] in ['K', 'V', 'r', 'O', 'R']) do Inc(P);
  Result := ((Copy(Name, P, 1) = 'S') and (Copy(Name, P + 1, 1) <> '') and (Name[P + 1] in ['t', 'a', 'b', 's', 'i', 'o', 'd'])) or
    StartsStr('9__gnu_cxx', Copy(Name, P, MaxInt)) or
    ((Copy(Name, P, 2) = 'nw') or (Copy(Name, P, 2) = 'dl')); // operator new and delete of <new>
end;

function Hex(const S: String): QWord;
begin
  Result := StrToQWordDef('$' + S, 0);
end;

function ReadProfile(const Profile, Symbols: String; out Rows: TProfileRows): Boolean;
var
  Lines, Names, Found: TStringList;
  Parts: TStringArray;
  All: TProfileRows;
  Local: array of Integer; // the functions of a thread -> All
  Nodes: array of TNode;
  Clock: Double;
  Here, There: QWord;
  I, J, N: Integer;
  Name: String;
  Row: TProfileRow;

  // Address, type and name; '' in the lines that are not of a function
  function Symbol(const Line: String; out Address: QWord; out Kind: Char): String;
  var
    P: TStringArray;
  begin
    Result := '';
    P := Line.Split([' '], TStringSplitOptions.ExcludeEmpty);
    if (Length(P) <> 3) or not (P[1][1] in ['T', 't', 'W', 'w']) or (P[2][1] = '.') or StartsStr('ltmp', P[2]) then
      Exit;
    Address := Hex(P[0]);
    Kind := P[1][1];
    Result := P[2];
  end;

  procedure ReadNames;
  var
    K, At: Integer;
    Address: QWord;
    Kind: Char;
    Prefix: String;
  begin
    There := 0;
    Prefix := '';
    for K := 0 to Names.Count - 1 do begin
      Name := Symbol(Names[K], Address, Kind);
      if (Name = REFERENCE) or (Name = '_' + REFERENCE) then begin
        There := Address;
        if Name[1] = '_' then Prefix := '_'; // macOS adds it to all of them
      end;
    end;
    if There = 0 then Exit;
    for K := 0 to Names.Count - 1 do begin
      Name := Symbol(Names[K], Address, Kind);
      if Name = '' then Continue;
      At := Found.IndexOf(IntToHex(Address - There + Here, 16));
      if At < 0 then Continue;
      At := PtrInt(Found.Objects[At]);
      if (Prefix <> '') and StartsStr(Prefix, Name) then Delete(Name, 1, 1);
      if (All[At].Name = '') or (All[At].IsStatic and (Kind <> 't')) then begin
        All[At].Name := Name;
        All[At].IsStatic := Kind = 't';
      end;
    end;
  end;

begin
  Rows := nil;
  All := nil;
  Local := nil;
  Nodes := nil;
  Result := False;
  Lines := TStringList.Create;
  Names := TStringList.Create;
  Found := TStringList.Create;
  try
    Lines.Text := Profile;
    if (Lines.Count < 4) or (Lines[0] <> 'penguin-profile 1') or not StartsStr('clock ', Lines[1]) or
      not StartsStr('here ', Lines[2]) then Exit;
    Clock := StrToFloatDef(Copy(Lines[1], 7, MaxInt), 0, DefaultFormatSettings);
    Here := Hex(Copy(Lines[2], 6, MaxInt));
    if Clock <= 0 then Exit;

    // First the functions, to know their names
    Found.Sorted := True;
    for I := 3 to Lines.Count - 1 do
      if StartsStr('f ', Lines[I]) then begin
        Parts := Lines[I].Split([' ']);
        if (Length(Parts) = 4) and (Found.IndexOf(IntToHex(Hex(Parts[1]), 16)) < 0) then begin
          Found.AddObject(IntToHex(Hex(Parts[1]), 16), TObject(PtrInt(Length(All))));
          SetLength(All, Length(All) + 1);
          FillChar(Row, SizeOf(Row), 0);
          All[High(All)] := Row;
        end;
      end;
    Names.Text := Symbols;
    ReadNames;
    if There = 0 then Exit;

    for I := 3 to Lines.Count - 1 do begin
      Parts := Lines[I].Split([' ']);
      if Lines[I] = 'thread' then begin
        Local := nil;
        SetLength(Nodes, 1);
        Nodes[0].Item := -1;
        Nodes[0].Parent := -1;
      end else if (Length(Parts) = 4) and (Parts[0] = 'f') then begin
        N := PtrInt(Found.Objects[Found.IndexOf(IntToHex(Hex(Parts[1]), 16))]);
        SetLength(Local, Length(Local) + 1);
        Local[High(Local)] := N;
        Inc(All[N].Calls, StrToInt64Def(Parts[2], 0));
        All[N].Total := All[N].Total + StrToInt64Def(Parts[3], 0) / Clock;
      end else if (Length(Parts) = 4) and (Parts[0] = 'n') then begin
        N := StrToIntDef(Parts[1], -1);
        J := StrToIntDef(Parts[2], -1);
        if (N < 0) or (N > High(Local)) or (J < 0) or (J > High(Nodes)) then Exit; // damaged
        SetLength(Nodes, Length(Nodes) + 1);
        Nodes[High(Nodes)].Item := Local[N];
        Nodes[High(Nodes)].Parent := J;
        // The library works for the function that called it
        J := High(Nodes);
        while (J > 0) and ((All[Nodes[J].Item].Name = '') or IsLibrary(All[Nodes[J].Item].Name)) do
          J := Nodes[J].Parent;
        if J > 0 then
          All[Nodes[J].Item].Own := All[Nodes[J].Item].Own + StrToInt64Def(Parts[3], 0) / Clock;
      end;
    end;

    for I := 0 to High(All) do begin
      if (All[I].Name = '') or IsLibrary(All[I].Name) then Continue;
      Row := All[I];
      SetLength(Rows, Length(Rows) + 1);
      J := High(Rows);
      while (J > 0) and (Rows[J - 1].Own < Row.Own) do begin
        Rows[J] := Rows[J - 1];
        Dec(J);
      end;
      Rows[J] := Row;
    end;
    Result := True;
  finally
    Found.Free;
    Names.Free;
    Lines.Free;
  end;
end;

end.
