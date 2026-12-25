{
    SPDX-License-Identifier: GPL-2.0-or-later
    Copyright (c) 2026 Juan Francisco Gonzalez - Penguin cpp

    This file is part of Penguin cpp, a port of Embarcadero Dev-C++.

    The look of the whole application: menus, toolbars, buttons and dialogs,
    light or dark like the editor's color scheme (PenguinPalette colors the
    IDE's own panels). Qt5 draws them like macOS does, so that Penguin is the
    same in both; with GTK2 they follow the desktop's theme.
}

unit PenguinTheme;

{$MODE DELPHI}

interface

// Applies the light or the dark palette to the application (Qt5 only)
procedure ApplyApplicationPalette(Dark: Boolean);

implementation

{$IFDEF LCLQt5}
uses
  SysUtils, Graphics, qt5, qtobjects, devPlatform, PenguinPalette;

var
  StyleSet: Boolean = False;

procedure SetRole(P: QPaletteH; Group: QPaletteColorGroup; Role: QPaletteColorRole; Color: TColor);
var
  C: TQColor;
begin
  ColorRefToTQColor(ColorToRGB(Color), C);
  QPalette_setColor(P, Group, Role, @C);
end;

procedure SetAll(P: QPaletteH; Role: QPaletteColorRole; Color: TColor);
begin
  SetRole(P, QPaletteActive, Role, Color);
  SetRole(P, QPaletteInactive, Role, Color);
  SetRole(P, QPaletteDisabled, Role, Color);
end;

const
  // The controls as macOS draws them: flat, gray and with round corners. $ are the
  // colors of the light or the dark appearance, and % the folder of the arrows and
  // marks. The background of lists and fields is not here: the IDE gives it to each
  STYLE_SHEET =
    'QPushButton, QComboBox { background: $face; color: $text; border: 1px solid $face; border-radius: 5px; padding: 1px 10px; }' +
    'QPushButton:hover, QComboBox:hover { background: $hover; border-color: $hover; }' +
    'QPushButton:pressed { background: $press; border-color: $press; }' +
    'QPushButton:focus { border: 1px solid $focus; }' +
    'QPushButton:disabled, QComboBox:disabled { color: $dim; background: $off; border-color: $off; }' +
    'QComboBox { padding: 1px 4px 1px 9px; }' +
    'QComboBox::drop-down { border: none; width: 20px; }' +
    'QComboBox::down-arrow { image: url(%both.png); width: 9px; height: 13px; }' +
    'QComboBox:editable { background: $field; border: 1px solid $line; }' +
    'QComboBox:editable:focus { border-color: $focus; }' +
    'QComboBox::down-arrow:editable { image: url(%down.png); width: 9px; height: 9px; }' +
    'QComboBox QAbstractItemView { background: $field; color: $text; border: 1px solid $line; selection-background-color: $select; selection-color: $text; }' +
    'QLineEdit, QAbstractSpinBox { border: 1px solid $line; border-radius: 5px; padding: 0px 4px; }' +
    'QLineEdit:focus, QAbstractSpinBox:focus { border-color: $focus; }' +
    'QAbstractSpinBox::up-button { subcontrol-origin: border; subcontrol-position: top right; width: 18px; border: none; }' +
    'QAbstractSpinBox::down-button { subcontrol-origin: border; subcontrol-position: bottom right; width: 18px; border: none; }' +
    'QAbstractSpinBox::up-arrow { image: url(%up.png); width: 9px; height: 9px; }' +
    'QAbstractSpinBox::down-arrow { image: url(%down.png); width: 9px; height: 9px; }' +
    'QCheckBox::indicator, QRadioButton::indicator { width: 14px; height: 14px; background: $press; border-radius: 4px; }' +
    'QRadioButton::indicator { border-radius: 7px; }' +
    'QCheckBox::indicator:checked { image: url(%check.png); }' +
    'QRadioButton::indicator:checked { image: url(%dot.png); }' +
    'QCheckBox::indicator:disabled, QRadioButton::indicator:disabled { background: $face; }' +
    'QCheckBox:disabled, QRadioButton:disabled { color: $dim; }' +
    'QTabWidget::pane { border: none; border-top: 1px solid $line; }' +
    'QTabBar::tab { background: transparent; color: $text; padding: 5px 11px; border: 1px solid transparent; border-top: 2px solid transparent; }' +
    'QTabBar::tab:selected { border: 1px solid $edge; border-top: 2px solid #E39A6F; border-bottom: none; background: $back; }' +
    'QTabBar::tab:hover:!selected { background: $off; }' +
    'QHeaderView { background: $back; }' +
    'QHeaderView::section { background: $back; color: $text; border: none; border-right: 1px solid $line; border-bottom: 1px solid $line; padding: 3px 6px; }' +
    'QScrollBar:vertical { background: transparent; width: 12px; margin: 0; }' +
    'QScrollBar:horizontal { background: transparent; height: 12px; margin: 0; }' +
    'QScrollBar::handle { background: $bar; border-radius: 4px; margin: 2px; }' +
    'QScrollBar::handle:vertical { min-height: 28px; }' +
    'QScrollBar::handle:horizontal { min-width: 28px; }' +
    'QScrollBar::add-line, QScrollBar::sub-line { width: 0; height: 0; border: none; }' +
    'QScrollBar::add-page, QScrollBar::sub-page { background: transparent; }' +
    'QMenu { background: $field; color: $text; border: 1px solid $edge; padding: 4px; }' +
    'QMenu::item:selected, QMenuBar::item:selected { background: $select; color: $text; border-radius: 4px; }' +
    'QMenu::item:disabled { color: $dim; }' +
    'QMenuBar { background: $back; color: $text; }' +
    'QMenuBar::item { background: transparent; padding: 4px 8px; }' +
    'QToolTip { background: $field; color: $text; border: 1px solid $edge; padding: 3px; }';

function StyleSheet(const Folder: String; Dark: Boolean): String;
const
  Names: array[0..11] of String = ('$back', '$field', '$face', '$hover', '$press', '$select', '$text', '$dim', '$off',
    '$line', '$edge', '$focus');
  Colors: array[Boolean, 0..11] of String = (
    ('#ffffff', '#ffffff', '#ececec', '#e2e2e2', '#d9d9d9', '#dcdcdc', '#1f1f1f', '#a8a8a8', '#f5f5f5',
     '#dedede', '#a5a5a5', '#8a8a8a'),
    ('#1e1e1e', '#2a2a2a', '#3a3a3a', '#464646', '#505050', '#4a4a4a', '#ececec', '#7d7d7d', '#2c2c2c',
     '#454545', '#6a6a6a', '#9a9a9a'));
  Tones: array[Boolean] of String = ('light', 'dark');
var
  I: Integer;
begin
  Result := StringReplace(STYLE_SHEET, '.png)', '-' + Tones[Dark] + '.png)', [rfReplaceAll]);
  Result := StringReplace(Result, 'url(%', 'url("' + Folder, [rfReplaceAll]);
  Result := StringReplace(Result, '.png)', '.png")', [rfReplaceAll]);
  Result := StringReplace(Result, '$bar', '#8c8c8c', [rfReplaceAll]);
  for I := Low(Names) to High(Names) do
    Result := StringReplace(Result, Names[I], Colors[Dark, I], [rfReplaceAll]);
end;

procedure ApplyApplicationPalette(Dark: Boolean);
var
  P: QPaletteH;
  StyleName: WideString;
  Style: QStyleH;
  Back, Field, Face, Text, Dim, Select: TColor;
  Folder: String;
begin
  // Fusion draws the same on every desktop; the desktop's own style may keep
  // some of its colors and shapes
  if not StyleSet then begin
    StyleName := 'Fusion';
    Style := QStyleFactory_create(@StyleName);
    if Assigned(Style) then
      QApplication_setStyle(Style);
    StyleSet := True;
  end;

  // The neutral colors of the style sheet, for what it does not draw. The panels
  // of the IDE have the ones of Penguin in both systems (PenguinPalette)
  if Dark then begin
    Back := RGBToColor($1E, $1E, $1E);
    Field := RGBToColor($2A, $2A, $2A);
    Face := RGBToColor($3A, $3A, $3A);
    Text := RGBToColor($EC, $EC, $EC);
    Dim := RGBToColor($7D, $7D, $7D);
    Select := RGBToColor($4A, $4A, $4A);
  end else begin
    Back := clWhite;
    Field := clWhite;
    Face := RGBToColor($EC, $EC, $EC);
    Text := RGBToColor($1F, $1F, $1F);
    Dim := RGBToColor($A8, $A8, $A8);
    Select := RGBToColor($DC, $DC, $DC);
  end;

  P := QPalette_Create();
  try
    SetAll(P, QPaletteWindow, Back);
    SetAll(P, QPaletteWindowText, Text);
    SetAll(P, QPaletteBase, Field);
    SetAll(P, QPaletteAlternateBase, Face);
    SetAll(P, QPaletteText, Text);
    SetAll(P, QPaletteButton, Back);
    SetAll(P, QPaletteButtonText, Text);
    SetAll(P, QPaletteBrightText, PenguinYellow);
    SetAll(P, QPaletteHighlight, Select);
    SetAll(P, QPaletteHighlightedText, Text);
    SetAll(P, QPaletteToolTipBase, Field);
    SetAll(P, QPaletteToolTipText, Text);
    SetAll(P, QPaletteLink, PenguinMidBlue);
    SetAll(P, QPaletteLinkVisited, PenguinMidBlue);
    // The 3D shades of frames: flat
    SetAll(P, QPaletteLight, Back);
    SetAll(P, QPaletteMidlight, Face);
    SetAll(P, QPaletteMid, Select);
    SetAll(P, QPaletteDark, Dim);
    SetAll(P, QPaletteShadow, Dim);
    SetRole(P, QPaletteDisabled, QPaletteWindowText, Dim);
    SetRole(P, QPaletteDisabled, QPaletteText, Dim);
    SetRole(P, QPaletteDisabled, QPaletteButtonText, Dim);

    // The LCL clears its cache of system colors (clWindow, clBtnFace...) on
    // this change, so forms and controls follow it
    QApplication_setPalette(P);
  finally
    QPalette_Destroy(P);
  end;
  // Without its marks nobody would see what is checked: then, those of Fusion
  Folder := GetDataDir(ExtractFilePath(ParamStr(0))) + 'Icons/controls/';
  if not FileExists(Folder + 'check-light.png') then
    Exit;
  StyleName := UTF8Decode(StyleSheet(Folder, Dark));
  QApplication_setStyleSheet(QApplicationH(QCoreApplication_instance()), @StyleName);
end;

{$ELSE}

uses
  MacSupport;

procedure ApplyApplicationPalette(Dark: Boolean);
begin
  // macOS: its own light or dark appearance; GTK2 and the others: the
  // desktop's theme (SetDarkAppearance does nothing there)
  SetDarkAppearance(Dark);
end;

{$ENDIF}

end.
