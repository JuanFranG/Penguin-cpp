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

unit CompOptionsList;

interface

uses
  Classes, ValEdit;

type
  // Compiler option grid. The Delphi version drew its own drop-down buttons
  // for rows with a pick list; Lazarus' TValueListEditor shows a combo box
  // editor for those rows by itself.
  TCompOptionsList = class(TValueListEditor)
  protected
    procedure SetEditText(ACol, ARow: Longint; const Value: String); override;
  end;

procedure Register;

implementation

procedure TCompOptionsList.SetEditText(ACol, ARow: Longint; const Value: String);
begin
  // LCL can finish the old cell editor after a category replaced its rows.
  if (ARow < FixedRows) or (ARow - FixedRows >= Strings.Count) then Exit;
  inherited SetEditText(ACol, ARow, Value);
end;

procedure Register;
begin
  RegisterComponents('Dev-C++', [TCompOptionsList]);
end;

end.
