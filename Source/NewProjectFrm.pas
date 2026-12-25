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

unit NewProjectFrm;

interface

uses
  LCLIntf, LCLType, LMessages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, StdCtrls,
  ExtCtrls, ImgList, Buttons, ComCtrls, Templates, Inifiles;

type
  TNewProjectForm = class(TForm)
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    rbC: TRadioButton;
    rbCpp: TRadioButton;
    cbDefault: TCheckBox;
    lblPrjName: TLabel;
    edProjectName: TEdit;
    CategoryLabel: TLabel;
    CategorySelector: TComboBox;
    ProjView: TListView;
    TemplateLabel: TLabel;
    btnHelp: TBitBtn;
    ImageList: TImageList;
    procedure ProjViewChange(Sender: TObject; Item: TListItem; Change: TItemChange);
    procedure FormCreate(Sender: TObject);
    procedure LoadText;
    procedure FormDestroy(Sender: TObject);
    procedure CategoryChange(Sender: TObject);
    procedure ProjViewDblClick(Sender: TObject);
    procedure btnHelpClick(Sender: TObject);
    procedure edProjectNameChange(Sender: TObject);
    procedure UpdateViewColorIcon;
  private
    procedure FitLayout(Sender: TObject);
    procedure AddTemplate(const FileName: String);
    procedure ReadTemplateDir;
  private
    fTemplates: TList;
  public
    function GetTemplate: TTemplate;
  end;

implementation

uses
  MultiLangSupport, Utils, DataFrm, FileCtrl, devCFG, Version, Project, ProjectTypes, IconFrm, Math;

{$R *.lfm}

procedure TNewProjectForm.FormCreate(Sender: TObject);
begin
  fTemplates := TList.Create;
  LoadText;
  TemplateLabel.Caption := '';
  ReadTemplateDir;
  OnShow := FitLayout;
end;

procedure TNewProjectForm.FitLayout(Sender: TObject);
const
  Margin = 12;
  Gap = 8;
var
  TextHeight, RowHeight, TopPos, ButtonWidth, ViewWidth, I: Integer;
begin
  // Measure after native controls exist so larger fonts and translations fit.
  AutoScroll := False;
  DisableAlign;
  try
    Canvas.Font.Assign(Font);
    TextHeight := Canvas.TextHeight('Ag');
    RowHeight := Max(28, TextHeight + 12);
    for I := 0 to ControlCount - 1 do
      Controls[I].Anchors := [akLeft, akTop];
    rbC.AutoSize := False;
    rbCpp.AutoSize := False;
    cbDefault.AutoSize := False;
    lblPrjName.AutoSize := False;
    TemplateLabel.WordWrap := True;
    ProjView.ParentFont := True;
    ProjView.Color := clWindow;
    rbC.Width := Canvas.TextWidth(StringReplace(rbC.Caption, '&', '', [rfReplaceAll])) + 36;
    rbCpp.Width := Canvas.TextWidth(StringReplace(rbCpp.Caption, '&', '', [rfReplaceAll])) + 36;
    cbDefault.Width := Canvas.TextWidth(StringReplace(cbDefault.Caption, '&', '', [rfReplaceAll])) + 36;
    ButtonWidth := Max(96, Max(Canvas.TextWidth(btnOk.Caption),
      Max(Canvas.TextWidth(btnCancel.Caption), Canvas.TextWidth(btnHelp.Caption))) + 32);
    ClientWidth := Max(ClientWidth, Max(rbC.Width + rbCpp.Width + Gap,
      Max(cbDefault.Width, ButtonWidth * 3 + Gap * 2)) + Margin * 2);
    ViewWidth := ClientWidth - Margin * 2;
    CategoryLabel.SetBounds(Margin, Margin, ViewWidth, TextHeight + 4);
    CategorySelector.SetBounds(Margin, CategoryLabel.Top + CategoryLabel.Height + Gap, ViewWidth, RowHeight);
    TopPos := CategorySelector.Top + CategorySelector.Height + Gap;
    ProjView.SetBounds(Margin, TopPos, ViewWidth, Max(135, TextHeight * 6));
    if ProjView.Columns.Count > 0 then ProjView.Columns[0].Width := ViewWidth - 24;
    TopPos := ProjView.Top + ProjView.Height + Gap;
    TemplateLabel.SetBounds(Margin, TopPos, ViewWidth, TextHeight * 2 + Gap);
    TopPos := TopPos + TemplateLabel.Height + Gap;
    rbC.SetBounds(Margin, TopPos, rbC.Width, RowHeight);
    rbCpp.SetBounds(Margin + rbC.Width + Gap, TopPos, rbCpp.Width, RowHeight);
    TopPos := TopPos + RowHeight + Gap;
    cbDefault.SetBounds(Margin, TopPos, cbDefault.Width, RowHeight);
    TopPos := TopPos + RowHeight + Gap;
    lblPrjName.SetBounds(Margin, TopPos, ViewWidth, TextHeight + 4);
    TopPos := TopPos + lblPrjName.Height + Gap;
    edProjectName.SetBounds(Margin, TopPos, ViewWidth, RowHeight);
    TopPos := TopPos + edProjectName.Height + Gap;
    btnHelp.SetBounds(ClientWidth - Margin - ButtonWidth, TopPos, ButtonWidth, RowHeight);
    btnCancel.SetBounds(btnHelp.Left - Gap - ButtonWidth, TopPos, ButtonWidth, RowHeight);
    btnOk.SetBounds(btnCancel.Left - Gap - ButtonWidth, TopPos, ButtonWidth, RowHeight);
    ClientHeight := TopPos + RowHeight + Margin;
  finally
    EnableAlign;
  end;
end;

procedure TNewProjectForm.FormDestroy(Sender: TObject);
var
  I: integer;
begin
  for I := 0 to fTemplates.Count - 1 do
    TTemplate(fTemplates[i]).Free;
  fTemplates.Free;
end;

procedure TNewProjectForm.AddTemplate(const FileName: String);
var
  Template: TTemplate;
  TypeImage: string;
begin
  if not FileExists(FileName) then
    Exit;
  if devdata.Style > 0 then
    TypeImage := 'svg'
  else
    TypeImage := 'Icon';

  Template := TTemplate.Create;
  Template.ReadTemplateFile(FileName, TypeImage);
  fTemplates.Add(Template);
end;

procedure TNewProjectForm.ReadTemplateDir;
var
  i: Integer;
  TemplateFileNames: TStringList;
begin
  TemplateFileNames := TStringList.Create;
  try
    FilesFromWildCard(devDirs.Templates, '*' + TEMPLATE_EXT, TemplateFileNames, FALSE, FALSE, TRUE);
    if DirectoryExists(devDirs.UserTemplates) then // the ones the user made
      FilesFromWildCard(devDirs.UserTemplates, '*' + TEMPLATE_EXT, TemplateFileNames, FALSE, FALSE, TRUE);
    if TemplateFileNames.Count > 0 then begin
      for i := 0 to TemplateFileNames.Count - 1 do
        AddTemplate(TemplateFileNames[i]);
      UpdateViewColorIcon;
    end;
  finally
    TemplateFileNames.Free;
  end;
end;

function TNewProjectForm.GetTemplate: TTemplate;
begin
  if Assigned(ProjView.Selected) then begin
    result := TTemplate(fTemplates[PtrInt(ProjView.Selected.Data)]);
    result.Options.useGPP := rbCpp.Checked;
    result.Name := edProjectName.Text;
  end else
    result := nil;
end;

procedure TNewProjectForm.ProjViewChange(Sender: TObject; Item: TListItem; Change: TItemChange);
var
  TemplateItem: TTemplate;
begin
  if Assigned(ProjView.Selected) then begin
    TemplateItem := TTemplate(fTemplates[PtrInt(ProjView.Selected.Data)]);
    if not Assigned(TemplateItem) then
      Exit;

    TemplateLabel.Caption := TemplateItem.Description;
    if TemplateItem.Options.useGPP then begin
      rbC.Enabled := False;
      rbCpp.Checked := True;
    end else
      rbC.Enabled := True;
  end else
    TemplateLabel.Caption := '';

  btnOk.Enabled := Assigned(ProjView.Selected) and (edProjectName.Text <> '');
end;

procedure TNewProjectForm.LoadText;
begin
  // Set interface font
  Font.Name := devData.InterfaceFont;
  Font.Size := devData.InterfaceFontSize;

  TemplateLabel.Font.Name := devData.InterfaceFont;
  TemplateLabel.Font.Size := devData.InterfaceFontSize;

  Caption := Lang[ID_NP];
  CategoryLabel.Caption := Lang[ID_NEWTPL_CATEGORY];
  lblPrjName.Caption := Lang[ID_NP_PRJNAME];
  rbC.Caption := Lang[ID_NP_DEFAULTC];
  rbCpp.Caption := Lang[ID_NP_DEFAULTCPP];
  cbDefault.Caption := Lang[ID_NP_MAKEDEFAULT];

  btnOk.Caption := Lang[ID_BTN_OK];
  btnCancel.Caption := Lang[ID_BTN_CANCEL];
  btnHelp.Caption := Lang[ID_BTN_HELP];
  btnHelp.Enabled := True;

  edProjectName.Text := format(Lang[ID_NEWPROJECT], [dmMain.GetNewFileNumber]);
end;

procedure TNewProjectForm.UpdateViewColorIcon;
  function HasPage(const value: String): boolean;
  var
    I: integer;
  begin
    for I := 0 to CategorySelector.Items.Count - 1 do
      if CompareText(CategorySelector.Items[I], Value) = 0 then begin
        Result := True;
        Exit;
      end;
    Result := False;
  end;
var
  I: integer;
  TemplateItem: TTemplate;
  ListItem: TListItem;
  IconItem: TIcon;
  IconFileName: String;
begin
{$IFDEF DARWIN}
  ProjView.LargeImages := nil;
{$ELSE}
  ProjView.LargeImages := ImageList;
{$ENDIF}
  // Keep each icon in a separate image list
  ImageList.Clear;
  ProjView.Items.BeginUpdate;
  try
    ProjView.Items.Clear;

    // Walk all items
    for I := 0 to pred(fTemplates.Count) do begin
      TemplateItem := TTemplate(fTemplates[I]);

      if TemplateItem.Category = '' then
        TemplateItem.Category := Lang[ID_NP_PRJSHEET];
      if not HasPage(TemplateItem.Category) then
        CategorySelector.Items.Append(TemplateItem.Category);
      if CategorySelector.ItemIndex < 0 then CategorySelector.ItemIndex := 0;

      // Only add if we're viewing this category
      if SameText(TemplateItem.Category, CategorySelector.Items[CategorySelector.ItemIndex]) then begin
        ListItem := ProjView.Items.Add;
        ListItem.Caption := TemplateItem.Name;
        ListItem.Data := Pointer(PtrInt(I));
        IconFileName := ValidateFile(TemplateItem.Icon, ExtractFilePath(TemplateItem.FileName), true);
        if IconFileName <> '' then begin
          // Add icon to central dump and tell ListItem to use it
          IconItem := TIcon.Create;
          try
            LoadIconFile(IconItem, IconFileName); // ValidateFile prepends path
            ListItem.ImageIndex := ImageList.AddIcon(IconItem);
            if ListItem.ImageIndex = -1 then
              ListItem.ImageIndex := 0;
          finally
            IconItem.Free;
          end;
        end else
          ListItem.ImageIndex := -1; // don't use an icon
      end;
    end;
  finally
    ProjView.Items.EndUpdate;
  end;
  if ProjView.Items.Count > 0 then ProjView.ItemIndex := 0;
  ProjViewChange(ProjView, ProjView.Selected, ctState);
end;

procedure TNewProjectForm.CategoryChange(Sender: TObject);
begin
  UpdateViewColorIcon;
end;

procedure TNewProjectForm.ProjViewDblClick(Sender: TObject);
begin
  if Assigned(ProjView.Selected) then
    ModalResult := mrOk;
end;

procedure TNewProjectForm.btnHelpClick(Sender: TObject);
begin
  OpenManual;
end;

procedure TNewProjectForm.edProjectNameChange(Sender: TObject);
begin
  btnOk.Enabled := Assigned(ProjView.Selected) and (edProjectName.Text <> '');
end;

end.

