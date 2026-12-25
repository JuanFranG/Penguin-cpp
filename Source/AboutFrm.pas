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

unit AboutFrm;

interface

uses
  LCLIntf, SysUtils, Classes, Version, Graphics, Controls, Forms, Dialogs, StdCtrls, ExtCtrls;

type
  TAboutForm = class(TForm)
    lblVersion, lblCreatorTitle, lblCreator, lblDescription: TLabel;
    lblRepositoryURL, lblLicense, lblDocs: TLabel;
    grpLinks: TGroupBox;
    paBanner: TPanel;
    imgBanner: TImage;
    btnUpdateCheck, btnAuthors, btnOk: TButton;
    procedure URLLabelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure LayoutLinks(Sender: TObject);
    procedure FitLayout(Sender: TObject);
    procedure btnAuthorsClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnUpdateCheckClick(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
  end;

implementation

uses
  devCFG, Utils, MultiLangSupport, main, UpdateCheckFrm, PenguinPalette, Math;

{$R *.lfm}

procedure TAboutForm.URLLabelClick(Sender: TObject);
begin
  OpenURL(TLabel(Sender).Hint);
end;

procedure TAboutForm.FormCreate(Sender: TObject);
  procedure StyleLink(Link: TLabel);
  begin
    Link.Font.Color := PanelPaletteFor(ColorToRGB(Self.Color)).Link;
    Link.Font.Style := [fsUnderline];
    Link.ShowHint := True;
  end;
begin
  Font.Name := devData.InterfaceFont;
  Font.Size := devData.InterfaceFontSize;
  Caption := Lang[80026];
  lblVersion.Caption := 'Version ' + DEVCPP_VERSION;
  lblVersion.Hint := DEVCPP_RELEASE_URL;
  lblVersion.ShowHint := True;
  lblCreatorTitle.Caption := Lang[80019];
  lblCreator.Caption := DEVCPP_CREATOR;
  lblCreator.Font.Assign(Font);
  lblCreator.Font.Style := [fsBold];
  lblDescription.Caption := Lang[80020];
  grpLinks.Caption := Lang[80021];
  lblRepositoryURL.Hint := DEVCPP_REPOSITORY_URL;
  lblLicense.Hint := DEVCPP_REPOSITORY_URL + '/blob/v' + DEVCPP_VERSION + '/COPYING.txt';
  lblDocs.Caption := Lang[80023];
  lblDocs.Hint := OnlineManualURL;
  StyleLink(lblVersion); StyleLink(lblRepositoryURL);
  StyleLink(lblLicense); StyleLink(lblDocs);
  btnAuthors.Caption := Lang[80022];
  btnUpdateCheck.Caption := Lang[80000];
  btnOk.Caption := Lang[80008];
  if FileExists(devData.Splash) then imgBanner.Picture.LoadFromFile(devData.Splash);
end;

procedure TAboutForm.FitLayout(Sender: TObject);
var
  TopPos: Integer;
begin
  AutoScroll := False;
  DisableAlign;
  try
    btnUpdateCheck.Anchors := [akLeft, akTop];
    btnAuthors.Anchors := [akLeft, akTop];
    btnOk.Anchors := [akLeft, akTop];
    btnUpdateCheck.AutoSize := True;
    btnAuthors.AutoSize := True;
    btnOk.AutoSize := True;
    ClientWidth := Max(ClientWidth, Max(lblCreator.Width + 32,
      Max(lblDescription.Width + 32, btnUpdateCheck.Width + btnAuthors.Width + btnOk.Width + 48)));
    lblCreatorTitle.Top := lblVersion.Top + lblVersion.Height + 10;
    lblCreator.Top := lblCreatorTitle.Top + lblCreatorTitle.Height + 8;
    lblDescription.Top := lblCreator.Top + lblCreator.Height + 10;
    grpLinks.Top := lblDescription.Top + lblDescription.Height + 12;
    TopPos := grpLinks.Top + grpLinks.Height + 16;
    btnUpdateCheck.SetBounds(16, TopPos, btnUpdateCheck.Width, btnUpdateCheck.Height);
    // Anchored, not placed: the automatic widths arrive later
    btnAuthors.Top := TopPos;
    btnAuthors.AnchorToNeighbour(akLeft, 12, btnUpdateCheck);
    btnOk.Top := TopPos;
    btnOk.AnchorToNeighbour(akLeft, 12, btnAuthors);
    ClientHeight := TopPos + Max(btnUpdateCheck.Height, Max(btnAuthors.Height, btnOk.Height)) + 16;
  finally
    EnableAlign;
  end;
  LayoutLinks(Self);
end;

procedure TAboutForm.LayoutLinks(Sender: TObject);
var Y: Integer;
begin
  if not Assigned(lblDocs) or not Assigned(lblRepositoryURL) then Exit;
  grpLinks.HandleNeeded;
  Y := (grpLinks.ClientHeight - lblRepositoryURL.Height) div 2;
  if Y < 0 then Y := 0;
  lblRepositoryURL.Top := Y;
  lblLicense.Top := Y;
  // Apart, also with large letters
  lblLicense.Left := Max(lblLicense.Left, lblRepositoryURL.Left + lblRepositoryURL.Width + 16);
  lblDocs.Left := Max(lblDocs.Left, lblLicense.Left + lblLicense.Width + 16);
  lblDocs.Top := Y;
  Y := lblDocs.Left + lblDocs.Width + 16 - grpLinks.ClientWidth;
  if Y > 0 then begin
    ClientWidth := ClientWidth + Y;
    grpLinks.Width := ClientWidth - 2 * grpLinks.Left;
  end;
end;

procedure TAboutForm.btnAuthorsClick(Sender: TObject);
const
  HistoricalCredits =
    '- Post-5.12 development sponsored by Embarcadero'#13#10 +
    '- 4.9.9.2 to 5.12 development: Johan Mes'#13#10 +
    '- Development: Colin Laplace, Mike Berg, Hongli Lai, Yiannis Mandravellos'#13#10 +
    '- Contributors: Peter Schraut, Marek Januszewski, Anonymous'#13#10 +
    '- MinGW compiler system: Mumit Khan, J.J. van der Heijden, Colin Hendrix and GNU developers'#13#10 +
    '- Splash screen and association icons: Matthijs Crielaard'#13#10 +
    '- New Look theme: Gerard Caulfield'#13#10 +
    '- Gnome icons: Gnome designers'#13#10 +
    '- Blue theme: Thomas Thron';
begin
  MessageDlg('Penguin cpp' + LineEnding + DEVCPP_CREATOR + LineEnding + LineEnding +
    'AI-assisted development: Claude Opus 5.5 (Anthropic), Chat GPT 6.1 Sol (OpenAI).' +
    LineEnding + LineEnding + 'Dev-C++ contributors:' + LineEnding + HistoricalCredits,
    mtInformation, [mbOK], 0);
end;

procedure TAboutForm.btnOkClick(Sender: TObject);
begin
  Close;
end;

procedure TAboutForm.btnUpdateCheckClick(Sender: TObject);
begin
  if ShowUpdateCheck then begin
    ModalResult := mrOK;
    Application.QueueAsyncCall(MainForm.RequestUpdate, 0);
  end;
end;

procedure TAboutForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

end.
