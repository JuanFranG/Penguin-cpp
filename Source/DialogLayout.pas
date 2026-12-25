{ SPDX-License-Identifier: GPL-2.0-or-later }
unit DialogLayout;
{$mode objfpc}{$H+}
interface
uses Controls, Forms, Types;
// Scale spacing after native controls exist; preserve the form's existing OnShow.
procedure ScaleDialogForFont(Form:TCustomForm);
procedure FitDialogToWorkArea(Form:TCustomForm; const Area:TRect);
// Shared by compiler and project directory editors; measures native font sizes.
procedure LayoutDirectoryEditor(Form:TCustomForm; Parent:TWinControl;
  Selector,List,Entry,Browse,Up,Down:TControl; const Buttons:array of TControl);
implementation
uses Classes, SysUtils, Buttons, StdCtrls, Graphics, Math, ExtCtrls, MacSupport, MultiLangSupport;
type
 TControlAccess=class(TControl);
 TFontLayout=class(TComponent)
 public
  Points:Integer;
  Language:String;
  PreviousShow:TNotifyEvent;
  procedure FormShown(Sender:TObject);
 end;
procedure TFontLayout.FormShown(Sender:TObject);
type TBounds=record Control:TControl; Bounds:TRect end;
var Form:TCustomForm; Items:array of TBounds; I,OldWidth,OldHeight:Integer;
 XRatio,YRatio,Needed:Double; Metrics:TBitmap; C,Other:TControl; J,Available,Desired:Integer;
 procedure Collect(Parent:TWinControl);
 var J,N:Integer; Child:TControl;
 begin
  Parent.DisableAlign;
  for J:=0 to Parent.ControlCount-1 do begin
   Child:=Parent.Controls[J];
   if Child.Name='' then Continue;
   N:=Length(Items); SetLength(Items,N+1);
   Items[N].Control:=Child; Items[N].Bounds:=Child.BoundsRect;
   if Child is TWinControl then Collect(TWinControl(Child));
  end;
 end;
begin
 Form:=TCustomForm(Sender);
 if Assigned(PreviousShow) then PreviousShow(Sender);
 if (Max(10,Form.Font.Size)=Points) and (Language=Lang.CurrentLanguage) then Exit;
 YRatio:=Max(10,Form.Font.Size)/Points; XRatio:=YRatio;
 OldWidth:=Form.ClientWidth; OldHeight:=Form.ClientHeight;
 Collect(Form); Metrics:=TBitmap.Create;
 try
  // Translated captions can need more horizontal space than English at the same font.
  for I:=0 to High(Items) do begin
   C:=Items[I].Control;
   if not C.Visible then Continue;
   if not ((C is TLabel) or (C is TCustomCheckBox) or (C is TButton) or (C is TGroupBox)) then Continue;
   if (C is TLabel) and (not C.AutoSize or TLabel(C).WordWrap) then Continue;
   if TControlAccess(C).Caption='' then Continue;
   Metrics.Canvas.Font.Assign(TControlAccess(C).Font);
   Desired:=Metrics.Canvas.TextWidth(StringReplace(TControlAccess(C).Caption,'&','',[rfReplaceAll]));
   if C is TLabel then begin
    Desired:=C.Width;
    Available:=C.Parent.ClientWidth-C.Left-8;
    for J:=0 to C.Parent.ControlCount-1 do begin
     Other:=C.Parent.Controls[J];
     if (Other<>C) and Other.Visible and (Other.Name<>'') and
       not (Other is TBevel) and not (Other is TSplitter) and (Other.Left>C.Left) and
       (Abs(Other.Top-C.Top)<=8) then
      Available:=Min(Available,Other.Left-C.Left-8);
    end;
   end else begin
    Available:=C.Width;
    if C is TCustomCheckBox then Inc(Desired,30) else Inc(Desired,24);
   end;
   if (Available>0) and (Desired>Available+4) then begin
    Needed:=(Desired+4)/Available; XRatio:=Max(XRatio,Needed)
   end;
  end;
  Form.ClientWidth:=Round(OldWidth*XRatio); Form.ClientHeight:=Round(OldHeight*YRatio);
  for I:=0 to High(Items) do with Items[I] do
   Control.SetBounds(Round(Bounds.Left*XRatio),Round(Bounds.Top*YRatio),
    Round((Bounds.Right-Bounds.Left)*XRatio),Round((Bounds.Bottom-Bounds.Top)*YRatio));
  Points:=Max(10,Form.Font.Size); Language:=Lang.CurrentLanguage;
 finally
  Metrics.Free;
  for I:=High(Items) downto 0 do
   if Items[I].Control is TWinControl then TWinControl(Items[I].Control).EnableAlign;
  Form.EnableAlign;
 end;
 FitMacCheckBoxes(Form);
 FitDialogToWorkArea(Form,Form.Monitor.WorkAreaRect);
end;

// The buttons that are only an icon of the toolbars' list
procedure HintIconButtons(Form:TCustomForm);
var I:Integer; Button:TSpeedButton;
begin
 for I:=0 to Form.ComponentCount-1 do if Form.Components[I] is TSpeedButton then begin
  Button:=TSpeedButton(Form.Components[I]);
  if Button.Caption<>'' then Continue;
  case Button.ImageIndex of
   56: Button.Hint:=Lang[80327];
   57: Button.Hint:=Lang[80328];
   59: Button.Hint:=Lang[80329];
  end;
  Button.ShowHint:=True;
 end;
end;

procedure ScaleDialogForFont(Form:TCustomForm);
var Marker:TFontLayout; Previous:TNotifyEvent;
begin
 HintIconButtons(Form);
 if Assigned(Form.FindComponent('PenguinFontLayout')) then Exit;
 Marker:=TFontLayout.Create(Form); Marker.Name:='PenguinFontLayout';
 {$IFDEF LINUX} Marker.Points:=7; {$ELSE} Marker.Points:=10; {$ENDIF}
 Marker.PreviousShow:=Form.OnShow; Form.OnShow:=@Marker.FormShown;
 if Form.Showing then begin
  Previous:=Marker.PreviousShow; Marker.PreviousShow:=nil;
  try Marker.FormShown(Form) finally Marker.PreviousShow:=Previous end;
 end;
end;

procedure FitDialogToWorkArea(Form:TCustomForm; const Area:TRect);
type TChildBounds=record
 Control:TControl; Bounds:TRect; Anchors:TAnchors;
 end;
var Items:array of TChildBounds; I,Width,Height,ContentWidth,ContentHeight:Integer;
 Viewport:TScrollBox; Document:TPanel; Parent:TWinControl;
begin
 Width:=Max(240,Area.Right-Area.Left-16);
 Height:=Max(200,Area.Bottom-Area.Top-(Form.Height-Form.ClientHeight)-16);
 Viewport:=TScrollBox(Form.FindComponent('PenguinDialogViewport'));
 Document:=TPanel(Form.FindComponent('PenguinDialogContent'));
 if Assigned(Document) then Parent:=Document else Parent:=Form;
 ContentWidth:=Form.ClientWidth; ContentHeight:=Form.ClientHeight;
 SetLength(Items,Parent.ControlCount);
 for I:=0 to Parent.ControlCount-1 do begin
  Items[I].Control:=Parent.Controls[I]; Items[I].Bounds:=Parent.Controls[I].BoundsRect;
  Items[I].Anchors:=Parent.Controls[I].Anchors;
  ContentWidth:=Max(ContentWidth,Items[I].Bounds.Right+8);
  ContentHeight:=Max(ContentHeight,Items[I].Bounds.Bottom+8);
 end;
 if not Assigned(Viewport) and (ContentWidth<=Width) and (ContentHeight<=Height) then Exit;
 Form.DisableAlign;
 try
  if not Assigned(Viewport) then begin
   Viewport:=TScrollBox.Create(Form); Viewport.Name:='PenguinDialogViewport';
   Viewport.Parent:=Form; Viewport.BorderStyle:=bsNone; Viewport.Align:=alClient;
   Viewport.AutoScroll:=True; Viewport.ParentColor:=True; Viewport.ParentFont:=True;
   Document:=TPanel.Create(Form); Document.Name:='PenguinDialogContent';
   Document.Parent:=Viewport; Document.BevelOuter:=bvNone;
   Document.ParentColor:=True; Document.ParentFont:=True;
   Document.Anchors:=[akLeft,akTop];
  end;
  Document.DisableAlign;
  try
   for I:=0 to High(Items) do Items[I].Control.Anchors:=[akLeft,akTop];
   Form.AutoScroll:=False;
   Form.ClientWidth:=Min(ContentWidth,Width); Form.ClientHeight:=Min(ContentHeight,Height);
   Document.SetBounds(0,0,ContentWidth,ContentHeight);
   for I:=0 to High(Items) do begin
    Items[I].Control.Parent:=Document;
    Items[I].Control.BoundsRect:=Items[I].Bounds;
    Items[I].Control.Anchors:=Items[I].Anchors;
   end;
  finally Document.EnableAlign end;
 finally Form.EnableAlign end;
 Viewport.UpdateScrollbars;
end;

procedure LayoutDirectoryEditor(Form:TCustomForm; Parent:TWinControl;
  Selector,List,Entry,Browse,Up,Down:TControl; const Buttons:array of TControl);
const Gap=8;
var Row,Width,Columns,Rows,ButtonWidth,Footer,I,X,Y:Integer; Canvas:TBitmap;
begin
 Canvas:=TBitmap.Create;
 try
  Canvas.Canvas.Font.Assign(Form.Font);
  Row:=Max(28,Canvas.Canvas.TextHeight('Ag')+12);
  Width:=Parent.ClientWidth-2*Gap;
  ButtonWidth:=80;
  for I:=0 to High(Buttons) do
   ButtonWidth:=Max(ButtonWidth,Canvas.Canvas.TextWidth(StringReplace(
     TButton(Buttons[I]).Caption,'&','',[rfReplaceAll]))+28);
  Columns:=Max(1,Min(Length(Buttons),(Width+Gap) div (ButtonWidth+Gap)));
  Rows:=(Length(Buttons)+Columns-1) div Columns;
  ButtonWidth:=(Width-(Columns-1)*Gap) div Columns;
  Footer:=Parent.ClientHeight-Gap-Rows*(Row+Gap)+Gap;
  for I:=0 to High(Buttons) do begin
   Buttons[I].Anchors:=[akLeft,akTop]; Buttons[I].AutoSize:=False;
   X:=Gap+(I mod Columns)*(ButtonWidth+Gap); Y:=Footer+(I div Columns)*(Row+Gap);
   Buttons[I].SetBounds(X,Y,ButtonWidth,Row);
  end;
  Y:=Footer-Gap-Row;
  Entry.Anchors:=[akLeft,akTop]; Entry.SetBounds(Gap,Y,Width-Row-Gap,Row);
  Browse.Anchors:=[akLeft,akTop]; Browse.SetBounds(Parent.ClientWidth-Gap-Row,Y,Row,Row);
  Selector.SetBounds(Gap,Gap,Width,Row);
  List.Anchors:=[akLeft,akTop]; List.SetBounds(Gap,Row+2*Gap,Width-2*(Row+Gap),Max(Row,Y-Row-3*Gap));
  Up.Anchors:=[akLeft,akTop]; Up.SetBounds(Browse.Left,Row+2*Gap,Row,Row);
  Down.Anchors:=[akLeft,akTop]; Down.SetBounds(Browse.Left-Row-Gap,Row+2*Gap,Row,Row);
 finally Canvas.Free end;
end;
end.
