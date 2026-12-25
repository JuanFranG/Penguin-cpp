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

unit IconFrm;

interface

uses
  LCLIntf, LCLType, LMessages, SysUtils, Classes, Graphics, Forms, ImgList, ComCtrls, Buttons,
  StdCtrls, Controls, Dialogs, ExtDlgs, DataFrm;

type
  TIconForm = class(TForm)
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    ImageList: TImageList;
    dlgPic: TOpenPictureDialog;
    IconView: TListView;
    procedure btnOkClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure IconViewInfoTip(Sender: TObject; Item: TListItem;
      var InfoTip: string);
    procedure IconViewDblClick(Sender: TObject);
   private
    procedure LoadText;
    function AddItem(const FileName: String): TListItem;
    function GetSelected: String;
   public
    property Selected: String read GetSelected;
  end;

{ ** modify with browse ablity - include options to copy ico to directory}

// Any icon file, also one with PNG in its small images
procedure LoadIconFile(Icon: TIcon; const FileName: String);

implementation

uses DialogLayout,
  Version, MultiLangSupport, devCFG, Utils;

{$R *.lfm}

// The LCL only looks for a PNG in the 256 pixel image, whose size is written as
// 0, but icons made today have it in all of them; it takes the size from the PNG
procedure LoadIconFile(Icon: TIcon; const FileName: String);
const
  ENTRY = 16; // bytes for each image, after the 6 of the header
var
  Data: TMemoryStream;
  Bytes: PByte;
  I, Offset: Int64;
begin
  Data := TMemoryStream.Create;
  try
    Data.LoadFromFile(FileName);
    Bytes := Data.Memory;
    if Data.Size >= 6 then
      for I := 0 to LEtoN(PWord(Bytes + 4)^) - 1 do begin
        if 6 + (I + 1) * ENTRY > Data.Size then Break;
        Offset := LEtoN(PLongWord(Bytes + 6 + I * ENTRY + 12)^);
        if (Offset + 4 <= Data.Size) and (CompareByte(Bytes[Offset], #137'PNG', 4) = 0) then
          FillChar(Bytes[6 + I * ENTRY], 2, 0);
      end;
    Icon.LoadFromStream(Data);
  finally
    Data.Free;
  end;
end;

procedure TIconForm.LoadText;
begin
	// Set interface font
	Font.Name := devData.InterfaceFont;
	Font.Size := devData.InterfaceFontSize;

  Caption:=             Lang[ID_IF];
  btnOk.Caption:=       Lang[ID_IF_USEICO];
  btnCancel.Caption:=   Lang[ID_BTN_CANCEL];
	ScaleDialogForFont(Self);
end;

procedure TIconForm.btnOkClick(Sender: TObject);
begin
  if IconView.Selected = nil then
  begin
    ModalResult := mrNone;
    exit;
  end;
end;

procedure TIconForm.FormActivate(Sender: TObject);
begin
end;

// modifed to work with multiple directories.
procedure TIconForm.FormCreate(Sender: TObject);
var
	SRec: TSearchRec;
	SFile, IconDirectory: String;
begin
	LoadText;
	with IconView do try
		ImageList.Clear;
		Items.BeginUpdate;
		Items.Clear;

		IconDirectory := IncludeTrailingPathDelimiter(ExpandFileto(devDirs.Icons, devDirs.Exec));
    sFile := IconDirectory + '*.ico';
		if FindFirst(sFile, faAnyFile, SRec) = 0 then begin
			repeat
				// pase filename with full path
				if (SRec.Attr and faDirectory) = 0 then
          Self.AddItem(IconDirectory + SRec.Name);
			until FindNext(SRec) <> 0;
			FindClose(SRec);
		end;
	finally
		Items.EndUpdate;
	end;
end;

procedure TIconForm.FormDestroy(Sender: TObject);
begin
  ImageList.Clear;
end;

function TIconForm.GetSelected: String;
begin
  if assigned(IconView.Selected) then
   result:= IconView.Selected.SubItems[0]
  else
   result:= '';
end;

function TIconForm.AddItem(const FileName: String): TListItem;
var
  Icon: TIcon;
  ImageIndex: Integer;
begin
  Result := nil;
  Icon := TIcon.Create;
  try
    try
      LoadIconFile(Icon, FileName);
    except
      on E: EInvalidGraphic do Exit;
      on E: EFOpenError do Exit;
    end;
    ImageIndex := ImageList.AddIcon(Icon);
    Result := IconView.Items.Add;
    Result.Caption := ChangeFileExt(ExtractFileName(FileName), '');
    Result.SubItems.Add(FileName);
    Result.ImageIndex := ImageIndex;
  finally
    Icon.Free;
  end;
end;

procedure TIconForm.IconViewInfoTip(Sender: TObject; Item: TListItem;
  var InfoTip: String);
begin
  InfoTip:= Item.SubItems[0];
end;

procedure TIconForm.IconViewDblClick(Sender: TObject);
begin
  if Assigned(IconView.Selected) then
    ModalResult := mrOk;
end;

end.


