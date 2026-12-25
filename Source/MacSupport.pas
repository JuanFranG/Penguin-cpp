{
    SPDX-License-Identifier: GPL-2.0-or-later
    Copyright (c) 2026 Juan Francisco Gonzalez - Penguin cpp

    This file is part of Penguin cpp, a port of Embarcadero Dev-C++.

    What macOS does differently, in one place; on other systems these do
    nothing (or what they did before):
      - font pickers are the system's own pop-up menus (Cocoa draws the
        owner-drawn ones badly);
      - light or dark windows, menus and dialogs follow the editor's color
        scheme (NSAppearance; Qt's palette is Linux only);
      - shortcuts use the Command key where Linux uses Ctrl, except those
        macOS keeps for itself (Command-Space: Spotlight, Command-Tab: switch
        apps, Command-H: hide, Command-M: minimize, Command-Q: quit);
      - the editor gets the Mac's cursor keys (Command and Option with the
        arrows and backspace): a Mac keyboard has no Home or End;
      - a pinch on the trackpad reaches the IDE.
}
unit MacSupport;

{$MODE OBJFPC}{$H+}

interface

uses
  Classes, SysUtils, Controls, LCLType, LCLProc, Menus, ActnList, StdCtrls, ExtCtrls, Forms, SynEditKeyCmds;

// Restore the clipping expected by Lazarus Cocoa views when linked with modern SDKs.
procedure InstallMacViewCompatibility;

// Enlarge legacy fixed-coordinate dialogs without enlarging their text.
// Native Cocoa controls need more room than the original Delphi metrics.
procedure FitMacCheckBoxes(Parent: TWinControl);
procedure ExpandMacDialog(Form: TCustomForm; WidthPercent, HeightPercent: Integer);

// On macOS, owner-drawn font pickers become plain native dropdowns.
procedure UseNativeComboBox(Combo: TComboBox);

// The LCL never gives a list view its font on macOS: this does, with rows of the
// height it needs. 0 returns to the normal one. Nothing to do in other systems
procedure SetListLetters(List: TWinControl; Size: Integer);

// Light or dark windows, menus and dialogs (macOS)
procedure SetDarkAppearance(Dark: Boolean);

// The modifier of the usual shortcuts: Command on macOS, Ctrl elsewhere
function CommandShift: TShiftState;

// On macOS, the Ctrl shortcuts of Owner's actions and menu items become
// Command shortcuts (see above for the ones that stay)
procedure UseCommandKey(Owner: TComponent);

// A shortcut as the system writes it: Command-O as the Mac's symbols on macOS
// (the LCL writes "Meta+O"), as ShortCutToText elsewhere
function KeyText(Value: TShortCut): String;

// The key held to zoom the editors with the wheel: Command on macOS
function ZoomKeyText: String;
function IsZoomShift(Shift: TShiftState): Boolean;

// Adds another shortcut to an action, by its value: the list's Add takes the
// shortcut's text, and on macOS that text (with symbols such as the Option
// sign) does not read back
procedure AddSecondaryShortCut(Action: TCustomAction; Key: Word; Shift: TShiftState);

// On macOS, adds the Mac's cursor and deletion keys to an editor's keys
procedure AddMacKeystrokes(Keys: TSynEditKeyStrokes);

type
  // Magnification: how much the fingers opened (closed, below 0) since the
  // last call
  TPinchEvent = procedure(Magnification: Double) of object;

// On macOS, Handler hears the trackpad's pinches over Form (the LCL has no
// gestures); elsewhere nothing
procedure SetPinchHandler(Form: TCustomForm; Handler: TPinchEvent);

implementation

{$IFDEF DARWIN}
uses
  CocoaWSScrollers;
{$ENDIF}


procedure FitMacCheckBoxes(Parent: TWinControl);
{$IFDEF DARWIN}
var I,J,RightEdge:Integer; C,Other:TControl;
begin
  // Radio groups own their item layout; changing it before the first show stacks the items.
  if Parent is TRadioGroup then Exit;
  for I:=0 to Parent.ControlCount-1 do begin
    C:=Parent.Controls[I];
    if not C.Visible then Continue;
    if C is TCustomCheckBox then begin
      RightEdge:=Parent.ClientWidth-12;
      for J:=0 to Parent.ControlCount-1 do begin
        Other:=Parent.Controls[J];
        if (Other<>C) and Other.Visible and (Other.Left>C.Left) and
          (Other.Top<C.Top+C.Height) and (C.Top<Other.Top+Other.Height) then
          if Other.Left-12 < RightEdge then RightEdge:=Other.Left-12;
      end;
      C.AutoSize:=False;
      if C is TRadioButton then C.BorderSpacing.CellAlignHorizontal:=ccaFill;
      if RightEdge>C.Left then C.Width:=RightEdge-C.Left;
    end;
    if C is TWinControl then FitMacCheckBoxes(TWinControl(C));
  end;
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure ExpandMacDialog(Form: TCustomForm; WidthPercent, HeightPercent: Integer);
{$IFDEF DARWIN}
type
  TControlBounds = record
    Control: TControl;
    Bounds: TRect;
  end;
var
  Items: array of TControlBounds;
  I, W, H: Integer;
  procedure Collect(Parent: TWinControl);
  var
    J, N: Integer;
  begin
    Parent.DisableAlign;
    for J := 0 to Parent.ControlCount - 1 do begin
      N := Length(Items);
      SetLength(Items, N + 1);
      Items[N].Control := Parent.Controls[J];
      Items[N].Bounds := Parent.Controls[J].BoundsRect;
      if Parent.Controls[J] is TWinControl then
        Collect(TWinControl(Parent.Controls[J]));
    end;
  end;
begin
  W := Form.ClientWidth;
  H := Form.ClientHeight;
  Collect(Form);
  try
    Form.ClientWidth := W * WidthPercent div 100;
    Form.ClientHeight := H * HeightPercent div 100;
    for I := 0 to High(Items) do
      with Items[I] do
        Control.SetBounds(Bounds.Left * WidthPercent div 100,
          Bounds.Top * HeightPercent div 100,
          (Bounds.Right - Bounds.Left) * WidthPercent div 100,
          (Bounds.Bottom - Bounds.Top) * HeightPercent div 100);
  finally
    for I := High(Items) downto 0 do
      if Items[I].Control is TWinControl then
        TWinControl(Items[I].Control).EnableAlign;
    Form.EnableAlign;
  end;
  FitMacCheckBoxes(Form);
end;
{$ELSE}
begin
end;
{$ENDIF}

function KeyText(Value: TShortCut): String;
{$IFDEF DARWIN}
var
  Key: Word;
begin
  // ⌃ ⌥ ⇧ ⌘ in the Mac's order, then the key
  Key := Value and $FF;
  Result := '';
  if (Value and scCtrl) <> 0 then
    Result := Result + #$E2#$8C#$83;
  if (Value and scAlt) <> 0 then
    Result := Result + #$E2#$8C#$A5;
  if (Value and scShift) <> 0 then
    Result := Result + #$E2#$87#$A7;
  if (Value and scMeta) <> 0 then
    Result := Result + #$E2#$8C#$98;
  Result := Result + ShortCutToText(Key);
end;
{$ELSE}
begin
  Result := ShortCutToText(Value);
end;
{$ENDIF}

function ZoomKeyText: String;
begin
{$IFDEF DARWIN}
  Result := #$E2#$8C#$98; // Command
{$ELSE}
  Result := 'Ctrl';
{$ENDIF}
end;

function IsZoomShift(Shift: TShiftState): Boolean;
begin
{$IFDEF DARWIN}
  Result := Shift * [ssCtrl, ssMeta, ssAlt, ssShift] = [ssMeta];
{$ELSE}
  Result := Shift * [ssCtrl, ssAlt, ssShift] = [ssCtrl];
{$ENDIF}
end;

procedure AddSecondaryShortCut(Action: TCustomAction; Key: Word; Shift: TShiftState);
var
  Value: TShortCut;
begin
  Value := KeyToShortCut(Key, Shift);
  Action.SecondaryShortCuts.AddObject(ShortCutToText(Value), TObject(PtrUInt(Value)));
end;

{$IFDEF DARWIN}

// A few C functions of macOS, declared here: FPC's Cocoa headers (CocoaAll)
// stop it with an internal error when it writes debug information for their
// Objective-C classes (dbgdwarf, 200609171), and the IDE is built with it.
const
  kCFStringEncodingUTF8 = $08000100;

function CFStringCreateWithCString(Alloc: Pointer; CStr: PAnsiChar; Encoding: LongWord): Pointer; cdecl;
  external name 'CFStringCreateWithCString';
procedure CFRelease(CF: Pointer); cdecl; external name 'CFRelease';
function objc_getClass(Name: PAnsiChar): Pointer; cdecl; external name 'objc_getClass';
function sel_registerName(Name: PAnsiChar): Pointer; cdecl; external name 'sel_registerName';
procedure objc_msgSend; cdecl; external name 'objc_msgSend';
function object_getClass(Obj: Pointer): Pointer; cdecl; external name 'object_getClass';
function class_addMethod(Cls, Sel, Imp: Pointer; Types: PAnsiChar): Boolean; cdecl; external name 'class_addMethod';
function class_getMethodImplementation(Cls, Sel: Pointer): Pointer; cdecl; external name 'class_getMethodImplementation';
function class_replaceMethod(Cls, Sel, Imp: Pointer; Types: PAnsiChar): Pointer; cdecl; external name 'class_replaceMethod';

{$LINKFRAMEWORK CoreFoundation}

type
  // objc_msgSend must be called with the exact types of each message (arm64)
  TMsgSend0 = function(Obj, Sel: Pointer): Pointer; cdecl;
  TMsgSend1 = function(Obj, Sel, Arg: Pointer): Pointer; cdecl;
  TMsgSendBool1 = function(Obj, Sel, Arg: Pointer): Boolean; cdecl;
  TMsgSendVoid0 = procedure(Obj, Sel: Pointer); cdecl;
  TMsgSendSetBool = procedure(Obj, Sel: Pointer; Value: Boolean); cdecl;
  TMsgSendDouble0 = function(Obj, Sel: Pointer): Double; cdecl;

var
  OriginalViewDidMove: Pointer = nil;
  ViewCompatibilityInstalled: Boolean = False;
  PinchForm: TCustomForm = nil;
  PinchHandler: TPinchEvent = nil;

// LCL 3.8 paints custom controls assuming that AppKit clips to their bounds.
// Since SDK 14 the default is false; a panel/editor can paint over sibling
// toolbars and native controls. Apply the public property to LCL's own views
// as they join a window, including editors/dialogs created later. Native
// AppKit controls retain their own clipping/shadow behavior.
procedure LCLViewDidMoveToWindow(Obj, Cmd: Pointer); cdecl;
begin
  if Assigned(OriginalViewDidMove) then TMsgSendVoid0(OriginalViewDidMove)(Obj,Cmd);
  TMsgSendSetBool(@objc_msgSend)(Obj,sel_registerName('setClipsToBounds:'),True);
end;
// The LCL enlarges each push button by the margins it had in Mac OS X 10.6.
// macOS 26 draws the button over its whole frame: neighbours touched each
// other, and the automatic size was 12 points too low.
function ButtonFrameMargins(Obj, Cmd: Pointer): TRect; cdecl;
begin
  Result := Rect(0, 0, 0, 0);
end;

function ListFrameMargins(Obj, Cmd: Pointer): TRect; cdecl;
begin
  Result := Rect(0, 2, 0, -4); // up and down as before: their height does not change
end;

// When a scroll bar changes, the LCL leaves for later AdjustSize of its form. If
// the form was destroyed before, it used the freed memory: closing a window that
// had just changed could end the IDE. The object that waits has nothing else.
type
  TPendingSize = class
    procedure FormRemoved(Sender: TObject; Form: TCustomForm);
  end;

procedure TPendingSize.FormRemoved(Sender: TObject; Form: TCustomForm);
begin
  Application.RemoveAsyncCalls(ASyncLCLControlAdjustSizer);
  FreeAndNil(ASyncLCLControlAdjustSizer);
  ASyncLCLControlAdjustSizer := TASyncLCLControlAdjustSizer.Create;
end;

procedure InstallMacViewCompatibility;
var ViewClass, Selector: Pointer;
begin
  if ViewCompatibilityInstalled then Exit;
  Screen.AddHandlerRemoveForm(@TPendingSize(nil).FormRemoved); // it uses no Self
  ViewClass := objc_getClass('TCocoaButton');
  if Assigned(ViewClass) then
    class_replaceMethod(ViewClass, sel_registerName('lclGetFrameToLayoutDelta'), @ButtonFrameMargins, '{TRect=iiii}@:');
  // Its drop-down lists too: they were 3 points wider on each side than the fields
  ViewClass := objc_getClass('TCocoaReadOnlyComboBox');
  if Assigned(ViewClass) then
    class_replaceMethod(ViewClass, sel_registerName('lclGetFrameToLayoutDelta'), @ListFrameMargins, '{TRect=iiii}@:');
  ViewClass := objc_getClass('TCocoaComboBox');
  if Assigned(ViewClass) then
    class_replaceMethod(ViewClass, sel_registerName('lclGetFrameToLayoutDelta'), @ListFrameMargins, '{TRect=iiii}@:');
  ViewClass := objc_getClass('TCocoaCustomControl');
  if not Assigned(ViewClass) then Exit;
  Selector := sel_registerName('viewDidMoveToWindow');
  OriginalViewDidMove := class_getMethodImplementation(ViewClass,Selector);
  ViewCompatibilityInstalled := class_addMethod(ViewClass,Selector,@LCLViewDidMoveToWindow,'v@:');
end;

// [NSWindow magnifyWithEvent:], added to the class of the LCL's windows: a
// pinch goes to the view under the fingers, and up from view to view to the
// window when none of them takes it (the LCL's views do not). Only the
// form's own window answers; nothing may raise back into Cocoa. The form is
// the application's main one: once it is gone (MainForm nil), so is it.
procedure WindowMagnify(Obj, Cmd, Event: Pointer); cdecl;
begin
  try
    if Assigned(PinchForm) and (PinchForm = Application.MainForm) and Assigned(PinchHandler) and
      PinchForm.HandleAllocated and
      (TMsgSend0(@objc_msgSend)(Event, sel_registerName('window')) =
       TMsgSend0(@objc_msgSend)(Pointer(PinchForm.Handle), sel_registerName('window'))) then
      PinchHandler(TMsgSendDouble0(@objc_msgSend)(Event, sel_registerName('magnification')));
  except
  end;
end;

procedure SetPinchHandler(Form: TCustomForm; Handler: TPinchEvent);
var
  Window: Pointer;
begin
  // The form's handle is its window's content view
  Window := TMsgSend0(@objc_msgSend)(Pointer(Form.Handle), sel_registerName('window'));
  if not Assigned(Window) then
    Exit;
  PinchForm := Form;
  PinchHandler := Handler;
  class_addMethod(object_getClass(Window), sel_registerName('magnifyWithEvent:'), @WindowMagnify, 'v@:@');
end;

var
  BigLists: array of record View: Pointer; Size: Integer; Row, Letters: Double end; // Size 0: normal again
  OriginalRowHeight, OriginalRowCell: Pointer;

function BigListIndex(View: Pointer): Integer;
begin
  for Result := 0 to High(BigLists) do
    if BigLists[Result].View = View then
      Exit;
  Result := -1;
end;

function ListRowHeight(Obj, Cmd, Table: Pointer; Row: PtrInt): Double; cdecl;
type
  TOriginal = function(Obj, Cmd, Table: Pointer; Row: PtrInt): Double; cdecl;
var
  I: Integer;
begin
  I := BigListIndex(Obj);
  if (I >= 0) and (BigLists[I].Size > 0) then
    Result := BigLists[I].Size * 3 / 2
  else
    Result := TOriginal(OriginalRowHeight)(Obj, Cmd, Table, Row);
end;

function ListRowCell(Obj, Cmd, Table, Column: Pointer; Row: PtrInt): Pointer; cdecl;
type
  TOriginal = function(Obj, Cmd, Table, Column: Pointer; Row: PtrInt): Pointer; cdecl;
  TFontOfSize = function(Obj, Sel: Pointer; Size: Double): Pointer; cdecl;
var
  I: Integer;
  Size: Double;
  Cell: Pointer;
begin
  Result := TOriginal(OriginalRowCell)(Obj, Cmd, Table, Column, Row);
  I := BigListIndex(Obj);
  Cell := Result;
  if not Assigned(Cell) and Assigned(Column) then
    Cell := TMsgSend0(@objc_msgSend)(Column, sel_registerName('dataCell')); // the one it will use
  if (I < 0) or not Assigned(Cell) then
    Exit;
  if BigLists[I].Letters = 0 then
    BigLists[I].Letters := TMsgSendDouble0(@objc_msgSend)(TMsgSend0(@objc_msgSend)(Cell, sel_registerName('font')),
      sel_registerName('pointSize'));
  Size := BigLists[I].Size;
  if Size = 0 then
    Size := BigLists[I].Letters;
  TMsgSend1(@objc_msgSend)(Cell, sel_registerName('setFont:'),
    TFontOfSize(@objc_msgSend)(objc_getClass('NSFont'), sel_registerName('systemFontOfSize:'), Size));
end;

procedure SetListLetters(List: TWinControl; Size: Integer);
type
  TSetDouble = procedure(Obj, Sel: Pointer; Value: Double); cdecl;
var
  View, ViewClass, Selector: Pointer;
  I: Integer;
  Row: Double;
begin
  List.HandleNeeded;
  View := TMsgSend0(@objc_msgSend)(Pointer(List.Handle), sel_registerName('lclContentView'));
  ViewClass := objc_getClass('TCellCocoaTableListView');
  if not Assigned(View) or not Assigned(ViewClass) or (object_getClass(View) <> ViewClass) then
    Exit;
  if not Assigned(OriginalRowCell) then begin
    Selector := sel_registerName('tableView:heightOfRow:');
    OriginalRowHeight := class_getMethodImplementation(ViewClass, Selector);
    class_replaceMethod(ViewClass, Selector, @ListRowHeight, 'd@:@q');
    Selector := sel_registerName('tableView:dataCellForTableColumn:row:');
    OriginalRowCell := class_getMethodImplementation(ViewClass, Selector);
    class_replaceMethod(ViewClass, Selector, @ListRowCell, '@@:@@q');
  end;
  I := BigListIndex(View);
  if I < 0 then begin
    I := Length(BigLists);
    SetLength(BigLists, I + 1);
    BigLists[I].View := View;
    BigLists[I].Letters := 0;
    BigLists[I].Row := TMsgSendDouble0(@objc_msgSend)(View, sel_registerName('rowHeight'));
  end;
  BigLists[I].Size := Size;
  Row := BigLists[I].Row;
  if Size > 0 then
    Row := Size * 3 / 2;
  TSetDouble(@objc_msgSend)(View, sel_registerName('setRowHeight:'), Row);
  TMsgSendVoid0(@objc_msgSend)(View, sel_registerName('reloadData'));
end;

procedure UseNativeComboBox(Combo: TComboBox);
begin
  Combo.OnDrawItem := nil;
  Combo.OnMeasureItem := nil;
  Combo.Style := csDropDownList;
end;

procedure SetDarkAppearance(Dark: Boolean);
var
  App, Name, Appearance, AppearanceClass, SetSel: Pointer;
begin
  // [NSApp setAppearance: [NSAppearance appearanceNamed: ...]] (macOS 10.14)
  App := TMsgSend0(@objc_msgSend)(objc_getClass('NSApplication'), sel_registerName('sharedApplication'));
  if not Assigned(App) then
    Exit;
  if Dark then
    Name := CFStringCreateWithCString(nil, 'NSAppearanceNameDarkAqua', kCFStringEncodingUTF8)
  else
    Name := CFStringCreateWithCString(nil, 'NSAppearanceNameAqua', kCFStringEncodingUTF8);
  try
    AppearanceClass := objc_getClass('NSAppearance');
    Appearance := TMsgSend1(@objc_msgSend)(AppearanceClass, sel_registerName('appearanceNamed:'), Name);
    SetSel := sel_registerName('setAppearance:');
    if Assigned(Appearance) and TMsgSendBool1(@objc_msgSend)(App, sel_registerName('respondsToSelector:'), SetSel) then
      TMsgSend1(@objc_msgSend)(App, SetSel, Appearance);
    // Outside a view's drawing, the system colors (ColorToRGB) follow this one,
    // which starts as the Mac's: with a light IDE on a dark Mac, text fields got
    // white text and some panels a black background
    SetSel := sel_registerName('setCurrentAppearance:');
    if Assigned(Appearance) and TMsgSendBool1(@objc_msgSend)(AppearanceClass, sel_registerName('respondsToSelector:'), SetSel) then
      TMsgSend1(@objc_msgSend)(AppearanceClass, SetSel, Appearance);
  finally
    CFRelease(Name);
  end;
end;

function CommandShift: TShiftState;
begin
  Result := [ssMeta];
end;

// Command instead of Ctrl, but not where macOS answers first
function MacShortCut(Value: TShortCut): TShortCut;
var
  Key: Word;
begin
  Result := Value;
  if (Value and scCtrl) = 0 then
    Exit;
  Key := Value and $FF;
  if Key in [VK_SPACE, VK_TAB, VK_H, VK_M, VK_Q] then
    Exit;
  Result := (Value and not scCtrl) or scMeta;
end;

procedure UseCommandKey(Owner: TComponent);
var
  I, J: Integer;
  Action: TCustomAction;
  Item: TMenuItem;
  Texts: TStringList;
begin
  Texts := TStringList.Create;
  try
  for I := 0 to Owner.ComponentCount - 1 do
    if Owner.Components[I] is TCustomAction then begin
      Action := TCustomAction(Owner.Components[I]);
      Action.ShortCut := MacShortCut(Action.ShortCut);
      if Action.SecondaryShortCuts.Count > 0 then begin
        // Read-only one by one: the list is made again
        Texts.Clear;
        for J := 0 to Action.SecondaryShortCuts.Count - 1 do
          Texts.AddObject('', TObject(PtrUInt(MacShortCut(Action.SecondaryShortCuts.ShortCuts[J]))));
        Action.SecondaryShortCuts.Clear;
        for J := 0 to Texts.Count - 1 do
          Action.SecondaryShortCuts.AddObject(ShortCutToText(TShortCut(PtrUInt(Texts.Objects[J]))),
            Texts.Objects[J]);
      end;
    end else if Owner.Components[I] is TMenuItem then begin
      Item := TMenuItem(Owner.Components[I]);
      if not Assigned(Item.Action) then
        Item.ShortCut := MacShortCut(Item.ShortCut);
    end;
  finally
    Texts.Free;
  end;
end;

procedure AddMacKeystrokes(Keys: TSynEditKeyStrokes);

  procedure Add(ACommand: TSynEditorCommand; AKey: Word; AShift: TShiftState);
  var
    Index: Integer;
    Item: TSynEditKeyStroke;
  begin
    // A Linux key on the same combination (Alt+Shift+arrows: column
    // selection) gives way
    Index := Keys.FindKeycode(AKey, AShift);
    if Index <> -1 then
      Keys.Delete(Index);
    Item := Keys.Add;
    Item.Command := ACommand;
    Item.Key := AKey;
    Item.Shift := AShift;
  end;

begin
  Add(ecLineStart, VK_LEFT, [ssMeta]);
  Add(ecLineEnd, VK_RIGHT, [ssMeta]);
  Add(ecEditorTop, VK_UP, [ssMeta]);
  Add(ecEditorBottom, VK_DOWN, [ssMeta]);
  Add(ecWordLeft, VK_LEFT, [ssAlt]);
  Add(ecWordRight, VK_RIGHT, [ssAlt]);
  Add(ecSelLineStart, VK_LEFT, [ssMeta, ssShift]);
  Add(ecSelLineEnd, VK_RIGHT, [ssMeta, ssShift]);
  Add(ecSelEditorTop, VK_UP, [ssMeta, ssShift]);
  Add(ecSelEditorBottom, VK_DOWN, [ssMeta, ssShift]);
  Add(ecSelWordLeft, VK_LEFT, [ssAlt, ssShift]);
  Add(ecSelWordRight, VK_RIGHT, [ssAlt, ssShift]);
  Add(ecDeleteLastWord, VK_BACK, [ssAlt]);
  Add(ecDeleteBOL, VK_BACK, [ssMeta]);
end;

{$ELSE}

procedure UseNativeComboBox(Combo: TComboBox);
begin
end;

procedure SetListLetters(List: TWinControl; Size: Integer);
begin
end;

procedure SetDarkAppearance(Dark: Boolean);
begin
end;

function CommandShift: TShiftState;
begin
  Result := [ssCtrl];
end;

procedure UseCommandKey(Owner: TComponent);
begin
end;

procedure AddMacKeystrokes(Keys: TSynEditKeyStrokes);
begin
end;

procedure SetPinchHandler(Form: TCustomForm; Handler: TPinchEvent);
begin
end;

{$ENDIF}

{$IFNDEF DARWIN}
procedure InstallMacViewCompatibility;
begin
end;
{$ENDIF}

end.
