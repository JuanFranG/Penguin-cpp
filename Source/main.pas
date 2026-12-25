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

unit main;

interface

uses
  System.UITypes, LCLIntf, LCLType, LMessages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Menus, StdCtrls, ComCtrls, ExtCtrls, Buttons, Utils, Project, Editor, DateUtils, Compiler,
  ActnList, ToolFrm, Debugger, ClassBrowser, CodeCompletion, CppParser, CppTokenizer, SyncObjs,
  StrUtils, SynEditTypes, devFileMonitor, devMonitorTypes, EditorList, devShortcuts,
  devCFG, SynEditTextBuffer, CppPreprocessor, CBUtils, StatementList, AStyleFormatterOptionsFrm,
  ClangFormatterOptionsFrm, ExtDlgs, PenguinPalette, WelcomeTiles, UpdateCheckFrm, UpdateInstall, WindowsGameFrm, WindowsGameCore, WindowsSetupFrm, ProgramTarget, ProgramTargetFrm;

type
  TRunEndAction = (reaNone, reaProfile);
  TCompSuccessAction = (csaNone, csaRun, csaDebug, csaProfile);

  TMainForm = class(TForm)
    MainMenu: TMainMenu;
    FileMenu: TMenuItem;
    NewprojectItem: TMenuItem;
    NewTemplateItem: TMenuItem;
    N34: TMenuItem;
    OpenprojectItem: TMenuItem;
    ClearhistoryItem: TMenuItem;
    N11: TMenuItem;
    NewSourceFileItem: TMenuItem;
    SaveUnitItem: TMenuItem;
    SaveUnitAsItem: TMenuItem;
    SaveallItem: TMenuItem;
    N33: TMenuItem;
    CloseprojectItem: TMenuItem;
    CloseItem: TMenuItem;
    ExportItem: TMenuItem;
    HTMLItem: TMenuItem;
    N19: TMenuItem;
    ProjecttoHTMLItem: TMenuItem;
    PrintItem: TMenuItem;
    PrinterSetupItem: TMenuItem;
    N3: TMenuItem;
    ExitItem: TMenuItem;
    EditMenu: TMenuItem;
    UndoItem: TMenuItem;
    RedoItem: TMenuItem;
    N4: TMenuItem;
    CutItem: TMenuItem;
    CopyItem: TMenuItem;
    PasteItem: TMenuItem;
    ToggleBookmarksItem: TMenuItem;
    GotoBookmarksItem: TMenuItem;
    SelectallItem: TMenuItem;
    CodeCompletionItem: TMenuItem;
    SearchMenu: TMenuItem;
    FindItem: TMenuItem;
    ReplaceItem: TMenuItem;
    N7: TMenuItem;
    GotolineItem: TMenuItem;
    ViewMenu: TMenuItem;
    ProjectManagerItem: TMenuItem;
    StatusbarItem: TMenuItem;
    ToolbarsItem: TMenuItem;
    ToolMainItem: TMenuItem;
    ToolCompileandRunItem: TMenuItem;
    ToolProjectItem: TMenuItem;
    ToolSpecialsItem: TMenuItem;
    ProjectMenu: TMenuItem;
    NewunitinprojectItem: TMenuItem;
    AddtoprojectItem: TMenuItem;
    RemovefromprojectItem: TMenuItem;
    N6: TMenuItem;
    ProjectoptionsItem: TMenuItem;
    ExecuteMenu: TMenuItem;
    CompileItem: TMenuItem;
    RunItem: TMenuItem;
    N10: TMenuItem;
    CompileandRunItem: TMenuItem;
    RebuildallItem: TMenuItem;
    N8: TMenuItem;
    CompileroptionsItem: TMenuItem;
    EnvironmentoptionsItem: TMenuItem;
    ToolsMenu: TMenuItem;
    ConfiguretoolsItem: TMenuItem;
    WindowMenu: TMenuItem;
    CloseAllItem: TMenuItem;
    N28: TMenuItem;
    FullscreenmodeItem: TMenuItem;
    N36: TMenuItem;
    NextItem: TMenuItem;
    PreviousItem: TMenuItem;
    N32: TMenuItem;
    HelpMenu: TMenuItem;
    AboutDevCppItem: TMenuItem;
    MessageControl: TPageControl;
    CompSheet: TTabSheet;
    LogSheet: TTabSheet;
    ToolbarDock: TFlowPanel; // wraps the toolbars into rows as the window narrows
    tbMain: TToolBar;
    OpenBtn: TToolButton;
    tbCompile: TToolBar;
    CleanItem: TMenuItem;
    NewFileBtn: TToolButton;
    SaveBtn: TToolButton;
    CloseBtn: TToolButton;
    CompileBtn: TToolButton;
    RunBtn: TToolButton;
    CompileAndRunBtn: TToolButton;
    DebugBtn: TToolButton;
    RebuildAllBtn: TToolButton;
    tbProject: TToolBar;
    AddToProjectBtn: TToolButton;
    RemoveFromProjectBtn: TToolButton;
    ToolButton20: TToolButton;
    ProjectOptionsBtn: TToolButton;
    CloseSheet: TTabSheet;
    SaveAllBtn: TToolButton;
    SplitterLeft: TSplitter;
    EditorPopup: TPopupMenu;
    UndoPopItem: TMenuItem;
    RedoPopItem: TMenuItem;
    MenuItem1: TMenuItem;
    CutPopItem: TMenuItem;
    CopyPopItem: TMenuItem;
    PastePopItem: TMenuItem;
    MenuItem2: TMenuItem;
    InsertPopItem: TMenuItem;
    TogglebookmarksPopItem: TMenuItem;
    GotobookmarksPopItem: TMenuItem;
    SelectAllPopItem: TMenuItem;
    UnitPopup: TPopupMenu;
    RemoveFilefromprojectPopItem: TMenuItem;
    RenamefilePopItem: TMenuItem;
    N30: TMenuItem;
    ClosefilePopItem: TMenuItem;
    ProjectPopup: TPopupMenu;
    NewunitinprojectPopItem: TMenuItem;
    AddtoprojectPopItem: TMenuItem;
    RemovefromprojectPopItem: TMenuItem;
    MenuItem18: TMenuItem;
    ProjectoptionsPopItem: TMenuItem;
    InfoGroupBox: TPanel;
    Statusbar: TStatusbar;
    FindSheet: TTabSheet;
    FindOutput: TListView;
    FindinallfilesItem: TMenuItem;
    N20: TMenuItem;
    mnuNew: TMenuItem;
    N13: TMenuItem;
    ActionList: TActionList;
    actNewSource: TAction;
    actNewProject: TAction;
    actNewTemplate: TAction;
    actOpen: TAction;
    actHistoryClear: TAction;
    actSave: TAction;
    actSaveAs: TAction;
    actSaveAll: TAction;
    actClose: TAction;
    actCloseAll: TAction;
    actCloseProject: TAction;
    actExportHTML: TAction;
    actExportRTF: TAction;
    actExportTex: TAction;
    RTFItem: TMenuItem;
    TEXItem: TMenuItem;
    actExportProject: TAction;
    actExportProgram: TAction;
    ExportProgramItem: TMenuItem;
    N44Export: TMenuItem;
    actPrint: TAction;
    actPrintSU: TAction;
    actExit: TAction;
    actUndo: TAction;
    actRedo: TAction;
    actCut: TAction;
    actCopy: TAction;
    actPaste: TAction;
    actSelectAll: TAction;
    actFind: TAction;
    actFindAll: TAction;
    actReplace: TAction;
    actGotoLine: TAction;
    actProjectManager: TAction;
    actStatusbar: TAction;
    actProjectNew: TAction;
    actProjectAdd: TAction;
    actProjectRemove: TAction;
    actProjectOptions: TAction;
    actCompile: TAction;
    actRun: TAction;
    actCompRun: TAction;
    actRebuild: TAction;
    actClean: TAction;
    actDebug: TAction;
    actCompOptions: TAction;
    actEnviroOptions: TAction;
    actEditorOptions: TAction;
    actConfigTools: TAction;
    actFullScreen: TAction;
    actClassMode: TAction;
    ClassModeItem: TMenuItem;
    ClassModeBtn: TToolButton;
    actNext: TAction;
    actPrev: TAction;
    actAbout: TAction;
    actProjectSource: TAction;
    actUnitRemove: TAction;
    actUnitRename: TAction;
    actUnitHeader: TAction;
    actUnitOpen: TAction;
    actUnitClose: TAction;
    EditorOptionsItem: TMenuItem;
    tbEdit: TToolBar;
    UndoBtn: TToolButton;
    RedoBtn: TToolButton;
    tbSearch: TToolBar;
    FindBtn: TToolButton;
    ReplaceBtn: TToolButton;
    FindNextBtn: TToolButton;
    GotoLineBtn: TToolButton;
    OpenPopItem: TMenuItem;
    ToolEditItem: TMenuItem;
    ToolSearchItem: TMenuItem;
    N2: TMenuItem;
    N9: TMenuItem;
    tbSpecials: TToolBar;
    actProjectMakeFile: TAction;
    MessagePopup: TPopupMenu;
    MsgCopyItem: TMenuItem;
    MsgCopyAllItem: TMenuItem;
    MsgSaveAllItem: TMenuItem;
    MsgClearItem: TMenuItem;
    actBreakPoint: TAction;
    actIncremental: TAction;
    IncrementalSearch1: TMenuItem;
    actShowBars: TAction;
    EditorPageControlLeft: TPageControl;
    Close1: TMenuItem;
    N16: TMenuItem;
    DebugSheet: TTabSheet;
    actAddWatch: TAction;
    actEditWatch: TAction;
    actNextLine: TAction;
    actStepOver: TAction;
    actWatchItem: TAction;
    actRemoveWatch: TAction;
    actStopExecute: TAction;
    InsertBtn: TToolButton;
    ToggleBtn: TToolButton;
    GotoBtn: TToolButton;
    CppParser: TCppParser;
    CodeCompletion: TCodeCompletion;
    N22: TMenuItem;
    Swapheadersource1: TMenuItem;
    N23: TMenuItem;
    actSwapHeaderSource: TAction;
    InsertItem: TMenuItem;
    SyntaxCheckItem: TMenuItem;
    actSyntaxCheck: TAction;
    Shortcuts: TdevShortcuts;
    actConfigdevShortcuts: TAction;
    ConfiguredevShortcuts1: TMenuItem;
    DateTimeMenuItem: TMenuItem;
    N25: TMenuItem;
    Programreset1: TMenuItem;
    CommentheaderMenuItem: TMenuItem;
    actComment: TAction;
    actUncomment: TAction;
    actIndent: TAction;
    actUnindent: TAction;
    N26: TMenuItem;
    Comment1: TMenuItem;
    Uncomment1: TMenuItem;
    Indent1: TMenuItem;
    Unindent1: TMenuItem;
    N27: TMenuItem;
    actGotoFunction: TAction;
    Gotofunction1: TMenuItem;
    BrowserPopup: TPopupMenu;
    mnuBrowserGotoDecl: TMenuItem;
    mnuBrowserGotoImpl: TMenuItem;
    mnuBrowserSep1: TMenuItem;
    mnuBrowserNewClass: TMenuItem;
    mnuBrowserNewMember: TMenuItem;
    mnuBrowserNewVariable: TMenuItem;
    mnuBrowserViewMode: TMenuItem;
    mnuBrowserViewAll: TMenuItem;
    mnuBrowserViewCurrent: TMenuItem;
    actBrowserGotoDeclaration: TAction;
    actBrowserGotoDefinition: TAction;
    actBrowserNewClass: TAction;
    actBrowserNewMember: TAction;
    actBrowserNewVar: TAction;
    actBrowserViewAll: TAction;
    actBrowserViewCurrent: TAction;
    actProfile: TAction;
    N29: TMenuItem;
    Profileanalysis1: TMenuItem;
    N24: TMenuItem;
    N31: TMenuItem;
    actBrowserAddFolder: TAction;
    actBrowserRemoveFolder: TAction;
    actBrowserRenameFolder: TAction;
    actCloseAllButThis: TAction;
    CloseAll1: TMenuItem;
    Closeallexceptthis1: TMenuItem;
    CloseAll2: TMenuItem;
    actStepLine: TAction;
    DebugPopup: TPopupMenu;
    AddwatchPop: TMenuItem;
    RemoveWatchPop: TMenuItem;
    FileMonitor: TdevFileMonitor;
    actFileProperties: TAction;
    N35: TMenuItem;
    N1: TMenuItem;
    Properties1: TMenuItem;
    actViewToDoList: TAction;
    actAddToDo: TAction;
    AddToDoitem1: TMenuItem;
    N38: TMenuItem;
    oDolist1: TMenuItem;
    N39: TMenuItem;
    actProjectNewFolder: TAction;
    actProjectRemoveFolder: TAction;
    actProjectRenameFolder: TAction;
    Newfolder1: TMenuItem;
    N40: TMenuItem;
    N41: TMenuItem;
    ToggleBreakpointPopupItem: TMenuItem;
    AddWatchPopupItem: TMenuItem;
    actViewCPU: TAction;
    actExecParams: TAction;
    mnuExecParameters: TMenuItem;
    actShowTips: TAction;
    ShowTipsItem: TMenuItem;
    N42: TMenuItem;
    HelpMenuItem: TMenuItem;
    OnlineHelpItem: TMenuItem;
    actBrowserViewProject: TAction;
    mnuBrowserViewProject: TMenuItem;
    N43: TMenuItem;
    btnAbortCompilation: TSpeedButton;
    actAbortCompilation: TAction;
    N45: TMenuItem;
    N48: TMenuItem;
    ListItem: TMenuItem;
    mnuFileProps: TMenuItem;
    mnuUnitProperties: TMenuItem;
    N63: TMenuItem;
    actBrowserShowInherited: TAction;
    Showinheritedmembers1: TMenuItem;
    LeftPageControl: TPageControl;
    LeftProjectSheet: TTabSheet;
    ProjectView: TTreeView;
    LeftClassSheet: TTabSheet;
    AddWatchBtn: TButton;
    FloatingPojectManagerItem: TMenuItem;
    actSaveProjectAs: TAction;
    SaveprojectasItem: TMenuItem;
    mnuOpenWith: TMenuItem;
    tbClasses: TToolBar;
    cmbClasses: TComboBox;
    cmbMembers: TComboBox;
    cmbCompilers: TComboBox;
    N17: TMenuItem;
    ToolClassesItem: TMenuItem;
    LeftDebugSheet: TTabSheet;
    DebugView: TTreeView;
    StepOverBtn: TButton;
    DebugStartPanel: TPanel;
    DDebugBtn: TSpeedButton;
    StopExecBtn: TSpeedButton;
    N67: TMenuItem;
    FloatingReportwindowItem: TMenuItem;
    actAttachProcess: TAction;
    ModifyWatchPop: TMenuItem;
    actModifyWatch: TAction;
    ClearallWatchPop: TMenuItem;
    CompilerOutput: TListView;
    N5: TMenuItem;
    NewClassItem: TMenuItem;
    DeleteProfilingInformation: TMenuItem;
    actDeleteProfile: TAction;
    GotoDefineEditor: TMenuItem;
    GotoDeclEditor: TMenuItem;
    N15: TMenuItem;
    actGotoDeclEditor: TAction;
    actGotoImplEditor: TAction;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ProfileBtn: TToolButton;
    ProfilingInforBtn: TToolButton;
    CompResGroupBox: TPanel;
    LogOutput: TMemo;
    N64: TMenuItem;
    CollapseAll: TMenuItem;
    UncollapseAll: TMenuItem;
    actCollapse: TAction;
    actUnCollapse: TAction;
    actInsert: TAction;
    actToggle: TAction;
    actGoto: TAction;
    NextLineBtn: TButton;
    IntoLineBtn: TButton;
    lblSendCommandGdb: TLabel;
    edGdbCommand: TComboBox;
    DebugOutput: TMemo;
    DebugSendPanel: TPanel;
    ViewCPUBtn: TButton;
    EvaluateInput: TComboBox;
    lblEvaluate: TLabel;
    EvalOutput: TMemo;
    SkipFuncBtn: TButton;
    actSkipFunction: TAction;
    IntoInsBtn: TButton;
    actNextIns: TAction;
    NextInsBtn: TButton;
    actStepIns: TAction;
    MsgPasteItem: TMenuItem;
    actMsgCopy: TAction;
    actMsgCopyAll: TAction;
    actMsgPaste: TAction;
    actMsgClear: TAction;
    actMsgSaveAll: TAction;
    actReplaceAll: TAction;
    ReplaceAll1: TMenuItem;
    N72: TMenuItem;
    actMsgCut: TAction;
    actMsgCut1: TMenuItem;
    N71: TMenuItem;
    N73: TMenuItem;
    N74: TMenuItem;
    MsgSellAllItem: TMenuItem;
    actMsgSelAll: TAction;
    actNewClass: TAction;
    actSearchAgain: TAction;
    actSearchAgain1: TMenuItem;
    N75: TMenuItem;
    ToolButton3: TToolButton;
    SplitterBottom: TSplitter;
    N76: TMenuItem;
    N12: TMenuItem;
    Abortcompilation1: TMenuItem;
    oggleBreakpoint1: TMenuItem;
    N18: TMenuItem;
    StopBtn: TToolButton;
    ToolButton5: TToolButton;
    actRevSearchAgain: TAction;
    SearchAgainBackwards1: TMenuItem;
    actDeleteLine: TAction;
    pbCompilation: TProgressBar;
    N21: TMenuItem;
    actToggleComment: TAction;
    ToggleComment1: TMenuItem;
    ToolCompilersItem: TMenuItem;
    tbCompilers: TToolBar;
    actDuplicateLine: TAction;
    N37: TMenuItem;
    DuplicateLine1: TMenuItem;
    DeleteLine1: TMenuItem;
    CppPreprocessor: TCppPreprocessor;
    CppTokenizer: TCppTokenizer;
    actBrowserViewIncludes: TAction;
    mnuBrowserViewInclude: TMenuItem;
    actMoveSelUp: TAction;
    actMoveSelDown: TAction;
    N68: TMenuItem;
    actMoveSelUp1: TMenuItem;
    actMoveSelDown1: TMenuItem;
    actCodeCompletion: TAction;
    actPackageCheck: TAction;
    CheckUpdatesItem: TMenuItem;
    WindowsGameItem: TMenuItem;
    AttachProcessItem: TMenuItem;
    actHelp: TAction;
    FolderPopup: TPopupMenu;
    Addfolder2: TMenuItem;
    Renamefolder2: TMenuItem;
    Removefolder2: TMenuItem;
    N44: TMenuItem;
    Addfile1: TMenuItem;
    N49: TMenuItem;
    N69: TMenuItem;
    CloseProject1: TMenuItem;
    SourceFile1: TMenuItem;
    chkShortenPaths: TCheckBox;
    actShortenCompPaths: TAction;
    actSyntaxCheckFile: TAction;
    SyntaxCheckCurrentFile1: TMenuItem;
    PageControlPanel: TPanel;
    EditorPageControlRight: TPageControl;
    EditorPageControlSplitter: TSplitter;
    actSwapEditor: TAction;
    N57: TMenuItem;
    Movetootherview1: TMenuItem;
    CloseAllBtn: TToolButton;
    ToolButton7: TToolButton;
    PrintBtn: TToolButton;
    N14: TMenuItem;
    MoveToOtherViewItem: TMenuItem;
    SwapHeaderSourceItem: TMenuItem;
    actOpenFolder: TAction;
    N77: TMenuItem;
    actOpenFolder1: TMenuItem;
    actGotoBreakPoint: TAction;
    Abortcompilation2: TMenuItem;
    actToggleCommentInline: TAction;
    actCommentInlineSel1: TMenuItem;
    FormatMenu: TMenuItem;
    PopupMenu1: TPopupMenu;
    MainPanel: TPanel;
    PanelLeft: TPanel;
    ImageBackGround: TImage;
    PanelRight: TPanel;
    ButtonNewDocument: TBitBtn;
    ButtonOpenDocument: TBitBtn;
    ButtonOptions: TBitBtn;
    ButtonChangeTheme: TBitBtn;
    ButtonChangeFont: TBitBtn;
    ButtonChangeLanguage: TBitBtn;
    ImageLogo: TImage;
    LabelWelcome: TLabel;
    LabelVersion: TLabel;
    LabelNumVersion: TLabel;
    LabelView: TLabel;
    LabelDocumentation: TLabel;
    LabelHotkeys: TLabel;
    LabelOpen: TLabel;
    LabelSave: TLabel;
    LabelZoom: TLabel;
    LabelRun: TLabel;
    LabelCompile: TLabel;
    LabelClear: TLabel;
    RichEdit1: TMemo;
    RichEdit2: TMemo;
    RichEdit3: TMemo;
    RichEdit4: TMemo;
    SpeedButton0: TSpeedButton;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    SpeedButton3: TSpeedButton;
    SpeedButton4: TSpeedButton;
    RichEdit0: TMemo;
    ClassBrowser: TClassBrowser;
    ImageEmbarcadero: TImage;
    LabelSponsor: TLabel;
    PanelDescOpen: TPanel;
    PanelDescSave: TPanel;
    PanelDescZoom: TPanel;
    PanelDescRun: TPanel;
    PanelDescCompile: TPanel;
    PanelDescClear: TPanel;
    miAStyle: TMenuItem;
    miClangFormat: TMenuItem;
    miAStyleFormatFile: TMenuItem;
    miAStyleOptions: TMenuItem;
    miClangFormatFile: TMenuItem;
    miClangFormatOptions: TMenuItem;
    actAStyleFormatCurrentFile: TAction;
    actAStyleFormatOptions: TAction;
    actClangFormatCurrentFile: TAction;
    actClangFormatOptions: TAction;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure ToggleBookmarkClick(Sender: TObject);
    procedure GotoBookmarkClick(Sender: TObject);
    procedure MessageControlChange(Sender: TObject);
    procedure ProjectViewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure ToolbarDockClick(Sender: TObject);
    procedure ToolbarDockContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure SplitterBottomMoved(Sender: TObject);
    procedure actNewSourceExecute(Sender: TObject);
    procedure actNewProjectExecute(Sender: TObject);
    procedure actNewTemplateExecute(Sender: TObject);
    procedure actOpenExecute(Sender: TObject);
    procedure actHistoryClearExecute(Sender: TObject);
    procedure actSaveExecute(Sender: TObject);
    procedure actSaveAsExecute(Sender: TObject);
    procedure actSaveAllExecute(Sender: TObject);
    procedure actCloseExecute(Sender: TObject);
    procedure actCloseExecuteByTab(Sender: TObject; CloseEditor:TEditor = nil);
    procedure actCloseAllExecute(Sender: TObject);
    procedure actCloseProjectExecute(Sender: TObject);
    procedure actExportHTMLExecute(Sender: TObject);
    procedure actExportRTFExecute(Sender: TObject);
    procedure actExportTexExecute(Sender: TObject);
    procedure actExportProjectExecute(Sender: TObject);
    procedure actExportProgramExecute(Sender: TObject);
    procedure actExportProgramUpdate(Sender: TObject);
    procedure actPrintExecute(Sender: TObject);
    procedure actPrintSUExecute(Sender: TObject);
    procedure actExitExecute(Sender: TObject);
    procedure actUndoExecute(Sender: TObject);
    procedure actRedoExecute(Sender: TObject);
    procedure actCutExecute(Sender: TObject);
    procedure actCopyExecute(Sender: TObject);
    procedure actPasteExecute(Sender: TObject);
    procedure actSelectAllExecute(Sender: TObject);
    procedure actProjectManagerExecute(Sender: TObject);
    procedure actStatusBarExecute(Sender: TObject);
    procedure actFullScreenExecute(Sender: TObject);
    procedure actClassModeExecute(Sender: TObject);
    procedure actNextExecute(Sender: TObject);
    procedure actPrevExecute(Sender: TObject);
    procedure actCompOptionsExecute(Sender: TObject);
    procedure actEditorOptionsExecute(Sender: TObject);
    procedure actConfigToolsExecute(Sender: TObject);
    procedure actUnitRemoveExecute(Sender: TObject);
    procedure actUnitRenameExecute(Sender: TObject);
    procedure actUnitOpenExecute(Sender: TObject);
    procedure actUnitCloseExecute(Sender: TObject);
    procedure actAboutExecute(Sender: TObject);
    procedure actProjectNewExecute(Sender: TObject);
    procedure actProjectAddExecute(Sender: TObject);
    procedure actProjectRemoveExecute(Sender: TObject);
    procedure actProjectOptionsExecute(Sender: TObject);
    procedure actProjectSourceExecute(Sender: TObject);
    procedure actFindExecute(Sender: TObject);
    procedure actFindAllExecute(Sender: TObject);
    procedure actReplaceExecute(Sender: TObject);
    procedure actGotoLineExecute(Sender: TObject);
    procedure actCompileExecute(Sender: TObject);
    procedure StartCompilation(Rebuild: Boolean; FollowUp: TCompSuccessAction);
    procedure actRunExecute(Sender: TObject);
    procedure actCompRunExecute(Sender: TObject);
    procedure actRebuildExecute(Sender: TObject);
    procedure actCleanExecute(Sender: TObject);
    procedure actDebugExecute(Sender: TObject);
    procedure actEnviroOptionsExecute(Sender: TObject);
    procedure actProjectMakeFileExecute(Sender: TObject);
    procedure actMsgCopyExecute(Sender: TObject);
    procedure actMsgClearExecute(Sender: TObject);
    procedure actMsgHideExecute(Sender: TObject);
    procedure actUpdatePageCount(Sender: TObject); // enable on pagecount> 0
    procedure actUpdateProject(Sender: TObject); // enable on fproject assigned
    procedure actUpdateMakeFile(Sender: TObject); // enable on fproject assigned and compilation allowed
    procedure actUpdatePageorProject(Sender: TObject); // enable on either of above
    procedure actUpdateEmptyEditor(Sender: TObject); // enable on unempty editor
    procedure actUpdateDebuggerRunning(Sender: TObject); // enable when debugger running
    procedure actUpdateDeleteWatch(Sender: TObject); // enable on watch var selection
    procedure actIncrementalExecute(Sender: TObject);
    procedure CompilerOutputDblClick(Sender: TObject);
    procedure FindOutputDblClick(Sender: TObject);
    procedure actShowBarsExecute(Sender: TObject);
    procedure btnFullScrRevertClick(Sender: TObject);
    procedure FormContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure actAddWatchExecute(Sender: TObject);
    procedure ProjectViewClick(Sender: TObject);
    procedure actNextLineExecute(Sender: TObject);
    procedure actRemoveWatchExecute(Sender: TObject);
    procedure actStepOverExecute(Sender: TObject);
    procedure actStopExecuteExecute(Sender: TObject);
    procedure actUndoUpdate(Sender: TObject);
    procedure actRedoUpdate(Sender: TObject);
    procedure actCutUpdate(Sender: TObject);
    procedure actCopyUpdate(Sender: TObject);
    procedure actPasteUpdate(Sender: TObject);
    procedure actSaveUpdate(Sender: TObject);
    procedure actSaveAsUpdate(Sender: TObject);
    procedure actFileMenuExecute(Sender: TObject);
    procedure actToolsMenuExecute(Sender: TObject);
    procedure WindowsGameClick(Sender: TObject);
    procedure PrepareCompatibility(Data: PtrInt);
    procedure actDeleteExecute(Sender: TObject);
    procedure ClassBrowserSelect(Sender: TObject; Filename: TFileName; Line: Integer);
    procedure CppParserTotalProgress(Sender: TObject; const FileName: string; Total, Current: Integer);
    procedure CodeCompletionResize(Sender: TObject);
    procedure actSwapHeaderSourceExecute(Sender: TObject);
    procedure actSyntaxCheckExecute(Sender: TObject);
    procedure EditorPageControlChange(Sender: TObject);
    procedure actConfigdevShortcutsExecute(Sender: TObject);
    procedure DateTimeMenuItemClick(Sender: TObject);
    procedure CommentheaderMenuItemClick(Sender: TObject);
    procedure EditorPageControlMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure actNewTemplateUpdate(Sender: TObject);
    procedure actCommentExecute(Sender: TObject);
    procedure actUncommentExecute(Sender: TObject);
    procedure actIndentExecute(Sender: TObject);
    procedure actUnindentExecute(Sender: TObject);
    procedure EditorPageControlDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure EditorPageControlDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept:
      Boolean);
    procedure actGotoFunctionExecute(Sender: TObject);
    procedure actBrowserGotoDeclarationUpdate(Sender: TObject);
    procedure actBrowserGotoDefinitionUpdate(Sender: TObject);
    procedure actBrowserGotoDeclarationExecute(Sender: TObject);
    procedure actBrowserGotoDefinitionExecute(Sender: TObject);
    procedure actBrowserNewClassUpdate(Sender: TObject);
    procedure actBrowserNewMemberUpdate(Sender: TObject);
    procedure actBrowserNewVarUpdate(Sender: TObject);
    procedure actBrowserViewAllUpdate(Sender: TObject);
    procedure actBrowserNewClassExecute(Sender: TObject);
    procedure actBrowserNewMemberExecute(Sender: TObject);
    procedure actBrowserNewVarExecute(Sender: TObject);
    procedure actBrowserViewAllExecute(Sender: TObject);
    procedure actBrowserViewCurrentExecute(Sender: TObject);
    procedure actProfileExecute(Sender: TObject);
    procedure actCloseAllButThisExecute(Sender: TObject);
    procedure actStepLineExecute(Sender: TObject);
    procedure lvBacktraceCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; var
      DefaultDraw: Boolean);
    procedure lvBacktraceMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure actRunUpdate(Sender: TObject);
    procedure actCompileRunUpdate(Sender: TObject);
    procedure actCompileUpdate(Sender: TObject);
    procedure FileMonitorNotifyChange(Sender: TObject; ChangeType: TdevMonitorChangeType; Filename: String);
    procedure actFilePropertiesExecute(Sender: TObject);
    procedure actViewToDoListExecute(Sender: TObject);
    procedure actAddToDoExecute(Sender: TObject);
    procedure actProjectNewFolderExecute(Sender: TObject);
    procedure actProjectRemoveFolderExecute(Sender: TObject);
    procedure actProjectRenameFolderExecute(Sender: TObject);
    procedure ProjectViewDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
    procedure ProjectViewDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ViewCPUItemClick(Sender: TObject);
    procedure edGdbCommandKeyPress(Sender: TObject; var Key: Char);
    procedure edGdbCommandKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function GdbCommandTyped: Boolean;
    procedure actExecParamsExecute(Sender: TObject);
    procedure actShowTipsExecute(Sender: TObject);
    procedure CppParserStartParsing(Sender: TObject);
    procedure CppParserEndParsing(Sender: TObject; Total: Integer);
    procedure actBrowserViewProjectExecute(Sender: TObject);
    procedure actAbortCompilationUpdate(Sender: TObject);
    procedure actAbortCompilationExecute(Sender: TObject);
    procedure ProjectViewKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure RemoveItem(Node: TTreeNode);
    procedure ProjectViewChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean);
    procedure actOpenEditorByTagExecute(Sender: TObject);
    procedure actWindowMenuExecute(Sender: TObject);
    procedure actGotoProjectManagerExecute(Sender: TObject);
    procedure ListItemClick(Sender: TObject);
    procedure ProjectViewCompare(Sender: TObject; Node1, Node2: TTreeNode; var Compare: Integer);
    procedure ProjectViewKeyPress(Sender: TObject; var Key: Char);
    procedure ProjectViewMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure GoToClassBrowserItemClick(Sender: TObject);
    procedure actBrowserShowInheritedExecute(Sender: TObject);
    procedure ReportWindowClose(Sender: TObject; var Action: TCloseAction);
    procedure FloatingPojectManagerItemClick(Sender: TObject);
    procedure actSaveProjectAsExecute(Sender: TObject);
    procedure mnuOpenWithClick(Sender: TObject);
    procedure cmbClassesChange(Sender: TObject);
    procedure cmbMembersChange(Sender: TObject);
    procedure CompilerOutputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FindOutputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DebugViewKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DebugPopupPopup(Sender: TObject);
    procedure FloatingReportwindowItemClick(Sender: TObject);
    procedure actAttachProcessUpdate(Sender: TObject);
    procedure actAttachProcessExecute(Sender: TObject);
    procedure actModifyWatchExecute(Sender: TObject);
    procedure actModifyWatchUpdate(Sender: TObject);
    procedure ClearallWatchPopClick(Sender: TObject);
    procedure actMsgCopyAllExecute(Sender: TObject);
    procedure actMsgSaveAllExecute(Sender: TObject);
    procedure actDeleteProfileExecute(Sender: TObject);
    procedure actGotoImplDeclEditorExecute(Sender: TObject);
    procedure CompilerOutputAdvancedCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState;
      Stage: TCustomDrawStage; var DefaultDraw: Boolean);
    procedure cmbGenericDropDown(Sender: TObject);
    procedure NewFileBtnClick(Sender: TObject);
    procedure actUnCollapseExecute(Sender: TObject);
    procedure actCollapseExecute(Sender: TObject);
    procedure actInsertExecute(Sender: TObject);
    procedure actToggleExecute(Sender: TObject);
    procedure actGotoExecute(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure EditorPageControlMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure actBreakPointExecute(Sender: TObject);
    procedure EvaluateInputKeyPress(Sender: TObject; var Key: Char);
    procedure FormShow(Sender: TObject);
    procedure actSkipFunctionExecute(Sender: TObject);
    procedure actNextInsExecute(Sender: TObject);
    procedure actStepInsExecute(Sender: TObject);
    procedure actMsgPasteExecute(Sender: TObject);
    procedure actUpdateDebuggerRunningCPU(Sender: TObject);
    procedure actUpdateEmptyEditorFindForm(Sender: TObject);
    procedure actReplaceAllExecute(Sender: TObject);
    procedure DebugViewAdvancedCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; Stage:
      TCustomDrawStage; var PaintImages, DefaultDraw: Boolean);
    procedure FindOutputAdvancedCustomDrawSubItem(Sender: TCustomListView; Item: TListItem; SubItem: Integer; State:
      TCustomDrawState; Stage: TCustomDrawStage; var DefaultDraw: Boolean);
    procedure actMsgCutExecute(Sender: TObject);
    procedure FindOutputAdvancedCustomDraw(Sender: TCustomListView; const ARect: TRect; Stage: TCustomDrawStage; var
      DefaultDraw: Boolean);
    procedure CompilerOutputAdvancedCustomDraw(Sender: TCustomListView; const ARect: TRect; Stage: TCustomDrawStage; var
      DefaultDraw: Boolean);
    procedure actMsgSelAllExecute(Sender: TObject);
    procedure actSearchAgainExecute(Sender: TObject);
    procedure FindOutputDeletion(Sender: TObject; Item: TListItem);
    procedure CompilerOutputDeletion(Sender: TObject; Item: TListItem);
    procedure actStopExecuteUpdate(Sender: TObject);
    procedure actUpdateIndent(Sender: TObject);
    procedure actRevSearchAgainExecute(Sender: TObject);
    procedure actDeleteLineExecute(Sender: TObject);
    procedure actToggleCommentExecute(Sender: TObject);
    procedure cmbCompilersChange(Sender: TObject);
    procedure actDuplicateLineExecute(Sender: TObject);
    procedure actBrowserViewIncludesExecute(Sender: TObject);
    procedure actMoveSelUpExecute(Sender: TObject);
    procedure actMoveSelDownExecute(Sender: TObject);
    procedure actCodeCompletionUpdate(Sender: TObject);
    procedure actCodeCompletionExecute(Sender: TObject);
    procedure actPackageCheckExecute(Sender: TObject);
    procedure actHelpExecute(Sender: TObject);
    procedure OnlineHelpItemClick(Sender: TObject);
    procedure actShortenCompPathsExecute(Sender: TObject);
    procedure actSyntaxCheckFileExecute(Sender: TObject);
    procedure LeftPageControlChange(Sender: TObject);
    procedure actSwapEditorExecute(Sender: TObject);
    procedure actSwapEditorUpdate(Sender: TObject);
    procedure actSaveAllUpdate(Sender: TObject);
    procedure PageControlPanelResize(Sender: TObject);
    procedure actOpenFolderExecute(Sender: TObject);
    procedure actGotoBreakPointExecute(Sender: TObject);
    procedure actToggleCommentInlineExecute(Sender: TObject);
    procedure actToggleCommentInlineUpdate(Sender: TObject);
    procedure actFormatCurrentFileExecute(Sender: TObject);
    procedure actFormatOptionsExecute(Sender: TObject);
    procedure FindOutputSelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
    procedure FormResize(Sender: TObject);
    procedure LayoutDebugControls(Sender: TObject);
    procedure ButtonChangeThemeClick(Sender: TObject);
    procedure RecentFileClick(Sender: TObject);
    procedure RecentFileEnter(Sender: TObject);
    procedure RecentFileLeave(Sender: TObject);
    procedure SpeedButton0Click(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure SpeedButton2Click(Sender: TObject);
    procedure SpeedButton3Click(Sender: TObject);
    procedure SpeedButton4Click(Sender: TObject);
    procedure LabelDocumentationClick(Sender: TObject);
    procedure SpeedButton0DblClick(Sender: TObject);
    procedure SpeedButton1DblClick(Sender: TObject);
    procedure SpeedButton2DblClick(Sender: TObject);
    procedure SpeedButton3DblClick(Sender: TObject);
    procedure SpeedButton4DblClick(Sender: TObject);
    procedure EditorPageControlCloseTabClicked(Sender: TObject);
    procedure actAStyleFormatCurrentFileExecute(Sender: TObject);
    procedure actClangFormatCurrentFileExecute(Sender: TObject);
    procedure actAStyleFormatOptionsExecute(Sender: TObject);
    procedure actClangFormatOptionsExecute(Sender: TObject);
  private
    fDebugLayoutBusy: Boolean;
    fPreviousHeight: integer; // stores MessageControl height to be able to restore to previous height
    fTools: TToolController; // tool list controller
    fProjectToolWindow: TForm; // floating left tab control
    fReportToolWindow: TForm; // floating bottom tab control
    FullScreenSavedBounds: TRect; // window size and state before full screen
    FullScreenSavedState: Forms.TWindowState;
    fFirstShow: boolean; // true for first WM_SHOW, false for others
    fItemPopup: TPopupMenu; // shows a main menu item's submenu at the mouse
    fRunEndAction: TRunEndAction; // determines what to do when program execution finishes
    fCompSuccessAction: TCompSuccessAction; // determines what to do when compilation finishes
    fParseStartTime: QWord; // GetTickCount64: a Cardinal overflows after 49.7 days of uptime
    fOldCompilerToolbarIndex: integer;
    fAutoSaveTimer: TTimer;
    fProject: TProject;
    fDebugger: TDebugger;
    fCompiler: TCompiler;
    fParserTarget: String;            // the Windows compiler and headers that the parser reads, '' native
    cmbTarget: TComboBox; // the computer the program is for, beside the compilers
    cmbStandard: TComboBox; // C++11, C++14... for the program in view
    fToolbarFile: String; // of the lists of classes and functions, without a project
    fPanelHeights: array[0..4] of Integer; // letters before the class mode
    fPendingFileChanges: TStringList; // file and what happened to it, while another dialog is open
    fTargetAsked: TStringList; // programs left for the compilation, or confirmed, in this session
    fTargetQueued: Boolean;
    fParserSet: TdevCompilerSet;      // what that compiler answered
    fUpdatePending: Boolean;
    fZoomDelta: Integer; // wheel turned towards the next zoom step
    fWelcomeScroll: TScrollBox;
    fWelcomeContent: TPanel;
    fWelcomeTiles: array of TWelcomeTile; // the welcome buttons, drawn by WelcomeTiles
    fEditorList: TEditorList;
    fPanelPalette: TPanelPalette;
    fInstanceTimer: TTimer; // polls devInstance for files from other starts
    fCurrentPageHint: String;
    fLogOutputRawData: TStringList;
    fCriticalSection: TCriticalSection; // protects fFilesToOpen
    fFilesToOpen: TStringList; // files to open on show
    function ParseToolParams(s: String): String;
    procedure BuildBookMarkMenus;
    procedure SetHints;
    procedure MRUClick(Sender: TObject);
    procedure CodeInsClick(Sender: TObject);
    procedure ToolItemClick(Sender: TObject);
    procedure FormDropFiles(Sender: TObject; const FileNames: array of String);
    procedure LogEntryProc(const Msg: String);
    procedure CompOutputProc(const _Line, _Col, _Unit, _Message: String);
    function MessagePage: integer;
    procedure CompEndProc;
    procedure CompSuccessProc;
    procedure RunEndProc;
    procedure AppException(Sender: TObject; E: Exception);
    procedure LoadText;
    procedure OpenUnit;
    function PrepareBuildEnvironment: Boolean;
    procedure SelectCompilerTarget(ForcedCompileTarget: TTarget);
    function BindExistingTarget(ForcedCompileTarget: TTarget = ctInvalid): Boolean;
    function PrepareForCompile(ForcedCompileTarget: TTarget = ctInvalid; AskTarget: Boolean = True): Boolean;
    function PrepareForClean(ForcedCompileTarget: TTarget = ctInvalid): Boolean;
    procedure ProjectWindowClose(Sender: TObject; var Action: TCloseAction);
    procedure BuildOpenWith;
    function InClassesToolbar(Statement: PStatement): Boolean;
    function SingleFileInView: String;
    procedure RebuildClassesToolbar;
    procedure PrepareDebugger;
    procedure DebugWindowsProgram(const Exe: String);
    procedure ClearCompileMessages;
    procedure ClearMessageControl;
    procedure UpdateClassBrowsing;
    function ParseParameters: Integer;
    //procedure Delphi Style

    //Procedure New Screen
    procedure GetProjectHistory;
    procedure AddFileRTB(RBName: TMemo; aFileName: string; aDirection: string);
    procedure OpenFileProject(s: string; AEncoding: TEncoding = nil);
    procedure ResizeWelcomeComponent;
    procedure SetHotkeyCaption(Panel: TPanel; const Caption: String);
    procedure ApplyPanelColors;
    procedure InstanceTimerTick(Sender: TObject);
    procedure InstanceFiles(Files: TStrings);


  private
    procedure PopupMenuItemAt(Item: TMenuItem; const P: TPoint);
    procedure FitToolbarDock(Data: PtrInt);
    procedure ForwardMenuClick(Sender: TObject);
  public
    procedure RequestUpdate(Data: PtrInt);
    procedure ZoomEditors(WheelDelta: Integer);
    procedure SetEditorsSize(Size, GutterSize: Integer);
    procedure SetClassMode(Value: Boolean);
    procedure LoadIcons;
    procedure QueueFitToolbars;
    procedure PinchEditors(Magnification: Double);
    procedure EvaluateInputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function EvaluateTyped: Boolean;
    procedure LayOutWelcomeRight;
    procedure EditorTabClose(Sender: TObject; Page: TTabSheet);
    procedure ReleaseTabImages; // before closing without FormClose (Halt)
    procedure CloseTabProc(Sender: TObject);
    procedure ScanActiveProject;
    function ProfiledProgram: String;
    function ProfileDataFile(const ProgramFile: String): String;
    function WindowsToolReady(const Tool: String; out Changed: Boolean): Boolean;
    procedure SelectParserTarget(const FileName: String; Rescan: Boolean = True);
    // The computer the program is for: the open project, or the file in the editor
    function TargetProgram(out FileName, ProgramName: String): Boolean;
    function CurrentTarget: TProgramTarget;
    procedure SetCurrentTarget(Target: TProgramTarget);
    function ProgramNeed(const FileName: String; out Reason: String): TWindowsNeed;
    function DecideTarget(Compiling: Boolean): Boolean;
    procedure QueueTargetQuestion;
    procedure ApplicationModalEnd(Sender: TObject);
    procedure NotifyPendingFiles(Data: PtrInt);
    procedure AskOpenedTarget(Data: PtrInt);
    procedure UpdateTargetSelector;
    procedure cmbTargetChange(Sender: TObject);
    function CurrentStandard(out Typed: Boolean): String;
    procedure UpdateStandardSelector;
    procedure cmbStandardChange(Sender: TObject);
    procedure UpdateCompilerList;
    function GetCompileTarget: TTarget;
    procedure UpdateAppTitle;
    procedure OpenCloseMessageSheet(Open: boolean);
    procedure OpenFile(const FileName: String; AEncoding: TEncoding = nil);
    procedure OpenFileList(List: TStringList; AEncoding: TEncoding = nil);
    procedure OpenProject(const s: String);
    function ConfirmProjectCommands(Project: TProject): Boolean;
    procedure GotoBreakpoint(const FileName: String; Line: integer);
    procedure RemoveActiveBreakpoints;
    procedure AddFindOutputItem(const line, col, filename, msg, keyword: String);
    procedure EditorSaveTimer(sender: TObject);
    procedure OnInputEvalReady(Ok: Boolean; const evalvalue: String);
    procedure SetStatusbarLineCol;
    procedure SetStatusbarMessage(const msg: String);

    // Hide variables
    property AutoSaveTimer: TTimer read fAutoSaveTimer write fAutoSaveTimer;
    property Compiler: TCompiler read fCompiler;
    property Project: TProject read fProject write fProject;
    property Debugger: TDebugger read fDebugger write fDebugger;
    property EditorList: TEditorList read fEditorList write fEditorList;
    property CurrentPageHint: String read fCurrentPageHint write fCurrentPageHint;
  end;

var
  MainForm: TMainForm;


implementation

uses
  ErrorLog, MacSupport, PageTabs, Math, IniFiles, Clipbrd, MultiLangSupport, Version, DataFrm, NewProjectFrm, AboutFrm, PrintFrm,
  CompOptionsFrm, EditorOptFrm, IncrementalFrm, EnviroFrm, SynEdit, SynEditKeyCmds, Types, FindFrm, ProjectTypes, devExec, NewTemplateFrm, FunctionSearchFrm,
  NewFunctionFrm, NewVarFrm, NewClassFrm, ProfileAnalysisFrm, FilePropertiesFrm, AddToDoFrm,
  ViewToDoFrm, CPUFrm, TipOfTheDayFrm, WindowListFrm, RemoveUnitFrm,
  ParamsFrm, ProcessListFrm, SynEditHighlighter, devPlatform, SynEditCompat, LCLProc,
  EditorPrint, PdfPrint, ToolRunner, ProgramExport, ProgramExportFrm, WindowsResources, crc, devInstance, PenguinTheme, FileCtrl;

{$R *.lfm}

procedure TMainForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // Try to close the current project. If it stays open (user says cancel), stop quitting
  if Assigned(fProject) then
    actCloseProjectExecute(Self);
  if Assigned(fProject) then begin
    Action := caNone;
    fUpdatePending := False;
    Exit;
  end;

  // Try to close all editors. If some are left open, stop quitting
  actCloseAllExecute(Self);
  if fEditorList.PageCount > 0 then begin
    Action := caNone;
    fUpdatePending := False;
    Exit;
  end;

  // A compile still running would call back into objects freed below
  fCompiler.StopAndWait;
  // So would a debugging session (it walks the editors when it stops)
  fDebugger.Stop;

  // Errors during this session: say where their report is
  if ErrorsLogged > 0 then
    if MessageDlg(Format(Lang[ID_MSG_ERRORLOG], [ErrorsLogged, ErrorLogFileName]), mtWarning, [mbYes, mbNo],
      0) = mrYes then
      OpenDocument(ErrorLogFileName);

  // Remember toolbar placement
  devData.LeftActivePage := LeftPageControl.ActivePageIndex;
  devData.ToolbarMainX := tbMain.Left;
  devData.ToolbarMainY := tbMain.Top;
  devData.ToolbarEditX := tbEdit.Left;
  devData.ToolbarEditY := tbEdit.Top;
  devData.ToolbarCompileX := tbCompile.Left;
  devData.ToolbarCompileY := tbCompile.Top;
  devData.ToolbarProjectX := tbProject.Left;
  devData.ToolbarProjectY := tbProject.Top;
  devData.ToolbarSpecialsX := tbSpecials.Left;
  devData.ToolbarSpecialsY := tbSpecials.Top;
  devData.ToolbarSearchX := tbSearch.Left;
  devData.ToolbarSearchY := tbSearch.Top;
  devData.ToolbarClassesX := tbClasses.Left;
  devData.ToolbarClassesY := tbClasses.Top;
  devData.ToolbarCompilersX := tbCompilers.Left;
  devData.ToolbarCompilersY := tbCompilers.Top;

  // Save left page control states
  devData.ProjectWidth := LeftPageControl.Width;
  devData.OutputHeight := fPreviousHeight;
  devData.ProjectFloat := Assigned(fProjectToolWindow) and fProjectToolWindow.Visible;
  devData.MessageFloat := Assigned(fReportToolWindow) and fReportToolWindow.Visible;

  // Remember window placement
  devData.WindowState.GetPlacement(Self);
  if Assigned(fProjectToolWindow) then
    devData.ProjectWindowState.GetPlacement(fProjectToolWindow);
  if Assigned(fReportToolWindow) then
    devData.ReportWindowState.GetPlacement(fReportToolWindow);

  try
    SaveOptions;
  except
    on E: Exception do begin
      Action := caNone;
      MessageDlg(Format(Lang[ID_ERR_SAVEFILE], [devData.INIFileName]) + LineEnding + E.Message,
        mtError, [mbOK], 0);
      Exit;
    end;
  end;

  if fUpdatePending and not LaunchUpdateInstaller then begin
    fUpdatePending := False;
    Action := caNone;
    MessageDlg(Lang[80017], mtError, [mbOK], 0);
    Exit;
  end;
  ReleaseTabImages;
  Action := caFree;
end;

// Freeing an image list makes its page controls drop their tab icons, and
// Lazarus' Qt5 backend then reads each tab's window. While the form is being
// destroyed, tabs that were never shown (hidden sheets) cannot get one any
// more, and that read is an access violation. Drop the icons while the form is
// still whole, right before it closes.
procedure TMainForm.ReleaseTabImages;
begin
  MessageControl.Images := nil;
  LeftPageControl.Images := nil;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  StopInstanceServer; // removes the socket
  Application.OnException := nil; // AppException is a method of this form
  Application.RemoveAsyncCalls(Self); // queued FitToolbarDock calls
  FreeAndNil(fFilesToOpen);
  FreeAndNil(fCriticalSection);
  FreeAndNil(fLogOutputRawData);
  FreeAndNil(fTools);
  FreeAndNil(fAutoSaveTimer);
  FreeAndNil(fEditorList);
  FreeAndNil(fCompiler);
  FreeAndNil(fTargetAsked);
  Application.RemoveOnModalEndHandler(ApplicationModalEnd);
  FreeAndNil(fPendingFileChanges);
  FreeAndNil(fParserSet);
  FreeAndNil(fDebugger);
  FreeAndNil(dmMain);
  devExecutor.Free; // sets itself to nil
  Lang.Free; // sets itself to nil
  DestroyOptions;
end;

procedure TMainForm.BuildBookMarkMenus;
var
  idx: integer;
  Text: String;
  Shortcutnumber: Word;
  GItem, TItem: TMenuItem;
begin
  Text := Lang[ID_MARKTEXT];
  ToggleBookMarksItem.Clear;
  GotoBookmarksItem.Clear;
  for idx := 1 to 9 do begin
    Shortcutnumber := Ord(inttostr(idx)[1]);

    TItem := TMenuItem.Create(ToggleBookmarksItem);
    TItem.Caption := format('%s &%d', [Text, idx]);
    TItem.OnClick := ToggleBookmarkClick;
    TItem.Tag := idx;
    TItem.ShortCut := ShortCut(Shortcutnumber, CommandShift);
    ToggleBookmarksItem.Add(TItem);

    GItem := TMenuItem.Create(GotoBookmarksItem);
    GItem.Caption := TItem.Caption;
    GItem.OnClick := GotoBookmarkClick;
    GItem.Tag := idx;
    GItem.ShortCut := ShortCut(Shortcutnumber, [ssAlt]);
    GotoBookmarksItem.Add(GItem);
  end;

  CloneMenu(ToggleBookmarksItem, TogglebookmarksPopItem);
  CloneMenu(GotoBookmarksItem, GotobookmarksPopItem);
end;

procedure TMainForm.SetHints;
var
  idx: integer;
begin
  for idx := 0 to pred(ActionList.ActionCount) do
    TCustomAction(ActionList.Actions[idx]).Hint := StripHotKey(TCustomAction(ActionList.Actions[idx]).Caption);
end;

procedure TMainForm.LoadText;
var
  len: integer;
begin
  // Set interface font
  Font.Name := devData.InterfaceFont;
  Font.Size := devData.InterfaceFontSize;

  // Welcome screen version, from the one place it is defined
  LabelNumVersion.Caption := DEVCPP_VERSION;

  // Menus
  FileMenu.Caption := Lang[ID_MNU_FILE];
  EditMenu.Caption := Lang[ID_MNU_EDIT];
  SearchMenu.Caption := Lang[ID_MNU_SEARCH];
  ViewMenu.Caption := Lang[ID_MNU_VIEW];
  ProjectMenu.Caption := Lang[ID_MNU_PROJECT];
  ExecuteMenu.Caption := Lang[ID_MNU_EXECUTE];
  ToolsMenu.Caption := Lang[ID_MNU_TOOLS];
  WindowsGameItem.Caption := Lang[80100];
  FormatMenu.Caption := Lang[ID_MNU_FORMATTING];
  WindowMenu.Caption := Lang[ID_MNU_WINDOW];
  HelpMenu.Caption := Lang[ID_MNU_HELP];

  // File menu
  mnuNew.Caption := Lang[ID_SUB_NEW];

  // New submenu
  NewFileBtn.Hint := Lang[ID_HINT_NEW];
  actNewSource.Caption := Lang[ID_ITEM_NEWSOURCE];
  actNewProject.Caption := Lang[ID_ITEM_NEWPROJECT];
  actNewTemplate.Caption := Lang[ID_ITEM_NEWTEMPLATE];
  actNewClass.Caption := Lang[ID_ITEM_NEWCLASS];

  // Top level
  actOpen.Caption := Lang[ID_ITEM_OPEN];
  actSave.Caption := Lang[ID_ITEM_SAVEFILE];
  actSaveAs.Caption := Lang[ID_ITEM_SAVEAS];
  actSaveProjectAs.Caption := Lang[ID_ITEM_SAVEASPROJECT];
  actSaveAll.Caption := Lang[ID_ITEM_SAVEALL];
  actClose.Caption := Lang[ID_ITEM_CLOSEFILE];
  actCloseProject.Caption := Lang[ID_ITEM_CLOSEPROJECT];
  actCloseAll.Caption := Lang[ID_ITEM_CLOSEALL];
  actFileProperties.Caption := Lang[ID_ITEM_PROPERTIES];

  // Import submenu

  // Exprt submenu
  ExportItem.Caption := Lang[ID_SUB_EXPORT];
  actExportHTML.Caption := Lang[ID_ITEM_EXPORTHTML];
  actExportRTF.Caption := Lang[ID_ITEM_EXPORTRTF];
  actExportTex.Caption := Lang[ID_ITEM_EXPORTTEX];
  actExportProject.Caption := Lang[ID_ITEM_EXPORTPROJECT];
  actExportProgram.Caption := Lang[80261];

  // Top level
  actPrint.Caption := Lang[ID_ITEM_PRINT];
  actPrintSU.Caption := Lang[ID_ITEM_PRINTSETUP];
  actHistoryClear.Caption := Lang[ID_ITEM_CLEARHISTORY];
  actExit.Caption := Lang[ID_ITEM_EXIT];

  actMsgCut.Caption := Lang[ID_ITEM_CUT];
  actMsgCopy.Caption := Lang[ID_ITEM_COPY];
  actMsgCopyAll.Caption := Lang[ID_ITEM_COPYALL];
  actMsgPaste.Caption := Lang[ID_ITEM_PASTE];
  actMsgSelAll.Caption := Lang[ID_ITEM_SELECTALL];
  actMsgSaveAll.Caption := Lang[ID_ITEM_SAVEALL];
  actMsgClear.Caption := Lang[ID_ITEM_CLEAR];

  // Edit menu
  actUndo.Caption := Lang[ID_ITEM_UNDO];
  actRedo.Caption := Lang[ID_ITEM_REDO];
  actCut.Caption := Lang[ID_ITEM_CUT];
  actCopy.Caption := Lang[ID_ITEM_COPY];
  actPaste.Caption := Lang[ID_ITEM_PASTE];
  actSelectAll.Caption := Lang[ID_ITEM_SELECTALL];
  actCodeCompletion.Caption := Lang[ID_ITEM_CODECOMPLETION];

  // Insert submenu
  actInsert.Caption := Lang[ID_TB_INSERT];
  DateTimeMenuItem.Caption := Lang[ID_ITEM_DATETIME];
  CommentHeaderMenuItem.Caption := Lang[ID_ITEM_COMMENTHEADER];

  // Top level
  actToggle.Caption := Lang[ID_TB_TOGGLE];
  actGoto.Caption := Lang[ID_TB_GOTO];

  actComment.Caption := Lang[ID_ITEM_COMMENTSELECTION];
  actUncomment.Caption := Lang[ID_ITEM_UNCOMMENTSELECTION];
  actToggleComment.Caption := Lang[ID_ITEM_TOGGLECOMMENT];
  actToggleCommentInline.Caption := Lang[ID_ITEM_TOGGLECOMMENTINLINE];
  actIndent.Caption := Lang[ID_ITEM_INDENTSELECTION];
  actUnindent.Caption := Lang[ID_ITEM_UNINDENTSELECTION];
  actCollapse.Caption := Lang[ID_ITEM_COLLAPSEALL];
  actUnCollapse.Caption := Lang[ID_ITEM_UNCOLLAPSEALL];
  actDuplicateLine.Caption := Lang[ID_ITEM_DUPLICATELINE];
  actDeleteLine.Caption := Lang[ID_ITEM_DELETELINE];
  actMoveSelUp.Caption := Lang[ID_ITEM_MOVESELUP];
  actMoveSelDown.Caption := Lang[ID_ITEM_MOVESELDOWN];

  // Search Menu
  actFind.Caption := Lang[ID_ITEM_FIND];
  actFindAll.Caption := Lang[ID_ITEM_FINDINALL];
  actReplace.Caption := Lang[ID_ITEM_REPLACE];
  actReplaceAll.Caption := Lang[ID_ITEM_REPLACEFILES];
  actSearchAgain.Caption := Lang[ID_ITEM_FINDNEXT];
  actRevSearchAgain.Caption := Lang[ID_ITEM_FINDPREV];
  actIncremental.Caption := Lang[ID_ITEM_INCREMENTAL];
  actGotoFunction.Caption := Lang[ID_ITEM_GOTOFUNCTION];
  actGotoLine.Caption := Lang[ID_ITEM_GOTO];

  // View Menu
  actProjectManager.Caption := Lang[ID_ITEM_PROJECTVIEW];
  actStatusbar.Caption := Lang[ID_ITEM_STATUSBAR];
  actSwapHeaderSource.Caption := Lang[ID_ITEM_SWAPHEADERSOURCE];
  actSwapEditor.Caption := Lang[ID_ITEM_SWAPEDITOR];

  // Toolbar submenu
  ToolBarsItem.Caption := Lang[ID_SUB_TOOLBARS];
  ToolMainItem.Caption := Lang[ID_TOOLMAIN];
  ToolEditItem.Caption := Lang[ID_TOOLEDIT];
  ToolSearchItem.Caption := Lang[ID_TOOLSEARCH];
  ToolCompileAndRunItem.Caption := Lang[ID_TOOLCOMPRUN];
  ToolProjectItem.Caption := Lang[ID_TOOLPROJECT];
  ToolSpecialsItem.Caption := Lang[ID_TOOLSPECIAL];
  ToolClassesItem.Caption := Lang[ID_LP_CLASSES];
  ToolCompilersItem.Caption := Lang[ID_TOOLCOMPILERS];

  // Top level
  actViewToDoList.Caption := Lang[ID_VIEWTODO_MENUITEM];
  FloatingPojectManagerItem.Caption := Lang[ID_ITEM_FLOATWINDOW];
  FloatingReportWindowItem.Caption := Lang[ID_ITEM_FLOATREPORT];

  // Project menu
  actProjectNew.Caption := Lang[ID_ITEM_NEWFILE];
  actProjectAdd.Caption := Lang[ID_ITEM_ADDFILE];
  actProjectRemove.Caption := Lang[ID_ITEM_REMOVEFILE];
  actProjectOptions.Caption := Lang[ID_ITEM_PROJECTOPTIONS];
  actProjectMakeFile.Caption := Lang[ID_ITEM_EDITMAKE];

  // Execute menu
  actCompile.Caption := Lang[ID_ITEM_COMP];
  actRun.Caption := Lang[ID_ITEM_RUN];
  actCompRun.Caption := Lang[ID_ITEM_COMPRUN];
  actRebuild.Caption := Lang[ID_ITEM_REBUILD];
  actExecParams.Caption := Lang[ID_ITEM_EXECPARAMS];
  actSyntaxCheck.Caption := Lang[ID_ITEM_SYNTAXCHECK];
  actSyntaxCheckFile.Caption := Lang[ID_ITEM_SYNTAXCHECKFILE];
  actClean.Caption := Lang[ID_ITEM_CLEAN];
  actProfile.Caption := Lang[ID_ITEM_PROFILE];
  actDebug.Caption := Lang[ID_ITEM_DEBUG];
  actGotoBreakPoint.Caption := Lang[ID_ITEM_GOTOBREAKPOINT];
  actBreakPoint.Caption := Lang[ID_ITEM_TOGGLEBREAK];
  actDeleteProfile.Caption := Lang[ID_ITEM_DELPROFINFORMATION];
  actAbortCompilation.Caption := Lang[ID_ITEM_ABORTCOMP];

  // Tools menu
  actCompOptions.Caption := Lang[ID_ITEM_COMPOPTIONS];
  actEnviroOptions.Caption := Lang[ID_ITEM_ENVIROOPTIONS];
  actEditorOptions.Caption := Lang[ID_ITEM_EDITOROPTIONS];
  actConfigTools.Caption := Lang[ID_ITEM_TOOLCONFIG];
  actConfigdevShortcuts.Caption := Lang[ID_ITEM_SHORTCUTSCONFIG];
  actPackageCheck.Caption := Lang[ID_ITEM_UPDATECHECK];

  // Formatter menu
  actAStyleFormatCurrentFile.Caption := Lang[ID_FORMATTER_FORMATCURFILE];
  actAStyleFormatOptions.Caption := Lang[ID_FORMATTER_MENU];
  actClangFormatCurrentFile.Caption := Lang[ID_FORMATTER_FORMATCURFILE];
  actClangFormatOptions.Caption := Lang[ID_FORMATTER_MENU];

  // Window menu
  actClassMode.Caption := Lang[80321];
  actClassMode.Hint := Lang[80322];
  if devData.FullScreen then
    actFullScreen.Caption := Lang[ID_ITEM_FULLSCRBACK]
  else
    actFullScreen.Caption := Lang[ID_ITEM_FULLSCRMODE];
  actNext.Caption := Lang[ID_ITEM_NEXT];
  actPrev.Caption := Lang[ID_ITEM_PREV];
  ListItem.Caption := Lang[ID_ITEM_LIST];

  // Help menu
  actHelp.Caption := Lang[ID_ITEM_HELPDEVCPP];
  OnlineHelpItem.Caption := Lang[80024];
  actAbout.Caption := Lang[ID_ITEM_ABOUT];
  actShowTips.Caption := Lang[ID_ITEM_TIP];

  // Debugging buttons
  actAddWatch.Caption := Lang[ID_ITEM_WATCHADD];
  actEditWatch.Caption := Lang[ID_ITEM_WATCHEDIT];
  actModifyWatch.Caption := Lang[ID_ITEM_MODIFYVALUE];
  actRemoveWatch.Caption := Lang[ID_ITEM_WATCHREMOVE];
  actNextLine.Caption := Lang[ID_ITEM_STEPNEXT];
  actStepLine.Caption := Lang[ID_ITEM_STEPINTO];
  actStepOver.Caption := Lang[ID_ITEM_STEPOVER];
  actWatchItem.Caption := Lang[ID_ITEM_WATCHITEMS];
  actStopExecute.Caption := Lang[ID_ITEM_STOPEXECUTION];
  actViewCPU.Caption := Lang[ID_ITEM_CPUWINDOW];
{$IFDEF DARWIN}
  ViewCPUBtn.Caption := 'CPU…'; // the native button has room for a short label
{$ENDIF}
  ClearallWatchPop.Caption := Lang[ID_ITEM_CLEARALL];
  actNextIns.Caption := Lang[ID_ITEM_NEXTINS];
  actStepIns.Caption := Lang[ID_ITEM_STEPINS];
  actSkipFunction.Caption := Lang[ID_ITEM_SKIPFUNCTION];

  // Project/Unit/Folder popup
  actUnitRemove.Caption := Lang[ID_POP_REMOVE];
  actUnitRename.Caption := Lang[ID_POP_RENAME];
  actUnitOpen.Caption := Lang[ID_POP_OPEN];
  actUnitClose.Caption := Lang[ID_POP_CLOSE];
  actProjectNewFolder.Caption := Lang[ID_POP_ADDFOLDER];
  actProjectRemoveFolder.Caption := Lang[ID_POP_REMOVEFOLDER];
  actProjectRenameFolder.Caption := Lang[ID_POP_RENAMEFOLDER];
  mnuOpenWith.Caption := Lang[ID_POP_OPENWITH];

  // Editor popup
  actGotoDeclEditor.Caption := Lang[ID_POP_GOTODECL];
  actGotoImplEditor.Caption := Lang[ID_POP_GOTOIMPL];
  actCloseAllButThis.Caption := Lang[ID_POP_CLOSEALLBUTTHIS];
  actOpenFolder.Caption := Lang[ID_POP_OPENCONTAINING];
  actAddToDo.Caption := Lang[ID_POP_ADDTODOITEM];

  // Class Browser Popup
  actBrowserGotoDeclaration.Caption := Lang[ID_POP_GOTODECL];
  actBrowserGotoDefinition.Caption := Lang[ID_POP_GOTOIMPL];
  actBrowserNewClass.Caption := Lang[ID_POP_NEWCLASS];
  actBrowserNewMember.Caption := Lang[ID_POP_NEWMEMBER];
  actBrowserNewVar.Caption := Lang[ID_POP_NEWVAR];
  mnuBrowserViewMode.Caption := Lang[ID_POP_VIEWMODE];
  actBrowserViewAll.Caption := Lang[ID_POP_VIEWALLFILES];
  actBrowserViewProject.Caption := Lang[ID_POP_VIEWPROJECT];
  actBrowserViewCurrent.Caption := Lang[ID_POP_VIEWCURRENT];
  actBrowserAddFolder.Caption := Lang[ID_POP_ADDFOLDER];
  actBrowserRemoveFolder.Caption := Lang[ID_POP_REMOVEFOLDER];
  actBrowserRenameFolder.Caption := Lang[ID_POP_RENAMEFOLDER];
  actBrowserShowInherited.Caption := Lang[ID_POP_SHOWINHERITED];

  // Message Control tabs
  CompSheet.Caption := Lang[ID_SHEET_COMP];
  cmbTarget.Hint := Lang[80250];
  cmbTarget.ShowHint := True;
  cmbStandard.Hint := Lang[80320];
  cmbStandard.ShowHint := True;
  cmbCompilers.Hint := Lang[80323];
  cmbCompilers.ShowHint := True;
  cmbClasses.Hint := Lang[80324];
  cmbClasses.ShowHint := True;
  cmbMembers.Hint := Lang[80325];
  cmbMembers.ShowHint := True;
  cmbTarget.Items.Text := Lang[80251] + LineEnding + TargetName(ptHost) + LineEnding + TargetName(ptWindows) +
    LineEnding + TargetName(ptOther); // in the order of TProgramTarget
  UpdateTargetSelector;
  LogSheet.Caption := Lang[ID_SHEET_COMPLOG];
  actShortenCompPaths.Caption := Lang[80025];
  Canvas.Font.Assign(Font); // room for the check box beside the log
  InfoGroupBox.Width := Max(156, Canvas.TextWidth(Lang[80025]) + 40);
  DebugSheet.Caption := Lang[ID_SHEET_DEBUG];
  FindSheet.Caption := Lang[ID_SHEET_FIND];
  CloseSheet.Caption := Lang[ID_SHEET_CLOSE];

  // Compiler Tab
  CompilerOutput.Columns[0].Caption := Lang[ID_COL_LINE];
  CompilerOutput.Columns[1].Caption := Lang[ID_COL_COL];
  CompilerOutput.Columns[2].Caption := Lang[ID_COL_FILE];
  CompilerOutput.Columns[3].Caption := Lang[ID_COL_MSG];

  // Resource Tab

  // Debug Tab
  lblSendCommandGdb.Caption := Lang[ID_DEB_SENDGDBCOMMAND];
{$IFDEF DARWIN}
  // The commands go to lldb
  lblSendCommandGdb.Caption := StringReplace(lblSendCommandGdb.Caption, 'GDB', 'LLDB', []);
{$ENDIF}
  lblEvaluate.Caption := Lang[ID_DEB_EVALUATE];

  // Adapt UI spacing to translation text length
  len := Canvas.TextWidth(lblSendCommandGdb.Caption);
  edGdbCommand.Left := len + 10;
  edGdbCommand.Width := DebugOutput.Width - len - 6;

  len := Canvas.TextWidth(lblEvaluate.Caption);
  EvaluateInput.Left := len + 10;
  EvaluateInput.Width := EvalOutput.Width - len - 6;

  // Find Results Tab
  FindOutput.Columns[0].Caption := '';
  FindOutput.Columns[1].Caption := Lang[ID_COL_LINE];
  FindOutput.Columns[2].Caption := Lang[ID_COL_COL];
  FindOutput.Columns[3].Caption := Lang[ID_COL_FILE];
  FindOutput.Columns[4].Caption := Lang[ID_COL_MSG];

  // Left page control
  LeftProjectSheet.Caption := Lang[ID_LP_PROJECT];
  LeftClassSheet.Caption := Lang[ID_LP_CLASSES];
  LeftDebugSheet.Caption := Lang[ID_SHEET_DEBUG];
  Canvas.Font.Assign(LeftPageControl.Font);
  Canvas.Font.Style := [fsBold];
  LeftPageControl.Constraints.MinWidth := Canvas.TextWidth(LeftProjectSheet.Caption) +
    Canvas.TextWidth(LeftClassSheet.Caption) + Canvas.TextWidth(LeftDebugSheet.Caption) + 84;

  //Welcome Screen
  ButtonNewDocument.Caption := Lang[ID_ITEM_NEWDOCUMENT];
  ButtonOpenDocument.Caption :=  Lang[ID_ITEM_OPENDOCUMENT];
  ButtonOptions.Caption :=  Lang[ID_EOPT_OPTIONS];
  ButtonChangeTheme.Caption :=  Lang[ID_ITEM_CHANGETHEME];
  ButtonChangeFont.Caption := Lang[ID_ITEM_CHANGEFONT];
  ButtonChangeLanguage.Caption := Lang[ID_ITEM_CHANGELANGUAGE];
  LabelWelcome.Caption := Lang[ID_WELCOME_TITLE];
  LabelVersion.Caption := Lang[ID_WELCOME_VERSION];
  LabelView.Caption := Lang[ID_WELCOME_VIEW];
  LabelDocumentation.Caption := Lang[ID_WELCOME_DOCUMENTATION];
  LabelHotkeys.Caption := Lang[ID_WELCOME_HOTKEYS];
  LabelOpen.Caption := Lang[ID_WELCOME_OPEN];
  LabelSave.Caption := Lang[ID_WELCOME_SAVE];
  LabelZoom.Caption := Lang[ID_WELCOME_ZOOM];
  LabelRun.Caption := Lang[ID_WELCOME_RUN];
  LabelCompile.Caption := Lang[ID_WELCOME_COMPILE];
  LabelClear.Caption := Lang[ID_WELCOME_CLOSE];

  // The keys come from the actions, so they always match the menus
  SetHotkeyCaption(PanelDescOpen, KeyText(actOpen.ShortCut));
  SetHotkeyCaption(PanelDescSave, KeyText(actSave.ShortCut));
  SetHotkeyCaption(PanelDescZoom, ZoomKeyText + ' + ' + Lang[ID_WELCOME_WHEEL]);
  SetHotkeyCaption(PanelDescRun, KeyText(actRun.ShortCut));
  SetHotkeyCaption(PanelDescCompile, KeyText(actCompile.ShortCut));
  SetHotkeyCaption(PanelDescClear, KeyText(actClose.ShortCut));
  ResizeWelcomeComponent; // the labels are placed by their width

  BuildBookMarkMenus;
  SetHints;
end;

procedure TMainForm.SetStatusbarLineCol;
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    Statusbar.Panels[0].Text := Format(Lang[ID_STATUSBARPLUS],
      [e.Text.CaretY,
       e.Text.DisplayXY.Column,
       e.Text.SelLength,
       e.Text.Lines.Count,
       Length(e.Text.Text)]) + ' ';

    Statusbar.Canvas.Font.Assign(Statusbar.Font);
    Statusbar.Panels[0].Width := Statusbar.Canvas.TextWidth(Statusbar.Panels[0].Text);
  end else begin
    StatusBar.Panels.BeginUpdate;
    try
      Statusbar.Panels[0].Text := '';
      Statusbar.Panels[1].Text := '';
      StatusBar.Panels[2].Text := '';
    finally
      StatusBar.Panels.EndUpdate; // redraw once
    end;
  end;
end;

procedure TMainForm.SetStatusbarMessage(const msg: String);
begin
  Statusbar.Panels[2].Text := msg;
end;

procedure TMainForm.ToggleBookmarkClick(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  with Sender as TMenuItem do
    if Assigned(e) then begin
      Checked := not Checked;
      if (Parent = ToggleBookmarksItem) then
        TogglebookmarksPopItem.Items[Tag - 1].Checked := Checked
      else
        TogglebookmarksItem.Items[Tag - 1].Checked := Checked;
      if Checked then
        e.Text.SetBookMark(Tag, e.Text.CaretX, e.Text.CaretY)
      else
        e.Text.ClearBookMark(Tag);
    end;
end;

procedure TMainForm.GotoBookmarkClick(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if assigned(e) then
    e.Text.GotoBookMark(TMenuItem(Sender).Tag);
end;

procedure TMainForm.OpenCloseMessageSheet(Open: boolean);
begin
  if Assigned(fReportToolWindow) then
    Exit;

  // Switch between open and close
  with MessageControl do
    if Open then
    begin
      Height := fPreviousHeight; // remember height
    end
    else begin
      Height := Height - CompSheet.Height; // only show the tab captions
      ActivePageIndex := -1;
    end;
  CloseSheet.TabVisible := Open;
  SplitterBottom.Visible := Open;
  Statusbar.Top := Self.ClientHeight;
end;

procedure TMainForm.MessageControlChange(Sender: TObject);
begin
  if MessageControl.ActivePage = CloseSheet then begin
    if Assigned(fReportToolWindow) then begin
      fReportToolWindow.Close;
      MessageControl.ActivePageIndex := 0;
    end else
      OpenCloseMessageSheet(false);
  end else
    OpenCloseMessageSheet(true);
end;

procedure TMainForm.MRUClick(Sender: TObject);
var
  s: String;
begin
  s := PMRUItem(dmMain.MRU[TMenuItem(Sender).Tag])^.FileName;

  OpenFileProject(s);
end;

procedure TMainForm.CodeInsClick(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.InsertString(dmMain.CodeInserts[TMenuItem(Sender).Tag].Line, TRUE);
end;

procedure TMainForm.ToolItemClick(Sender: TObject);
var
  idx: integer;
begin // TODO: ask on SO
  idx := (Sender as TMenuItem).Tag;

  with fTools.ToolList[idx]^ do
    devPlatform.ExecuteFile(ParseToolParams(Exec), ParseToolParams(Params), ParseToolParams(WorkDir));
end;

// Asks before opening a project that runs commands of its own when built or
// run (TProject.ListOwnCommands). The answer is kept in the user's settings,
// not in the project, for that project with exactly those commands.
function TMainForm.ConfirmProjectCommands(Project: TProject): Boolean;
var
  Lines: TStringList;
  Raw, Key, Hash: String;
begin
  Lines := TStringList.Create;
  try
    Project.ListOwnCommands(Lines, Raw);
    if Lines.Count = 0 then
      Exit(True);
    Key := IntToHex(crc32(0, PByte(PChar(Project.FileName)), Length(Project.FileName)), 8);
    Hash := IntToHex(crc32(0, PByte(PChar(Raw)), Length(Raw)), 8);
    if devData.ReadS('TrustedProjects', Key) = Hash then
      Exit(True);
    Result := MessageDlg(Format(Lang[ID_MSG_PROJECTCOMMANDS], [Lines.Text]), mtWarning, [mbYes, mbNo], 0) = mrYes;
    if Result then
      devData.Write('TrustedProjects', Key, Hash);
  finally
    Lines.Free;
  end;
end;

procedure TMainForm.OpenProject(const s: String);
var
  s2: String;
begin
  if Assigned(fProject) then begin
    // Already open. macOS also delivers command line files as dropped files.
    if SameFileName(ExpandFileName(s), ExpandFileName(fProject.FileName)) then
      Exit;
    if fProject.Name = '' then
      s2 := fProject.FileName
    else
      s2 := fProject.Name;
    if MessageDlg(format(Lang[ID_MSG_CLOSEPROJECTPROMPT], [s2]), mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      actCloseProject.Execute
    else
      exit;
    if Assigned(fProject) then Exit; // Save failed or the close was cancelled.
  end;

  // Only update class browser once
  ClassBrowser.BeginUpdate;
  try
    fProject := TProject.Create(s, DEV_INTERNAL_OPEN);
    if (fProject.FileName <> '') and not ConfirmProjectCommands(fProject) then begin
      actCloseProjectExecute(Self);
      Exit;
    end;
    if fProject.FileName <> '' then begin
      dmMain.RemoveFromHistory(s);

      // if project manager isn't open then open it
      if not devData.ShowLeftPages then
        actProjectManager.Execute;

      UpdateAppTitle;
      UpdateCompilerList;
      ScanActiveProject;
      MainPanel.Visible := False;
      QueueTargetQuestion;
    end else begin
      fProject.Free;
      fProject := nil;
    end;
  finally
    ClassBrowser.EndUpdate;
  end;
end;

procedure TMainForm.OpenFile(const FileName: String; AEncoding: TEncoding = nil);
var
  e: TEditor;
  UnitIndex: Integer;
begin
  UnitIndex := -1;
  if Assigned(fProject) then UnitIndex := fProject.GetUnitFromString(FileName);
  // Don't bother opening duplicates
  e := fEditorList.FileIsOpen(FileName);
  if Assigned(e) then begin
    if UnitIndex >= 0 then
      fProject.Units[UnitIndex].Editor := e;
    e.Activate;
    Exit;
  end;

  // Issue an error if it doesn't exist
  if not FileExists(FileName) then begin
    Application.MessageBox(PChar(Format(Lang[ID_ERR_FILENOTFOUND], [FileName])), PChar(Lang[ID_ERROR]),
      MB_ICONHAND);
    Exit;
  end;

  // Open the file in an editor
  e := fEditorList.NewEditor(FileName, UnitIndex >= 0, False, nil, AEncoding);
  if UnitIndex >= 0 then fProject.Units[UnitIndex].Editor := e;
  if Assigned(fProject) then begin
    if (not SameFileName(fProject.FileName, FileName)) and (UnitIndex < 0) then
      dmMain.RemoveFromHistory(FileName);
  end else begin
    dmMain.RemoveFromHistory(FileName);
  end;
  e.Activate;
  MainPanel.Visible := False;

  // Parse it after is has been shown so the user will not see random unpainted stuff for a while.
  if not Assigned(fProject) then
    SelectParserTarget(e.FileName);
    CppParser.ParseFile(e.FileName, e.InProject, True);
  QueueTargetQuestion;
end;

procedure TMainForm.OpenFileList(List: TStringList; AEncoding: TEncoding = nil);
var
  I: integer;
begin
  if List.Count = 0 then
    Exit;

  // Check if there is a project file inside the list
  for I := 0 to List.Count - 1 do begin
    if GetFileTyp(List[I]) = utPrj then begin
      OpenProject(List[I]); // open only the first found project
      Exit;
    end;
  end;

  // Didn't find a project? Open the whole list
  ClassBrowser.BeginUpdate;
  try
    fEditorList.BeginUpdate;
    try
      for I := 0 to List.Count - 1 do
      begin
        OpenFile(List[I], AEncoding); // open all files
      end;
    finally
      fEditorList.EndUpdate;
    end;
  finally
    ClassBrowser.EndUpdate;
  end;
end;

procedure TMainForm.AddFindOutputItem(const line, col, filename, msg, keyword: String);
var
  ListItem: TListItem;
begin
  ListItem := FindOutput.Items.Add;
  ListItem.Caption := '';
  ListItem.Data := Pointer(Length(keyword));
  ListItem.SubItems.Add(line);
  ListItem.SubItems.Add(col);
  ListItem.SubItems.Add(filename);
  ListItem.SubItems.Add(msg);
end;

function TMainForm.ParseToolParams(s: String): String;
const
  cEXEName = '<EXENAME>';
  cPrjName = '<PROJECTNAME>';
  cPrjFile = '<PROJECTFILE>';
  cPrjPath = '<PROJECTPATH>';
  cCurSrc = '<SOURCENAME>';
  cSrcPath = '<SOURCEPATH>';
  cDevVer = '<DEVCPPVERSION>';

  cDefault = '<DEFAULT>';
  cExecDir = '<EXECPATH>';
  cSrcList = '<SOURCESPCLIST>';
  cWordxy = '<WORDXY>';
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;

  // <DEFAULT>
  s := StringReplace(s, cDefault, devDirs.Default, [rfReplaceAll]);

  // <EXECPATH>
  s := Stringreplace(s, cExecDir, devDirs.Exec, [rfReplaceAll]);

  // <DEVCPPVERISON>
  s := StringReplace(s, cDevVer, DEVCPP_VERSION, [rfReplaceAll]);

  if assigned(fProject) then begin
    // <EXENAME>
    s := StringReplace(s, cEXEName, '"' + fProject.Executable + '"', [rfReplaceAll]);

    // <PROJECTNAME>
    s := StringReplace(s, cPrjName, fProject.Name, [rfReplaceAll]);

    // <PROJECTFILE>
    s := StringReplace(s, cPrjFile, fProject.FileName, [rfReplaceAll]);

    // <PROJECTPATH>
    s := StringReplace(s, cPrjPath, fProject.Directory, [rfReplaceAll]);

    if Assigned(e) then begin
      // <SOURCENAME>
      s := StringReplace(s, cCurSrc, e.FileName, [rfReplaceAll]);

      // <SOURCEPATH>
      s := StringReplace(s, cSrcPath, ExtractFilePath(e.FileName), [rfReplaceAll]);
    end;

    // <SOURCESPCLIST>
    s := StringReplace(s, cSrcList, fProject.ListUnitStr(' '), [rfReplaceAll]);
  end else if assigned(e) then begin
    // <EXENAME>
    s := StringReplace(s, cEXEName, '"' + ChangeFileExt(e.FileName, EXE_EXT) + '"', [rfReplaceAll]);

    // <PROJECTNAME>
    s := StringReplace(s, cPrjName, e.FileName, [rfReplaceAll]);

    // <PRJECTFILE>
    s := StringReplace(s, cPrjFile, e.FileName, [rfReplaceAll]);

    // <PROJECTPATH>
    s := StringReplace(s, cPrjPath, ExtractFilePath(e.FileName), [rfReplaceAll]);

    // <SOURCENAME>
    s := StringReplace(s, cCurSrc, e.FileName, [rfReplaceAll]);

    // <SOURCEPATH>
    s := StringReplace(s, cSrcPath, ExtractFilePath(e.FileName), [rfReplaceAll]);

    // <WORDXY>
    s := StringReplace(s, cWordXY, e.Text.WordAtCursor, [rfReplaceAll]);
  end;

  // clear unchanged macros

  if not assigned(fProject) then
    s := StringReplace(s, cSrcList, '', [rfReplaceAll]);

  if not assigned(e) then begin
    s := StringReplace(s, cCurSrc, '', [rfReplaceAll]);
    s := StringReplace(s, cWordXY, '', [rfReplaceAll]);
    // if no editor assigned return users default directory
    s := StringReplace(s, cSrcPath, devDirs.Default, [rfReplaceAll]);
  end;

  if not assigned(fProject) and not assigned(e) then begin
    s := StringReplace(s, cEXEName, '', [rfReplaceAll]);
    s := StringReplace(s, cPrjName, '', [rfReplaceAll]);
    s := StringReplace(s, cPrjFile, '', [rfReplaceAll]);
    s := StringReplace(s, cPrjPath, '', [rfReplaceAll]);
  end;

  Result := s;
end;

procedure TMainForm.CompOutputProc(const _Line, _Col, _Unit, _Message: String);
begin
  with CompilerOutput.Items.Add do begin
    Caption := _Line;
    SubItems.Add(_Col);
    SubItems.Add(GetRealPath(_Unit));
    SubItems.Add(_Message);
  end;

  // Update tab caption
  CompSheet.Caption := Lang[ID_SHEET_COMP] + ' (' + IntToStr(CompilerOutput.Items.Count) + ')'
end;

// An error nobody handled: besides the usual dialog, its backtrace goes to
// the terminal (with line numbers in the Debug build) and to the error
// report on the desktop (ErrorLog), so that a report of it says where it
// happened
procedure TMainForm.AppException(Sender: TObject; E: Exception);
begin
  try
    WriteLn(StdErr, 'Penguin cpp: ', E.ClassName, ': ', E.Message);
    DumpExceptionBackTrace(StdErr);
  except
    // no terminal to write to
  end;
  LogException(E);
  Application.ShowException(E);
end;

procedure TMainForm.CompEndProc;
var
  I: integer;
begin
  if not fCompiler.Succeeded then fCompSuccessAction := csaNone;
  // Close it if there's nothing to show
  if (CompilerOutput.Items.Count = 0) and devData.AutoCloseProgress then begin
    OpenCloseMessageSheet(FALSE)

    // Or open it if there is anything to show
  end else begin
    if (CompilerOutput.Items.Count > 0) then begin
      if MessageControl.ActivePage <> CompSheet then
        MessageControl.ActivePage := CompSheet;
    end;
    OpenCloseMessageSheet(TRUE);
  end;

  // Jump to problem location, sorted by significance
  if fCompiler.ErrorCount > 0 then begin

    // First try to find errors
    for I := 0 to CompilerOutput.Items.Count - 1 do begin

      // Caption equals the 'Line' column
      if not SameStr(CompilerOutput.Items[I].Caption, '') then begin

        if StartsStr('[Error]', CompilerOutput.Items[I].SubItems[2]) then begin

          // This item has a line number, proceed to set cursor properly
          CompilerOutput.Selected := CompilerOutput.Items[I];
          CompilerOutput.Selected.MakeVisible(False);
          CompilerOutputDblClick(CompilerOutput);
          Exit;
        end;
      end;
    end;

    // Then try to find warnings
    for I := 0 to CompilerOutput.Items.Count - 1 do begin
      if not SameStr(CompilerOutput.Items[I].Caption, '') then begin
        if StartsStr('[Warning]', CompilerOutput.Items[I].SubItems[2]) then begin
          CompilerOutput.Selected := CompilerOutput.Items[I];
          CompilerOutput.Selected.MakeVisible(False);
          CompilerOutputDblClick(CompilerOutput);
          Exit;
        end;
      end;
    end;

    // Then try to find anything with a line number...
    for I := 0 to CompilerOutput.Items.Count - 1 do begin
      if not SameStr(CompilerOutput.Items[I].Caption, '') then begin
        CompilerOutput.Selected := CompilerOutput.Items[I];
        CompilerOutput.Selected.MakeVisible(False);
        CompilerOutputDblClick(CompilerOutput);
        Exit;
      end;
    end;
  end;
end;

procedure TMainForm.CompSuccessProc;
var FollowUp: TCompSuccessAction;
begin
  FollowUp := fCompSuccessAction;
  fCompSuccessAction := csaNone;
  case FollowUp of
    csaRun: begin
        fCompiler.Run;
      end;
    csaDebug: begin
        actDebug.Execute;
      end;
    csaProfile: begin
        actProfile.Execute
      end;
  end;
end;

procedure TMainForm.RunEndProc;
begin
  if devExecutor.LastError <> '' then begin
    LogEntryProc('[Error] Cannot run program: ' + devExecutor.LastError);
    OpenCloseMessageSheet(True);
    MessageControl.ActivePage := LogSheet;
    fRunEndAction := reaNone;
    Exit;
  end;
  case fRunEndAction of
    reaProfile: begin
        if not Assigned(ProfileAnalysisForm) then
          ProfileAnalysisForm := TProfileAnalysisForm.Create(Self);
        ProfileAnalysisForm.Show;
      end;
  end;
  fRunEndAction := reaNone;
end;

procedure TMainForm.LogEntryProc(const Msg: String);
var
  BackSlashMsg: String;
begin
  // Keep original, but use backslash everywhere
  BackSlashMsg := StringReplace(Msg, '/', '\', [rfReplaceAll]);
  fLogOutputRawData.Add(BackSlashMsg);

  // Immediately add to UI component
  if devData.ShortenCompPaths then
    LogOutput.Lines.Add(ShortenLogOutput(BackSlashMsg))
  else
    LogOutput.Lines.Add(Msg);
end;

procedure TMainForm.ProjectViewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  pt: TPoint;
  Node: TTreeNode;
begin
  if not assigned(fProject) or devData.FullScreen then
    exit;

  pt := ProjectView.ClientToScreen(MousePos);
  Node := ProjectView.GetNodeAt(MousePos.X, MousePos.Y);
  if not assigned(Node) then
    exit;
  ProjectView.Selected := Node;

  // Is this the project node?
  if Node.Level = 0 then
    ProjectPopup.Popup(pt.x, pt.Y)

    // This is either a folder or a file
  else if Node.Data <> Pointer(-1) then begin
    BuildOpenWith;
    UnitPopup.Popup(pt.X, pt.Y);
  end else begin
    FolderPopup.Popup(pt.X, pt.Y);
  end;
  Handled := TRUE;
end;

procedure TMainForm.OpenUnit;
var
  Node: TTreeNode;
  i: integer;
  pt: TPoint;
  e: TEditor;
begin
  // Determine what node we have clicked on
  if Assigned(ProjectView.Selected) then
    Node := ProjectView.Selected
  else begin
    pt := ProjectView.ScreenToClient(Mouse.CursorPos);
    Node := ProjectView.GetNodeAt(pt.x, pt.y);
  end;

  // Open the file that belongs to said node
  if Assigned(Node) and (Node.Data <> Pointer(-1)) then begin

    // Do not accept the project node
    if (Node.Level >= 1) then begin
      i := PtrInt(Node.Data);

      // Only open the file if it hasn't been opened yet
      e := fEditorList.FileIsOpen(fProject.Units[i].FileName, TRUE);
      if not Assigned(e) then
        e := fProject.OpenUnit(i);

      // Activate it
      if Assigned(e) then
      begin
        e.Activate;
        MainPanel.Visible := False;
      end;
    end;
  end;
end;

procedure TMainForm.ProjectViewClick(Sender: TObject);
var
  e: TEditor;
begin
  if not Assigned(ProjectView.Selected) then
    Exit;
  if ProjectView.Selected.Data <> Pointer(-1) then
    OpenUnit
  else
  begin
    e := fEditorList.GetEditor;
    if Assigned(e) then
    begin
      e.Activate;
      MainPanel.Visible := False;
    end;
  end;
end;

procedure TMainForm.actNewSourceExecute(Sender: TObject);
var
  NewEditor: TEditor;
begin
  if Assigned(fProject) then begin
    if MessageDlg(Lang[ID_MSG_NEWFILE], mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
      actProjectNewExecute(Sender);
      exit;
    end;
  end;
  NewEditor := fEditorList.NewEditor('', False, True);
  NewEditor.InsertDefaultText;
  NewEditor.Activate;
  MainPanel.Visible := False;
end;

procedure TMainForm.actNewProjectExecute(Sender: TObject);
var
  s: String;
begin
  with TNewProjectForm.Create(nil) do try
    rbCpp.Checked := devData.DefCpp;
    rbC.Checked := not rbCpp.Checked;
    if ShowModal = mrOk then begin
      if cbDefault.Checked then
        devData.DefCpp := rbCpp.Checked;

      // Take care of the currently opened project
      if Assigned(fProject) then begin
        if fProject.Name = '' then
          s := fProject.FileName
        else
          s := fProject.Name;

        // Ask if the user wants to close the current one. If not, abort
        if MessageDlg(format(Lang[ID_MSG_CLOSECREATEPROJECT], [s]), mtConfirmation, [mbYes, mbNo], 0) = mrYes then
        begin
          actCloseProject.Execute;
          if Assigned(fProject) then Exit;
        end
        else
          Exit;
      end;

      // Ask the user where he wants to save
      with TSaveDialog.Create(nil) do try
        Filter := FLT_PROJECTS;
        InitialDir := devDirs.Default;
        FileName := edProjectName.Text + DEV_EXT; // guess initial name
        Options := Options + [ofOverwritePrompt];
        DefaultExt := 'dev';

        // The user pressed the OK key. Save initial copy to disk
        if Execute then begin
          s := FileName;

          // Create an empty project
          fProject := TProject.Create(s, edProjectName.Text);

          // Assign the selected template to it
          if not fProject.AssignTemplate(s, GetTemplate) then begin
            FreeAndNil(fProject);
            Application.MessageBox(PChar(Lang[ID_ERR_TEMPLATE]), PChar(Lang[ID_ERROR]), MB_OK or
              MB_ICONERROR);
            Exit;
          end;

          // Save project preferences to disk. Don't force save all editors yet
          fProject.SaveOptions;
          QueueTargetQuestion;
        end;
      finally
        MainPanel.Visible := False;
        Free;
      end;
    end;
  finally
    Free;
  end;
end;

procedure TMainForm.actNewTemplateExecute(Sender: TObject);
begin
  // change to save cur project as template maybe?
  with TNewTemplateForm.Create(Self) do begin
    TempProject := fProject;
    ShowModal;
  end;
end;

procedure TMainForm.actOpenExecute(Sender: TObject);
begin
  with TOpenDialog.Create(Self) do try
    Filter := BuildFilter([FLT_PROJECTS, FLT_CS, FLT_CPPS, FLT_HEADS]);
    Title := Lang[ID_NV_OPENFILE];
    Options := Options + [ofAllowMultiSelect];

    // Open all provided files; the encoding is detected (UTF-8, else Windows-1252)
    if Execute then
    begin
      OpenFileList(TStringList(Files), nil);

      MainPanel.Visible := False;
    end;
  finally
    Free;
  end;
end;

procedure TMainForm.actHistoryClearExecute(Sender: TObject);
begin
  dmMain.ClearHistory;
end;

procedure TMainForm.actSaveExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Save;
end;

procedure TMainForm.actSaveAsExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.SaveAs;
end;

procedure TMainForm.actSaveAllExecute(Sender: TObject);
var
  I: integer;
  e: TEditor;
begin
  // Pause the change notifier
  FileMonitor.BeginUpdate;
  try
    // Make changes to files
    if Assigned(fProject) then begin
      if not fProject.SaveAll then Exit;
      UpdateAppTitle;
      if CppParser.Statements.Count = 0 then // only scan entire project if it has not already been scanned...
        ScanActiveProject;
    end;

    // Make changes to files
    for I := 0 to pred(EditorList.PageCount) do begin
      e := fEditorList[I];
      if e.Text.Modified and not e.InProject then
        if not e.Save then
          Break;
    end;
  finally
    FileMonitor.EndUpdate;
  end;
end;

procedure TMainForm.actCloseExecute(Sender: TObject);
begin
  actCloseExecuteByTab(Sender);
end;

procedure TMainForm.actCloseExecuteByTab(Sender: TObject; CloseEditor:TEditor = nil);
var
  e: TEditor;
begin
  if CloseEditor = nil then
    e := fEditorList.GetEditor
  else
    e := CloseEditor;
  if Assigned(e) then
    fEditorList.CloseEditor(e);

  if fEditorList.PageCount = 0 then
  begin
    MainPanel.Visible := True;
    GetProjectHistory;
  end;
end;

procedure TMainForm.actCloseAllExecute(Sender: TObject);
begin
  ClassBrowser.BeginUpdate;
  try
    fEditorList.CloseAll; // PageControlChange triggers other UI updates
    if fEditorList.PageCount = 0 then
    begin
      MainPanel.Visible := True;
      GetProjectHistory;
    end;
  finally
    ClassBrowser.EndUpdate;
  end;
end;

procedure TMainForm.actCloseProjectExecute(Sender: TObject);
var
  s: String;
begin
  if not Assigned(fProject) then Exit;
  fCompSuccessAction := csaNone;
  fCompiler.StopAndWait;

  // Stop executing program
  actStopExecuteExecute(Self);

  // Only update file monitor once (and ignore updates)
  FileMonitor.BeginUpdate;
  try
    // TODO: should we save watches?
    if fProject.Modified then begin
      if fProject.Name = '' then
        s := fProject.FileName
      else
        s := fProject.Name;

      case MessageDlg(Format(Lang[ID_MSG_SAVEPROJECT], [s]), mtConfirmation, mbYesNoCancel, 0) of
        mrYes: begin
            if not fProject.SaveAll then Exit;
          end;
        mrNo: begin
            fProject.Modified := FALSE;
            fProject.SaveLayout;
          end;
      else
        Exit; // Cancel or no native dialog result: retain the project.
      end;
    end else
      fProject.SaveLayout; // always save layout, but not when SaveAll has been called

    // Remember it
    dmMain.AddtoHistory(fProject.FileName);

    // Only update class browser once
    ClassBrowser.BeginUpdate;
    try
      // Only update page control once
      fEditorList.BeginUpdate;
      try
        FreeandNil(fProject);
      finally
        fEditorList.EndUpdate;
      end;

      // Clear project browser
      ProjectView.Items.Clear;

      // Clear error browser
      ClearMessageControl;

      // The compiler keeps the project it built last
      fCompiler.Project := nil;

      // Clear class browser
      ClassBrowser.ProjectDir := '';
      CppParser.Reset;
      RebuildClassesToolbar; // its lists point to the statements just freed

      // Because fProject was assigned during editor closing, force update trigger again
      EditorPageControlLeft.OnChange(EditorPageControlLeft);
    finally
      ClassBrowser.EndUpdate;
    end;
  finally
    if not Assigned(fProject) then MainPanel.Visible := True;
    GetProjectHistory;
    FileMonitor.EndUpdate;
  end;
end;

procedure TMainForm.actExportHTMLExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if assigned(e) then
    e.ExportToHTML;
end;

procedure TMainForm.actExportRTFExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.ExportToRTF;
end;

procedure TMainForm.actExportTexExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.ExportToTEX;
end;

procedure TMainForm.actExportProjectExecute(Sender: TObject);
begin
  if assigned(fProject) then
    fProject.ExportToHTML;
end;

procedure TMainForm.actExportProgramUpdate(Sender: TObject);
var
  FileName, ProgramName: String;
begin
  TAction(Sender).Enabled := TargetProgram(FileName, ProgramName) and not fCompiler.Compiling;
end;

procedure TMainForm.actExportProgramExecute(Sender: TObject);
var
  Prog: TExportProgram;
  Tools: TExportTools;
  System: TExportSystem;
  Config: TWindowsGameConfig;
  I: Integer;
  Icon: String;
  Files: TStringList;

  procedure AddOther(const Name: String);
  begin
    if Name = '' then
      Exit;
    SetLength(Prog.OtherFiles, Length(Prog.OtherFiles) + 1);
    Prog.OtherFiles[High(Prog.OtherFiles)] := fProject.ResolvePath(Name);
  end;

  procedure AddResource(const Name: String);
  begin
    SetLength(Prog.Units, Length(Prog.Units) + 1);
    Prog.Units[High(Prog.Units)].FileName := fProject.ResolvePath(Name);
    Prog.Units[High(Prog.Units)].Resource := True;
    Prog.Units[High(Prog.Units)].Link := True;
  end;

  procedure AddFolder(const Name: String);
  begin
    SetLength(Prog.IncludeDirs, Length(Prog.IncludeDirs) + 1);
    Prog.IncludeDirs[High(Prog.IncludeDirs)] := fProject.ResolvePath(Name);
  end;

begin
  if not PrepareForCompile(ctInvalid, False) then // saves what is being edited
    Exit;
  Finalize(Prog);
  FillChar(Prog, SizeOf(Prog), 0);
  fCompiler.ExportFlags(Prog.CFlags, Prog.CppFlags, Prog.Libs);
  if Assigned(fProject) then begin
    if not fProject.SaveAll then
      Exit;
    Prog.MainFile := fProject.FileName;
    Prog.LinkCpp := fProject.Options.useGPP;
    Prog.OwnMakefile := fProject.Options.UseCustomMakefile;
    case fProject.Options.typ of
      dptGUI: Prog.Kind := ekWindow;
      dptStat: Prog.Kind := ekStatic;
      dptDyn: Prog.Kind := ekShared;
    else
      Prog.Kind := ekConsole;
    end;
    Prog.Name := ExtractFileName(fProject.Executable);
    if Prog.Kind in [ekConsole, ekWindow] then
      Prog.Name := ChangeFileExt(Prog.Name, '');
    for I := 0 to fProject.Units.Count - 1 do
      with fProject.Units[I] do
        if Compile and (GetFileTyp(FileName) in [utcSrc, utcppSrc]) then begin
          SetLength(Prog.Units, Length(Prog.Units) + 1);
          Prog.Units[High(Prog.Units)].FileName := fProject.ResolvePath(FileName);
          Prog.Units[High(Prog.Units)].Cpp := CompileCpp;
          Prog.Units[High(Prog.Units)].Link := Link;
          if OverrideBuildCmd then
            Prog.Units[High(Prog.Units)].Command := BuildCmd;
        end else if ActiveResource(fProject, I) then
          AddResource(FileName)
        else
          AddOther(FileName);
    for I := 0 to fProject.Options.ObjFiles.Count - 1 do
      if GetFileTyp(fProject.Options.ObjFiles[I]) = utResSrc then
        AddResource(fProject.Options.ObjFiles[I]);
    for I := 0 to fProject.Options.ResourceIncludes.Count - 1 do begin
      SetLength(Prog.ResourceDirs, I + 1);
      Prog.ResourceDirs[I] := fProject.ResolvePath(fProject.Options.ResourceIncludes[I]);
    end;
    if Prog.Kind in [ekConsole, ekWindow] then begin
      Icon := fProject.Options.Icon;
      if Icon <> '' then
        Icon := fProject.ResolvePath(Icon);
      if not FileExists(Icon) then
        Icon := '';
      if Icon <> '' then
        Icon := ExtractRelativePath(fProject.FileName, Icon);
      Files := TStringList.Create;
      try
        for I := 0 to High(Prog.Units) do
          if Prog.Units[I].Resource and SameText(ExtractFileExt(Prog.Units[I].FileName), RC_EXT) then
            Files.Add(ExtractRelativePath(fProject.FileName, Prog.Units[I].FileName));
        Prog.Script := ResourceScript(fProject.Options, fProject.Name, Icon, fProject.Directory, Files);
      finally
        Files.Free;
      end;
    end;
    AddOther(fProject.Options.Icon);
    AddOther(fProject.Options.PrivateResource);
    for I := 0 to fProject.Options.MakeIncludes.Count - 1 do
      AddOther(fProject.Options.MakeIncludes[I]);
    if Prog.OwnMakefile then
      AddOther(fProject.Options.CustomMakefile);
    for I := 0 to fProject.Options.Includes.Count - 1 do
      AddFolder(fProject.Options.Includes[I]);
    for I := 0 to fProject.Options.Libs.Count - 1 do
      if (fProject.Options.Libs[I] <> '') and (fProject.Options.Libs[I][1] <> '/') then
        Prog.Libs := Trim('"-L' + fProject.Options.Libs[I] + '" ' + Prog.Libs);
    Config := fProject.Options.WindowsGame;
  end else begin
    Prog.MainFile := fCompiler.SourceFile;
    Prog.Name := ChangeFileExt(ExtractFileName(Prog.MainFile), '');
    SetLength(Prog.Units, 1);
    Prog.Units[0].FileName := Prog.MainFile;
    Prog.Units[0].Cpp := GetFileTyp(Prog.MainFile) = utcppSrc;
    Prog.Units[0].Link := True;
    Prog.LinkCpp := Prog.Units[0].Cpp;
    Config := fCompiler.StandaloneConfig;
  end;

  FillChar(Tools, SizeOf(Tools), 0);
  if DeveloperToolsInstalled then
    Tools.Make := devCompilerSets.CompilationSet.makeName;
  if ResolveWindowsCompilers(Config, Tools.WindowsC, Tools.WindowsCpp) <> wgOK then
    Tools.WindowsC := ''
  else
  begin
    Tools.WindowsMake := WindowsMakeProgram(Config);
    Tools.Windres := ExtractFilePath(Tools.WindowsC) + 'x86_64-w64-mingw32-windres';
  end;
  case CurrentTarget of
    ptWindows: System := esWindows;
    ptOther: System := OtherUnix;
  else
    System := HostSystem;
  end;
  ExportProgram(Prog, System, Tools, devDirs.Exec, GetPrivateTempDir);
end;

// Lazarus' SynEdit has no printing: the file is laid out as a PDF and sent to
// CUPS, or saved where the user picks (see EditorPrint and PdfPrint)
procedure TMainForm.actPrintExecute(Sender: TObject);
var
  e: TEditor;
  Options: TEditorPrintOptions;
  Target, Error: String;
  SaveDialog: TSaveDialog;
begin
  e := fEditorList.GetEditor;
  if not Assigned(e) then
    Exit; // Action checks this...

  with TPrintForm.Create(Self) do try
    if ShowModal <> mrOk then
      Exit;

    Options.Title := ExtractFileName(e.FileName);
    Options.Colors := cbColors.Checked;
    Options.Highlight := cbHighlight.Checked;
    Options.WordWrap := cbWordWrap.Checked;
    Options.LineNumbers := rbLN.Checked or rbLNMargin.Checked;
    Options.LineNumbersInMargin := rbLNMargin.Checked;
    Options.SelectionOnly := cbSelection.Checked;
    Options.TabWidth := devEditor.TabSize;

    devData.PrintColors := cbColors.Checked;
    devData.PrintHighlight := cbHighlight.Checked;
    devData.PrintWordWrap := cbWordWrap.Checked;
    devData.PrintLineNumbers := rbLN.Checked;
    devData.PrintLineNumbersMargins := rbLNMargin.Checked;

    if SaveAsPDF then begin
      SaveDialog := TSaveDialog.Create(Self);
      try
        SaveDialog.Filter := Lang[ID_PRT_PDFFILES] + ' (*.pdf)|*.pdf';
        SaveDialog.DefaultExt := 'pdf';
        SaveDialog.Options := SaveDialog.Options + [ofOverwritePrompt];
        SaveDialog.InitialDir := ExtractFilePath(e.FileName);
        SaveDialog.FileName := ChangeFileExt(ExtractFileName(e.FileName), '.pdf');
        if not SaveDialog.Execute then
          Exit;
        Target := SaveDialog.FileName;
      finally
        SaveDialog.Free;
      end;
    end else begin
      // lp reads the file before it returns; the copy is removed below
      // Never the shared /tmp, where a name like this can be taken over
      Target := GetPrivateTempDir;
      if Target = '' then begin
        MessageDlg(Format(Lang[ID_PRT_FAILED], ['~/.cache/penguin-cpp/tmp']), mtError, [mbOK], 0);
        Exit;
      end;
      Target := Target + 'print-' + IntToStr(GetProcessID) + '.pdf';
    end;

    Screen.Cursor := crHourGlass;
    try
      try
        PrintEditorToPDF(e.Text, Options, Target);
      except
        on Ex: Exception do begin
          Screen.Cursor := crDefault;
          MessageDlg(Format(Lang[ID_PRT_FAILED], [Ex.Message]), mtError, [mbOK], 0);
          Exit;
        end;
      end;

      if SaveAsPDF then
        SetStatusbarMessage(Format(Lang[ID_PRT_SAVED], [Target]))
      else begin
        if PrintPDF(Target, PrinterName, Options.Title, seCopies.Value, Error, @RunPrintTool) then
          SetStatusbarMessage(Format(Lang[ID_PRT_SENT], [PrinterName]))
        else if Error <> '' then begin
          Screen.Cursor := crDefault;
          MessageDlg(Format(Lang[ID_PRT_FAILED], [Error]), mtError, [mbOK], 0);
        end;
        DeleteFile(Target);
      end;
    finally
      Screen.Cursor := crDefault;
    end;
  finally
    Free;
  end;
end;

// The desktop's printer settings (Mint, Ubuntu and Debian use
// system-config-printer)
procedure TMainForm.actPrintSUExecute(Sender: TObject);
begin
  if not ExecuteFile('system-config-printer', '', '') then
    MessageDlg(Lang[ID_PRT_NOSETUP], mtInformation, [mbOK], 0);
end;

procedure TMainForm.actExitExecute(Sender: TObject);
begin
  Close;
end;

procedure TMainForm.actUndoExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.Undo;
end;

procedure TMainForm.actRedoExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.Redo;
end;

procedure TMainForm.actCutExecute(Sender: TObject);
var
  e: TEditor;
  oldbottomline: integer;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    oldbottomline := e.Text.TopLine + e.Text.LinesInWindow;
    e.Text.CutToClipboard;
    if (e.Text.TopLine + e.Text.LinesInWindow) <> oldbottomline then
      e.Text.Repaint; // fix for repaint fail
  end;
end;

procedure TMainForm.actCopyExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CopyToClipboard;
end;

procedure TMainForm.actPasteExecute(Sender: TObject);
var
  e: TEditor;
  oldbottomline: integer;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    oldbottomline := e.Text.TopLine + e.Text.LinesInWindow;
    e.Text.PasteFromClipboard;
    if (e.Text.TopLine + e.Text.LinesInWindow) <> oldbottomline then
      e.Text.Repaint; // fix for repaint fail
  end;
end;

procedure TMainForm.actSelectAllExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if assigned(e) then
    e.Text.SelectAll;
end;

procedure TMainForm.actDeleteExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.ClearSelection;
end;

procedure TMainForm.actProjectManagerExecute(Sender: TObject);
begin
  // Hide/show this first, or otherwhise it'll show up to the left of ProjectToolWindow
  SplitterLeft.Visible := actProjectManager.Checked;
  if Assigned(fProjectToolWindow) then
    fProjectToolWindow.Close;
  LeftPageControl.Visible := actProjectManager.Checked;
  devData.ShowLeftPages := actProjectManager.Checked;
end;

procedure TMainForm.actStatusbarExecute(Sender: TObject);
begin
  devData.Statusbar := actStatusbar.Checked;
  Statusbar.Visible := actStatusbar.Checked;
  Statusbar.Top := Self.ClientHeight;
end;

procedure TMainForm.btnFullScrRevertClick(Sender: TObject);
begin
  actFullScreen.Execute;
end;

procedure TMainForm.actFullScreenExecute(Sender: TObject);
var
  Active: TWinControl;
begin
  // Remember focus
  Active := Screen.ActiveControl;

  devData.FullScreen := FullScreenModeItem.Checked;
  if devData.FullScreen then begin

    // Remember old window position
    FullScreenSavedBounds := BoundsRect;
    FullScreenSavedState := WindowState;

    // Hide stuff the user has hidden
    FullScreenModeItem.Caption := Lang[ID_ITEM_FULLSCRBACK];
    ToolbarDock.Visible := devData.ShowBars;
    WindowState := wsFullScreen;

    // Put hint in status bar
    SetStatusbarMessage(Format(Lang[ID_FULLSCREEN_MSGNEW], [ShortCutToText(actFullScreen.ShortCut),
      ShortCutToText(actShowBars.ShortCut)]));
  end else begin

    // Reset old window position
    WindowState := FullScreenSavedState;
    if WindowState = wsNormal then
      BoundsRect := FullScreenSavedBounds;

    // Reset captions etc
    FullScreenModeItem.Caption := Lang[ID_ITEM_FULLSCRMODE];
    ToolbarDock.Visible := TRUE;
  end;

  // Remember focus
  if Active.CanFocus then
    Active.SetFocus;
end;

procedure TMainForm.actNextExecute(Sender: TObject);
begin
  EditorList.SelectNextPage;
end;

procedure TMainForm.actPrevExecute(Sender: TObject);
begin
  EditorList.SelectPrevPage;
end;

procedure TMainForm.actCompOptionsExecute(Sender: TObject);
begin
  with TCompOptForm.Create(nil) do try
    if ShowModal = mrOk then
      UpdateCompilerList;
  finally
    Free;
  end;
end;

procedure TMainForm.actEditorOptionsExecute(Sender: TObject);
var
  I: integer;
  e1, e2: TEditor;
begin
  SetClassMode(False); // the size shown there is the normal one
  with TEditorOptForm.Create(nil) do try
    ShowModal;
    //if ShowModal = mrOk then begin

      // Apply editor options
      dmMain.UpdateHighlighter;
      for I := 0 to EditorList.PageCount - 1 do begin
        e1 := EditorList.Editors[i];
        if Assigned(e1) then begin
          devEditor.AssignEditor(e1.Text, e1.FileName);
          e1.InitCompletion;
        end;
      end;

      // The panels follow the scheme too (light or dark)
      ApplyPanelColors;

      // Repaint current editor to show new colors
      fEditorList.GetVisibleEditors(e1, e2);
      if Assigned(e1) then
        e1.Text.Repaint;
      if Assigned(e2) then
        e2.Text.Repaint;

      // Only do a lengthy reparse if completion options have changed
      if taCompletion in AccessedTabs then begin
        UpdateClassBrowsing;
        ScanActiveProject;
      end;
    //end;
  finally
    Free;
  end;
end;

procedure TMainForm.actConfigToolsExecute(Sender: TObject);
begin
  fTools.Edit;
end;

procedure TMainForm.actUnitRemoveExecute(Sender: TObject);
var
  idx: integer;
  node: TTreeNode;
begin
  if not assigned(fProject) then
    exit;
  // The selected files, last unit first: removing one renumbers those after
  // it. (Looping while something is selected hung on a selected folder.)
  for idx := fProject.Units.Count - 1 downto 0 do begin
    node := fProject.Units[idx].Node;
    if Assigned(node) and (node.Selected or node.MultiSelected) then
      if not fProject.RemoveEditor(idx, true) then
        exit;
  end;
end;

procedure TMainForm.actUnitRenameExecute(Sender: TObject);
var
  I, ProjIndex: integer;
  OldName, NewName, CurDir: String;
  e: TEditor;
begin
  if not assigned(fProject) then
    exit;
  if not assigned(ProjectView.Selected) or
    (ProjectView.Selected.Level < 1) then
    exit;

  if ProjectView.Selected.Data = Pointer(-1) then
    Exit;

  // Get the original name
  I := PtrInt(ProjectView.Selected.Data);
  OldName := fProject.Units[I].FileName;
  NewName := ExtractFileName(OldName);
  CurDir := ExtractFilePath(OldName);

  // Do we want to rename?
  if InputQuery(Lang[ID_RENAME], Lang[ID_MSG_FILERENAME], NewName) and (ExtractFileName(NewName) <> '') then begin

    NewName := ExpandFileto(NewName, CurDir);

    // Only continue if the user says so...
    if FileExists(NewName) and not SameFileName(OldName, NewName) then
      begin // don't remove when changing case for example
      if MessageDlg(Lang[ID_MSG_FILEEXISTS], mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin

        // Close the target file...
        e := fEditorList.FileIsOpen(NewName);
        if Assigned(e) and not fEditorList.CloseEditor(e) then
          Exit; // the user kept it

        // User didn't want to overwrite
      end else
        Exit;
    end;

    FileMonitor.BeginUpdate;
    try
      // Failed filesystem operations leave both the files and project references intact.
      if not RenameFile(OldName, NewName) then begin
        MessageDlg(Format(Lang[ID_ERR_RENAMEFILE], [OldName]), mtError, [mbOK], 0);
        Exit;
      end;
      projindex := fProject.Units.IndexOf(NewName);
      if (projindex <> -1) and (projindex <> I) then begin
        fProject.RemoveEditor(projindex, False);
        if projindex < I then Dec(I);
      end;
      fProject.SaveUnitAs(I, NewName);
      FileMonitor.UnMonitor(OldName);
      FileMonitor.Monitor(NewName);
    finally
      FileMonitor.EndUpdate;
    end;
  end;
end;

procedure TMainForm.actUnitOpenExecute(Sender: TObject);
var
  I: integer;
  e: TEditor;
begin
  if not Assigned(fProject) then
    Exit;
  if not Assigned(ProjectView.Selected) or (ProjectView.Selected.Level < 1) then
    Exit;
  if ProjectView.Selected.Data = Pointer(-1) then
    Exit;

  I := PtrInt(ProjectView.Selected.Data);
  e := fEditorList.FileIsOpen(fProject.Units[I].FileName, TRUE);
  if Assigned(e) then
    e.Activate
  else
    fProject.OpenUnit(I);
end;

procedure TMainForm.actUnitCloseExecute(Sender: TObject);
var
  e: TEditor;
begin
  // A file, not the project (Data nil) or a folder (Data -1)
  if Assigned(fProject) and Assigned(ProjectView.Selected) and (ProjectView.Selected.Level >= 1) and
    (ProjectView.Selected.Data <> Pointer(-1)) then begin
    e := fEditorList.FileIsOpen(fProject.Units[PtrInt(ProjectView.Selected.Data)].FileName, TRUE);
    if Assigned(e) then
      fEditorList.CloseEditor(e);
  end;
end;

procedure TMainForm.actPackageCheckExecute(Sender: TObject);
begin
  if ShowUpdateCheck then RequestUpdate(0);
end;

procedure TMainForm.RequestUpdate(Data: PtrInt);
begin
  fUpdatePending := True;
  Close;
end;

procedure TMainForm.actAboutExecute(Sender: TObject);
begin
  with TAboutForm.Create(Self) do begin
    ShowModal;
  end;
end;

procedure TMainForm.actProjectNewExecute(Sender: TObject);
var
  Index: integer;
  FolderNode: TTreeNode;
  NewEditor: TEditor;
begin
  if not Assigned(fProject) then
    Exit;
  if Assigned(ProjectView.Selected) and (ProjectView.Selected.Data = Pointer(-1)) then
    FolderNode := ProjectView.Selected
  else
    FolderNode := fProject.Node;
  Index := fProject.NewUnit(False, FolderNode);
  NewEditor := fProject.OpenUnit(Index);
  if Assigned(NewEditor) then begin
    NewEditor.Activate;
    NewEditor.Text.Modified := True;
  end;
end;

procedure TMainForm.actProjectAddExecute(Sender: TObject);
var
  idx: integer;
  FolderNode: TTreeNode;
begin
  if not Assigned(fProject) then
    Exit;

  // Let the user point to a file
  with TOpenDialog.Create(nil) do try
    Title := Lang[ID_NV_OPENADD];
    Filter := BuildFilter([FLT_CS, FLT_CPPS, FLT_HEADS]);
    Options := Options + [ofAllowMultiSelect];

    // If sucessful, add to selected node
    if Execute then begin
      if Assigned(ProjectView.Selected) and (ProjectView.Selected.Data = Pointer(-1)) then
        FolderNode := ProjectView.Selected
      else
        FolderNode := fProject.Node;

      // Add all files
      for idx := 0 to Files.Count - 1 do begin
        fProject.AddUnit(Files[idx], FolderNode, false); // add under folder
        CppParser.AddFileToScan(Files[idx], true);
      end;

      // Rebuild project tree and parse
      fProject.RebuildNodes;
      CppParser.ParseFileList;
    end;
  finally
    Free;
  end;
end;

{ end XXXKF changed }

procedure TMainForm.actProjectRemoveExecute(Sender: TObject);
var
  I: integer;
begin
  with TRemoveUnitForm.Create(MainForm) do begin

    // Add list of project files
    for i := 0 to fProject.Units.Count - 1 do
      UnitList.Items.Add(fProject.Units[i].FileName);

    ShowModal;
  end;
end;

procedure TMainForm.actProjectOptionsExecute(Sender: TObject);
begin
  if Assigned(fProject) then begin
    if fProject.ShowOptions = mrOk then begin
      UpdateAppTitle;
      UpdateCompilerList;
    end;
  end;
end;

procedure TMainForm.actProjectSourceExecute(Sender: TObject);
begin
  if assigned(fProject) then
    OpenFile(fProject.FileName);
end;

procedure TMainForm.actFindExecute(Sender: TObject);
var
  e: TEditor;
  s: String;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin

    // Create it when needed!
    if not Assigned(FindForm) then
      FindForm := TFindForm.Create(Self);

    s := e.Text.SelText;
    if s = '' then
      s := e.Text.WordAtCursor;

    FindForm.TabIndex := 0;
    FindForm.cboFindText.Text := s;
    FindForm.Show;
  end;
end;

procedure TMainForm.actFindAllExecute(Sender: TObject);
var
  e: TEditor;
  s: String;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin

    // Create it when needed!
    if not Assigned(FindForm) then
      FindForm := TFindForm.Create(Self);

    s := e.Text.SelText;
    if s = '' then
      s := e.Text.WordAtCursor;

    FindForm.TabIndex := 1;
    FindForm.cboFindText.Text := s;
    FindForm.Show;
  end;
end;

procedure TMainForm.actReplaceExecute(Sender: TObject);
var
  e: TEditor;
  s: String;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin

    // Create it when needed!
    if not Assigned(FindForm) then
      FindForm := TFindForm.Create(Self);

    s := e.Text.SelText;
    if s = '' then
      s := e.Text.WordAtCursor;

    FindForm.TabIndex := 2;
    FindForm.cboFindText.Text := s;
    FindForm.Show;
  end;
end;

procedure TMainForm.actReplaceAllExecute(Sender: TObject);
var
  e: TEditor;
  s: String;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin

    // Create it when needed!
    if not Assigned(FindForm) then
      FindForm := TFindForm.Create(Self);

    s := e.Text.SelText;
    if s = '' then
      s := e.Text.WordAtCursor;

    FindForm.TabIndex := 3;
    FindForm.cboFindText.Text := s;
    FindForm.Show;
  end;
end;

procedure TMainForm.actGotoLineExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.GotoLine;
end;

function TMainForm.GetCompileTarget: TTarget;
var
  ActiveEditor: TEditor;
begin
  ActiveEditor := fEditorList.GetEditor;
  if not Assigned(ActiveEditor) then begin
    if Assigned(fProject) then Exit(ctProject);
    Exit(ctNone);
  end;

  if not Assigned(fProject) then Exit(ctFile);
  if ActiveEditor.InProject or (ActiveEditor.FileName = fProject.MakeFileName) then
    Exit(ctProject);
  Result := ctFile;
end;

procedure TMainForm.SelectCompilerTarget(ForcedCompileTarget: TTarget);
begin
  fCompiler.Project := nil;
  fCompiler.SourceFile := '';
  fCompiler.CompilerSet := devCompilerSets.CompilationSet;
  if ForcedCompileTarget <> ctInvalid then
    fCompiler.Target := ForcedCompileTarget
  else
    fCompiler.Target := GetCompileTarget;
end;

function TMainForm.PrepareBuildEnvironment: Boolean;
begin
  Result := False;
  ClearCompileMessages;

  // always show compilation log (no intrusive windows anymore)
  if devData.ShowProgress then begin
    OpenCloseMessageSheet(True);
    MessageControl.ActivePage := LogSheet;
  end;

  // No compiler at all (gcc not installed): the compiler would be nil
  if not Assigned(devCompilerSets.CompilationSet) then begin
    MessageDlg(Lang[ID_ERR_NOCOMPILER], mtError, [mbOK], 0);
    Exit; // returns false
  end;

  // Set PATH variable (not overriden by SetCurrentDir)
  if devCompilerSets.CompilationSet.BinDir.Count > 0 then
    SetPath(devCompilerSets.CompilationSet.BinDir[0])
  else begin
    LogEntryProc(Format(Lang[ID_LOG_NOBINDIRABORT], [devCompilerSets.CompilationSet.Name]));
    Exit; // returns false
  end;

  Result := True;
end;

function TMainForm.BindExistingTarget(ForcedCompileTarget: TTarget = ctInvalid): Boolean;
var
  ActiveEditor: TEditor;
begin
  Result := False;
  SelectCompilerTarget(ForcedCompileTarget);
  case fCompiler.Target of
    ctFile: begin
      ActiveEditor := fEditorList.GetEditor;
      if not Assigned(ActiveEditor) then Exit;
      fCompiler.SourceFile := ActiveEditor.FileName;
    end;
    ctProject: begin
      if not Assigned(fProject) then Exit;
      fCompiler.Project := fProject;
    end;
    else Exit;
  end;
  Result := True;
end;

function TMainForm.PrepareForCompile(ForcedCompileTarget: TTarget = ctInvalid; AskTarget: Boolean = True): Boolean;
var
  i: Integer;
  e: TEditor;
begin
  Result := False;

  if not PrepareBuildEnvironment then Exit;
  SelectCompilerTarget(ForcedCompileTarget);
  case fCompiler.Target of
    ctInvalid: begin
        Exit;
      end;
    ctNone: begin
        LogEntryProc(Lang[ID_LOG_NOTHINGABORT]);
        Exit;
      end;
    ctFile: begin
        e := fEditorList.GetEditor;
        if not Assigned(e) then
        begin
          ProjectViewClick(nil);
          e := fEditorList.GetEditor;
        end;

        if (not Assigned(e)) or (not e.Save) then
          Exit;

        fCompiler.SourceFile := e.FileName;
      end;
    ctProject: begin
        fCompiler.Project := fProject;

        // Save all files that are in a project
        if not fProject.SaveUnits then
          Exit;
        UpdateAppTitle;
        if CppParser.Statements.Count = 0 then // only scan entire project if it has not already been scanned...
          ScanActiveProject;

        // Check if saves have been succesful
        for i := 0 to EditorList.PageCount - 1 do begin // check if saving failed
          e := fEditorList.Editors[i];
          if e.InProject and e.Text.Modified then
            Exit;
        end;

      end;
  end;

  Result := not AskTarget or DecideTarget(True);
end;

function TMainForm.PrepareForClean(ForcedCompileTarget: TTarget = ctInvalid): Boolean;
begin
  Result := PrepareBuildEnvironment;
  if not Result then Exit;
  Result := BindExistingTarget(ForcedCompileTarget);
  if fCompiler.Target = ctNone then
    LogEntryProc(Lang[ID_LOG_NOTHINGABORT]);
end;

procedure TMainForm.StartCompilation(Rebuild: Boolean; FollowUp: TCompSuccessAction);
begin
  actStopExecuteExecute(nil);
  if fCompiler.Compiling then begin
    MessageDlg(Lang[ID_MSG_ALREADYCOMP], mtInformation, [mbOK], 0);
    Exit;
  end;
  fCompSuccessAction := csaNone;
  if not PrepareForCompile then Exit;
  fCompSuccessAction := FollowUp;
  try
    if Rebuild then begin
      if not fCompiler.RebuildAll then fCompSuccessAction := csaNone;
    end else if not fCompiler.Compile then fCompSuccessAction := csaNone;
  finally
    if not fCompiler.Compiling then fCompSuccessAction := csaNone;
  end;
end;

procedure TMainForm.actCompileExecute(Sender: TObject);
begin
  StartCompilation(False, csaNone);
end;

procedure TMainForm.actRunExecute(Sender: TObject);
begin
  actStopExecuteExecute(nil);
  if fCompiler.Compiling then begin
    MessageDlg(Lang[ID_MSG_ALREADYCOMP], mtInformation, [mbOK], 0);
    Exit;
  end;
  if not BindExistingTarget then
    Exit;
  fCompiler.Run;
end;

procedure TMainForm.actCompRunExecute(Sender: TObject);
begin
  StartCompilation(False, csaRun);
end;

procedure TMainForm.actRebuildExecute(Sender: TObject);
begin
  StartCompilation(True, csaNone);
end;

procedure TMainForm.actClangFormatCurrentFileExecute(Sender: TObject);
var
  e: TEditor;
  OldCaretXY: TBufferCoord;
  OldTopLine: integer;
begin
  if devFormatterClang.Validate then begin
    e := fEditorList.GetEditor;
    if Assigned(e) then begin
      // Save for undo list creation
      OldTopLine := e.Text.TopLine;
      OldCaretXY := e.Text.CaretXY;

      devFormatterClang.FormatMemory(e, devFormatterClang.FullCommand);

      // Attempt to not scroll view
      e.Text.TopLine := OldTopLine;
      e.Text.CaretXY := OldCaretXY;
    end;
  end else
    MessageDlg(Lang[ID_FORMATTER_CLANG_NOTVALID], mtWarning, [mbOK], 0);
end;

procedure TMainForm.actClangFormatOptionsExecute(Sender: TObject);
begin
  devFormatterClang.ExecFromOpt := false;
  with TClangFormatterOptionsForm.Create(nil) do try
    if ShowModal = mrOk then begin
    end;
  finally
    Free;
  end;
  if devFormatterClang.ExecFromOpt then
    actClangFormatCurrentFileExecute(Sender);
end;

procedure TMainForm.actCleanExecute(Sender: TObject);
begin
  actStopExecuteExecute(nil);
  if fCompiler.Compiling then begin
    MessageDlg(Lang[ID_MSG_ALREADYCOMP], mtInformation, [mbOK], 0);
    Exit;
  end;
  if not PrepareForClean then
    Exit;
  fCompiler.Clean;
end;

procedure TMainForm.PrepareDebugger;
begin
  fDebugger.Stop;

  // Clear logs
  DebugOutput.Clear;
  EvalOutput.Clear;

  // Restore when no watch vars are shown
  fDebugger.LeftPageIndexBackup := MainForm.LeftPageControl.ActivePageIndex;

  // Focus on the debugging buttons
  LeftPageControl.ActivePage := LeftDebugSheet;
  MessageControl.ActivePage := DebugSheet;
  OpenCloseMessageSheet(True);

  // Reset watch vars
  fDebugger.DeleteWatchVars(false);
  LayoutDebugControls(nil);
end;

// LLDB comes with LLVM, not with GCC MinGW-w64. The user can
// go to the compatibility window to change it, or leave it and get the error.
// Changed: the program must be built again with the new choice
function TMainForm.WindowsToolReady(const Tool: String; out Changed: Boolean): Boolean;
begin
  Changed := False;
  Result := not fCompiler.WindowsActive or (fCompiler.WindowsTool(Tool) <> '');
  if Result then Exit;
  if QuestionDlg(Lang[80100], Lang[80114], mtWarning, [mrYes, Lang[80115], 'IsDefault', mrNo, Lang[80116], 'IsCancel'],
    0) = mrYes then begin
    actStopExecuteExecute(nil);
    WindowsGameClick(nil);
    if not fCompiler.SelectCompatibility then Exit;
    Result := not fCompiler.WindowsActive or (fCompiler.WindowsTool(Tool) <> '');
    Changed := Result;
  end;
  if not Result then
    MessageDlg(Lang[80113], mtError, [mbOK], 0);
end;

// The program runs in its terminal as with F11, waiting for the debugger
procedure TMainForm.DebugWindowsProgram(const Exe: String);
var
  Port: Integer;
  Adapter: String;
begin
  Adapter := fCompiler.WindowsTool('lldb-dap');
  if devExecutor.Running then
    devExecutor.Reset;
  PrepareDebugger;
  if fDebugger.StartWindows(Exe, Adapter, Port) then
    fCompiler.RunWindowsGame(Port);
end;

procedure TMainForm.actDebugExecute(Sender: TObject);
var
  e: TEditor;
  filepath: String;
  DebugEnabled, StripEnabled, Changed: boolean;
begin
  if not BindExistingTarget or not fCompiler.SelectCompatibility then Exit;
  if not WindowsToolReady('lldb-dap', Changed) then Exit;
  if Changed then begin
    StartCompilation(True, csaDebug); Exit;
  end;
  case GetCompileTarget of
    ctProject: begin
        // Check if we enabled proper options
        DebugEnabled := fProject.GetCompilerOption('-g3') <> 0;
        StripEnabled := fProject.GetCompilerOption('-s') <> 0;

        // Ask the user if he wants to enable debugging...
        if (not DebugEnabled or StripEnabled) and (MessageDlg(Lang[ID_MSG_NODEBUGSYMBOLS], mtConfirmation, [mbYes,
          mbNo], 0) = mrYes) then begin

          // Enable debugging, disable stripping
          fProject.SetCompilerOption('-g3', 1);
          fProject.SetCompilerOption('-s', 0);

          StartCompilation(True, csaDebug);
          Exit;
        end;

        // Did we compile?
        if not FileExists(fProject.Executable) then begin
          if MessageDlg(Lang[ID_ERR_PROJECTNOTCOMPILEDSUGGEST], mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
            actCompileExecute(nil);
          end;
          exit;
        end;

        // Did we choose a host application for our DLL?
        if fProject.Options.typ = dptDyn then begin
          if fProject.Options.HostApplication = '' then begin
            MessageDlg(Lang[ID_ERR_HOSTMISSING], mtWarning, [mbOK], 0);
            exit;
          end else if not FileExists(fProject.Options.HostApplication) then begin
            MessageDlg(Lang[ID_ERR_HOSTNOTEXIST], mtWarning, [mbOK], 0);
            exit;
          end;
        end;

        if fCompiler.WindowsActive then begin
          DebugWindowsProgram(fProject.Executable); Exit;
        end;

        // Reset UI, remove invalid breakpoints
        PrepareDebugger;

        // A library runs inside its host program
        filepath := fProject.Executable;
        if fProject.Options.typ = dptDyn then
          fDebugger.Start(fProject.Options.HostApplication, fProject.Options.CmdLineArgs, ExtractFileDir(filepath))
        else
          fDebugger.Start(filepath, fProject.Options.CmdLineArgs, ExtractFileDir(filepath));
      end;
    ctFile: begin
        // Check if we enabled proper options
        with devCompilerSets.CompilationSet do begin
          DebugEnabled := GetOption('-g3') <> 0;
          StripEnabled := GetOption('-s') <> 0;
        end;

        // Ask the user if he wants to enable debugging...
        if (not DebugEnabled or StripEnabled) and (MessageDlg(Lang[ID_MSG_NODEBUGSYMBOLS], mtConfirmation, [mbYes,
          mbNo], 0) = mrYes) then begin

          // Enable debugging, disable stripping
          with devCompilerSets.CompilationSet do begin
            SetOption('-g3', 1);
            SetOption('-s', 0);
          end;

          // Save changes to compiler set
          devCompilerSets.SaveSet(devCompilerSets.CompilationSetIndex);

          StartCompilation(True, csaDebug);
          Exit;
        end;

        e := fEditorList.GetEditor;
        if Assigned(e) then begin

          // Did we compile?
          if not FileExists(fCompiler.SourceExecutable) then begin
            if MessageDlg(Lang[ID_ERR_SRCNOTCOMPILEDSUGGEST], mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
              StartCompilation(False, csaDebug);
            end;
            Exit;
          end;

          // Did we save?
          if e.Text.Modified then // if file is modified
            if not e.Save then // save it first
              Exit;

          if fCompiler.WindowsActive then begin
            DebugWindowsProgram(fCompiler.SourceExecutable); Exit;
          end;
          PrepareDebugger;

          filepath := ChangeFileExt(e.FileName, EXE_EXT);
          fDebugger.Start(filepath, fCompiler.RunParams, ExtractFileDir(filepath));
        end;
      end;
    ctNone: Exit;
  end;
  // The debugger pauses at the start of main, sets the breakpoints, and
  // evaluates the watches at every stop
end;

procedure TMainForm.actEnviroOptionsExecute(Sender: TObject);
var
  TabIndex: integer;
begin
  TabIndex := 0;
  if (Sender = ButtonChangeTheme) or (Sender = ButtonChangeFont) then
    TabIndex := 4;
  if (Sender = ButtonChangeLanguage) then
    TabIndex := 0;

  with TEnviroForm.Create(nil) do try
    PagesMain.TabIndex := TabIndex;
    if ShowModal = mrOk then begin
      // Update pagecontrol
      EditorList.SetPreferences(devData.MsgTabs, devData.MultiLineTab);

      // Update fullscreen options
      if devData.FullScreen then
        ToolbarDock.Visible := devData.ShowBars;

      // Pick new language if we have to (long process)
      if devData.LangChange then begin
        Lang.SetLang(devData.Language);
        LoadText;
      end;

      Shortcuts.Filename := devDirs.Config + DEV_SHORTCUTS_FILE;

      // Rebuild recent file list (max count could have changed
      dmMain.RebuildMRU;
    end;
  finally
    Close;
  end;
end;

procedure TMainForm.actUpdatePageCount(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := fEditorList.PageCount > 0;
end;

procedure TMainForm.actUpdateDeleteWatch(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := Assigned(DebugView.Selected);
end;

procedure TMainForm.actUpdatePageorProject(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := Assigned(fProject) or (fEditorList.PageCount > 0);
end;

procedure TMainForm.actCompileUpdate(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := (not fCompiler.Compiling) and (GetCompileTarget <> ctNone) and
    Assigned(devCompilerSets.CompilationSet);

  if (Sender = actSyntaxCheckFile) and TCustomAction(Sender).Enabled then
    TCustomAction(Sender).Enabled := (fEditorList.GetEditor <> nil) or Assigned(ProjectView.Selected);
end;

procedure TMainForm.actUpdateProject(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := assigned(fProject);
end;

procedure TMainForm.actUpdateMakeFile(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := assigned(fProject) and (not fCompiler.Compiling) and (GetCompileTarget <> ctNone) and
    Assigned(devCompilerSets.CompilationSet);
end;

procedure TMainForm.actUpdateEmptyEditor(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  TCustomAction(Sender).Enabled := Assigned(e) and not e.Text.Text.IsEmpty;
end;

procedure TMainForm.actUpdateDebuggerRunning(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := fDebugger.Executing;
end;

procedure TMainForm.actUpdateDebuggerRunningCPU(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := fDebugger.Executing and not Assigned(CPUForm);
end;

procedure TMainForm.actUpdateEmptyEditorFindForm(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  TCustomAction(Sender).Enabled := Assigned(e) and (not Assigned(FindForm) or not FindForm.Showing);
end;

procedure TMainForm.actRunUpdate(Sender: TObject);
begin
  if Assigned(fProject) then
    TCustomAction(Sender).Enabled := (GetCompileTarget <> ctNone) and (fProject.Options.typ <> dptStat) and (not
      fCompiler.Compiling)
  else
    TCustomAction(Sender).Enabled := (GetCompileTarget <> ctNone) and (not fCompiler.Compiling);
end;

procedure TMainForm.actCompileRunUpdate(Sender: TObject);
begin
  if Assigned(fProject) then
    TCustomAction(Sender).Enabled := (fProject.Options.typ <> dptStat) and (not fCompiler.Compiling) and
      (GetCompileTarget <> ctNone) and Assigned(devCompilerSets.CompilationSet)
  else
    TCustomAction(Sender).Enabled := (not fCompiler.Compiling) and (GetCompileTarget <> ctNone) and
      Assigned(devCompilerSets.CompilationSet);
  // No profiler in this compiler set
  if (Sender = actProfile) and Assigned(devCompilerSets.CompilationSet) and
    (devCompilerSets.CompilationSet.gprofName = '') then
    TCustomAction(Sender).Enabled := False;
end;

procedure TMainForm.ToolbarDockClick(Sender: TObject);
begin
  tbMain.Visible := ToolMainItem.Checked;
  tbEdit.Visible := ToolEditItem.Checked;
  tbCompile.Visible := ToolCompileandRunItem.Checked;
  tbProject.Visible := ToolProjectItem.Checked;
  tbSpecials.Visible := ToolSpecialsItem.Checked;
  tbSearch.Visible := ToolSearchItem.Checked;
  tbClasses.Visible := ToolClassesItem.Checked;
  tbCompilers.Visible := ToolCompilersItem.Checked;
  Application.QueueAsyncCall(FitToolbarDock, 0);

  devData.ToolbarMain := ToolMainItem.Checked;
  devData.ToolbarEdit := ToolEditItem.Checked;
  devData.ToolbarCompile := ToolCompileandRunItem.Checked;
  devData.ToolbarProject := ToolProjectItem.Checked;
  devData.ToolbarSpecials := ToolSpecialsItem.Checked;
  devData.ToolbarSearch := ToolSearchItem.Checked;
  devData.ToolbarClasses := ToolClassesItem.Checked;
  devData.ToolbarCompilers := ToolCompilersItem.Checked;
end;

procedure TMainForm.ToolbarDockContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  pt: TPoint;
begin
  pt := ToolbarDock.ClientToScreen(MousePos);
  PopupMenuItemAt(ToolbarsItem, pt);
  Handled := TRUE;
end;

procedure TMainForm.SpeedButton0Click(Sender: TObject);
var
  s: string;
begin
  s := PMRUItem(dmMain.MRU.Items[RichEdit0.Tag])^.FileName;
  OpenFileProject(s);
  MainPanel.Visible := False;
end;

procedure TMainForm.SpeedButton0DblClick(Sender: TObject);
begin
  Exit;
end;

procedure TMainForm.SpeedButton1Click(Sender: TObject);
var
  s: string;
begin
  s := PMRUItem(dmMain.MRU.Items[RichEdit1.Tag])^.FileName;
  OpenFileProject(s);
  MainPanel.Visible := False;
end;

procedure TMainForm.SpeedButton1DblClick(Sender: TObject);
begin
  Exit;
end;

procedure TMainForm.SpeedButton2Click(Sender: TObject);
var
  s: string;
begin
  s := PMRUItem(dmMain.MRU.Items[RichEdit2.Tag])^.FileName;
  OpenFileProject(s);
  MainPanel.Visible := False;
end;

procedure TMainForm.SpeedButton2DblClick(Sender: TObject);
begin
  Exit;
end;

procedure TMainForm.SpeedButton3Click(Sender: TObject);
var
  s: string;
begin
  s := PMRUItem(dmMain.MRU.Items[RichEdit3.Tag])^.FileName;
  OpenFileProject(s);
  MainPanel.Visible := False;
end;

procedure TMainForm.SpeedButton3DblClick(Sender: TObject);
begin
  Exit;
end;

procedure TMainForm.SpeedButton4Click(Sender: TObject);
var
  s: string;
begin
  s := PMRUItem(dmMain.MRU.Items[RichEdit4.Tag])^.FileName;
  OpenFileProject(s);
  MainPanel.Visible := False;
end;

procedure TMainForm.SpeedButton4DblClick(Sender: TObject);
begin
        Exit;
end;

procedure TMainForm.SplitterBottomMoved(Sender: TObject);
begin
  fPreviousHeight := MessageControl.Height;
end;

procedure TMainForm.actProjectMakeFileExecute(Sender: TObject);
begin
  // Fake a project compilation step
  ClearCompileMessages;
  fCompiler.Target := ctProject;
  fCompiler.Project := fProject;
  fCompiler.CompilerSet := devCompilerSets.CompilationSet;
  fCompiler.BuildMakeFile;

  // Show the results
  OpenFile(fCompiler.MakeFile);
end;

// The message tab shown, by what it holds: 0 compiler, 2 log, 3 debug,
// 4 find results (1 was Windows' resource compiler), -1 none. The actions of
// the message menu use these codes, so removing a tab does not shift them.
function TMainForm.MessagePage: integer;
begin
  if MessageControl.ActivePage = CompSheet then
    Result := 0
  else if MessageControl.ActivePage = LogSheet then
    Result := 2
  else if MessageControl.ActivePage = DebugSheet then
    Result := 3
  else if MessageControl.ActivePage = FindSheet then
    Result := 4
  else
    Result := -1;
end;

procedure TMainForm.actMsgCutExecute(Sender: TObject);
begin
  case MessagePage of
    3: begin
        if EvaluateInput.Focused then begin
          Clipboard.AsText := EvaluateInput.SelText;
          EvaluateInput.SelText := '';
        end else if edGDBcommand.Focused then begin
          Clipboard.AsText := edGDBCommand.SelText;
          edGDBCommand.SelText := '';
        end;
      end;
  end;
end;

procedure TMainForm.actMsgCopyExecute(Sender: TObject);
begin
  case MessagePage of
    0:
      Clipboard.AsText := GetPrettyLine(CompilerOutput);
    2: begin
        if LogOutput.Focused then
          LogOutput.CopyToClipboard;
      end;
    3: begin
        if EvaluateInput.Focused then
          Clipboard.AsText := EvaluateInput.SelText
        else if EvalOutput.Focused then
          EvalOutput.CopyToClipboard
        else if edGDBcommand.Focused then
          Clipboard.AsText := edGDBCommand.SelText
        else if DebugOutput.Focused then
          DebugOutput.CopyToClipboard;
      end;
    4:
      Clipboard.AsText := GetPrettyLine(FindOutput);
  end;
end;

procedure TMainForm.actMsgCopyAllExecute(Sender: TObject);
var
  i: integer;
begin
  case MessagePage of
    0: begin
        ClipBoard.AsText := '';
        for i := 0 to pred(CompilerOutput.Items.Count) do
          Clipboard.AsText := Clipboard.AsText + GetPrettyLine(CompilerOutput, i) + #13#10;
      end;
    2:
      LogOutput.CopyToClipboard;
    3: begin
        if EvaluateInput.Focused then
          Clipboard.AsText := EvaluateInput.Text
        else if EvalOutput.Focused then
          Clipboard.AsText := EvalOutput.Text
        else if edGDBcommand.Focused then
          Clipboard.AsText := edGDBcommand.Text
        else if DebugOutput.Focused then
          Clipboard.AsText := DebugOutput.Text
      end;
    4: begin
        ClipBoard.AsText := '';
        for i := 0 to pred(FindOutput.Items.Count) do
          Clipboard.AsText := Clipboard.AsText + GetPrettyLine(FindOutput, i) + #13#10;
      end;
  end;
end;

procedure TMainForm.actMsgPasteExecute(Sender: TObject);
begin
  case MessagePage of
    3: begin
        if EvaluateInput.Focused then
          EvaluateInput.SelText := ClipBoard.AsText
        else if edGDBcommand.Focused then
          edGdbCommand.SelText := ClipBoard.AsText
      end;
  end;
end;

procedure TMainForm.actMsgSelAllExecute(Sender: TObject);
begin
  case MessagePage of
    2: begin
        if LogOutput.Focused then
          LogOutput.SelectAll;
      end;
    3: begin
        if EvaluateInput.Focused then
          EvaluateInput.SelectAll
        else if edGdbCommand.Focused then
          edGdbCommand.SelectAll
        else if EvalOutput.Focused then
          EvalOutput.SelectAll
        else if DebugOutput.Focused then
          DebugOutput.SelectAll;
      end;
  end;
end;

procedure TMainForm.actMsgSaveAllExecute(Sender: TObject);
var
  i: integer;
  fulloutput: String;
  Stream: TFileStream;
  e: TEditor;
begin
  fulloutput := '';
  with TSaveDialog.Create(self) do try
    case MessagePage of
      0: begin
          FileName := 'Formatted Compiler Output';
          for i := 0 to CompilerOutput.Items.Count - 1 do
            fulloutput := fulloutput + GetPrettyLine(CompilerOutput, i) + #13#10;
        end;
      2: begin
          FileName := 'Raw Build Log';
          if Length(LogOutput.Text) > 0 then
            fulloutput := LogOutput.Text;
        end;
      3: begin
          FileName := 'Raw GDB Output';
          if Length(DebugOutput.Text) > 0 then
            fulloutput := DebugOutput.Text;
        end;
      4: begin
          FileName := 'Find Results';
          for i := 0 to FindOutput.Items.Count - 1 do
            fulloutput := fulloutput + GetPrettyLine(FindOutput, i) + #13#10;
        end;
    end;

    if Length(fulloutput) > 0 then begin

      Title := Lang[ID_NV_SAVEFILE];
      Filter := BuildFilter([FLT_TEXTS]);
      DefaultExt := 'txt';
      FilterIndex := 1;
      Options := Options + [ofOverwritePrompt];

      if Assigned(fProject) then begin
        InitialDir := fProject.Directory;
      end else begin
        e := fEditorList.GetEditor;
        if Assigned(e) then
          InitialDir := ExtractFilePath(e.FileName)
        else
          InitialDir := GetUserDir;
      end;

      if Execute then begin
        Stream := TFileStream.Create(FileName, fmCreate);
        try
          Stream.Write(fulloutput[1], Length(fulloutput));
        finally
          Stream.Free;
        end;
      end;
    end;
  finally
    Free;
  end;
end;

procedure TMainForm.actMsgClearExecute(Sender: TObject);
begin
  case MessagePage of
    0:
      CompilerOutput.Items.Clear;
    2:
      LogOutput.Clear;
    3: begin
        if EvaluateInput.Focused then
          EvaluateInput.Clear
        else if EvalOutput.Focused then
          EvalOutput.Clear
        else if edGDBcommand.Focused then
          edGDBcommand.Clear
        else if DebugOutput.Focused then
          DebugOutput.Clear;
      end;
    4: begin
        FindOutput.Clear;
      end;
  end;
end;

procedure TMainForm.actMsgHideExecute(Sender: TObject);
begin
  OpenCloseMessageSheet(MessageControl.Height <> fPreviousHeight);
end;

procedure TMainForm.actIncrementalExecute(Sender: TObject);
var
  pt: TPoint;
  e: TEditor;
  PageControl: TPageControl;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin

    // Only create the form when we need to do so
    if not Assigned(IncrementalForm) then
      IncrementalForm := TIncrementalForm.Create(self);

    PageControl := e.PageControl;
    pt := ClienttoScreen(point(PageControl.Left + PageControl.Width - IncrementalForm.Width - 10, PageControl.Top));

    IncrementalForm.Left := pt.x;
    IncrementalForm.Top := pt.y;
    IncrementalForm.editor := e.Text;
    IncrementalForm.Show;
  end;
end;

procedure TMainForm.CompilerOutputDblClick(Sender: TObject);
var
  Col, Line: integer;
  selection: TListItem;
  errorfiletab: TEditor;
begin
  selection := TListView(Sender).Selected; // used by compile and resource lists
  if Assigned(selection) then begin
    Line := StrToIntDef(selection.Caption, 1);
    Col := StrToIntDef(selection.SubItems[0], 1);
    errorfiletab := fEditorList.GetEditorFromFileName(selection.SubItems[1], TEncoding.Default);

    if Assigned(errorfiletab) then begin
      errorfiletab.SetErrorFocus(Col, Line);
      errorfiletab.Activate;
    end;
  end;
end;

procedure TMainForm.FindOutputDblClick(Sender: TObject);
var
  col, line: integer;
  e: TEditor;
  selected: TListItem;
begin
  selected := FindOutPut.Selected;
  if Assigned(selected) and not SameStr(selected.Caption, '') then begin
    Col := StrToIntDef(selected.SubItems[1], 1);
    Line := StrToIntDef(selected.SubItems[0], 1);

    // And open up
    e := fEditorList.GetEditorFromFileName(selected.SubItems[2], TEncoding.Default);
    if Assigned(e) then begin

      // Position the caret
      // uncollapse folds if needed
      e.SetCaretPosAndActivate(Line, Col);

      // Then select the word we searched for
      e.Text.SelectWord;
      e.Text.CaretXY := e.Text.BlockBegin;
    end;
  end;
end;

procedure TMainForm.actShowBarsExecute(Sender: TObject);
begin
  if devData.FullScreen then
    ToolbarDock.Visible := not ToolbarDock.Visible;
end;

// Windows could pop up a main menu item's submenu directly (TrackPopupMenu).
// Here a popup menu is filled with stand-ins that forward the click to the
// real item, so checked states and handlers keep working on the originals.
procedure TMainForm.PopupMenuItemAt(Item: TMenuItem; const P: TPoint);

  procedure AddItems(Src, Dst: TMenuItem);
  var
    I: Integer;
    N: TMenuItem;
  begin
    for I := 0 to Src.Count - 1 do begin
      N := TMenuItem.Create(Dst);
      N.Caption := Src[I].Caption;
      N.Checked := Src[I].Checked;
      N.Enabled := Src[I].Enabled;
      N.Visible := Src[I].Visible;
      N.ShortCut := Src[I].ShortCut;
      N.ImageIndex := Src[I].ImageIndex;
      N.Tag := PtrInt(Src[I]);
      if Src[I].Count = 0 then
        N.OnClick := ForwardMenuClick;
      Dst.Add(N);
      AddItems(Src[I], N);
    end;
  end;

begin
  if not Assigned(fItemPopup) then
    fItemPopup := TPopupMenu.Create(Self);
  fItemPopup.Items.Clear;
  fItemPopup.Images := MainMenu.Images;
  AddItems(Item, fItemPopup.Items);
  fItemPopup.PopUp(P.X, P.Y);
end;

// Make the toolbar area exactly as tall as its rows. The flow panel's own
// AutoSize left a large empty band below them on GTK. Queued, so it runs
// after the panel has placed the toolbars for its new width.
procedure TMainForm.FitToolbarDock(Data: PtrInt);
var
  I, J, Right, Bottom: Integer;
  Bar: TToolBar;
begin
  // Each toolbar as wide as its visible buttons: on GTK they keep their design
  // width, which leaves gaps where hidden buttons were
  for I := 0 to ToolbarDock.ControlCount - 1 do
    if ToolbarDock.Controls[I] is TToolBar then begin
      Bar := TToolBar(ToolbarDock.Controls[I]);
      Right := 0;
      for J := 0 to Bar.ControlCount - 1 do
        if Bar.Controls[J].Visible then
          Right := Max(Right, Bar.Controls[J].Left + Bar.Controls[J].Width);
      if (Right > 0) and (Bar.Width <> Right + 2) then
        Bar.Width := Right + 2;
    end;
  ToolbarDock.ReAlign;

  // Start from a compact compiler selector on every resize, so a previously
  // maximized width cannot force extra rows when the window gets smaller.
  // Navigation occupies its own full-width row; the compiler fills the rest
  // of the preceding row without stretching the icon buttons.
  Right := Max(1, ToolbarDock.ClientWidth - 4);
  tbCompilers.AutoSize := False;
  tbClasses.AutoSize := False;
  if tbCompilers.Visible then begin
    cmbCompilers.Width := Min(250, Max(1, Right - cmbTarget.Width - cmbStandard.Width - 14));
    tbCompilers.Width := cmbCompilers.Width + cmbTarget.Width + cmbStandard.Width + 14; // two gaps of 6
  end;
  if tbClasses.Visible then begin
    cmbClasses.Width := Max(1, (Right - 8) div 2);
    cmbMembers.Width := Max(1, Right - 8 - cmbClasses.Width);
    tbClasses.Width := Right;
  end;
  ToolbarDock.ReAlign;
  if tbCompilers.Visible then begin
    Right := Max(1, ToolbarDock.ClientWidth - tbCompilers.Left - 4);
    cmbCompilers.Width := Max(1, Right - cmbTarget.Width - cmbStandard.Width - 14);
    tbCompilers.Width := Right;
    ToolbarDock.ReAlign;
  end;

  Bottom := 0;
  for I := 0 to ToolbarDock.ControlCount - 1 do
    if ToolbarDock.Controls[I].Visible then
      Bottom := Max(Bottom, ToolbarDock.Controls[I].Top + ToolbarDock.Controls[I].Height);
  if (Bottom > 0) and (ToolbarDock.Height <> Bottom + 2) then
    ToolbarDock.Height := Bottom + 2;
end;

procedure TMainForm.ForwardMenuClick(Sender: TObject);
begin
  TMenuItem(TMenuItem(Sender).Tag).Click;
end;

procedure TMainForm.FormContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  pt: TPoint;
begin
  pt := ClientToScreen(MousePos);
  PopupMenuItemAt(ViewMenu, pt);
  Handled := TRUE;
end;

procedure TMainForm.actAddWatchExecute(Sender: TObject);
var
  s: String;
  e: TEditor;
begin
  s := '';
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    if e.Text.SelAvail then
      s := e.Text.SelText
    else begin
      s := e.Text.WordAtCursor;
      if not InputQuery(Lang[ID_NV_ADDWATCH], Lang[ID_NV_ENTERVAR], s) then
        Exit;
    end;
    if s <> '' then
      fDebugger.AddWatchVar(s);
  end;
end;

procedure TMainForm.actAStyleFormatCurrentFileExecute(Sender: TObject);
var
  e: TEditor;
  OldCaretXY: TBufferCoord;
  OldTopLine: integer;
begin
  if devFormatterAStyle.Validate then begin
    e := fEditorList.GetEditor;
    if Assigned(e) then begin
      // Save for undo list creation
      OldTopLine := e.Text.TopLine;
      OldCaretXY := e.Text.CaretXY;

      devFormatterAStyle.FormatMemory(e, devFormatterAStyle.FullCommand);

      // Attempt to not scroll view
      e.Text.TopLine := OldTopLine;
      e.Text.CaretXY := OldCaretXY;
    end;
  end else
    MessageDlg(Lang[ID_FORMATTER_ASTYLE_NOTVALID], mtWarning, [mbOK], 0);
end;

procedure TMainForm.actAStyleFormatOptionsExecute(Sender: TObject);
begin
  with TAStyleFormatterOptionsForm.Create(nil) do try
    if ShowModal = mrOk then begin
    end;
  finally
    Free;
  end;
end;

procedure TMainForm.actNextLineExecute(Sender: TObject);
begin
  if fDebugger.Executing then begin
    fDebugger.Next;
  end;
end;

procedure TMainForm.actStepLineExecute(Sender: TObject);
begin
  if fDebugger.Executing then begin
    fDebugger.Step;
  end;
end;

procedure TMainForm.actRemoveWatchExecute(Sender: TObject);
var
  node: TTreeNode;
begin
  node := DebugView.Selected;
  if Assigned(node) then begin

    // Retrieve topmost node
    while Assigned(node.Parent) do
      node := node.Parent;

    fDebugger.RemoveWatchVar(node);
  end;
end;

procedure TMainForm.RemoveActiveBreakpoints;
var
  i: integer;
begin
  for i := 0 to EditorList.PageCount - 1 do
    fEditorList[i].RemoveBreakpointFocus;
end;

procedure TMainForm.GotoBreakpoint(const FileName: String; Line: integer);
var
  e: TEditor;
begin
  // Remove line focus in files left behind
  RemoveActiveBreakpoints;

  // Then active the current line in the current file
  e := fEditorList.GetEditorFromFileName(FileName, TEncoding.Default);
  if Assigned(e) then begin
    e.SetActiveBreakpointFocus(Line);
    e.Activate;
  end;
  Application.BringToFront;
end;

procedure TMainForm.actStepOverExecute(Sender: TObject);
begin
  if fDebugger.Executing then begin
    fDebugger.Continue;
  end;
end;

procedure TMainForm.actStopExecuteExecute(Sender: TObject);
begin
  if fDebugger.Executing then
    fDebugger.Stop
  else if devExecutor.Running then
    devExecutor.Reset;
end;

procedure TMainForm.actUndoUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  actUndo.Enabled := assigned(e) and e.Text.CanUndo;
end;

procedure TMainForm.actRedoUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  actRedo.enabled := assigned(e) and e.Text.CanRedo;
end;

procedure TMainForm.actCutUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  actCut.Enabled := assigned(e) and e.Text.SelAvail;
end;

procedure TMainForm.actCopyUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  actCopy.Enabled := Assigned(e) and e.Text.SelAvail;
end;

procedure TMainForm.actPasteUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  actPaste.Enabled := Assigned(e) and e.Text.CanPaste;
end;

procedure TMainForm.actSaveUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  actSave.Enabled := Assigned(e) and (e.Text.Modified or (e.FileName = ''));
end;

procedure TMainForm.actSaveAsUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  actSaveAs.Enabled := Assigned(e);
end;

procedure TMainForm.ClearCompileMessages;
begin
  CompilerOutput.Clear;
  LogOutput.Clear;
  fLogOutputRawData.Clear;
  DebugOutput.Clear;
end;

procedure TMainForm.ClearMessageControl;
begin
  FindOutput.Items.Clear; // don't clear this when compiling...
  ClearCompileMessages;
end;

procedure TMainForm.actFileMenuExecute(Sender: TObject);
begin
  //	dummy event to keep menu active
end;

procedure TMainForm.PrepareCompatibility(Data: PtrInt);
begin
  // Let Cocoa finish showing the main window before opening a modal setup form.
  // Keep environment preparation out of the initial visibility event.
  if RequiresIncludedWindowsEnvironment(devDirs.Exec) and
    not HasIncludedWindowsEnvironment(devDirs.Exec) then
    MessageDlg(Lang[80222],mtError,[mbOK],0)
  else EnsureWindowsEnvironment(fCompiler.StandaloneConfig,GetUserDataDir);
  Application.QueueAsyncCall(FitToolbarDock,0);
end;

procedure TMainForm.WindowsGameClick(Sender: TObject);
var Config: TWindowsGameConfig; FileName, ProgramName: String;
begin
  if fCompiler.Compiling or fDebugger.Executing or devExecutor.Running then Exit;
  if Assigned(fProject) then Config := fProject.Options.WindowsGame
  else Config := fCompiler.StandaloneConfig;
  if ConfigureWindowsGame(Config) then begin
    if Assigned(fProject) then begin
      fProject.Options.WindowsGame := Config; fProject.ResolveCompatibility;
      fProject.SaveOptions; fProject.Modified := True;
    end else begin
      devData.BeginUpdate;
      try
        // A mode chosen here also replaces the one of the file in view
        if (Config.Mode <> fCompiler.StandaloneConfig.Mode) and TargetProgram(FileName, ProgramName) then
          SetFileTarget(devData.Ini, FileName, ptUndecided);
        WriteWindowsGameConfig(devData.Ini, Config);
        devData.EndUpdate(True);
      except devData.EndUpdate(False); raise end;
      fCompiler.StandaloneConfig := Config;
    end;
  end;
end;

procedure TMainForm.actToolsMenuExecute(Sender: TObject);
var
  I, J: integer;
begin
  WindowsGameItem.Enabled := not fCompiler.Compiling and
    not fDebugger.Executing and not devExecutor.Running;
  for I := (ToolsMenu.IndexOf(N24) + 1) to ToolsMenu.Count - 1 do begin
    J := ToolsMenu.Items[I].tag;
    ToolsMenu.Items[I].Enabled := FileExists(ParseToolParams(fTools.ToolList[J]^.Exec));
    if not ToolsMenu.Items[I].Enabled then
      ToolsMenu.Items[I].Caption := fTools.ToolList[J]^.Title + ' (Tool not found)';
  end;
end;

function TMainForm.TargetProgram(out FileName, ProgramName: String): Boolean;
var
  e: TEditor;
begin
  FileName := '';
  ProgramName := '';
  Result := Assigned(fProject);
  if Result then begin
    ProgramName := fProject.Name;
    Exit;
  end;
  // A header is not a program, and a new file has no name to remember yet
  e := fEditorList.GetEditor;
  Result := Assigned(e) and not e.New and (GetFileTyp(e.FileName) in [utcSrc, utcppSrc]);
  if Result then begin
    FileName := e.FileName;
    ProgramName := ExtractFileName(FileName);
  end;
end;

function TMainForm.CurrentTarget: TProgramTarget;
var
  FileName, ProgramName: String;
begin
  Result := ptUndecided;
  if not TargetProgram(FileName, ProgramName) then
    Exit;
  if Assigned(fProject) then
    Result := ConfigTarget(fProject.Options.WindowsGame)
  else
    Result := ConfigTarget(FileConfig(devData.Ini, FileName, fCompiler.StandaloneConfig));
end;

procedure TMainForm.SetCurrentTarget(Target: TProgramTarget);
var
  FileName, ProgramName: String;
  Config: TWindowsGameConfig;
begin
  if not TargetProgram(FileName, ProgramName) then
    Exit;
  if Assigned(fProject) then begin
    Config := fProject.Options.WindowsGame;
    SetConfigTarget(Config, Target);
    fProject.Options.WindowsGame := Config;
    fProject.ResolveCompatibility;
    fProject.SaveOptions;
    fProject.Modified := True;
  end else begin
    devData.BeginUpdate;
    try
      SetFileTarget(devData.Ini, FileName, Target);
      devData.EndUpdate(True);
    except
      devData.EndUpdate(False);
      raise;
    end;
  end;
  SelectParserTarget(FileName);
  if FileName <> '' then
    CppParser.ParseFile(FileName, False, True);
  UpdateTargetSelector;
end;

function TMainForm.ProgramNeed(const FileName: String; out Reason: String): TWindowsNeed;
var
  Config: TWindowsGameConfig;
begin
  if Assigned(fProject) then
    Exit(fProject.WindowsNeed(Reason));
  Config := fCompiler.StandaloneConfig;
  Result := WindowsGameCore.WindowsNeed(FileName, nil, (Config.Toolchain <> '') and (Config.Runner <> ''), Reason);
end;

// Asks what the program is for, unless it is known. False: the user cancelled
function TMainForm.DecideTarget(Compiling: Boolean): Boolean;
var
  FileName, ProgramName, Reason, Key: String;
  Target, Chosen: TProgramTarget;
  Need: TWindowsNeed;
  Always: Boolean;
begin
  Result := True;
  if not AskProgramTarget or not TargetProgram(FileName, ProgramName) then
    Exit;
  Key := FileName;
  if Assigned(fProject) then
    Key := fProject.FileName;
  Target := CurrentTarget;
  if not Compiling and ((Target <> ptUndecided) or (fTargetAsked.IndexOf(Key) >= 0)) then
    Exit;
  Need := ProgramNeed(FileName, Reason);
  if Target <> ptUndecided then begin
    // windows.h may have been added after choosing. Once per session: the
    // code may avoid it in a way that only the compiler sees
    if (fTargetAsked.IndexOf(Key) < 0) and TargetLacks(Target, Need, Reason, devDirs.Exec) then begin
      fTargetAsked.Add(Key);
      Chosen := Target;
      ConfirmLackingTarget(Reason, Chosen);
      if Chosen <> Target then
        SetCurrentTarget(Chosen);
    end;
    Exit;
  end;
  Target := SessionTarget;
  Always := False;
  if (Target = ptUndecided) or TargetLacks(Target, Need, Reason, devDirs.Exec) then
    case ChooseProgramTarget(ProgramName, Need, Reason, devDirs.Exec, Compiling, Target, Always) of
      taCancelled:
        Exit(False);
      taLater: begin
          fTargetAsked.Add(Key);
          Exit;
        end;
      taChosen:
        if TargetLacks(Target, Need, Reason, devDirs.Exec) then
          fTargetAsked.Add(Key); // confirmed there: do not repeat it now
    end;
  if Always then
    SessionTarget := Target;
  SetCurrentTarget(Target);
end;

// Not while files are being opened: one question at the end, for what is in view
procedure TMainForm.QueueTargetQuestion;
begin
  if not AskProgramTarget or fTargetQueued then
    Exit;
  fTargetQueued := True;
  Application.QueueAsyncCall(AskOpenedTarget, 0);
end;

procedure TMainForm.AskOpenedTarget(Data: PtrInt);
begin
  fTargetQueued := False;
  // Another dialog is open: it is asked when compiling
  if Assigned(Screen.ActiveCustomForm) and (fsModal in Screen.ActiveCustomForm.FormState) then
    Exit;
  DecideTarget(False);
end;

procedure TMainForm.UpdateTargetSelector;
var
  FileName, ProgramName: String;
begin
  if not Assigned(cmbTarget) or (csDestroying in ComponentState) then
    Exit;
  cmbTarget.Enabled := TargetProgram(FileName, ProgramName) and not fCompiler.Compiling;
  cmbTarget.ItemIndex := Ord(CurrentTarget);
  UpdateStandardSelector;
end;

// The value of -std= for what would be compiled now. Typed: it is written in the
// extra commands, which go after the options and win
function TMainForm.CurrentStandard(out Typed: Boolean): String;
var
  CompilerSet: TdevCompilerSet;
  Commands: String;
  P: Integer;
begin
  Result := '';
  Commands := '';
  CompilerSet := devCompilerSets.CompilationSet;
  if Assigned(CompilerSet) then begin
    // The Windows compiler does not get the commands of this set
    if CompilerSet.AddtoComp and (CurrentTarget <> ptWindows) then
      Commands := CompilerSet.CompOpts;
    if GetCompileTarget = ctProject then begin
      Result := CompilerSet.StandardValue(fProject.GetCompilerOption(STD_OPTION));
      Commands := Commands + ' ' + StringReplace(fProject.Options.CppCompilerCmd, '_@@_', ' ', [rfReplaceAll]);
    end else
      Result := CompilerSet.StandardValue(CompilerSet.GetOption(STD_OPTION));
  end;
  P := RPos(STD_OPTION, Commands);
  Typed := P > 0;
  if Typed then
    Result := ExtractWord(1, Copy(Commands, P + Length(STD_OPTION), MaxInt), [' ', #9, #10, #13, '"', ''''])
  else if Pos('++', Result) = 0 then
    Result := DEFAULT_CPP_STANDARD; // the same as TCompiler.GetCompileParams
end;

procedure TMainForm.UpdateStandardSelector;
var
  Names: TStringList;
  Value, CppCompiler, C, Cxx: String;
  I, Index: Integer;
  Typed, Cpp: Boolean;
  Config: TWindowsGameConfig;
begin
  if not Assigned(cmbStandard) then
    Exit;
  case GetCompileTarget of
    ctProject: Cpp := fProject.Options.useGPP;
    ctFile: Cpp := GetFileTyp(fEditorList.GetEditor.FileName) <> utcSrc;
  else
    Cpp := True;
  end;
  Value := CurrentStandard(Typed);
  CppCompiler := '';
  if Assigned(devCompilerSets.CompilationSet) then
    CppCompiler := devCompilerSets.CompilationSet.CppCompilerPath;
  if CurrentTarget = ptWindows then begin
    if Assigned(fProject) then
      Config := fProject.Options.WindowsGame
    else
      Config := fCompiler.StandaloneConfig;
    if ResolveWindowsCompilers(Config, C, Cxx) = wgOK then
      CppCompiler := Cxx;
  end;
  Names := TStringList.Create;
  try
    Index := -1;
    if not Cpp then
      Index := Names.Add('C')
    else begin
      for I := Low(CppStandards) to High(CppStandards) do
        if (CppStandards[I].Value = Value) or ((GetCompileTarget <> ctNone) and
          AcceptsCppStandard(CppCompiler, CppStandards[I].Value)) then begin
          Names.Add(CppStandards[I].Name);
          if CppStandards[I].Value = Value then
            Index := Names.Count - 1;
        end;
      if Index < 0 then // C++98, or a strict one, from the options
        Index := Names.Add(Value);
    end;
    if not cmbStandard.Items.Equals(Names) then
      cmbStandard.Items.Assign(Names);
    cmbStandard.ItemIndex := Index;
  finally
    Names.Free;
  end;
  cmbStandard.Enabled := Cpp and not Typed and (GetCompileTarget <> ctNone) and not fCompiler.Compiling;
end;

procedure TMainForm.cmbStandardChange(Sender: TObject);
var
  CompilerSet: TdevCompilerSet;
  I, Old, Choice: Integer;
begin
  CompilerSet := devCompilerSets.CompilationSet;
  if fCompiler.Compiling or not Assigned(CompilerSet) then begin
    UpdateStandardSelector;
    Exit;
  end;
  Choice := 0;
  for I := Low(CppStandards) to High(CppStandards) do
    if CppStandards[I].Name = cmbStandard.Text then
      Choice := CompilerSet.StandardChoice(CppStandards[I].Value);
  if Choice = 0 then
    Exit; // the one it already had
  if GetCompileTarget = ctProject then begin
    if fProject.GetCompilerOption(STD_OPTION) = Choice then
      Exit;
    fProject.SetCompilerOption(STD_OPTION, Choice);
    fProject.SaveOptions;
    fProject.Modified := True;
    fCompiler.DeleteObjects(fProject);
  end else begin
    // Release, Debug and Profiling go together while they have the same one
    Old := CompilerSet.GetOption(STD_OPTION);
    for I := 0 to devCompilerSets.Count - 1 do
      if devCompilerSets[I].GetOption(STD_OPTION) = Old then begin
        devCompilerSets[I].SetOption(STD_OPTION, Choice);
        devCompilerSets.SaveSet(I);
      end;
  end;
end;

procedure TMainForm.cmbTargetChange(Sender: TObject);
begin
  if fCompiler.Compiling or fDebugger.Executing or devExecutor.Running then
    UpdateTargetSelector // the running program keeps its target
  else if cmbTarget.ItemIndex >= 0 then
    SetCurrentTarget(TProgramTarget(cmbTarget.ItemIndex));
end;

procedure TMainForm.UpdateCompilerList;
var
  I: integer;
begin
  cmbCompilers.Items.BeginUpdate;
  try
    cmbCompilers.Clear;

    // Populate list
    for I := 0 to devCompilerSets.Count - 1 do
      cmbCompilers.Items.Add(devCompilerSets[i].Name);

    // Select current compiler
    cmbCompilers.ItemIndex := devCompilerSets.CompilationSetIndex;

    // Mention change to compiler sets
    //devCompilerSets.OnCompilerSetChanged(
    //  devCompilerSets[fOldCompilerToolbarIndex],
    //  devCompilerSets[cmbCompilers.ItemIndex]);

    // Remember current index
    fOldCompilerToolbarIndex := cmbCompilers.ItemIndex;
  finally
    cmbCompilers.Items.EndUpdate;
  end;
  UpdateTargetSelector;
end;

procedure TMainForm.UpdateClassBrowsing;
var
  I: integer;
begin
  // Configure parser
  CppParser.Reset;
  RebuildClassesToolbar; // its lists point to the statements just freed
  CppParser.Tokenizer := CppTokenizer;
  CppParser.Preprocessor := CppPreprocessor;
  CppParser.Enabled := devCodeCompletion.Enabled;
  CppParser.ParseLocalHeaders := devCodeCompletion.ParseLocalHeaders;
  CppParser.ParseGlobalHeaders := devCodeCompletion.ParseGlobalHeaders;
  CppParser.OnStartParsing := CppParserStartParsing;
  CppParser.OnEndParsing := CppParserEndParsing;
  CppParser.OnTotalProgress := CppParserTotalProgress;
  fParserTarget := '';

  // Set options depending on the current compiler set
  // TODO: do this every time OnCompilerSetChanged
  if Assigned(devCompilerSets.DefaultSet) then
    with devCompilerSets.DefaultSet do begin
      CppParser.ClearIncludePaths;
      for I := 0 to CDir.Count - 1 do
        CppParser.AddIncludePath(CDir[I]);
      for I := 0 to CppDir.Count - 1 do
        CppParser.AddIncludePath(CppDir[I]);
      for I := 0 to DefInclude.Count - 1 do // Add default include dirs last, just like gcc does
        CppParser.AddIncludePath(DefInclude[I]); // TODO: retrieve those directories in devcfg

      // Set defines
      CppParser.ResetDefines;
      for I := 0 to Defines.Count - 1 do
        CppParser.AddHardDefineByLine(Defines[i]); // predefined constants from -dM -E
    end;

  // Configure code completion
  CodeCompletion.Color := devCodeCompletion.BackColor;
  CodeCompletion.Width := devCodeCompletion.Width;
  CodeCompletion.Height := devCodeCompletion.Height;

  // Only attempt to redraw once
  ClassBrowser.BeginUpdate;
  try
    ClassBrowser.ShowFilter := TShowFilter(devClassBrowsing.ShowFilter);
    ClassBrowser.ShowInheritedMembers := devClassBrowsing.ShowInheritedMembers;
    ClassBrowser.TabVisible := LeftPageControl.ActivePageIndex = 1;
  finally
    ClassBrowser.EndUpdate;
  end;

  // Configure class browser actions
  actBrowserViewAll.Checked := ClassBrowser.ShowFilter = sfAll;
  actBrowserViewProject.Checked := ClassBrowser.ShowFilter = sfProject;
  actBrowserViewCurrent.Checked := ClassBrowser.ShowFilter = sfCurrent;
  actBrowserViewIncludes.Checked := ClassBrowser.ShowFilter = sfSystemFiles;
  actBrowserShowInherited.Checked := ClassBrowser.ShowInheritedMembers;
end;

// Completion reads the headers and constants of the compiler that will build
// the file: MinGW-w64's for a Windows program, the system's otherwise
procedure TMainForm.SelectParserTarget(const FileName: String; Rescan: Boolean);
var
  Config: TWindowsGameConfig;
  Windows: Boolean;
  C, Cpp, Target, Data, Selected: String;
  I: Integer;
  Source: TdevCompilerSet;
begin
  UpdateTargetSelector;
  if not CppParser.Enabled then
    Exit;
  if Assigned(fProject) then begin
    fProject.ResolveCompatibility;
    Config := fProject.Options.WindowsGame;
    Windows := Config.Enabled;
  end else begin
    Config := FileConfig(devData.Ini, FileName, fCompiler.StandaloneConfig);
    Windows := (Config.Mode = cmWindows) or ((Config.Mode = cmAutomatic) and
      FileNeedsWindows(FileName, nil, (Config.Toolchain <> '') and (Config.Runner <> ''), devDirs.Exec));
  end;
  Target := '';
  if Windows and (ResolveWindowsCompilers(Config, C, Cpp) = wgOK) then
    Target := ExtractFileDir(Cpp);
  Selected := '';
  if Target <> '' then begin
    Data := IncludeTrailingPathDelimiter(Config.DataDirectory) + 'Compat/';
    Selected := Target + PathSeparator + Data;
  end;
  if Selected = fParserTarget then
    Exit;
  fParserTarget := Selected;
  CppParser.Reset;
  RebuildClassesToolbar; // its lists point to the statements just freed
  CppParser.ClearIncludePaths;
  Source := devCompilerSets.DefaultSet;
  if Target <> '' then begin
    if not Assigned(fParserSet) or (fParserSet.BinDir.Count = 0) or (fParserSet.BinDir[0] <> Target) then begin
      fParserSet.Free;
      fParserSet := TdevCompilerSet.Create;
      fParserSet.BinDir.Add(Target);
      fParserSet.SetProperties(Target, ExtractFileName(Cpp));
    end;
    Source := fParserSet;
    {$IFNDEF DARWIN}CppParser.AddIncludePath(Data + 'windows/include-case');{$ENDIF}
    CppParser.AddIncludePath(Data + 'windows/include');
    CppParser.AddIncludePath(Data + 'common/include');
  end;
  CppParser.ResetDefines;
  if (Target = '') and NativeCompatibilityReady(wnConsole, devDirs.Exec) then
    CppParser.AddIncludePath(devDirs.Exec + 'Compat/native/include');
  if not Assigned(Source) then
    Exit;
  for I := 0 to Source.CDir.Count - 1 do
    CppParser.AddIncludePath(Source.CDir[I]);
  for I := 0 to Source.CppDir.Count - 1 do
    CppParser.AddIncludePath(Source.CppDir[I]);
  for I := 0 to Source.DefInclude.Count - 1 do
    CppParser.AddIncludePath(Source.DefInclude[I]);
  for I := 0 to Source.Defines.Count - 1 do
    CppParser.AddHardDefineByLine(Source.Defines[I]);
  // The caller reads its own file again; a project needs all of them
  if Rescan and Assigned(fProject) then
    ScanActiveProject;
end;

procedure TMainForm.ScanActiveProject;
var
  I: integer;
  e: TEditor;
begin
  // The class toolbar's lists point to the statements Reset frees; ParseFileList
  // rebuilds it, but does nothing when code completion is off
  e := fEditorList.GetEditor;
  if Assigned(fProject) or Assigned(e) then begin
    if Assigned(e) then SelectParserTarget(e.FileName, False) else SelectParserTarget('', False);
  end;
  CppParser.Reset;
  CppParser.ClearProjectIncludePaths;
  RebuildClassesToolbar;
  with CppParser do begin
    if Assigned(fProject) then begin
      ProjectDir := fProject.Directory;
      for I := 0 to fProject.Units.Count - 1 do
        AddFileToScan(fProject.ResolvePath(fProject.Units[I].FileName), True);
      for I := 0 to fProject.Options.Includes.Count - 1 do
        AddProjectIncludePath(fProject.ResolvePath(fProject.Options.Includes[I]));
    end else begin
      e := fEditorList.GetEditor;
      if Assigned(e) then begin
        ProjectDir := ExtractFilePath(e.FileName);
        AddFileToScan(e.FileName);
      end else
        ProjectDir := '';
    end;
    ParseFileList;
  end;
end;

procedure TMainForm.ClassBrowserSelect(Sender: TObject; Filename: TFileName; Line: Integer);
var
  e: TEditor;
begin
  e := fEditorList.GetEditorFromFilename(FileName, TEncoding.Default);
  if Assigned(e) then begin
    e.SetCaretPosAndActivate(Line, 1);
  end;
end;

procedure TMainForm.CodeCompletionResize(Sender: TObject);
begin
  devCodeCompletion.Width := CodeCompletion.Width;
  devCodeCompletion.Height := CodeCompletion.Height;
end;

procedure TMainForm.actSwapHeaderSourceExecute(Sender: TObject);
var
  FromEditor, ToEditor: TEditor;
  CFile, HFile, ToFile: String;
  iscfile, ishfile: boolean;
begin
  FromEditor := fEditorList.GetEditor;
  if not Assigned(FromEditor) then
    Exit;

  iscfile := CppParser.IsCfile(FromEditor.FileName);
  ishfile := CppParser.IsHfile(FromEditor.FileName);

  CppParser.GetSourcePair(FromEditor.FileName, CFile, HFile);
  if iscfile then begin
    ToFile := HFile
  end else if ishfile then begin
    ToFile := CFile
  end else begin
    Exit; // don't know file type, don't bother searching
  end;

  // Fetch the file we want to go to
  ToEditor := fEditorList.FileIsOpen(ToFile);
  if Assigned(ToEditor) then
    ToEditor.Activate
  else begin
    // We need to open a new editor
    ToEditor := fEditorList.GetEditorFromFileName(ToFile, TEncoding.Default);
    if Assigned(ToEditor) then begin

      // Move the editors next to each other if possible
      // Do not try to do so if they are visible in separate editors
      if FromEditor.PageControl = ToEditor.PageControl then begin

        // Move source file to the left of the header file
        if iscfile then begin
          ToEditor.TabSheet.PageIndex := min(FromEditor.PageControl.PageCount - 1, FromEditor.TabSheet.PageIndex + 1);
        end else begin
          ToEditor.TabSheet.PageIndex := max(0, FromEditor.TabSheet.PageIndex);
        end;
      end;
      ToEditor.Activate;
    end else if iscfile then begin
      SetStatusBarMessage(Lang[ID_MSG_CORRESPONDINGHEADER]);
    end else if ishfile then begin
      SetStatusBarMessage(Lang[ID_MSG_CORRESPONDINGSOURCE]);
    end;
  end;
end;

procedure TMainForm.actSyntaxCheckExecute(Sender: TObject);
begin
  actStopExecuteExecute(nil);
  if fCompiler.Compiling then begin
    MessageDlg(Lang[ID_MSG_ALREADYCOMP], mtInformation, [mbOK], 0);
    Exit;
  end;
  if not PrepareForCompile then
    Exit;
  fCompiler.CheckSyntax;
end;

procedure TMainForm.EditorSaveTimer(Sender: TObject);
var
  e: TEditor;
  i: integer;
  EditorSaveList: TList;
  NewFileName: String;
begin
  EditorSaveList := TList.Create;
  try
    // Assemble a list of files that need saving
    case devEditor.AutoSaveFilter of
      0: begin // Save current file
          e := fEditorList.GetEditor;
          if Assigned(e) and not e.New then // don't save untitled files
            EditorSaveList.Add(e);
        end;
      1: begin // Save all open files
          for I := 0 to EditorList.PageCount - 1 do begin
            e := fEditorList[i];
            if Assigned(e) and not e.New then
              EditorSaveList.Add(e);
          end;
        end;
      2: begin // Save all project files
          for I := 0 to EditorList.PageCount - 1 do begin
            e := fEditorList[i];
            if Assigned(e) and e.InProject and not e.New then
              EditorSaveList.Add(e);
          end;
        end;
    end;

    // Then process the list
    // For each file, get original filename, determine copy filename, and save the copy
    for I := 0 to EditorSaveList.Count - 1 do begin
      e := TEditor(EditorSaveList[i]);
      case devEditor.AutoSaveMode of
        0: begin // overwrite (standard save)
            if e.Text.Modified and e.Save then
              SetStatusbarMessage(Format(Lang[ID_AUTOSAVEDFILE], [e.FileName]));
          end;
        1: begin // append UNIX timestamp (backup copy, don't update class browser)
            NewFileName := ChangeFileExt(e.FileName, '.' + IntToStr(DateTimeToUnix(Now)) + ExtractFileExt(e.FileName));
            e.Text.Lines.SaveToFile(NewFileName);
            SetStatusbarMessage(Format(Lang[ID_AUTOSAVEDFILEAS], [e.FileName, NewFileName]));
          end;
        2: begin // append formatted timestamp (backup copy, don't update class browser)
            NewFileName := ChangeFileExt(e.FileName, '.' + FormatDateTime('yyyy mm dd hh mm ss', Now) +
              ExtractFileExt(e.FileName));
            e.Text.Lines.SaveToFile(NewFileName);
            SetStatusbarMessage(Format(Lang[ID_AUTOSAVEDFILEAS], [e.FileName, NewFileName]));
          end;
      end;
    end;
  finally
    // Do not save members.
    EditorSaveList.Free;
  end;
end;

procedure TMainForm.EditorPageControlChange(Sender: TObject);
var
  e: TEditor;
  PageControl: TPageControl;
  I: integer;
begin
  // Determine who sent this message
  PageControl := TPageControl(Sender);
  e := fEditorList.GetEditor(-1, PageControl);
  if Assigned(e) then begin
    // Update focus so user can keep typing
    if e.Text.CanFocus then // TODO: can fail for some reason
      e.Text.SetFocus; // this should trigger then OnEnter even of the Text control
    // The other tab may be for Windows, and its headers are not these
    if not Assigned(fProject) and CppParser.Enabled then begin
      SelectParserTarget(e.FileName);
      CppParser.ParseFile(e.FileName, False, True);
    end;
    if SingleFileInView <> fToolbarFile then
      RebuildClassesToolbar;

    // No editors are visible
  end else begin
    // Set title bar to current file
    UpdateAppTitle;

    // Set classbrowser to current file
    ClassBrowser.CurrentFile := '';
    // Set compiler selector to current file
    UpdateCompilerList;

    // Update status bar
    SetStatusbarLineCol;

    // Update bookmark menu
    for i := 1 to 9 do begin
      TogglebookmarksPopItem.Items[i - 1].Checked := false;
      TogglebookmarksItem.Items[i - 1].Checked := false;
    end;

    // Update focus of incremental search
    if Assigned(IncrementalForm) and IncrementalForm.Showing then
      IncrementalForm.Close;
  end;
end;

procedure TMainForm.actConfigdevShortcutsExecute(Sender: TObject);
begin
  Shortcuts.Edit(
    Lang[ID_SC_CAPTION], // window
    Lang[ID_SC_HDRENTRY], // column 1
    Lang[ID_SC_HDRSHORTCUT], // column 2
    Lang[ID_SC_NEWTIP], // hint
    Lang[ID_BTN_OK], // OK button
    Lang[ID_BTN_CANCEL], // Cancel button
    Lang[ID_SC_RESETALL], // Reset All button
    Lang[ID_SC_RESETCURRENT], // Reset Current button
    Lang[ID_SC_NEWREPLACEHINT], // messagebox text when replacing
    Lang[ID_SC_CONFIRMALL], // messagebox text when setting to defaults
    Lang[ID_SC_CONFIRMONE], // messagebox text when setting to defaults
    Lang[ID_SC_BUTTON]); // Button/Misc
end;

procedure TMainForm.DateTimeMenuItemClick(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.InsertString(FormatDateTime('dd/mm/yy hh:nn', Now), TRUE);
end;

procedure TMainForm.CommentheaderMenuItemClick(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    e.InsertString('/*' + #13#10 +
      '	Name: ' + #13#10 +
      '	Copyright: ' + #13#10 +
      '	Author: ' + #13#10 +
      '	Date: ' + FormatDateTime('dd/mm/yy hh:nn', Now) + #13#10 +
      '	Description: ' + #13#10 +
      '*/' + #13#10, true);
  end;
end;

procedure TMainForm.EditorPageControlMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y:
  Integer);
var
  PageIndex: integer;
  SenderPageControl: TPageControl;
  e: TEditor;
begin
  SenderPageControl := TPageControl(Sender);
  if Button = mbRight then begin // select new tab even with right mouse button
    PageIndex := SenderPageControl.IndexOfTabAt(X, Y);
    if PageIndex <> -1 then begin
      SenderPageControl.ActivePageIndex := PageIndex;
      SenderPageControl.OnChange(SenderPageControl);
    end;
  end else if Button = mbMiddle then begin
    PageIndex := SenderPageControl.IndexOfTabAt(X, Y);
    if PageIndex <> -1 then begin
      e := fEditorList.GetEditor(PageIndex, SenderPageControl);
      if Assigned(e) then
        fEditorList.CloseEditor(e);
    end;
  end
  else // see if it's a drag operation
  begin
    if (Button = mbLeft) and (SenderPageControl.ActivePageIndex >= 0) then
      SenderPageControl.Pages[SenderPageControl.ActivePageIndex].BeginDrag(False);
  end;
end;

procedure TMainForm.actNewTemplateUpdate(Sender: TObject);
begin
  actNewTemplate.Enabled := Assigned(fProject);
end;

procedure TMainForm.actCommentExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(TSynEditEx.ecComment, #0, nil);
end;

procedure TMainForm.actUncommentExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(TSynEditEx.ecUncomment, #0, nil);
end;

procedure TMainForm.actToggleCommentExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(TSynEditEx.ecToggleComment, #0, nil);
end;

procedure TMainForm.actIndentExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.IndentSelection;
end;

procedure TMainForm.actUnindentExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.UnindentSelection;
end;

procedure TMainForm.EditorPageControlDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  I: integer;
  SenderPageControl: TPageControl;
begin
  SenderPageControl := TPageControl(Sender);
  I := SenderPageControl.IndexOfTabAt(X, Y);
  if (Source is TTabSheet) and (I <> SenderPageControl.ActivePageIndex) then
    SenderPageControl.Pages[SenderPageControl.ActivePageIndex].PageIndex := I;
end;

procedure TMainForm.EditorPageControlDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept:
  Boolean);
var
  I: integer;
  SenderPageControl: TPageControl;
begin
  SenderPageControl := TPageControl(Sender);
  I := SenderPageControl.IndexOfTabAt(X, Y);
  Accept := (Source is TTabSheet) and (I <> SenderPageControl.ActivePageIndex);
end;

procedure TMainForm.actGotoFunctionExecute(Sender: TObject);
var
  e: TEditor;
  st: PStatement;
begin
  e := fEditorList.GetEditor;
  if not Assigned(e) then
    Exit;

  with TFunctionSearchForm.Create(Self) do try

    fFileName := e.FileName;
    fParser := CppParser;

    if (ShowModal = mrOK) and Assigned(lvEntries.Selected) then begin
      st := PStatement(lvEntries.Selected.Data);
      if Assigned(st) then begin
        if st^._HasDefinition then
          e.SetCaretPosAndActivate(st^._DefinitionLine, 1)
        else
          e.SetCaretPosAndActivate(st^._Line, 1);
      end;
    end;
  finally
    Free;
  end;
end;

procedure TMainForm.actBrowserGotoDeclarationUpdate(Sender: TObject);
begin
  TAction(Sender).Enabled := Assigned(ClassBrowser.Selected);
end;

procedure TMainForm.actBrowserGotoDefinitionUpdate(Sender: TObject);
begin
  TAction(Sender).Enabled := Assigned(ClassBrowser.Selected);
end;

procedure TMainForm.actBrowserNewClassUpdate(Sender: TObject);
begin
  TAction(Sender).Enabled := Assigned(fProject);
end;

procedure TMainForm.actBrowserNewMemberUpdate(Sender: TObject);
begin
  if Assigned(ClassBrowser.Selected) and Assigned(ClassBrowser.Selected.Data) then
    TCustomAction(Sender).Enabled := (PStatement(ClassBrowser.Selected.Data)^._Kind = skClass)
  else
    TCustomAction(Sender).Enabled := False;
end;

procedure TMainForm.actBrowserNewVarUpdate(Sender: TObject);
begin
  if Assigned(ClassBrowser.Selected) and Assigned(ClassBrowser.Selected.Data) then
    TCustomAction(Sender).Enabled := (PStatement(ClassBrowser.Selected.Data)^._Kind = skClass)
  else
    TCustomAction(Sender).Enabled := False;
end;

procedure TMainForm.actBrowserViewAllUpdate(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := True;
end;

procedure TMainForm.actBrowserGotoDeclarationExecute(Sender: TObject);
var
  Editor: TEditor;
  Node: TTreeNode;
  FileName: String;
  Line: integer;
  Statement: PStatement;
begin
  Node := ClassBrowser.Selected;
  Statement := PStatement(Node.Data);
  FileName := Statement^._FileName;
  Line := Statement^._Line;
  Editor := fEditorList.GetEditorFromFileName(FileName, TEncoding.Default);
  if Assigned(Editor) then begin
    Editor.SetCaretPosAndActivate(Line, 1);
  end;
end;

procedure TMainForm.actBrowserGotoDefinitionExecute(Sender: TObject);
var
  Editor: TEditor;
  Node: TTreeNode;
  FileName: String;
  Line: integer;
  Statement: PStatement;
begin
  Node := ClassBrowser.Selected;
  Statement := PStatement(Node.Data);
  FileName := Statement^._DefinitionFileName;
  Line := Statement^._DefinitionLine;
  Editor := fEditorList.GetEditorFromFileName(FileName, TEncoding.Default);
  if Assigned(Editor) then begin
    Editor.SetCaretPosAndActivate(Line, 1);
  end;
end;

procedure TMainForm.actBrowserNewClassExecute(Sender: TObject);
begin
  with TNewClassForm.Create(Self) do try
    ShowModal;
  finally
    Close;
  end;
end;

procedure TMainForm.actBrowserNewMemberExecute(Sender: TObject);
begin
  with TNewFunctionForm.Create(Self) do try
    ShowModal;
  finally
    Close;
  end;
end;

procedure TMainForm.actBrowserNewVarExecute(Sender: TObject);
begin
  with TNewVarForm.Create(Self) do try
    ShowModal;
  finally
    Close;
  end;
end;

procedure TMainForm.actBrowserViewAllExecute(Sender: TObject);
var
  e: TEditor;
begin
  ClassBrowser.ShowFilter := sfAll;
  actBrowserViewAll.Checked := True;
  actBrowserViewProject.Checked := False;
  actBrowserViewCurrent.Checked := False;
  actBrowserViewIncludes.Checked := False;
  e := fEditorList.GetEditor;
  if Assigned(e) then
    ClassBrowser.CurrentFile := e.FileName
  else
    ClassBrowser.CurrentFile := '';
  devClassBrowsing.ShowFilter := Ord(ClassBrowser.ShowFilter);
end;

procedure TMainForm.actBrowserViewProjectExecute(Sender: TObject);
var
  e: TEditor;
begin
  ClassBrowser.ShowFilter := sfProject;
  actBrowserViewAll.Checked := False;
  actBrowserViewProject.Checked := True;
  actBrowserViewCurrent.Checked := False;
  actBrowserViewIncludes.Checked := False;
  e := fEditorList.GetEditor;
  if Assigned(e) then
    ClassBrowser.CurrentFile := e.FileName
  else
    ClassBrowser.CurrentFile := '';
  devClassBrowsing.ShowFilter := Ord(ClassBrowser.ShowFilter);
end;

procedure TMainForm.actBrowserViewCurrentExecute(Sender: TObject);
var
  e: TEditor;
begin
  ClassBrowser.ShowFilter := sfCurrent;
  actBrowserViewAll.Checked := False;
  actBrowserViewProject.Checked := False;
  actBrowserViewCurrent.Checked := True;
  actBrowserViewIncludes.Checked := False;
  e := fEditorList.GetEditor;
  if Assigned(e) then
    ClassBrowser.CurrentFile := e.FileName
  else
    ClassBrowser.CurrentFile := '';
  devClassBrowsing.ShowFilter := Ord(ClassBrowser.ShowFilter);
end;

procedure TMainForm.actBrowserViewIncludesExecute(Sender: TObject);
var
  e: TEditor;
begin
  ClassBrowser.ShowFilter := sfSystemFiles;
  actBrowserViewAll.Checked := False;
  actBrowserViewProject.Checked := False;
  actBrowserViewCurrent.Checked := False;
  actBrowserViewIncludes.Checked := True;
  e := fEditorList.GetEditor;
  if Assigned(e) then
    ClassBrowser.CurrentFile := e.FileName
  else
    ClassBrowser.CurrentFile := '';
  devClassBrowsing.ShowFilter := Ord(ClassBrowser.ShowFilter);
end;

// The program of the current file or project; '' without one
function TMainForm.ProfiledProgram: String;
var
  e: TEditor;
begin
  Result := '';
  e := fEditorList.GetEditor;
  case GetCompileTarget of
    ctProject: Result := fProject.Executable;
    ctFile: if Assigned(e) then begin
      Result := ChangeFileExt(e.FileName, EXE_EXT);
      if fCompiler.WindowsActive then
        Result := ChangeFileExt(e.FileName, '.exe');
    end;
  end;
end;

// What a profiled run leaves next to the program
function TMainForm.ProfileDataFile(const ProgramFile: String): String;
begin
{$IFNDEF DARWIN}
  if not fCompiler.WindowsActive then
    Exit(ExtractFilePath(ProgramFile) + GPROF_CHECKFILE);
{$ENDIF}
  Result := ProgramFile + TIMES_EXT;
end;

procedure TMainForm.actProfileExecute(Sender: TObject);
var
  ProfilingEnabled, StripEnabled: boolean;
  path: String;
begin
  if not BindExistingTarget or not fCompiler.SelectCompatibility then Exit;
  case GetCompileTarget of
    ctProject: begin
        // Check if we enabled proper options
        ProfilingEnabled := fProject.GetCompilerOption(PROFILE_OPTION) <> 0;
        StripEnabled := fProject.GetCompilerOption('-s') <> 0;

        // Ask the user if he wants to enable profiling
        if (not ProfilingEnabled or StripEnabled) and (MessageDlg(Lang[ID_MSG_NOPROFILE], mtConfirmation, [mbYes, mbNo],
          0) = mrYes) then begin

          // Enable profiling, disable stripping
          fProject.SetCompilerOption(PROFILE_OPTION, 1);
          fProject.SetCompilerOption('-s', 0);

          StartCompilation(True, csaProfile);
          Exit;
        end;
      end;
    ctFile: begin
        // Check if we enabled proper options
        with devCompilerSets.CompilationSet do begin
          ProfilingEnabled := GetOption(PROFILE_OPTION) <> 0;
          StripEnabled := GetOption('-s') <> 0;
        end;

        // Ask the user if he wants to enable profiling
        if (not ProfilingEnabled or StripEnabled) and (MessageDlg(Lang[ID_MSG_NOPROFILE], mtConfirmation, [mbYes, mbNo],
          0) = mrYes) then begin

          // Enable profiling, disable stripping
          with devCompilerSets.CompilationSet do begin
            SetOption(PROFILE_OPTION, 1);
            SetOption('-s', 0);
          end;

          // Save changes to compiler set
          devCompilerSets.SaveSet(devCompilerSets.CompilationSetIndex);

          StartCompilation(True, csaProfile);
          Exit;
        end;
      end;
  end;

  // If we're done setting up options, check if there's profiling data already
  if ProfiledProgram = '' then Exit;
  path := ProfileDataFile(ProfiledProgram);

  //Gather data by running our project...
  fRunEndAction := reaProfile;
  // Older than the program: of another version of it
  if not FileExists(path) or (FileAge(path) < FileAge(ProfiledProgram)) then begin
    DeleteFile(path);
    fRunEndAction := reaProfile;
    actRunExecute(nil);
  end else begin // If the data is there, open up the form
    RunEndProc;
  end;
end;

procedure TMainForm.actCloseAllButThisExecute(Sender: TObject);
begin
  ClassBrowser.BeginUpdate;
  try
    fEditorList.CloseAllButThis;
  finally
    ClassBrowser.EndUpdate;
  end;
end;

procedure TMainForm.lvBacktraceCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if not (cdsSelected in State) then begin
    if Assigned(Item.Data) then
      Sender.Canvas.Font.Color := clBlue
    else
      Sender.Canvas.Font.Color := clWindowText;
  end;
end;

procedure TMainForm.lvBacktraceMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  It: TListItem;
begin
  with Sender as TListView do begin
    It := GetItemAt(X, Y);
    if Assigned(It) and Assigned(It.Data) then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
  end;
end;

procedure TMainForm.FileMonitorNotifyChange(Sender: TObject; ChangeType: TdevMonitorChangeType; Filename: String);
var
  e: TEditor;
  p: TBufferCoord;
begin
  // Another question is open: this one waits until it closes
  if Application.ModalLevel > 0 then begin
    if fPendingFileChanges.IndexOf(Filename) < 0 then
      fPendingFileChanges.AddObject(Filename, TObject(PtrInt(Ord(ChangeType))));
    Exit;
  end;
  // Deactivate monitoring for this file. One message is enough
  FileMonitor.BeginUpdate;
  try
    case ChangeType of
      mctChanged: begin
          Application.Restore;
          if MessageDlg(Format(Lang[ID_ERR_FILECHANGED], [Filename]), mtConfirmation, [mbYes, mbNo], 0) = mrYes then
            begin
            e := fEditorList.GetEditorFromFileName(Filename, TEncoding.Default);
            if Assigned(e) then begin
              p := e.Text.CaretXY;
              e.Text.Lines.LoadFromFile(Filename);
              if (p.Line <= e.Text.Lines.Count) then
                e.Text.CaretXY := p;
            end;
          end;
        end;
      mctDeleted: begin
          Application.Restore;
          case MessageDlg(Format(Lang[ID_ERR_RENAMEDDELETEDKEEP], [Filename]), mtInformation, [mbYes, mbNo], 0) of
            mrYes: begin
                e := fEditorList.FileIsOpen(Filename);
                if Assigned(e) then
                  e.Text.Modified := True;
              end;
            mrNo: begin
                e := fEditorList.FileIsOpen(Filename);
                if Assigned(e) then
                  fEditorList.CloseEditor(e);
              end;
          end;
        end;
    end;
  finally
    FileMonitor.EndUpdate;
  end;
end;

procedure TMainForm.ApplicationModalEnd(Sender: TObject);
begin
  if fPendingFileChanges.Count > 0 then
    Application.QueueAsyncCall(NotifyPendingFiles, 0);
end;

procedure TMainForm.NotifyPendingFiles(Data: PtrInt);
var
  FileName: String;
  ChangeType: TdevMonitorChangeType;
begin
  while (fPendingFileChanges.Count > 0) and (Application.ModalLevel = 0) do begin
    FileName := fPendingFileChanges[0];
    ChangeType := TdevMonitorChangeType(PtrInt(fPendingFileChanges.Objects[0]));
    fPendingFileChanges.Delete(0);
    if Assigned(fEditorList.FileIsOpen(FileName)) then
      FileMonitorNotifyChange(FileMonitor, ChangeType, FileName);
  end;
end;

procedure TMainForm.actFilePropertiesExecute(Sender: TObject);
begin
  with TFilePropertiesForm.Create(Self) do begin
    if TAction(Sender).ActionComponent = mnuUnitProperties then
      if Assigned(fProject) and
        Assigned(ProjectView.Selected) and (ProjectView.Selected.Level >= 1) and
        (ProjectView.Selected.Data <> Pointer(-1)) then
        SetFile(fProject.Units[PtrInt(ProjectView.Selected.Data)].FileName);
    ShowModal;
  end;
end;

procedure TMainForm.actViewToDoListExecute(Sender: TObject);
begin
  TViewToDoForm.Create(Self).ShowModal;
end;

procedure TMainForm.actAddToDoExecute(Sender: TObject);
begin
  TAddToDoForm.Create(Self).ShowModal;
end;

procedure TMainForm.actProjectNewFolderExecute(Sender: TObject);
var
  fp, S: String;
begin
  S := 'New folder';
  if InputQuery(Lang[ID_POP_ADDFOLDER], Lang[ID_MSG_ADDBROWSERFOLDER], S) and (S <> '') then begin
    fp := fProject.GetFolderPath(ProjectView.Selected);
    if fp <> '' then
      fProject.AddFolder(fp + '/' + S)
    else
      fProject.AddFolder(S);
  end;
end;

procedure TMainForm.actProjectRemoveFolderExecute(Sender: TObject);
begin
  // Useless check...
  if not Assigned(fProject) then
    exit;

  // Check if the current item is a folder
  if Assigned(ProjectView.Selected) and (ProjectView.Selected.Data = Pointer(-1)) then

    // Ask if we want to remove...
    if MessageDlg(Lang[ID_MSG_REMOVEBROWSERFOLDER], mtConfirmation, [mbYes, mbNo], 0) = mrYes then begin
      ProjectView.Items.BeginUpdate;
      try
        fProject.RemoveFolder(ProjectView.Selected);
      finally
        ProjectView.Items.EndUpdate;
      end;
    end;
end;

procedure TMainForm.actProjectRenameFolderExecute(Sender: TObject);
var
  S: String;
begin
  if Assigned(ProjectView.Selected) and (ProjectView.Selected.Data = Pointer(-1)) then begin
    S := ProjectView.Selected.Text;
    if InputQuery(Lang[ID_POP_RENAMEFOLDER], Lang[ID_MSG_RENAMEBROWSERFOLDER], S) and (S <> '') then begin
      ProjectView.Selected.Text := S;
      fProject.UpdateFolders;
    end;
  end;
end;

{ begin XXXKF changed }

procedure TMainForm.ProjectViewDragOver(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
var
  Item: TTreeNode;
  Hits: THitTests;
begin
  Hits := ProjectView.GetHitTestInfoAt(X, Y);
  if ([htOnItem, htOnRight, htToRight] * Hits) <> [] then
    Item := ProjectView.GetNodeAt(X, Y)
  else
    Item := nil;
  Accept :=
    (
    (Sender = ProjectView) and Assigned(ProjectView.Selected) and Assigned(Item) //and
    // drop node is a folder or the project
    and ((Item.Data = Pointer(-1)) or (Item.SelectedIndex = 0))
    );
end;

procedure TMainForm.ProjectViewDragDrop(Sender, Source: TObject; X,
  Y: Integer);
var
  Item: TTreeNode;
  srcNode: TTreeNode;
  WasExpanded: Boolean;
  I: integer;
begin
  if not (Source is TTreeView) then
    exit;
  if ([htOnItem, htOnRight, htToRight] * ProjectView.GetHitTestInfoAt(X, Y)) <> [] then
    Item := ProjectView.GetNodeAt(X, Y)
  else
    Item := nil;
  for I := 0 to ProjectView.SelectionCount - 1 do begin
    srcNode := ProjectView.Selections[I];
    // Not the project itself, nor a folder into itself or its own subfolder
    if (srcNode.Level < 1) or (Assigned(Item) and ((Item = srcNode) or Item.HasAsParent(srcNode))) then
      Continue;
    if not Assigned(Item) then begin
      if srcNode.Data <> Pointer(-1) then
        fProject.Units[PtrInt(srcNode.Data)].Folder := '';
      srcNode.MoveTo(ProjectView.Items[0], naAddChild);
    end else begin
      if srcNode.Data <> Pointer(-1) then begin
        if Item.Data = Pointer(-1) then
          fProject.Units[PtrInt(srcNode.Data)].Folder := fProject.GetFolderPath(Item)
        else
          fProject.Units[PtrInt(srcNode.Data)].Folder := '';
      end;
      WasExpanded := Item.Expanded;
      ProjectView.Items.BeginUpdate;
      srcNode.MoveTo(Item, naAddChild);
      if not WasExpanded then
        Item.Collapse(False);
      Item.AlphaSort;
      ProjectView.Items.EndUpdate;

      fProject.UpdateFolders;
    end;
  end;
end;

procedure TMainForm.ViewCPUItemClick(Sender: TObject);
begin
  if not Assigned(CPUForm) then begin
    CPUForm := TCPUForm.Create(self);
    CPUForm.Show;
  end;
end;

procedure TMainForm.edGdbCommandKeyPress(Sender: TObject; var Key: Char);
begin
  if fDebugger.Executing then begin
    if Key = Chr(VK_RETURN) then
      if GdbCommandTyped then
        Key := #0;

    // View command examples only when edit is empty or when the UI itself added the current command
    fDebugger.CommandChanged := true;
  end;
end;

// macOS: Cocoa's combo box takes Enter before KeyPress, only KeyDown sees it
procedure TMainForm.edGdbCommandKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
    if GdbCommandTyped then
      Key := 0;
end;

// The command typed for the debugger, sent; False if there is none
function TMainForm.GdbCommandTyped: Boolean;
begin
  Result := fDebugger.Executing and (Length(edGdbCommand.Text) > 0);
  if not Result then
    Exit;

  // Make sure not to remove selected text
  edGdbCommand.SelStart := 0;
  edGdbCommand.SelLength := 0;

  fDebugger.UserCommand(edGdbCommand.Text);

  if edGdbCommand.Items.IndexOf(edGdbCommand.Text) = -1 then
    edGdbCommand.AddItem(edGdbCommand.Text, nil);
end;

procedure TMainForm.actExecParamsExecute(Sender: TObject);
begin
  with TParamsForm.Create(self) do try
    case GetCompileTarget of
      ctNone, ctFile:
        ParamEdit.Text := fCompiler.RunParams;
      ctProject: begin
          HostEdit.Text := fProject.Options.HostApplication;
          ParamEdit.Text := fProject.Options.CmdLineArgs;
        end;
    end;
    if not Assigned(fProject) or (fProject.Options.typ <> dptDyn) then
      DisableHost;
    if (ShowModal = mrOk) then begin
      case GetCompileTarget of
        ctNone, ctFile:
          fCompiler.RunParams := ParamEdit.Text;
        ctProject: begin
            if (HostEdit.Enabled) then
              fProject.Options.HostApplication := HostEdit.Text;
            fProject.Options.CmdLineArgs := ParamEdit.Text;
            fProject.Modified := true;
          end;
      end;
    end;
  finally
    Free;
  end;
end;

procedure TMainForm.actShowTipsExecute(Sender: TObject);
begin
  with TTipOfTheDayForm.Create(Self) do
    ShowModal;
end;

procedure TMainForm.CppParserStartParsing(Sender: TObject);
var
  e: TEditor;
begin
  // No Application.ProcessMessages while parsing: the parser frees and
  // rebuilds its statements, which the class browser, completion and tooltips
  // point into; letting clicks and paints in at that moment read freed memory

  // Loading...
  Screen.Cursor := crHourglass;

  // Pause updating the class browser (which will be invalidated), and drop
  // its nodes, which point to the statements; EndUpdate rebuilds them
  ClassBrowser.BeginUpdate;
  ClassBrowser.Items.Clear;

  // Hide anything that uses the database (which will be invalidated)
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    e.FunctionTip.ReleaseHandle;
    e.CompletionBox.Hide;
  end;

  fParseStartTime := GetTickCount64;
end;

procedure TMainForm.CppParserTotalProgress(Sender: TObject; const FileName: string; Total, Current: Integer);
var
  ShowStep: Integer;
begin
  // Mention every 5% progress
  ShowStep := Total div 20;

  // For Total = 1, avoid division by zero
  if ShowStep = 0 then
    ShowStep := 1;

  // Only show if needed (it's a very slow operation)
  if (Current mod ShowStep = 0) or (Current = 1) then begin
    SetStatusBarMessage(Format(Lang[ID_PARSINGFILECOUNT], [Current, Total, Filename]));
    StatusBar.Update; // repaint only, see CppParserStartParsing
  end;
end;

procedure TMainForm.CppParserEndParsing(Sender: TObject; Total: Integer);
var
  ParseTimeFloat, ParsingFrequency: Extended;
begin
  Screen.Cursor := crDefault;

  // Done. Rebuild stuff that uses the database
  RebuildClassesToolbar;

  // The class browser can redraw again
  ClassBrowser.EndUpdate;

  // do this work only if this was the last file scanned
  ParseTimeFloat := (GetTickCount64 - fParseStartTime) / 1000;
  if Total > 1 then begin
    if ParseTimeFloat <> 0 then
      ParsingFrequency := Total / ParseTimeFloat
    else
      ParsingFrequency := 999;
    SetStatusbarMessage(Format(Lang[ID_DONEPARSINGINCOUNT], [Total, ParseTimeFloat, ParsingFrequency]))
  end else
    SetStatusbarMessage(Format(Lang[ID_DONEPARSINGIN], [ParseTimeFloat]));
end;

procedure TMainForm.UpdateAppTitle;
var
  e: TEditor;
begin
  UpdateTargetSelector;
  if (SingleFileInView <> fToolbarFile) and not (csDestroying in ComponentState) then
    RebuildClassesToolbar;
  if Assigned(fProject) then begin
    if fDebugger.Executing then begin
      Caption := Format('%s - [%s] - [Debugging] - %s %s',
        [fProject.Name, ExtractFilename(fProject.Filename), DEVCPP, DEVCPP_VERSION]);
      Application.Title := Format('%s - [Debugging] - %s', [fProject.Name, DEVCPP]);
    end else if devExecutor.Running then begin
      Caption := Format('%s - [%s] - [Executing] - %s %s',
        [fProject.Name, ExtractFilename(fProject.Filename), DEVCPP, DEVCPP_VERSION]);
      Application.Title := Format('%s - [Executing] - %s', [fProject.Name, DEVCPP]);
    end else if fCompiler.Compiling then begin
      Caption := Format('%s - [%s] - [Compiling] - %s %s',
        [fProject.Name, ExtractFilename(fProject.Filename), DEVCPP, DEVCPP_VERSION]);
      Application.Title := Format('%s - [Compiling] - %s', [fProject.Name, DEVCPP]);
    end else begin
      Caption := Format('%s - [%s] - %s %s',
        [fProject.Name, ExtractFilename(fProject.Filename), DEVCPP, DEVCPP_VERSION]);
      Application.Title := Format('%s - %s', [fProject.Name, DEVCPP]);
    end;
  end else begin
    e := fEditorList.GetEditor;
    if Assigned(e) then begin
      if fDebugger.Executing then begin
        Caption := Format('%s - [Debugging] - %s %s', [e.FileName, DEVCPP, DEVCPP_VERSION]);
        Application.Title := Format('%s - [Debugging] - %s', [ExtractFileName(e.FileName), DEVCPP]);
      end else if devExecutor.Running then begin
        Caption := Format('%s - [Executing] - %s %s', [e.FileName, DEVCPP, DEVCPP_VERSION]);
        Application.Title := Format('%s - [Executing] - %s', [ExtractFileName(e.FileName), DEVCPP]);
      end else if fCompiler.Compiling then begin
        Caption := Format('%s - [Compiling] - %s %s', [e.FileName, DEVCPP, DEVCPP_VERSION]);
        Application.Title := Format('%s - [Compiling] - %s', [ExtractFileName(e.FileName), DEVCPP]);
      end else begin
        Caption := Format('%s - %s %s', [e.FileName, DEVCPP, DEVCPP_VERSION]);
        Application.Title := Format('%s - %s', [ExtractFileName(e.FileName), DEVCPP]);
      end;
    end else begin
      Caption := Format('%s %s', [DEVCPP, DEVCPP_VERSION]);
      Application.Title := Format('%s', [DEVCPP]);
    end;
  end;
end;

procedure TMainForm.actAbortCompilationUpdate(Sender: TObject);
begin
  TAction(Sender).Enabled := fCompiler.Compiling;
end;

procedure TMainForm.actAbortCompilationExecute(Sender: TObject);
begin
  fCompiler.AbortThread;
end;

{ begin XXXKF }

procedure TMainForm.actWindowMenuExecute(Sender: TObject);
var
  Item: TMenuItem;
  E: TEditor;
  i: integer;
  Act: TAction;
begin
  // Remove old items
  while WindowMenu.Count > 8 do begin
    Item := WindowMenu.Items[7];
    WindowMenu.Remove(Item);
    Item.Destroy;
  end;

  // Add new items, 9 at most
  for i := 0 to min(9, pred(EditorList.PageCount)) do begin
    e := fEditorList[i];
    if Assigned(e) then begin
      Item := TMenuItem.Create(self);

      // Create an action that executes when clicking on the item
      Act := TAction.Create(Item);
      Act.Name := 'dynactOpenEditorByTag';
      Act.Tag := PtrInt(e); // Integer cut the address in half on 64 bits
      Act.OnExecute := actOpenEditorByTagExecute;

      // Attach it to the new menu item
      Item.Action := Act;
      Item.Caption := '&' + IntToStr(i) + ' ' + e.FileName;
      if e.Text.Modified then
        Item.Caption := Item.Caption + ' *';
      WindowMenu.Insert(WindowMenu.Count - 1, Item);
    end;
  end;
end;

procedure TMainForm.RemoveItem(Node: TTreeNode);
begin
  if Assigned(Node) and (Node.Level >= 1) then begin
    if Node.Data = Pointer(-1) then
      actProjectRemoveFolderExecute(nil)
    else
      fProject.RemoveEditor(PtrInt(Node.Data), true);
  end;
end;

procedure TMainForm.ProjectViewKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_DELETE) and Assigned(ProjectView.Selected) then
    RemoveItem(ProjectView.Selected)
  else if (Key = VK_ESCAPE) and (Shift = []) then begin
    if (EditorList.PageCount > 0) then
      fEditorList.GetEditor(-1).Activate;
  end else if (Key = VK_ESCAPE) and (Shift = [ssShift]) then begin
    actProjectManager.Checked := False;
    actProjectManagerExecute(nil);
    if (EditorList.PageCount > 0) then
      fEditorList.GetEditor(-1).Activate;
  end else if (Key = VK_RETURN) and Assigned(ProjectView.Selected) then begin
    if ProjectView.Selected.Data <> Pointer(-1) then begin { if not a directory }
      OpenUnit;
      if Shift = [ssShift] then begin
        {
         crap hack, SHIFT+ENTER=open file and close projman
         I *really* don't think it's the acceptable interface idea.
         Can't find a better one though.
        }
        actProjectManager.Checked := False;
        actProjectManagerExecute(nil);
      end;
    end;
  end;
end;

procedure TMainForm.ProjectViewChanging(Sender: TObject; Node: TTreeNode; var AllowChange: Boolean);
begin
  Node.MakeVisible;
end;

procedure TMainForm.actOpenEditorByTagExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditorFromTag(TAction(Sender).Tag);
  if Assigned(e) then
    e.Activate;
end;

{ end XXXKF }

procedure TMainForm.actGotoProjectManagerExecute(Sender: TObject);
begin
  if not actProjectManager.Checked then begin
    actProjectManager.Checked := True;
    actProjectManagerExecute(nil);
  end;
  LeftPageControl.ActivePageIndex := 0;
  ProjectView.SetFocus;
end;

procedure TMainForm.ListItemClick(Sender: TObject);
var
  I: integer;
  e: TEditor;
  item: TListItem;
begin
  with TWindowListForm.Create(self) do try
    // Fill here instead of in Window itself?
    UnitList.Items.BeginUpdate;
    try
      for I := 0 to fEditorList.PageCount - 1 do begin
        e := fEditorList[i];

        item := UnitList.Items.Add;
        item.Caption := ExtractFileName(e.FileName);
        item.SubItems.Add(e.FileName);
      end;
    finally
      UnitList.Items.EndUpdate;
    end;

    if (ShowModal = mrOk) and (UnitList.ItemIndex <> -1) then begin
      e := fEditorList[UnitList.ItemIndex];
      if Assigned(e) then
        e.Activate;
    end;
  finally
    Close;
  end;
end;

procedure TMainForm.ProjectViewCompare(Sender: TObject; Node1, Node2: TTreeNode; var Compare: Integer);
begin
  if (Node1.Data = pointer(-1)) and (Node2.Data = pointer(-1)) then
    Compare := CompareStr(Node1.Text, Node2.Text)
  else if Node1.Data = pointer(-1) then
    Compare := -1
  else if Node2.Data = pointer(-1) then
    Compare := +1
  else
    Compare := CompareStr(Node1.Text, Node2.Text);
end;

procedure TMainForm.ProjectViewKeyPress(Sender: TObject; var Key: Char);
begin
  // fixs an annoying bug/behavior of the tree ctrl (a beep on enter key)
  if Key = #13 then
    Key := #0;
end;

procedure TMainForm.ProjectViewMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  // bug-fix: when *not* clicking on an item, re-opens the last clicked file-node
  // this was introduced in the latest commit by XXXKF (?)
  if (Button = mbLeft) and not (htOnItem in ProjectView.GetHitTestInfoAt(X, Y)) then
    ProjectView.Selected := nil;
end;

procedure TMainForm.GoToClassBrowserItemClick(Sender: TObject);
begin
  if not actProjectManager.Checked then begin
    actProjectManager.Checked := True;
    actProjectManagerExecute(nil);
  end;
  LeftPageControl.ActivePageIndex := 1;
  if ClassBrowser.Visible then
    ClassBrowser.SetFocus;
end;

procedure TMainForm.actBrowserShowInheritedExecute(Sender: TObject);
begin
  actBrowserShowInherited.Checked := not actBrowserShowInherited.Checked;
  devClassBrowsing.ShowInheritedMembers := actBrowserShowInherited.Checked;
  ClassBrowser.ShowInheritedMembers := actBrowserShowInherited.Checked;
  ClassBrowser.Refresh;
end;

procedure TMainForm.ProjectWindowClose(Sender: TObject; var Action: TCloseAction);
begin
  FloatingPojectManagerItem.Checked := False;

  LeftPageControl.Align := alLeft;
  LeftPageControl.Visible := actProjectManager.Checked;
  LeftPageControl.Parent := Self;

  fProjectToolWindow.Free;
  fProjectToolWindow := nil;

  if assigned(fProject) then
    fProject.SetNodeValue(ProjectView.TopItem); // nodes needs to be recreated

end;

procedure TMainForm.ReportWindowClose(Sender: TObject; var Action: TCloseAction);
begin
  FloatingReportWindowItem.Checked := False;

  MessageControl.Align := alBottom;
  MessageControl.Parent := Self;
  MessageControl.Top := SplitterBottom.Top;
  Statusbar.Top := MessageControl.Top + MessageControl.Height;

  fReportToolWindow.Free;
  fReportToolWindow := nil;
end;

procedure TMainForm.FloatingPojectManagerItemClick(Sender: TObject);
var
  SPos: TPoint;
  LeftPageControlW: Integer;
  LeftPageControlH: Integer;
begin
  FloatingPojectManagerItem.Checked := not FloatingPojectManagerItem.Checked;

  if Assigned(fProjectToolWindow) then
    fProjectToolWindow.Close
  else begin
    fProjectToolWindow := TForm.Create(self);
    fProjectToolWindow.Caption := Lang[ID_TB_PROJECT];
    fProjectToolWindow.FormStyle := fsStayOnTop;
    fProjectToolWindow.OnClose := ProjectWindowClose;
    fProjectToolWindow.BorderStyle := bsSizeable;
    fProjectToolWindow.BorderIcons := [biSystemMenu];
    SPos := LeftPageControl.ClientToScreen(TPoint.Zero);
    LeftPageControlW := LeftPageControl.Width;
    LeftPageControlH := LeftPageControl.Height;

    LeftPageControl.Parent := fProjectToolWindow;
    LeftPageControl.Align := alClient;
    LeftPageControl.Visible := True;

    fProjectToolWindow.Show;
    fProjectToolWindow.Left := SPos.X;
    fProjectToolWindow.Top := SPos.Y;
    fProjectToolWindow.ClientWidth := LeftPageControlW;
    fProjectToolWindow.ClientHeight := LeftPageControlH;

    if assigned(fProject) then
      fProject.SetNodeValue(ProjectView.TopItem); // nodes needs to be recreated
  end;
end;

procedure TMainForm.actSaveProjectAsExecute(Sender: TObject);
begin
  if not Assigned(fProject) then
    Exit;

  with TSaveDialog.Create(nil) do try

    Filter := FLT_PROJECTS;
    Options := Options + [ofOverwritePrompt];
    Title := Lang[ID_NV_SAVEPROJECT];

    if Execute then begin
      if not fProject.SaveAll(FileName) then Exit;
      UpdateAppTitle;
    end;
  finally
    Free;
  end;
end;

procedure TMainForm.BuildOpenWith;
var
  idx, idx2: integer;
  item: TMenuItem;
  ext: String;
begin
  mnuOpenWith.Clear;
  if not assigned(fProject) then
    exit;
  if not assigned(ProjectView.Selected) or
    (ProjectView.Selected.Level < 1) then
    exit;
  if ProjectView.Selected.Data = Pointer(-1) then
    Exit;
  idx := PtrInt(ProjectView.Selected.Data);

  ext := ExtractFileExt(fProject.Units[idx].FileName);
  idx2 := devExternalPrograms.AssignedProgram(ext);
  if idx2 <> -1 then begin
    item := TMenuItem.Create(nil);
    item.Caption := ExtractFilename(devExternalPrograms.ProgramName[idx2]);
    item.Tag := idx2;
    item.OnClick := mnuOpenWithClick;
    mnuOpenWith.Add(item);
  end;

end;

procedure TMainForm.ButtonChangeThemeClick(Sender: TObject);
begin
  actEnviroOptionsExecute(sender);
end;

procedure TMainForm.mnuOpenWithClick(Sender: TObject);
var
  idx, idx2: integer;
  item: TMenuItem;
  e: TEditor;
begin
  if (Sender = mnuOpenWith) and (mnuOpenWith.Count > 0) then
    Exit;
  if not Assigned(fProject) then
    Exit;
  if not assigned(ProjectView.Selected) or
    (ProjectView.Selected.Level < 1) then
    exit;
  if ProjectView.Selected.Data = Pointer(-1) then
    Exit;
  idx2 := PtrInt(ProjectView.Selected.Data);

  item := TMenuItem(Sender);
  if item = mnuOpenWith then begin
    idx := -2;
    with TOpenDialog.Create(Self) do try
      Filter := FLT_ALLFILES;
      if Execute then
        idx := devExternalPrograms.AddProgram(ExtractFileExt(fProject.Units[idx2].FileName), Filename);
    finally
      Free;
    end;
  end else
    idx := item.Tag;

  e := fEditorList.FileIsOpen(fProject.Units[idx2].FileName, TRUE);
  if Assigned(e) then
    fEditorList.CloseEditor(e);

  if idx > -1 then // devcpp-based
    devPlatform.ExecuteFile(devExternalPrograms.ProgramName[idx],
      [fProject.Units[idx2].FileName],
      ExtractFilePath(fProject.Units[idx2].FileName))
      // idx=-2 means we prompted the user for a program, but didn't select one
  else if idx <> -2 then // desktop default
    OpenDocument(fProject.Units[idx2].FileName);
end;

// The lists have what is in the project, or in the file in view if it is on its
// own. With the project alone, as in Dev-C++, a single file never showed anything
function TMainForm.InClassesToolbar(Statement: PStatement): Boolean;
begin
  Result := Statement^._InProject or ((fToolbarFile <> '') and ((Statement^._FileName = fToolbarFile) or
    (Statement^._DefinitionFileName = fToolbarFile)));
end;

function TMainForm.SingleFileInView: String;
var
  e: TEditor;
begin
  Result := '';
  if not Assigned(fEditorList) then
    Exit;
  e := fEditorList.GetEditor;
  if Assigned(e) and not e.InProject then
    Result := e.FileName;
end;

procedure TMainForm.RebuildClassesToolbar;
var
  Node: PStatementNode;
  Statement: PStatement;
  OldSelection: String;
begin
  OldSelection := cmbClasses.Text;
  fToolbarFile := SingleFileInView;

  cmbClasses.Items.BeginUpdate;
  try
    cmbClasses.Clear;

    // Add globals list
    cmbClasses.Items.AddObject('(globals)', nil);

    // Add all classes inside the current project
    Node := CppParser.Statements.FirstNode;
    while Assigned(Node) do begin
      Statement := Node^.Data;
      if InClassesToolbar(Statement) and (Statement^._Kind = skClass) then // skClass equals struct + typedef struct + class
        cmbClasses.Items.AddObject(Statement^._Command, Pointer(Statement));
      Node := Node^.NextNode;
    end;

    // if we can't find the old selection anymore (-> -1), default to 0 (globals)
    cmbClasses.ItemIndex := max(0, cmbClasses.Items.IndexOf(OldSelection));
    cmbClassesChange(cmbClasses);
  finally
    cmbClasses.Items.EndUpdate;
  end;
end;

procedure TMainForm.cmbClassesChange(Sender: TObject);
var
  Node: PStatementNode;
  Statement, ParentStatement: PStatement;
  Found: TStringList;
  procedure AddStatementKind(AddKind: TStatementKind);
  begin
    Node := CppParser.Statements.FirstNode;
    while Assigned(Node) do begin
      Statement := Node^.Data;
      if (Statement^._Parent = ParentStatement) and (Statement^._Kind = AddKind) and InClassesToolbar(Statement) then
        Found.AddObject(CppParser.StatementKindStr(AddKind) + ' ' + Statement^._Command + Statement^._Args +
          ' : ' + Statement^._Type,
          Pointer(Statement));
      Node := Node^.NextNode;
    end;
  end;
begin
  Found := TStringList.Create;
  cmbMembers.Items.BeginUpdate;
  try
    cmbMembers.Clear;

    // Select what parent we need to display info for
    if cmbClasses.ItemIndex > 0 then
      ParentStatement := PStatement(cmbClasses.Items.Objects[cmbClasses.ItemIndex]) // any class
    else if cmbClasses.ItemIndex = 0 then
      ParentStatement := nil // '(globals)'
    else
      Exit; // -1?

    // Show functions that belong to this scope or class/struct
    AddStatementKind(skConstructor);
    AddStatementKind(skDestructor);
    AddStatementKind(skFunction);
    Found.Sort;
    // While none is chosen, it says what it is
    if Found.Count > 0 then
      cmbMembers.Items.Add(Lang[80337])
    else
      cmbMembers.Items.Add(Lang[80338]);
    cmbMembers.Items.AddStrings(Found);
    cmbMembers.ItemIndex := 0;
  finally
    Found.Free;
    cmbMembers.Items.EndUpdate;
  end;
end;

procedure TMainForm.cmbMembersChange(Sender: TObject);
var
  Statement: PStatement;
  Line: Integer;
  e: TEditor;
  FileName: String;
begin
  if cmbMembers.ItemIndex = -1 then // sometimes happens too?
    Exit;

  Statement := PStatement(cmbMembers.Items.Objects[cmbMembers.ItemIndex]);
  if not Assigned(Statement) then
    Exit;

  // Go to definition if applicable
  Line := Statement^._DefinitionLine;
  FileName := Statement^._DefinitionFileName;

  e := fEditorList.GetEditorFromFilename(FileName);
  if Assigned(e) then begin
    e.SetCaretPosAndActivate(Line, 1);
  end;
end;

procedure TMainForm.CompilerOutputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
    CompilerOutputDblClick(sender);
end;

procedure TMainForm.FindOutputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
    FindOutputDblClick(sender);
end;

procedure TMainForm.DebugViewKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_DELETE then
    actRemoveWatchExecute(sender);
end;

procedure TMainForm.DebugPopupPopup(Sender: TObject);
begin
  RemoveWatchPop.Enabled := Assigned(DebugView.Selected);
end;

procedure TMainForm.FloatingReportwindowItemClick(Sender: TObject);
var
  SPos: TPoint;
  MessageControlW: Integer;
  MessageControlH: Integer;
begin
  FloatingReportWindowItem.Checked := not FloatingReportWindowItem.Checked;
  if assigned(fReportToolWindow) then
    fReportToolWindow.Close
  else begin
    OpenCloseMessageSheet(true);
    if MessageControl.ActivePage = CloseSheet then
      MessageControl.ActivePageIndex := 0;

    fReportToolWindow := TForm.Create(self);
    fReportToolWindow.Caption := Lang[ID_TB_REPORT];
    fReportToolWindow.FormStyle := fsStayOnTop;
    fReportToolWindow.OnClose := ReportWindowClose;
    fReportToolWindow.BorderStyle := bsSizeable;
    fReportToolWindow.BorderIcons := [biSystemMenu];

    SPos := MessageControl.ClientToScreen(TPoint.Zero);
    MessageControlW := MessageControl.Width;
    MessageControlH := MessageControl.Height;

    MessageControl.Parent := fReportToolWindow;
    MessageControl.Align := TAlign.alClient;

    fReportToolWindow.Show;

    fReportToolWindow.Left := SPos.X;
    fReportToolWindow.Top := SPos.Y;
    fReportToolWindow.ClientWidth := MessageControlW;
    fReportToolWindow.ClientHeight := MessageControlH;
  end;
end;

procedure TMainForm.actAttachProcessUpdate(Sender: TObject);
begin
  TCustomAction(Sender).Visible := True;
  // While a Windows program that Penguin started is running, to that one
  TCustomAction(Sender).Enabled := (GetCompileTarget <> ctNone) and not fCompiler.Compiling and
    not fDebugger.Executing and (not devExecutor.Running or fCompiler.CanAttachWindows);
end;

procedure TMainForm.actAttachProcessExecute(Sender: TObject);
var
  Exe: String;
  E: TEditor;
begin
  if fCompiler.CanAttachWindows then begin
    PrepareDebugger;
    fDebugger.AttachWindows(fCompiler.AttachProgram, fCompiler.AttachDebugger, fCompiler.AttachPort, fCompiler.AttachKey);
    Exit;
  end;
  if not BindExistingTarget or not fCompiler.SelectCompatibility then Exit;
  if fCompiler.WindowsActive then begin
    MessageDlg(Lang[80111], mtInformation, [mbOK], 0); Exit;
  end;
  Exe := '';
  if Assigned(fProject) then
    Exe := fProject.Executable
  else begin
    E := EditorList.GetEditor;
    if Assigned(E) then Exe := ChangeFileExt(E.FileName, EXE_EXT);
  end;
  if not FileExists(Exe) then begin
    MessageDlg(Lang[ID_ERR_PROJECTNOTCOMPILED], mtWarning, [mbOK], 0);
    Exit;
  end;
  PrepareDebugger;
  ProcessListForm := TProcessListForm.Create(Self);
  try
    if (ProcessListForm.ShowModal = mrOK) and (ProcessListForm.ProcessCombo.ItemIndex >= 0) then
      fDebugger.Attach(Exe, PtrInt(ProcessListForm.ProcessList[ProcessListForm.ProcessCombo.ItemIndex]));
  finally
    FreeAndNil(ProcessListForm);
  end;
end;

procedure TMainForm.actModifyWatchExecute(Sender: TObject);
var
  curnode: TTreeNode;
  fullname: String;
  value: String;

  function GetNodeName(node: TTreeNode): String;
  var
    epos: integer;
  begin
    Result := '';
    epos := Pos(' = ', node.Text);
    if epos > 0 then
      Result := Copy(node.Text, 1, epos - 1);
  end;

  function GetNodeValue(node: TTreeNode): String;
  var
    epos: integer;
  begin
    Result := '';
    epos := Pos(' = ', node.Text);
    if epos > 0 then
      Result := Copy(node.Text, epos + 3, Length(node.Text) - epos);
  end;

begin
  curnode := DebugView.Selected;
  if Assigned(curnode) then begin // only edit members

    fullname := GetNodeName(curnode);

    // Assemble full name including parents: a.b, or a[2] for array elements
    while Assigned(curnode.Parent) do begin
      curnode := curnode.Parent;
      if StartsStr('[', fullname) then
        fullname := GetNodeName(curnode) + fullname
      else
        fullname := GetNodeName(curnode) + '.' + fullname;
    end;

    value := GetNodeValue(DebugView.Selected);

    if InputQuery(Lang[ID_NV_MODIFYVALUE], fullname, value) then
      fDebugger.Assign(fullname, value);
  end;
end;

procedure TMainForm.actModifyWatchUpdate(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := Assigned(DebugView.Selected) and fDebugger.Executing;
end;

procedure TMainForm.ClearallWatchPopClick(Sender: TObject);
begin
  fDebugger.DeleteWatchVars(true);
end;

procedure TMainForm.actDeleteProfileExecute(Sender: TObject);
var
  path: String;
begin
  path := '';
  if ProfiledProgram <> '' then
    path := ProfileDataFile(ProfiledProgram);

  if path <> '' then begin
    if DeleteFile(PChar(path)) then begin
      SetStatusbarMessage(Format(Lang[ID_DELETEDPROFDATA], [path]));
    end else
      SetStatusbarMessage(Format(Lang[ID_COULDNOTFINDPROFDATA], [path]));
  end;
end;

procedure TMainForm.actGotoImplDeclEditorExecute(Sender: TObject);
var
  statement: PStatement;
  filename, phrase: String;
  line: integer;
  M: TMemoryStream;
  e: TEditor;
begin
  e := fEditorList.GetEditor;

  if Assigned(e) then begin

    // Exit early, don't bother creating a stream (which is slow)
    phrase := e.GetWordAtPosition(e.Text.CaretXY, wpInformation);
    if Phrase = '' then
      Exit;

    // When searching using menu shortcuts, the caret is set to the proper place
    // When searching using ctrl+click, the cursor is set properly too, so do NOT use WordAtMouse
    M := TMemoryStream.Create;
    try
      e.Text.Lines.SaveToStream(M);
      statement := CppParser.FindStatementOf(
        e.FileName,
        phrase, e.Text.CaretY, M);
    finally
      M.Free;
    end;

    // Otherwise scan the returned class browser statement
    if Assigned(statement) then begin

      // If the caret position was used
      if Sender = e then begin // Ctrl+Click from current editor

        // Switching between declaration and definition
        if (e.Text.CaretY = statement^._DefinitionLine) and SameFileName(e.FileName, statement^._DefinitionFileName) then
          begin // clicked on declaration, move to definition
          filename := statement^._FileName;
          line := statement^._Line;
        end else begin // clicked anywhere, go to declaration
          filename := statement^._DefinitionFileName;
          line := statement^._DefinitionLine;
        end;

        // Menu item or mouse cursor
      end else begin

        // Switching between declaration and definition
        if Pos('Decl', TCustomAction(Sender).Name) > 0 then begin
          filename := statement^._FileName;
          line := statement^._Line;
        end else begin
          filename := statement^._DefinitionFileName;
          line := statement^._DefinitionLine;
        end;
      end;

      // Go to the location
      e := fEditorList.GetEditorFromFileName(filename);
      if Assigned(e) then begin
        e.SetCaretPosAndActivate(line, 1);
      end;

      SetStatusbarMessage('');
    end else
      SetStatusbarMessage(Format(Lang[ID_INFONOTFOUND], [phrase]));
  end;
end;

// The close box of a file's tab (macOS' tab strips, PageTabs)
procedure TMainForm.EditorTabClose(Sender: TObject; Page: TTabSheet);
begin
  if Page.Tag <> 0 then
    fEditorList.CloseEditor(TEditor(Page.Tag));
end;

// Ctrl + mouse wheel, Ctrl + '+' and Ctrl + '-' in an editor
// (TEditor.EditorMouseWheel, EditorKeyDown): the font of every editor, and
// the option, a point bigger or smaller for each notch of the wheel (120;
// a touchpad sends smaller steps, which add up)
procedure TMainForm.ZoomEditors(WheelDelta: Integer);
const
  Notch = 120;
var
  Steps, Size: integer;
begin
  Inc(fZoomDelta, WheelDelta);
  Steps := fZoomDelta div Notch;
  if Steps = 0 then
    Exit;
  Dec(fZoomDelta, Steps * Notch);

  Size := EnsureRange(devEditor.Font.Size + Steps, 6, 72);
  if Size <> devEditor.Font.Size then
    SetEditorsSize(Size, Size); // Lazarus' gutter draws with the editor font
end;

procedure TMainForm.SetEditorsSize(Size, GutterSize: Integer);
var
  I: Integer;
  e: TEditor;
begin
  devEditor.Font.Size := Size;
  devEditor.Gutterfont.Size := GutterSize;
  for I := 0 to pred(EditorList.PageCount) do begin
    e := fEditorList[I];
    if Assigned(e) then
      e.Text.Font.Size := Size;
  end;
end;

// Letters that are read from the back of the classroom, in the editor, the
// messages and the console; and back to the sizes there were
procedure TMainForm.SetClassMode(Value: Boolean);
const
  EditorSize = 22;
  PanelSize = 16;
var
  Panels: array[0..4] of TWinControl;
  I: Integer;
begin
  if Value = devEditor.ClassMode then
    Exit;
  Panels[0] := CompilerOutput;
  Panels[1] := LogOutput;
  Panels[2] := DebugOutput;
  Panels[3] := EvalOutput;
  Panels[4] := FindOutput;
  if Value then begin
    devEditor.NormalSize := devEditor.Font.Size;
    devEditor.NormalGutterSize := devEditor.GutterFont.Size;
    SetEditorsSize(Max(EditorSize, devEditor.Font.Size), Max(EditorSize, devEditor.Font.Size));
  end else
    SetEditorsSize(devEditor.NormalSize, devEditor.NormalGutterSize);
  for I := Low(Panels) to High(Panels) do
    if Value then begin
      fPanelHeights[I] := Panels[I].Font.Height;
      Panels[I].Font.Size := Max(PanelSize, Panels[I].Font.Size);
    end else
      Panels[I].Font.Height := fPanelHeights[I];
  SetListLetters(CompilerOutput, Ord(Value) * PanelSize);
  SetListLetters(FindOutput, Ord(Value) * PanelSize);
  devEditor.ClassMode := Value;
  BigTerminal := Value;
  actClassMode.Checked := Value;
end;

procedure TMainForm.actClassModeExecute(Sender: TObject);
begin
  SetClassMode(not devEditor.ClassMode);
end;

// A pinch on the trackpad (macOS): opening the fingers by the width of the
// pad (a magnification of about 1) is some five points
procedure TMainForm.PinchEditors(Magnification: Double);
begin
  ZoomEditors(Round(Magnification * 600));
end;

procedure TMainForm.LayoutDebugControls(Sender: TObject);
var Buttons:array[0..9] of TControl; I,Columns,Rows,ButtonWidth,EvalTop:Integer;
begin
  if fDebugLayoutBusy or not Assigned(IntoInsBtn) or not Assigned(EvalOutput) or
    (MessageControl.ActivePage<>DebugSheet) or (DebugSheet.ClientWidth<600) then Exit;
  fDebugLayoutBusy:=True;
  try
    DebugStartPanel.Width:=DebugSheet.ClientWidth*2 div 3;
    Columns:=Max(2,Min(5,(DebugStartPanel.ClientWidth-8) div 156));
    Rows:=(10+Columns-1) div Columns;
    ButtonWidth:=(DebugStartPanel.ClientWidth-24-(Columns-1)*16) div Columns;
    Buttons[0]:=DDebugBtn; Buttons[1]:=StepOverBtn; Buttons[2]:=StopExecBtn;
    Buttons[3]:=AddWatchBtn; Buttons[4]:=NextLineBtn; Buttons[5]:=IntoLineBtn;
    Buttons[6]:=SkipFuncBtn; Buttons[7]:=ViewCPUBtn; Buttons[8]:=NextInsBtn; Buttons[9]:=IntoInsBtn;
    EvalTop:=Rows*44+16;
    if MessageControl.Height<EvalTop+124 then MessageControl.Height:=EvalTop+124;
    for I:=0 to High(Buttons) do
      Buttons[I].SetBounds(12+(I mod Columns)*(ButtonWidth+16),8+(I div Columns)*44,ButtonWidth,32);
    lblEvaluate.SetBounds(12,EvalTop,92,24);
    EvaluateInput.SetBounds(112,EvalTop-2,DebugStartPanel.ClientWidth-124,28);
    EvalOutput.SetBounds(12,EvalTop+36,DebugStartPanel.ClientWidth-24,Max(32,DebugStartPanel.ClientHeight-EvalTop-48));
    lblSendCommandGdb.SetBounds(12,8,DebugSendPanel.ClientWidth-24,24);
    edGdbCommand.SetBounds(12,36,DebugSendPanel.ClientWidth-24,28);
    DebugOutput.SetBounds(12,76,DebugSendPanel.ClientWidth-24,Max(32,DebugSendPanel.ClientHeight-88));
  finally fDebugLayoutBusy:=False end;
end;

procedure TMainForm.FormResize(Sender: TObject);
begin
  ResizeWelcomeComponent;
  LayoutDebugControls(nil);
  Application.QueueAsyncCall(FitToolbarDock, 0); // rows change with the width
end;

procedure TMainForm.CompilerOutputAdvancedCustomDrawItem(Sender: TCustomListView; Item: TListItem; State:
  TCustomDrawState; Stage: TCustomDrawStage; var DefaultDraw: Boolean);
var
  lowersubitem: String;
begin
  if StartsStr('[Warning] ', Item.SubItems[2]) then
    Sender.Canvas.Font.Color := TColor($0066FF) // Orange
  else if StartsStr('[Error] ', Item.SubItems[2]) then
    Sender.Canvas.Font.Color := clRed
  else if StartsStr('[Hint] ', Item.SubItems[2]) then
    Sender.Canvas.Font.Color := fPanelPalette.Hint;

  // Make direction stuff bold
  lowersubitem := Trim(LowerCase(Item.SubItems[2]));
  if StartsStr('in ', lowersubitem) or
    StartsStr('at ', lowersubitem) then // direction stuff
    Sender.Canvas.Font.Style := [fsBold];
end;

procedure TMainForm.cmbGenericDropDown(Sender: TObject);
var
  widestwidth, I: integer;
  ComboBox: TComboBox;
begin
  ComboBox := TComboBox(Sender);

  // Set to default width first...
  ComboBox.ItemWidth := 0;

  widestwidth := 0;

  // Fix, cmbMembers.Canvas.Font was set to Tahoma for some reason?
  ComboBox.Canvas.Font.Name := 'Monospace'; // fontconfig's monospaced font

  // get the max needed with of the items in dropdown state
  for I := 0 to ComboBox.Items.Count - 1 do
    widestwidth := Max(widestwidth, ComboBox.Canvas.TextWidth(ComboBox.Items[I]) + 8); // padding

  if (widestwidth > ComboBox.Width) then begin

    // Add scrollbar width
    if ComboBox.DropDownCount < ComboBox.Items.Count then
      widestwidth := widestwidth + GetSystemMetrics(SM_CXVSCROLL);

    ComboBox.ItemWidth := widestwidth; // width of the drop-down list
  end;
end;

procedure TMainForm.NewFileBtnClick(Sender: TObject);
var
  pt: TPoint;
begin
  pt := tbMain.ClientToScreen(point(NewFileBtn.Left, NewFileBtn.Top + NewFileBtn.Height));
  PopupMenuItemAt(mnuNew, pt);
end;

procedure TMainForm.actUnCollapseExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.UncollapseAll;
end;

procedure TMainForm.actCollapseExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CollapseAll;
end;

procedure TMainForm.actInsertExecute(Sender: TObject);
var
  pt: TPoint;
begin
  pt := tbSpecials.ClientToScreen(point(Insertbtn.Left, Insertbtn.Top + Insertbtn.Height));
  PopupMenuItemAt(InsertItem, pt);
end;

procedure TMainForm.actToggleExecute(Sender: TObject);
var
  pt: TPoint;
begin
  pt := tbSpecials.ClientToScreen(point(Togglebtn.Left, Togglebtn.Top + togglebtn.Height));
  PopupMenuItemAt(ToggleBookmarksItem, pt);
end;

procedure TMainForm.actGotoExecute(Sender: TObject);
var
  pt: TPoint;
begin
  pt := tbSpecials.ClientToScreen(point(Gotobtn.Left, Gotobtn.Top + Gotobtn.Height));
  PopupMenuItemAt(GotoBookmarksItem, pt);
end;

// A toolbar puts its controls together, whatever their Left is. This
// leaves a gap
procedure SeparateFrom(Control: TControl);
var
  Gap: TToolButton;
begin
  Gap := TToolButton.Create(Control.Owner);
  Gap.Style := tbsSeparator;
  Gap.SetBounds(Control.Left + Control.Width - 1, 0, 6, Control.Height); // before the next one
  Gap.Parent := Control.Parent;
end;

procedure TMainForm.FormCreate(Sender: TObject);

begin
  fFirstShow := true;
  Application.OnException := AppException;

  // Backup PATH variable
  devDirs.OriginalPath := GetEnvironmentVariable('PATH');

  // Create a compiler
  fCompiler := TCompiler.Create;

  fTargetAsked := TStringList.Create;
  fPendingFileChanges := TStringList.Create;
  Application.AddOnModalEndHandler(ApplicationModalEnd);
  cmbTarget := TComboBox.Create(Self);
  cmbTarget.Name := 'cmbTarget';
  cmbTarget.Style := csDropDownList;
  cmbTarget.Parent := tbCompilers;
  cmbTarget.SetBounds(cmbCompilers.Width + 8, 0, 130, cmbCompilers.Height);
  cmbTarget.OnChange := cmbTargetChange;
  cmbStandard := TComboBox.Create(Self);
  cmbStandard.Name := 'cmbStandard';
  cmbStandard.Style := csDropDownList;
  cmbStandard.Parent := tbCompilers;
  cmbStandard.SetBounds(cmbTarget.Left + cmbTarget.Width + 8, 0, 84, cmbCompilers.Height);
  SeparateFrom(cmbCompilers);
  SeparateFrom(cmbTarget);
  SeparateFrom(cmbClasses);
  cmbStandard.OnChange := cmbStandardChange;
  with fCompiler do begin
    OnLogEntry := LogEntryProc;
    OnOutput := CompOutputProc;
    OnCompEnd := CompEndProc;
    OnCompSuccess := CompSuccessProc;
    OnRunEnd := RunEndProc;
  end;

  // Remember long version of paths
  fLogOutputRawData := TStringList.Create;

  // Create a debugger
  fDebugger := TDebugger.Create;
  with fDebugger do begin
    DebugView := Self.DebugView;
  end;

  // Create an editor manager
  fEditorList := TEditorList.Create;
  with fEditorList do begin
    LeftPageControl := Self.EditorPageControlLeft;
    RightPageControl := Self.EditorPageControlRight;
    Splitter := Self.EditorPageControlSplitter;
    Panel := Self.PageControlPanel;
  end;

  // Custom tools
  fTools := TToolController.Create;
  with fTools do begin
    Menu := ToolsMenu;
    Offset := ToolsMenu.IndexOf(N24);
    ToolClick := ToolItemClick;
    BuildMenu;
  end;

  // Don't create the autosave timer when we don't need it
  if devEditor.EnableAutoSave then begin
    AutoSaveTimer := TTimer.Create(nil);
    with AutoSaveTimer do begin
      OnTimer := EditorSaveTimer;
      Interval := devEditor.Interval * 60 * 1000; // miliseconds to minutes
      Enabled := devEditor.EnableAutoSave;
    end;
  end;

  // Create critical section to support a single instance
  fCriticalSection := TCriticalSection.Create;
  fFilesToOpen := TStringList.Create;

  // macOS: Command where Linux has Ctrl; Option-Space completes (Ctrl-Space
  // may be taken by the input source switch, and Option-Space alone types a
  // no-break space, which C++ compilers reject), and so do Ctrl-Space and
  // Option-Esc; Command-Shift-Z redoes
  UseCommandKey(Self);
{$IFDEF DARWIN}
  actCodeCompletion.ShortCut := KeyToShortCut(VK_SPACE, [ssAlt]);
  AddSecondaryShortCut(actCodeCompletion, VK_SPACE, [ssCtrl]);
  AddSecondaryShortCut(actCodeCompletion, VK_ESCAPE, [ssAlt]);
  AddSecondaryShortCut(actRedo, VK_Z, [ssMeta, ssShift]);
{$ENDIF}
  EvaluateInput.OnKeyDown := EvaluateInputKeyDown; // Enter, also on macOS
  edGdbCommand.OnKeyDown := edGdbCommandKeyDown;
  // Cocoa draws buttons with an icon badly and Qt cuts their long captions:
  // the welcome screen's are tiles
  SetLength(fWelcomeTiles, 6);
  fWelcomeTiles[0] := ReplaceWelcomeButton(ButtonNewDocument, True, 0);
  fWelcomeTiles[1] := ReplaceWelcomeButton(ButtonOpenDocument, True, 1);
  fWelcomeTiles[2] := ReplaceWelcomeButton(ButtonOptions, True, 2);
  fWelcomeTiles[3] := ReplaceWelcomeButton(ButtonChangeTheme, False, 80);
  fWelcomeTiles[4] := ReplaceWelcomeButton(ButtonChangeFont, False, 81);
  fWelcomeTiles[5] := ReplaceWelcomeButton(ButtonChangeLanguage, False, 82);
  // LayOutWelcomeRight places the column; an auto-sized panel moves its
  // shown children to its top left corner, so a recent file that appears
  // later went up over the tiles
  PanelRight.AutoSize := False;
  // Keep the welcome content reachable when the report pane or a smaller
  // window leaves too little room. MainPanel still owns its visibility.
  fWelcomeScroll := TScrollBox.Create(Self);
  fWelcomeScroll.Parent := MainPanel;
  fWelcomeScroll.Align := alClient;
  fWelcomeScroll.BorderStyle := bsNone;
  fWelcomeContent := TPanel.Create(Self);
  fWelcomeContent.Parent := fWelcomeScroll;
  fWelcomeContent.BevelOuter := bvNone;
  fWelcomeContent.ParentColor := True;
  PanelLeft.Parent := fWelcomeContent;
  PanelRight.Parent := fWelcomeContent;
{$IFDEF DARWIN}
  // A pinch on the trackpad zooms, like Command and the wheel
  SetPinchHandler(Self, PinchEditors);
{$ENDIF}
  // macOS: tabs on the left, as on Linux (Cocoa centers its own)
  AttachTabStrip(EditorPageControlLeft, EditorTabClose);
  AttachTabStrip(EditorPageControlRight, EditorTabClose);
  AttachTabStrip(LeftPageControl);
  AttachTabStrip(MessageControl);

  // Apply shortcuts BEFORE TRANSLATING!!!
  with Shortcuts do begin
    Filename := devDirs.Config + DEV_SHORTCUTS_FILE;
    Load(ActionList);
  end;

  // Accept file drags
  AllowDropFiles := True;
  OnDropFiles := FormDropFiles;

  // Set left page control to previous state
  actProjectManager.Checked := devData.ShowLeftPages;
  LeftPageControl.ActivePageIndex := devData.LeftActivePage;
  actProjectManagerExecute(nil);
  LeftPageControl.Width := devData.ProjectWidth;
  if devData.ProjectFloat then begin
    FloatingPojectManagerItem.Click;
    devData.ProjectWindowState.SetPlacement(fProjectToolWindow);
  end;

  // Set bottom page control to previous state
  fPreviousHeight := devData.OutputHeight;

  if devData.MessageFloat then begin
    FloatingReportwindowItem.Click;
    devData.ReportWindowState.SetPlacement(fReportToolWindow);
  end;
  actShortenCompPaths.Checked := devData.ShortenCompPaths;

  // Set statusbar to previous state
  actStatusbar.Checked := devData.Statusbar;
  actStatusbarExecute(nil);

  // Set toolbars to previous state.
  // 1) position: the flow panel lays them out in form order, wrapping as needed

  // Set toolbars to previous state.
  // 2) Visibility
  tbMain.Visible := devData.ToolbarMain;
  tbEdit.Visible := devData.ToolbarEdit;
  tbCompile.Visible := devData.ToolbarCompile;
  tbProject.Visible := devData.ToolbarProject;
  tbSpecials.Visible := devData.ToolbarSpecials;
  tbSearch.Visible := devData.ToolbarSearch;
  tbClasses.Visible := devData.ToolbarClasses;
  tbCompilers.Visible := devData.ToolbarCompilers;
  Application.QueueAsyncCall(FitToolbarDock, 0);

  // Set toolbars to previous state.
  // 3) UI components
  ToolMainItem.Checked := devData.ToolbarMain;
  ToolEditItem.Checked := devData.ToolbarEdit;
  ToolCompileandRunItem.Checked := devData.ToolbarCompile;
  ToolProjectItem.Checked := devData.ToolbarProject;
  ToolSpecialsItem.Checked := devData.ToolbarSpecials;
  ToolSearchItem.Checked := devData.ToolbarSearch;
  ToolClassesItem.Checked := devData.ToolbarClasses;
  ToolCompilersItem.Checked := devData.ToolbarCompilers;

  // PageControl settings
  fEditorList.SetPreferences(devData.MsgTabs, devData.MultiLineTab);

  // Create datamod
  dmMain := TdmMain.Create(Self);
  with dmMain do begin
    MRUMenu := ClearhistoryItem;
    MRUClick := Self.MRUClick;
    CodeMenu := InsertItem;
    CodePop := InsertPopItem;
    CodeClick := CodeInsClick;
    CodeOffset := 2;
    LoadDataMod;
  end;

  // Set languages and other first time stuff
  if RequiresIncludedWindowsEnvironment(devDirs.Exec) then begin
    if devData.Language = '' then devData.Language := 'English.lng';
    Lang.Open(devData.Language);
  end else if devData.First or (devData.Language = '') then
    Lang.SelectLanguage
  else
    Lang.Open(devData.Language);

  // Load bookmarks, captions and hints
  LoadText;
  ApplyPanelColors;

  // Files opened while the IDE runs come here instead of a second IDE
  StartInstanceServer(devData.INIFileName, InstanceFiles);
  fInstanceTimer := TTimer.Create(Self);
  fInstanceTimer.Interval := 300;
  fInstanceTimer.OnTimer := InstanceTimerTick;

  // Printer Setup opens the desktop's printer settings, if they are installed
  actPrintSU.Visible := ExeSearch('system-config-printer', GetEnvironmentVariable('PATH')) <> '';

  // Load the current compiler set
  devCompilerSets.LoadSets;

  // Update toolbar
  UpdateCompilerList;

  LoadIcons;

  // Configure parser, code completion, class browser
  UpdateClassBrowsing;

  // Showing for the first time? Maximize
  if devData.First then
    WindowState := wsMaximized
  else // Remember window placement
    devData.WindowState.SetPlacement(Self);

  // Recover oversized saved sidebars without taking space from the editor.
  if (not devData.ProjectFloat) and (LeftPageControl.Width > ClientWidth div 3) then
    LeftPageControl.Width := Max(LeftPageControl.Constraints.MinWidth, ClientWidth div 6);

  // We need this variable during the whole startup process
  devData.First := FALSE;

  //test change hint color
  application.HintColor := clCream;

  GetProjectHistory;

  // Editor tabs get the widgetset's own close buttons
  EditorPageControlLeft.Options := EditorPageControlLeft.Options + [nboShowCloseButtons];
  EditorPageControlLeft.OnCloseTabClicked := EditorPageControlCloseTabClicked;
  EditorPageControlRight.Options := EditorPageControlRight.Options + [nboShowCloseButtons];
  EditorPageControlRight.OnCloseTabClicked := EditorPageControlCloseTabClicked;
end;

procedure TMainForm.EditorPageControlCloseTabClicked(Sender: TObject);
begin
  // Sender is the tab sheet; each editor stores itself in its sheet's Tag
  if (Sender is TTabSheet) and (TTabSheet(Sender).Tag <> 0) then
    fEditorList.CloseEditor(TEditor(TTabSheet(Sender).Tag));
end;

procedure TMainForm.EditorPageControlMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  PageIndex: integer;
  newhint: String;
  e: TEditor;
  SenderPageControl: TPageControl;
begin
  SenderPageControl := TPageControl(Sender);
  PageIndex := SenderPageControl.IndexOfTabAt(X, Y);
  if PageIndex <> -1 then begin
    e := fEditorList.GetEditor(PageIndex, SenderPageControl);
    if Assigned(e) then
      newhint := e.FileName;
  end else
    newhint := '';

  // Only call CancelHint when the hint changes
  if (newhint <> fCurrentPageHint) then begin
    Application.CancelHint;
    fCurrentPageHint := newhint;
    SenderPageControl.Hint := newhint;
  end;
end;

procedure TMainForm.actBreakPointExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.ToggleBreakPoint(e.Text.CaretY);
end;

procedure TMainForm.OnInputEvalReady(Ok: Boolean; const evalvalue: String);
begin
  EvalOutput.Text := evalvalue;
  EvalOutput.Font.Color := fPanelPalette.Text;
end;

procedure TMainForm.EvaluateInputKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = Chr(VK_RETURN) then
    if EvaluateTyped then
      Key := #0;
end;

// macOS: Cocoa's combo box takes Enter before KeyPress, only KeyDown sees it
procedure TMainForm.EvaluateInputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
    if EvaluateTyped then
      Key := 0;
end;

// The expression typed in the Debug tab, evaluated; False when there is none
function TMainForm.EvaluateTyped: Boolean;
begin
  Result := fDebugger.Executing and (Length(EvaluateInput.Text) > 0);
  if not Result then
    Exit;

  // Make sure not to remove selected text
  EvaluateInput.SelStart := 0;
  EvaluateInput.SelLength := 0;

  fDebugger.CancelHandlers(Self); // an earlier answer would overwrite this one
  fDebugger.Evaluate(EvaluateInput.Text, OnInputEvalReady);

  // Tell the user we're updating...
  EvalOutput.Font.Color := fPanelPalette.Secondary;

  // Add to history
  if EvaluateInput.Items.IndexOf(EvaluateInput.Text) = -1 then
    EvaluateInput.AddItem(EvaluateInput.Text, nil);
end;

procedure TMainForm.FormShow(Sender: TObject);
var
  FileCount: Integer;
begin
  if not fFirstShow then
    Exit;

  fFirstShow := false;

  // Below a possible fix for the disappearing of controls in MessageControl is given:
  // Toggle visibility of bottom page control here.
  // If we do this in OnCreate, it messes with alignment options
  OpenCloseMessageSheet(False);

  // Open files passed to us (HAS to be done at FormShow)
  // This includes open file commands send to us via WMCopyData
  FileCount := ParseParameters;

  // Open them according to OpenFileList rules
  OpenFileList(fFilesToOpen);
  if FileCount = 0 then
    UpdateAppTitle;
  fFilesToOpen.Clear;

  // do not show tips if Dev-C++ is launched with a file and only slow
  // when the form shows for the first time, not when going fullscreen too
  if devData.ShowTipsOnStart and (FileCount = 0) then
    actShowTips.Execute;

  ResizeWelcomeComponent;

  if RequiresIncludedWindowsEnvironment(devDirs.Exec) then
    Application.QueueAsyncCall(PrepareCompatibility,0);

  // Native builds/debugging require Apple's SDK; Windows builds use bundled tools.
  if not DeveloperToolsInstalled and (devCompilerSets.Count = 0) and
    (MessageDlg(Lang[ID_MSG_NODEVTOOLS], mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
    InstallDeveloperTools;
end;

procedure TMainForm.actSkipFunctionExecute(Sender: TObject);
begin
  if fDebugger.Executing then begin
    fDebugger.Finish;
  end;
end;

procedure TMainForm.actNextInsExecute(Sender: TObject);
begin
  if fDebugger.Executing then begin
    fDebugger.NextInstruction;
  end;
end;

procedure TMainForm.actStepInsExecute(Sender: TObject);
begin
  if fDebugger.Executing then begin
    fDebugger.StepInstruction;
  end;
end;

procedure TMainForm.DebugViewAdvancedCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState;
  Stage: TCustomDrawStage; var PaintImages, DefaultDraw: Boolean);
var
  curnode: TTreeNode;
begin
  curnode := node;
  while Assigned(curnode.Parent) do
    curnode := curnode.Parent;

  // TODO: why does this happen?
  if not Assigned(curnode.Data) then
    Exit;

  // Paint top level items in red if they aren't found
  if (curnode.Level = 0) and not PWatchVar(curnode.Data)^.Available then begin
    if cdsSelected in State then
      Sender.Canvas.Font.Color := clWhite
    else
      Sender.Canvas.Font.Color := clRed;
  end else begin
    if cdsSelected in State then
      Sender.Canvas.Font.Color := clWhite
    else
      Sender.Canvas.Font.Color := fPanelPalette.Text;
  end;
end;

procedure TMainForm.FindOutputAdvancedCustomDrawSubItem(Sender: TCustomListView; Item: TListItem; SubItem: Integer;
  State: TCustomDrawState; Stage: TCustomDrawStage; var DefaultDraw: Boolean);
var
  LineToDraw: String;
  BoldStart, BoldLen, i: integer;
  Rect: TRect;
  OldBrushColor, OldFontColor: TColor;

  procedure Draw(const s: String);
  var
    sizerect: TRect;
  begin
    DrawText(Sender.Canvas.Handle, PChar(s), Length(s), rect, DT_EXPANDTABS or DT_NOCLIP or DT_NOPREFIX);

    // Get text extent
    FillChar(sizerect, sizeof(sizerect), 0);
    DrawText(Sender.Canvas.Handle, PChar(s), Length(s), sizerect, DT_CALCRECT or DT_EXPANDTABS or DT_NOCLIP or
      DT_NOPREFIX);
    Inc(rect.Left, sizerect.Right - sizerect.Left + 1); // 1 extra pixel for extra width caused by bold
  end;
begin
  // Draw the current line marker in bold
  {if SubItem = 0 then begin
    Sender.Canvas.Font.Style := [fsBold];
    Sender.Canvas.Refresh;
    DefaultDraw := True;

  // Draw the find result in bold
  end else}
  if SubItem = 4 then begin

    // Get rect of subitem to draw
    Rect := Item.DisplayRect(drBounds);
    for i := 0 to SubItem - 1 do begin
      Rect.Left := Rect.Left + Sender.Column[i].Width;
      Rect.Right := Rect.Right + Sender.Column[i].Width;
    end;

    // Draw blue highlight
    OldBrushColor := Sender.Canvas.Brush.Color;
    OldFontColor := Sender.Canvas.Font.Color;
    if (cdsSelected in State) then begin
      Sender.Canvas.Brush.Color := clHighlight;
      Sender.Canvas.Font.Color := clWhite;
      Sender.Canvas.FillRect(rect);
    end;

    // Get text to draw
    LineToDraw := Item.SubItems[SubItem - 1];

    // Make text location appear 'native', like Windows would draw it
    Types.OffsetRect(Rect, 4, 2);

    // Get location of bold part
    BoldStart := StrToIntDef(Item.SubItems[1], 1);
    BoldLen := PtrInt(Item.Data);

    // Draw part before bold highlight
    Draw(Copy(LineToDraw, 1, BoldStart - 1));

    // Enable bold
    Sender.Canvas.Font.Style := [fsBold];
    Sender.Canvas.Refresh;

    // Draw bold highlight
    Draw(Copy(LineToDraw, BoldStart, BoldLen));

    // Disable bold
    Sender.Canvas.Font.Style := [];
    Sender.Canvas.Refresh;

    // Draw part after bold highlight
    Draw(Copy(LineToDraw, BoldStart + BoldLen, MaxInt));

    // Restore colors
    Sender.Canvas.Brush.Color := OldBrushColor;
    Sender.Canvas.Font.Color := OldFontColor;

    DefaultDraw := false;
  end else
    DefaultDraw := true;
end;

procedure TMainForm.FindOutputAdvancedCustomDraw(Sender: TCustomListView; const ARect: TRect; Stage: TCustomDrawStage;
  var DefaultDraw: Boolean);
begin
end;

procedure TMainForm.CompilerOutputAdvancedCustomDraw(Sender: TCustomListView; const ARect: TRect; Stage:
  TCustomDrawStage; var DefaultDraw: Boolean);
begin
end;

procedure TMainForm.actSearchAgainExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if not Assigned(e) then
    Exit;

  // Repeat action if it was a finding action
  if Assigned(FindForm) then begin
    with FindForm do begin
      if FindMode.ItemIndex < 2 then begin // it's a find action

        // Disable entire scope searching
        if grpOrigin.Visible then
          rbFromCursor.Checked := true;

        // Always search forwards
        if grpDirection.Visible then
          rbForward.Checked := true;

        btnExecute.Click;
        e.Text.SetFocus;
      end;
    end;
  end;
end;

procedure TMainForm.actRevSearchAgainExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if not Assigned(e) then
    Exit;

  // Repeat action if it was a finding action
  if Assigned(FindForm) then begin
    with FindForm do begin
      if FindMode.ItemIndex < 2 then begin // it's a find action

        // Disable entire scope searching
        if grpOrigin.Visible then
          rbFromCursor.Checked := true;

        // Always search backwards
        if grpDirection.Visible then
          rbBackward.Checked := true;

        btnExecute.Click;
        e.Activate;
      end;
    end;
  end;
end;

procedure TMainForm.FindOutputDeletion(Sender: TObject; Item: TListItem);
begin
  // Form is being destroyed, don't use Lang which has been freed already
  // TODO: however, for some reason Lang might already have been destroyed
  // before Terminated is set to true. This causes the Lang singleton to be
  // recreated, which in turn fails because it needs a valid devDirs, which
  // has also already been deleted.
  // FIX: check for Assigned(devDirs) here
  if Application.Terminated or not Assigned(devDirs) then
    Exit;
  if FindOutput.Items.Count > 1 then
    FindSheet.Caption := Lang[ID_SHEET_FIND] + ' (' + IntToStr(FindOutput.Items.Count - 1) + ')'
  else
    FindSheet.Caption := Lang[ID_SHEET_FIND];
end;

procedure TMainForm.CompilerOutputDeletion(Sender: TObject; Item: TListItem);
begin
  if Application.Terminated or not Assigned(devDirs) then
    Exit;
  if CompilerOutput.Items.Count > 1 then
    CompSheet.Caption := Lang[ID_SHEET_COMP] + ' (' + IntToStr(CompilerOutput.Items.Count - 1) + ')'
  else
    CompSheet.Caption := Lang[ID_SHEET_COMP];
end;

// A recent file on the welcome screen. Its text is a memo over a speed
// button; Windows passes a click on a disabled control to what lies below,
// Qt does not, so the memo itself opens the file (Tag: its index in the
// history)
procedure TMainForm.RecentFileClick(Sender: TObject);
var
  Index: integer;
begin
  Index := TComponent(Sender).Tag;
  if (Index < 0) or (Index >= dmMain.MRU.Count) then
    Exit;
  OpenFileProject(PMRUItem(dmMain.MRU.Items[Index])^.FileName);
  MainPanel.Visible := False;
end;

procedure TMainForm.actStopExecuteUpdate(Sender: TObject);
begin
  if Assigned(fProject) then
    TCustomAction(Sender).Enabled := (not (fProject.Options.typ = dptStat) and devExecutor.Running) or
      fDebugger.Executing
  else
    TCustomAction(Sender).Enabled := ((EditorList.PageCount > 0) and devExecutor.Running) or fDebugger.Executing;
end;

procedure TMainForm.actUpdateIndent(Sender: TObject);
begin // special action to prevent tabs from being processed when using the find form
  TCustomAction(Sender).Enabled := (EditorList.PageCount > 0) and (not Assigned(FindForm) or not FindForm.Showing);
end;

procedure TMainForm.actDeleteLineExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(ecDeleteLine, #0, nil);
end;

procedure TMainForm.cmbCompilersChange(Sender: TObject);
var
  index: integer;
  e: TEditor;

  procedure ChangeProjectCompilerSet;
  begin
    // If true, continue, otherwise, revert selection change
    if MessageDlg(Lang[ID_POPT_DISCARDCUSTOM], mtConfirmation, [mbYes, mbNo], 0) = mrNo then begin // user cancels change
      TComboBox(Sender).ItemIndex := fOldCompilerToolbarIndex; // undo index change
      Exit;
    end;

    // Notify project
    // Discard changes made to the old set...
    fProject.Options.CompilerSet := index;
    fProject.Options.CompilerOptions := devCompilerSets[index].INIOptions;
    fProject.Modified := true;
  end;

  procedure ChangeNonProjectCompilerSet;
  begin
    // Notify compiler list
    devCompilerSets.DefaultSetIndex := index;
    devCompilerSets.SaveSetList;
  end;
begin
  index := TComboBox(Sender).ItemIndex;
  if index = fOldCompilerToolbarIndex then
    Exit;

  // Check if the current file belongs to a project
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    if e.InProject and Assigned(fProject) then begin
      ChangeProjectCompilerSet;
    end else begin
      ChangeNonProjectCompilerSet;
    end;

    // No editors have been opened. Check if a project is open
  end else if Assigned(fProject) then begin
    ChangeProjectCompilerSet;

    // No project, no editor, modify global
  end else begin
    ChangeNonProjectCompilerSet;
  end;

  // Mention change to compiler sets
  //devCompilerSets.OnCompilerSetChanged(
  //  devCompilerSets[fOldCompilerToolbarIndex],
  //  devCompilerSets[index]);

  fOldCompilerToolbarIndex := index;
end;

procedure TMainForm.actDuplicateLineExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(TSynEditEx.ecDuplicateLine, #0, nil);
end;

procedure TMainForm.actMoveSelUpExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(TSynEditEx.ecMoveSelUp, #0, nil);
end;

procedure TMainForm.actMoveSelDownExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(TSynEditEx.ecMoveSelDown, #0, nil);
end;

procedure TMainForm.actCodeCompletionUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  TCustomAction(Sender).Enabled := Assigned(e) and e.Text.Focused;
end;

procedure TMainForm.actCodeCompletionExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.ShowCompletion;
end;

procedure TMainForm.actHelpExecute(Sender: TObject);
begin
  OpenManual;
end;

procedure TMainForm.OnlineHelpItemClick(Sender: TObject);
begin
  OpenDocument(OnlineManualURL);
end;

procedure TMainForm.actShortenCompPathsExecute(Sender: TObject);
var
  I: integer;
begin
  devData.ShortenCompPaths := not devData.ShortenCompPaths;

  // Re-add data to undo/redo shortening
  LogOutput.Lines.BeginUpdate;
  try
    LogOutput.Lines.Clear;
    for I := 0 to fLogOutputRawData.Count - 1 do begin
      if devData.ShortenCompPaths then
        LogOutput.Lines.Add(ShortenLogOutput(fLogOutputRawData[i]))
      else
        LogOutput.Lines.Add(fLogOutputRawData[i]);
    end;
  finally
    LogOutput.Lines.EndUpdate;
  end;
end;

procedure TMainForm.actSyntaxCheckFileExecute(Sender: TObject);
begin
  actStopExecuteExecute(Self);
  if fCompiler.Compiling then begin
    MessageDlg(Lang[ID_MSG_ALREADYCOMP], mtInformation, [mbOK], 0);
    Exit;
  end;
  if not PrepareForCompile(ctFile) then
    Exit;
  fCompiler.CheckSyntax;
end;

procedure TMainForm.LabelDocumentationClick(Sender: TObject);
begin
  OpenManual;
end;

procedure TMainForm.LeftPageControlChange(Sender: TObject);
begin
  ClassBrowser.TabVisible := LeftPageControl.ActivePage = LeftClassSheet;
end;

procedure TMainForm.actSwapEditorExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    fEditorList.SwapEditor(e);
end;

procedure TMainForm.actSwapEditorUpdate(Sender: TObject);
begin
  TCustomAction(Sender).Enabled := fEditorList.PageCount > 1;
end;

procedure TMainForm.actSaveAllUpdate(Sender: TObject);
var
  e: TEditor;
  I: integer;
begin
  for I := 0 to fEditorList.PageCount - 1 do begin
    e := fEditorList[i];
    if Assigned(e) and (e.Text.Modified or (e.FileName = '')) then begin
      TCustomAction(Sender).Enabled := True;
      Exit;
    end;
  end;
  TCustomAction(Sender).Enabled := False;
end;

procedure TMainForm.PageControlPanelResize(Sender: TObject);
begin
  if not (csLoading in ComponentState) then
    ResizeWelcomeComponent;
  if MainForm.Visible then
    fEditorList.OnPanelResize(Sender);
end;

procedure TMainForm.actOpenFolderExecute(Sender: TObject);
var
  e: TEditor;
  Folder: String;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then begin
    Folder := ExtractFilePath(e.FileName);
    if Folder <> '' then
      OpenDocument(Folder);
  end;
end;

procedure TMainForm.actGotoBreakPointExecute(Sender: TObject);
var
  e: TEditor;
  FileName: String;
begin
  FileName := fDebugger.BreakPointFile;
  if FileName <> '' then begin
    e := fEditorList.GetEditorFromFileName(FileName);
    if Assigned(e) then begin
      e.GotoActiveBreakpoint;
      e.Activate;
    end;
  end;
end;

procedure TMainForm.actToggleCommentInlineExecute(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  if Assigned(e) then
    e.Text.CommandProcessor(TSynEditEx.ecCommentInline, #0, nil);
end;

procedure TMainForm.actToggleCommentInlineUpdate(Sender: TObject);
var
  e: TEditor;
begin
  e := fEditorList.GetEditor;
  TCustomAction(Sender).Enabled := Assigned(e) and e.Text.SelAvail;
end;

procedure TMainForm.actFormatCurrentFileExecute(Sender: TObject);
var
  e: TEditor;
  OldCaretXY: TBufferCoord;
  OldTopLine: integer;
begin
  if Sender = miAStyleFormatFile then
  begin
    if devFormatterAStyle.Validate then begin
      e := fEditorList.GetEditor;
      if Assigned(e) then begin
        // Save for undo list creation
        OldTopLine := e.Text.TopLine;
        OldCaretXY := e.Text.CaretXY;

        devFormatterAStyle.FormatMemory(e, devFormatterAStyle.FullCommand);

        // Attempt to not scroll view
        e.Text.TopLine := OldTopLine;
        e.Text.CaretXY := OldCaretXY;
      end;
    end else
      MessageDlg(Lang[ID_FORMATTER_ASTYLE_NOTVALID], mtWarning, [mbOK], 0);
  end;

  if Sender = miClangFormatFile then
  begin
    if devFormatterClang.Validate then begin
      e := fEditorList.GetEditor;
      if Assigned(e) then begin
        // Save for undo list creation
        OldTopLine := e.Text.TopLine;
        OldCaretXY := e.Text.CaretXY;

        devFormatterClang.FormatMemory(e, devFormatterClang.FullCommand);

        // Attempt to not scroll view
        e.Text.TopLine := OldTopLine;
        e.Text.CaretXY := OldCaretXY;
      end;
    end else
      MessageDlg(Lang[ID_FORMATTER_CLANG_NOTVALID], mtWarning, [mbOK], 0);
  end;
end;

procedure TMainForm.actFormatOptionsExecute(Sender: TObject);
begin
  if Sender = miAStyleFormatFile then
  begin
    with TAStyleFormatterOptionsForm.Create(nil) do try
      if ShowModal = mrOk then begin
      end;
    finally
      Free;
    end;
  end;

  if Sender = miClangFormatFile then
  begin
    with TClangFormatterOptionsForm.Create(nil) do try
      if ShowModal = mrOk then begin
      end;
    finally
      Free;
    end;
  end;
end;

procedure TMainForm.FindOutputSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected then
    Item.Caption := '>'
  else
    Item.Caption := '';
end;

function TMainForm.ParseParameters: Integer;
var
  I: Integer;
  Item: String;
begin
  // The RTL already splits the command line into ParamStr()
  I := 1;
  while I <= ParamCount do begin
    Item := ParamStr(I);

    // Skip the configuration redirect stuff
    if Item = '-c' then begin
      Inc(I, 2);
      Continue;
    end;

    if SameText(Item, 'portable') or SameText(Item, '-portable') then begin
      Inc(I);
      Continue;
    end;

    fFilesToOpen.Add(Item);
    Inc(I);
  end;
  Result := fFilesToOpen.Count;
end;

procedure TMainForm.QueueFitToolbars;
begin
  Application.QueueAsyncCall(FitToolbarDock, 0);
end;

procedure TMainForm.LoadIcons;
begin
      dmMain.LoadIconSet(devData.Style > 0);
      // Misc items images
      ActionList.Images := dmMain.SVGImageListMenuStyle;
      MainMenu.Images := dmMain.SVGImageListMenuStyle;
      MessageControl.Images := dmMain.SVGImageListMenuStyle;

      // Set toolbar images
      tbMain.Images := dmMain.SVGImageListMenuStyle;
      tbCompile.Images := dmMain.SVGImageListMenuStyle;
      tbProject.Images := dmMain.SVGImageListMenuStyle;
      tbClasses.Images := dmMain.SVGImageListMenuStyle;
      tbedit.Images := dmMain.SVGImageListMenuStyle;
      tbSearch.Images := dmMain.SVGImageListMenuStyle;
      tbSpecials.Images := dmMain.SVGImageListMenuStyle;
      tbCompilers.Images := dmMain.SVGImageListMenuStyle;

      // Set left control images
      ProjectView.Images := dmMain.SVGImageListProjectStyle;
      ClassBrowser.Images := dmMain.SVGImageListClassStyle;
      DebugView.Images := dmMain.SVGImageListMenuStyle;

      // Set left control and editor popup images
      ProjectPopup.Images := dmMain.SVGImageListMenuStyle;
      UnitPopup.Images := dmMain.SVGImageListMenuStyle;
      FolderPopup.Images := dmMain.SVGImageListMenuStyle;
      BrowserPopup.Images := dmMain.SVGImageListMenuStyle;
      DebugPopup.Images := dmMain.SVGImageListMenuStyle;
      EditorPopup.Images := dmMain.SVGImageListMenuStyle;

      ButtonNewDocument.ImageIndex := -1;
      ButtonOpenDocument.ImageIndex := -1;
      ButtonOptions.ImageIndex := -1;
      ButtonChangeTheme.ImageIndex := -1;
      ButtonChangeFont.ImageIndex := -1;
      ButtonChangeLanguage.ImageIndex := -1; // ReplaceWelcomeButton draws them
end;

procedure TMainForm.GetProjectHistory;
var
  Direction: String;
  FileName:String;
  I: Integer;
begin
  RichEdit0.Text := '';
  RichEdit1.Text := '';
  RichEdit2.Text := '';
  RichEdit3.Text := '';
  RichEdit4.Text := '';
  for I := 0 to dmMain.MRU.Count - 1 do
  begin
    Direction := PMRUItem(dmMain.MRU.Items[I])^.FileName;
    FileName := ExtractFileName(Direction);
    case I of
      0 : begin
            AddFileRTB(RichEdit0, FileName, Direction);
            RichEdit0.Visible := True;
            SpeedButton0.Visible := True;
          end;
      1 : begin
            AddFileRTB(RichEdit1, FileName, Direction);
            RichEdit1.Visible := True;
            SpeedButton1.Visible := True;
          end;
      2 :  begin
            AddFileRTB(RichEdit2, FileName, Direction);
            RichEdit2.Visible := True;
            SpeedButton2.Visible := True;
          end;
      3 : begin
            AddFileRTB(RichEdit3, FileName, Direction);
            RichEdit3.Visible := True;
            SpeedButton3.Visible := True;
          end;
      4 : begin
            AddFileRTB(RichEdit4, FileName, Direction);
            RichEdit4.Visible := True;
            SpeedButton4.Visible := True;
          end;
    end;
  end;
end;

// A recent file: its name, then its folder shortened in the middle to fit
// the box (the whole path shows as a hint)
procedure TMainForm.AddFileRTB(RBName: TMemo; aFileName: string; aDirection: string);
begin
  // Two lines and no line break after them: Lines.Add left an empty third
  // line, and Cocoa scrolled the box to it, cutting the name at the top
  Canvas.Font := RBName.Font;
  RBName.Text := aFileName + LineEnding + MinimizeName(aDirection, Canvas, RBName.Width - 12);
  RBName.SelStart := 0;
  RBName.Hint := aDirection;
  RBName.ShowHint := True;
end;

// The recent file under the mouse lights up, as a button would
procedure TMainForm.RecentFileEnter(Sender: TObject);
begin
  TMemo(Sender).Color := fPanelPalette.Selection;
  TMemo(Sender).Font.Color := fPanelPalette.SelectionText;
end;

procedure TMainForm.RecentFileLeave(Sender: TObject);
begin
  TMemo(Sender).Color := fPanelPalette.Back;
  TMemo(Sender).Font.Color := fPanelPalette.Text;
end;

procedure TMainForm.FormDropFiles(Sender: TObject; const FileNames: array of String);
var
  I: integer;
  FileList: TStringList;
begin
  FileList := TStringList.Create;
  try
    for I := 0 to High(FileNames) do
      FileList.Add(FileNames[I]);
    OpenFileList(FileList);
    Application.BringToFront;
  finally
    FileList.Free;
  end;
end;

procedure TMainForm.OpenFileProject(s: string; AEncoding: TEncoding = nil);
begin
  if FileExists(s) then begin
    if GetFileTyp(s) = utPrj then
      OpenProject(s)
    else
      OpenFile(s, AEncoding);
  end else
    MessageDlg(Format(Lang[ID_ERR_RENAMEDDELETED], [s]), mtInformation, [mbOK], 0);
end;

// The hotkey boxes of the welcome screen grow with their text (the Spanish
// "Ctrl + rueda del mouse" does not fit in the form's 69 pixels)
procedure TMainForm.SetHotkeyCaption(Panel: TPanel; const Caption: String);
var
  Bmp: TBitmap;
begin
  Panel.Caption := Caption;
  // Measure on a bitmap: at startup the panel may have no window to measure on
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(8, 8);
    Bmp.Canvas.Font.Assign(Panel.Font);
    Panel.Width := Max(69, Bmp.Canvas.TextWidth(Caption) + 16);
  finally
    Bmp.Free;
  end;
end;

procedure TMainForm.InstanceTimerTick(Sender: TObject);
begin
  // Not while a dialog waits for the user: the request waits in the socket
  if Assigned(Screen.ActiveForm) and (fsModal in Screen.ActiveForm.FormState) then
    Exit;
  PollInstanceServer;
end;

// Another start of the IDE sent these files (made absolute), maybe none
procedure TMainForm.InstanceFiles(Files: TStrings);
var
  List: TStringList;
begin
  List := TStringList.Create;
  try
    List.Assign(Files);
    OpenFileList(List);
  finally
    List.Free;
  end;
  if WindowState = wsMinimized then
    WindowState := wsNormal;
  Application.BringToFront;
  BringToFront;
end;

// The welcome screen, the trees on the left and the message lists in the
// colors of the icon: light, or dark when the editor's scheme is dark
procedure TMainForm.ApplyPanelColors;
var
  I: integer;
  Labels: array of TLabel;
  Hotkeys: array of TPanel;
  Trees: array of TCustomTreeView;
  Lists: array of TListView;
  Memos: array of TMemo;
begin
  dmMain.UpdateHighlighter;
  fPanelPalette := PanelPaletteFor(dmMain.Cpp.WhitespaceAttribute.Background);
  ApplyApplicationPalette(fPanelPalette.Dark); // menus and dialogs, with Qt5

  // Welcome screen
  MainPanel.ParentBackground := False;
  MainPanel.Color := fPanelPalette.Back;
  PanelLeft.ParentBackground := False;
  PanelLeft.Color := fPanelPalette.Back;
  PanelRight.ParentBackground := False;
  PanelRight.Color := fPanelPalette.Back;
  Labels := [LabelWelcome, LabelVersion, LabelView, LabelHotkeys, LabelOpen, LabelSave, LabelZoom, LabelRun,
    LabelCompile, LabelClear, LabelSponsor];
  for I := 0 to High(Labels) do
    Labels[I].Font.Color := fPanelPalette.Text;
  LabelNumVersion.Font.Color := fPanelPalette.Link;
  LabelDocumentation.Font.Color := fPanelPalette.Link;
  LabelDocumentation.Color := fPanelPalette.Back;
  Hotkeys := [PanelDescOpen, PanelDescSave, PanelDescZoom, PanelDescRun, PanelDescCompile, PanelDescClear];
  for I := 0 to High(Hotkeys) do begin
    Hotkeys[I].Color := fPanelPalette.Chip;
    Hotkeys[I].Font.Color := fPanelPalette.ChipText;
  end;
  Memos := [RichEdit0, RichEdit1, RichEdit2, RichEdit3, RichEdit4]; // recent files
  for I := 0 to High(Memos) do begin
    Memos[I].Color := fPanelPalette.Back;
    Memos[I].Font.Color := fPanelPalette.Text;
  end;

  // Project, classes and debug trees
  Trees := [ProjectView, ClassBrowser, DebugView];
  for I := 0 to High(Trees) do
    with Trees[I] do begin // TClassBrowser is a TCustomTreeView, not a TTreeView
      Color := fPanelPalette.Back;
      Font.Color := fPanelPalette.Text;
      SelectionColor := fPanelPalette.Selection;
      SelectionFontColor := fPanelPalette.SelectionText;
      SelectionFontColorUsed := True;
      TreeLineColor := fPanelPalette.Chip;
      ExpandSignColor := fPanelPalette.Text;
    end;
  ClassBrowser.ArgsColor := fPanelPalette.Args;
  ClassBrowser.SecondaryColor := fPanelPalette.Secondary;

  // Messages
  Lists := [CompilerOutput, FindOutput];
  for I := 0 to High(Lists) do begin
    Lists[I].Color := fPanelPalette.Back;
    Lists[I].Font.Color := fPanelPalette.Text;
  end;
  Memos := [LogOutput, DebugOutput, EvalOutput];
  for I := 0 to High(Memos) do begin
    Memos[I].Color := fPanelPalette.Back;
    Memos[I].Font.Color := fPanelPalette.Text;
  end;
end;

procedure TMainForm.ResizeWelcomeComponent;
var
  adj, WelcomeWidth: Integer;
  I, RowTop, RowStep: Integer;
  Labels: array of TLabel;
  Chips: array of TPanel;
begin
  MainPanel.Height := PageControlPanel.Height;
  MainPanel.Width := PageControlPanel.Width;
  WelcomeWidth := PageControlPanel.Width;
  if Assigned(fWelcomeContent) then begin
    // Keep the left column compact enough for a laptop window. The scroll
    // container remains available when even this block cannot fit.
    ImageLogo.Top := Max(24, (PageControlPanel.ClientHeight - 500) div 2);
    LabelWelcome.Top := ImageLogo.Top + ImageLogo.Height + 16;
    LabelVersion.Top := LabelWelcome.Top + LabelWelcome.Height + 24;
    LabelNumVersion.Top := LabelVersion.Top;
    LabelView.Top := LabelVersion.Top + LabelVersion.Height + 6;
    LabelDocumentation.Top := LabelView.Top;
    LabelHotkeys.Top := LabelView.Top + LabelView.Height + 20;
    Labels := [LabelOpen, LabelSave, LabelZoom, LabelRun, LabelCompile, LabelClear];
    Chips := [PanelDescOpen, PanelDescSave, PanelDescZoom, PanelDescRun, PanelDescCompile, PanelDescClear];
    RowTop := LabelHotkeys.Top + LabelHotkeys.Height + 16;
    RowStep := Max(28, PanelDescOpen.Height + 8);
    for I := 0 to High(Labels) do begin
      Labels[I].Top := RowTop + I * RowStep;
      Chips[I].Top := Labels[I].Top;
    end;
    fWelcomeContent.SetBounds(0, 0,
      Max(fWelcomeScroll.ClientWidth, 720),
      Max(fWelcomeScroll.ClientHeight, LabelClear.Top + LabelClear.Height + 40));
    WelcomeWidth := fWelcomeContent.Width;
  end;
  PanelLeft.Height := PageControlPanel.Height div 2;
  PanelLeft.Width := WelcomeWidth div 2;
  ImageBackGround.Height := PageControlPanel.Height div 2;
  ImageBackGround.Width := WelcomeWidth div 2;
  ImageLogo.Left := (WelcomeWidth div 4) - (ImageLogo.Width div 2);
  LabelWelcome.Left := (WelcomeWidth div 4) - (LabelWelcome.Width div 2);
  LabelSponsor.Top := Max(LabelClear.Top+LabelClear.Height+25,(PageControlPanel.Height - 60) - ImageEmbarcadero.Height - LabelSponsor.Height);
  LabelSponsor.Left := 50;
  ImageEmbarcadero.Top := Max(LabelClear.Top+LabelClear.Height+LabelSponsor.Height+25,(PageControlPanel.Height - 60) - ImageEmbarcadero.Height);
  ImageEmbarcadero.Left := 60;
  LabelVersion.Left := (WelcomeWidth div 4) - (LabelVersion.Width) + 10;
  LabelNumVersion.Left := (WelcomeWidth div 4) + 13;
  LabelView.Left := (WelcomeWidth div 4) - (LabelView.Width + 30);
  LabelDocumentation.Left := (WelcomeWidth div 4) - 23;
  LabelHotkeys.Left := (WelcomeWidth div 4) - (LabelHotkeys.Width div 2);

  adj := 45;
  LabelOpen   .Left     := (WelcomeWidth div 4) - adj - LabelOpen   .width;
  LabelSave   .Left     := (WelcomeWidth div 4) - adj - LabelSave   .width;
  LabelZoom   .Left     := (WelcomeWidth div 4) - adj - LabelZoom   .width;
  LabelRun    .Left     := (WelcomeWidth div 4) - adj - LabelRun    .width;
  LabelCompile.Left     := (WelcomeWidth div 4) - adj - LabelCompile.width;
  LabelClear  .left     := (WelcomeWidth div 4) - adj - LabelClear  .width;

  PanelDescOpen   .Left := (WelcomeWidth div 4) + adj;
  PanelDescSave   .Left := (WelcomeWidth div 4) + adj;
  PanelDescZoom   .Left := (WelcomeWidth div 4) + adj;
  PanelDescRun    .Left := (WelcomeWidth div 4) + adj;
  PanelDescCompile.Left := (WelcomeWidth div 4) + adj;
  PanelDescClear  .Left := (WelcomeWidth div 4) + adj;

  ButtonNewDocument.Left := Max(50, (PanelRight.Width div 2) - ButtonNewDocument.Width - (ButtonOpenDocument.Width div 2) - 65);
  ButtonOpenDocument.Left := ButtonNewDocument.Left + ButtonNewDocument.Width + 25;
  ButtonOptions.Left := ButtonOpenDocument.Left + ButtonOpenDocument.Width + 25;
  ButtonChangeTheme.Left := ButtonNewDocument.Left;
  ButtonChangeFont.Left := ButtonChangeTheme.Left + ButtonChangeTheme.Width + 25;
  ButtonChangeLanguage.Left := ButtonChangeFont.Left + ButtonChangeFont.Width + 25;
  RichEdit0.Left := ButtonNewDocument.Left;
  SpeedButton0.Left := ButtonNewDocument.Left;
  RichEdit1.Left := ButtonNewDocument.Left;
  SpeedButton1.Left := ButtonNewDocument.Left;
  RichEdit2.Left := ButtonNewDocument.Left;
  SpeedButton2.Left := ButtonNewDocument.Left;
  RichEdit3.Left := ButtonNewDocument.Left;
  SpeedButton3.Left := ButtonNewDocument.Left;
  RichEdit4.Left := ButtonNewDocument.Left;
  SpeedButton4.Left := ButtonNewDocument.Left;
  LayOutWelcomeRight;
  GetProjectHistory; // the folders are shortened to the boxes' width
end;

// Keep the welcome actions in ordered rows on Cocoa and Qt5. AutoSize
// must stay off: it moves visible children to the panel's upper left.
procedure TMainForm.LayOutWelcomeRight;
const
  Gap = 24;
var
  Row, Top, Block, I, TileWidth: Integer;
  Memos: array[0..4] of TMemo;
  Buttons: array[0..4] of TSpeedButton;
begin
  // Fit the three tiles to the available column instead of pushing the
  // last one outside a narrower window.
  TileWidth := Max(96, (PanelRight.ClientWidth - 72) div 3);
  TileWidth := Min(137, TileWidth);
  ButtonNewDocument.SetBounds(24, ButtonNewDocument.Top, TileWidth, ButtonNewDocument.Height);
  ButtonOpenDocument.SetBounds(36 + TileWidth, ButtonOpenDocument.Top, TileWidth, ButtonOpenDocument.Height);
  ButtonOptions.SetBounds(48 + 2 * TileWidth, ButtonOptions.Top, TileWidth, ButtonOptions.Height);
  ButtonChangeTheme.SetBounds(ButtonNewDocument.Left, ButtonChangeTheme.Top, TileWidth, 46);
  ButtonChangeFont.SetBounds(ButtonOpenDocument.Left, ButtonChangeFont.Top, TileWidth, 46);
  ButtonChangeLanguage.SetBounds(ButtonOptions.Left, ButtonChangeLanguage.Top, TileWidth, 46);

  // The small buttons: room for a caption of two lines (other languages
  // say "Change Language" in longer words)
  ButtonChangeTheme.Height := 46;
  ButtonChangeFont.Height := 46;
  ButtonChangeLanguage.Height := 46;

  Memos[0] := RichEdit0; Memos[1] := RichEdit1; Memos[2] := RichEdit2; Memos[3] := RichEdit3; Memos[4] := RichEdit4;
  Buttons[0] := SpeedButton0; Buttons[1] := SpeedButton1; Buttons[2] := SpeedButton2; Buttons[3] := SpeedButton3;
  Buttons[4] := SpeedButton4;
  Row := 2 * Abs(RichEdit0.Font.Height) * 3 div 2 + 14; // two lines and their margins
  Block := ButtonNewDocument.Height + Gap + ButtonChangeTheme.Height + 2 * Gap + 5 * (Row + 8);
  Top := Max(Gap, (PanelRight.Height - Block) div 2);
  ButtonNewDocument.Top := Top;
  ButtonOpenDocument.Top := Top;
  ButtonOptions.Top := Top;
  Inc(Top, ButtonNewDocument.Height + Gap);
  ButtonChangeTheme.Top := Top;
  ButtonChangeFont.Top := Top;
  ButtonChangeLanguage.Top := Top;
  Inc(Top, ButtonChangeTheme.Height + 2 * Gap);
  for I := 0 to 4 do begin
    Buttons[I].SetBounds(ButtonNewDocument.Left, Top, ButtonOptions.Left + ButtonOptions.Width - ButtonNewDocument.Left,
      Row);
    Memos[I].SetBounds(Buttons[I].Left + 6, Top + 6, Buttons[I].Width - 12, Row - 12);
    Inc(Top, Row + 8);
  end;

  // The tiles drawn over the buttons take their places
  for I := 0 to High(fWelcomeTiles) do
    fWelcomeTiles[I].Follow;
end;

// https://stackoverflow.com/questions/2201850/how-to-implement-a-close-button-for-a-ttabsheet-of-a-tpagecontrol
procedure TMainForm.CloseTabProc(Sender: TObject);
begin
  actCloseExecute(Sender);
end;

end.


