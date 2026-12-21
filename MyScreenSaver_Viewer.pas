unit MyScreenSaver_Viewer;

{ Full-screen / windowed media viewer. Built in code (no .dfm). }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.Generics.Collections,
  Vcl.Controls, Vcl.Forms, Vcl.Clipbrd, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Buttons, Vcl.Graphics, Vcl.Menus, Vcl.Imaging.pngimage,
  WMPLib, MyScreenSaver_Config, MyScreenSaver_Media, MyScreenSaver_SlideView, MyScreenSaver_Overlay, MyScreenSaver_ShareDialog, MyScreenSaver_InfoDialog;

const
  WM_SHOWVIEWERMENU = WM_APP + 1;   // posted by a right click: the context menu opens outside the message filter

type
  TViewerMode = (vmStandalone, vmScreenSaver);

  TViewerForm = class(TForm)
  private
    FMode: TViewerMode;
    FCatalog: TMediaCatalog;
    FScan: TScanThread;
    FQuick: TQuickSampler;
    FIndexer: TMetaIndexer;
    FHistory: TList<TMediaItem>;
    FHistPos: Integer;
    FView: TSlideView;           // the photo with transitions
    FOverlay: TOverlayWindow;    // selected fields over the photo / video
    FUserNav: Boolean;           // the move was made by the user (arrow keys): short transition
    FGoingBack: Boolean;         // the user goes to the previous slide
    FPendingVideo: string;       // a video waits until the photo has faded to black
    FWaitingOpen: Boolean;       // a video is opened and its size is checked before it plays
    FVideoFailRun: Integer;      // videos in a row that were skipped / did not play (photos are preferred then)
    FVideoStarting: Boolean;    // a video was started and WMP has not reported "playing" yet (watchdog)
    FSkips: Integer;             // videos skipped in a row because they are too large
    FVideoHost: TPanel;
    FPlayer: TWindowsMediaPlayer;
    FStatus: TLabel;         // centered message (no collections / no files / loading)
    FPauseBar: TPanel;       // "Paused" badge at the bottom, above the video window too
    FSoundBar: TPanel;       // "Sound is off" badge at the bottom while a muted video plays (or a short notice after S)
    FSoundTimer: TTimer;     // ends the short notice
    FSoundNotice: string;    // the short notice (sound switched with the key S)
    FInfoForm: TInfoForm;    // the information dialog (MyScreenSaver_InfoDialog.pas / .dfm): a window with a caption, it can be moved to another monitor
    FInfoPosSet: Boolean;    // the user has moved it: it opens at the same place the next time
    FInfoPos: TPoint;
    FShareBtn: TButton;      // opens the share dialog
    FDeleteBtn: TButton;     // deletes the file
    FCloseBtn: TButton;      // closes the information dialog
    FInfoText: TMemo;        // read-only: text can be selected and copied
    FCacheLabel: TLabel;     // state of the cache, below the text and above the buttons
    FSepText: TBevel;        // a line between the information about the file and the cache line
    FSepButtons: TBevel;     // a line between the cache line and the buttons
    FOpenCacheBtn: TSpeedButton;   // the buttons at the right end of the cache line (speed buttons: no tab stop)
    FClearShownBtn: TSpeedButton;
    FClearAllBtn: TSpeedButton;
    FTimer: TTimer;
    FNoticeTimer: TTimer;    // shows the "cache was cleared" message when the window is ready
    FPointerTimer: TTimer;   // standalone viewer: hides the mouse pointer 1 second after it stopped moving
    FPointerHidden: Boolean;
    FPointerPos: TPoint;
    FPointerMoved: UInt64;   // when the pointer moved the last time (GetTickCount64)
    FPaused: Boolean;
    FInfoShown: Boolean;
    FBusy: Boolean;
    FFailures: Integer;
    FCurrentPath: string;
    FCurrentItem: TMediaItem;
    FPrevItem: TMediaItem;       // the file shown before FCurrentItem (the photo that is fading out)
    FPrevPath: string;
    FHistoryRestored: Boolean;   // the history of the previous runs (history.cache) is loaded
    FAppendHistory: Boolean;     // the file that is being shown is new in the history: it goes to history.cache
    FFullScreen: Boolean;        // the standalone window covers the whole screen (no caption)
    FSavedPlacement: TWindowPlacement;   // the window before the full screen
    FCurrentMarked: Boolean;     // its counter in shown.cache was already increased
    FCurrentShown: Boolean;      // the current file was shown completely (a video: it is visible)
    FHasCurrent: Boolean;
    FStartPt: TPoint;
    FBlankForms: TList<TForm>;
    FPopup: TPopupMenu;          // standalone viewer: the menu of the right click
    FLastDownTick: UInt64;       // the previous left button press (a double click is two presses close in time)
    FLastDownPos: TPoint;
    FLastToggleTick: UInt64;     // double click -> full screen was done at this time (the same click can be reported twice)
    FLastMenuTick: UInt64;
    procedure StartScan;
    procedure CacheResetNotice;
    procedure NoticeTimerTick(Sender: TObject);
    procedure PointerTimerTick(Sender: TObject);
    procedure HidePointer(AHide: Boolean);
    procedure StopScan;
    procedure AppMessage(var Msg: TMsg; var Handled: Boolean);
    function HandleKey(AKey: Word; ARepeat: Boolean): Boolean;
    procedure TimerTick(Sender: TObject);
    procedure PlayerStateChange(ASender: TObject; ANewState: Integer);
    function CheckVideoSize: Boolean;
    procedure MarkVideoSkipped(AUnplayable: Boolean);
    function BuildFieldText(AOverlay: Boolean): string;
    function OverlayConfigured: Boolean;
    procedure UpdateOverlay;
    procedure StartPlaceLookup(ALat, ALon: Double; const AItem: TMediaItem);
    function CachedPlace(const AItem: TMediaItem; ALat, ALon: Double; out APlace: string): Boolean;
    procedure WMMove(var Msg: TWMMove); message WM_MOVE;
    procedure FitVideo;
    procedure PlayerError(Sender: TObject);
    procedure GoNext;
    procedure SetFullScreen(AOn: Boolean);
    procedure ConfirmExit;
    procedure RestoreHistory;
    procedure GoPrev;
    procedure ShowCurrent;
    procedure CommitCurrent(const AItem: TMediaItem; const APath: string);
    procedure BackToPrevious;
    procedure MarkCurrentShown;
    procedure ShowPhoto(const APath: string; const AItem: TMediaItem);
    procedure ShowVideo(const APath: string);
    procedure StartVideo(const APath: string);
    procedure VideoFadedOut(Sender: TObject);
    function TransitionLength: Integer;
    procedure ShowMessage(const AText: string);
    procedure ArmTimer;
    procedure CenterStatus;
    procedure SetPauseBar(AVisible: Boolean);
    procedure UpdateSoundBar;
    procedure ToggleSound;
    procedure SoundTimerTick(Sender: TObject);
    function HasEnabledCollection: Boolean;
    procedure TogglePause;
    procedure ToggleInfo;
    procedure HideInfo(AResume: Boolean = True);
    procedure InfoFormClose(Sender: TObject; var Action: TCloseAction);
    procedure ShowInfoPanel(const AText: string);
    procedure InfoDblClick(Sender: TObject);
    function BuildInfo: string;
    function CacheStateText: string;
    procedure OpenCacheClick(Sender: TObject);
    procedure ClearShownClick(Sender: TObject);
    procedure ClearAllClick(Sender: TObject);
    procedure ShareButtonClick(Sender: TObject);
    procedure DeleteButtonClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure PerformShareAction(AAction: TShareAction);
    procedure DeleteCurrentFile;
    procedure OpenSettings;
    procedure CreateBlankForms;
    procedure ToggleFullScreen;
    procedure DoubleClickToggle;
    procedure RequestContextMenu;
    procedure ShowContextMenu;
    function AddMenuItem(const ACaption: string; ACommand: Integer; AEnabled: Boolean = True;
      AChecked: Boolean = False): TMenuItem;
    procedure ContextMenuClick(Sender: TObject);
    procedure PlayerDoubleClick(ASender: TObject; nButton, nShiftState: Smallint; fX, fY: Integer);
    procedure PlayerMouseUp(ASender: TObject; nButton, nShiftState: Smallint; fX, fY: Integer);
    procedure WMShowViewerMenu(var Msg: TMessage); message WM_SHOWVIEWERMENU;
    procedure WMPowerBroadcast(var Msg: TMessage); message WM_POWERBROADCAST;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure DoShow; override;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  GViewerMode: TViewerMode = vmStandalone;

{ Loads a photo into a TPicture applying the EXIF orientation. }
procedure LoadPhotoPicture(APicture: TPicture; const APath: string);

implementation

{$R *.DFM}

uses
  System.IOUtils, System.DateUtils, System.StrUtils, System.Math, System.Types, Vcl.Imaging.jpeg, Vcl.Imaging.GIFImg,
  Winapi.Wincodec, Winapi.ShellAPI, Vcl.Dialogs, MyScreenSaver_Version, MyScreenSaver_Lang, MyScreenSaver_InfoFields, MyScreenSaver_Location, MyScreenSaver_Rules, MyScreenSaver_Exif, MyScreenSaver_Share, MyScreenSaver_SettingsForm;

var
  GViewer: TViewerForm;   // for the callbacks of background threads (never a dangling Self)

const
  MaxFailures = 25;
  // commands of the context menu
  cmPause = 1;
  cmPrev = 2;
  cmNext = 3;
  cmInfo = 4;
  cmSound = 5;
  cmFullScreen = 6;
  cmSettings = 7;
  cmShare = 8;
  cmDelete = 9;
  cmUnplayable = 10;
  cmCacheFolder = 11;
  cmExit = 12;
  // WM_POWERBROADCAST: the system goes to sleep / hibernation
  PbtApmSuspend = 4;
  PbtApmStandby = 5;
  VideoStartTimeoutMs = 6000;   // a video that does not start playing within this time is skipped

procedure LoadOrientedPicture(APicture: TPicture; const APath: string; AOrientation: Integer);
var
  vWic: TWICImage;
  vFactory: IWICImagingFactory;
  vRot: IWICBitmapFlipRotator;
  vBmp: IWICBitmap;
  vOpt: WICBitmapTransformOptions;
begin
  vWic := TWICImage.Create;
  try
    vWic.LoadFromFile(APath);
    case AOrientation of
      3: vOpt := WICBitmapTransformRotate180;
      6: vOpt := WICBitmapTransformRotate90;
      8: vOpt := WICBitmapTransformRotate270;
    else
      vOpt := WICBitmapTransformRotate0;
    end;
    if vOpt <> WICBitmapTransformRotate0 then
    begin
      vFactory := vWic.ImagingFactory;
      vFactory.CreateBitmapFlipRotator(vRot);
      vRot.Initialize(vWic.Handle, vOpt);
      vFactory.CreateBitmapFromSource(vRot, WICBitmapCacheOnLoad, vBmp);
      vWic.Handle := vBmp;
    end;
    APicture.Assign(vWic);
  finally
    vWic.Free;
  end;
end;

procedure LoadPhotoPicture(APicture: TPicture; const APath: string);
var
  vOrient: Integer;
begin
  vOrient := 0;
  if MatchText(LowerCase(ExtractFileExt(APath)), ['.jpg', '.jpeg', '.jfif']) then
    vOrient := ReadExif(APath).Orientation;
  LoadOrientedPicture(APicture, APath, vOrient);
end;

type
  { the keys of the yes / no question: Y and N without Alt }
  TAskKeys = class
    class procedure KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

class procedure TAskKeys.KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) and (Sender is TForm) then
    case Key of
      Ord('Y'): TForm(Sender).ModalResult := mrYes;
      Ord('N'): TForm(Sender).ModalResult := mrNo;
    end;
end;

{ A yes / no question with accelerators on the buttons: Alt+Y / Alt+N (the underlined letters; Y and N alone work as
  well); ADefaultYes: which button is the default (Enter). The captions follow the language of the application. }
function AskYesNo(const AText, ATitle: string; ADefaultYes: Boolean): Boolean;
var
  vDlg: TForm;
  vBtn: TButton;
  vDefault: TMsgDlgBtn;
begin
  if ADefaultYes then
    vDefault := mbYes
  else
    vDefault := mbNo;
  vDlg := CreateMessageDialog(AText, mtConfirmation, [mbYes, mbNo], vDefault);
  try
    vDlg.Caption := ATitle;
    vDlg.Position := poMainFormCenter;
    vDlg.KeyPreview := True;
    vDlg.OnKeyDown := TAskKeys.KeyDown;
    ShowAccelerators(vDlg);
    vBtn := TButton(vDlg.FindComponent('Yes'));
    if vBtn <> nil then
      vBtn.Caption := L('Да (&Y)', '&Yes');
    vBtn := TButton(vDlg.FindComponent('No'));
    if vBtn <> nil then
      vBtn.Caption := L('Нет (&N)', '&No');
    Result := vDlg.ShowModal = mrYes;
  finally
    vDlg.Free;
  end;
end;

type
  TExitChoice = (ecQuit, ecContinue, ecPause);

  { the keys of the exit question: Q, C and P without Alt }
  TExitKeys = class
    class procedure KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

class procedure TExitKeys.KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) and (Sender is TForm) then
    case Key of
      Ord('Q'): TForm(Sender).ModalResult := mrYes;
      Ord('C'): TForm(Sender).ModalResult := mrNo;
      Ord('P'): TForm(Sender).ModalResult := mrIgnore;
    end;
end;

{ The question of Esc in the standalone viewer: Quit (the default, Enter), Continue (Esc = this button too) or
  Pause (the slideshow stays on hold). Alt+Q / Alt+C / Alt+P, or the letters alone. }
function AskExitChoice(const AText, ATitle: string): TExitChoice;
const
  Gap = 8;
  Side = 16;
var
  vDlg: TForm;
  vBtn: array[0..2] of TButton;
  vNames: array[0..2] of string;
  vCaps: array[0..2] of string;
  i, vLeft, vTotal: Integer;
begin
  vNames[0] := 'Yes';
  vNames[1] := 'No';
  vNames[2] := 'Ignore';
  vCaps[0] := L('Выход (&Q)', '&Quit');
  vCaps[1] := L('Продолжить (&C)', '&Continue');
  vCaps[2] := L('Пауза (&P)', '&Pause');
  // Yes / No / Ignore: Esc closes the dialog with the "No" button (= Continue)
  vDlg := CreateMessageDialog(AText, mtConfirmation, [mbYes, mbNo, mbIgnore], mbYes);
  try
    vDlg.Caption := ATitle;
    vDlg.Position := poMainFormCenter;
    vDlg.KeyPreview := True;
    vDlg.OnKeyDown := TExitKeys.KeyDown;
    ShowAccelerators(vDlg);
    // the captions are longer than the standard ones: widen the buttons and put them in a row, centered
    vTotal := 0;
    for i := 0 to 2 do
    begin
      vBtn[i] := TButton(vDlg.FindComponent(vNames[i]));
      if vBtn[i] = nil then
        Exit(ecContinue);
      vBtn[i].Caption := vCaps[i];
      vDlg.Canvas.Font := vBtn[i].Font;
      vBtn[i].Width := Max(77, vDlg.Canvas.TextWidth(vCaps[i]) + 28);
      Inc(vTotal, vBtn[i].Width);
    end;
    Inc(vTotal, 2 * Gap);
    if vTotal + 2 * Side > vDlg.ClientWidth then
      vDlg.ClientWidth := vTotal + 2 * Side;
    vLeft := (vDlg.ClientWidth - vTotal) div 2;
    for i := 0 to 2 do
    begin
      vBtn[i].Left := vLeft;
      Inc(vLeft, vBtn[i].Width + Gap);
    end;
    case vDlg.ShowModal of
      mrYes: Result := ecQuit;
      mrIgnore: Result := ecPause;
    else
      Result := ecContinue;
    end;
  finally
    vDlg.Free;
  end;
end;

{ TViewerForm }

constructor TViewerForm.Create(AOwner: TComponent);
begin
  CreateNew(AOwner);
  GViewer := Self;
  FMode := GViewerMode;
  FHistory := TList<TMediaItem>.Create;
  FHistPos := -1;
  FBlankForms := TList<TForm>.Create;
  Color := clBlack;
  KeyPreview := True;
  Caption := Trim('MyScreenSaver ' + AppVersion);

  if FMode = vmScreenSaver then
  begin
    BorderStyle := bsNone;
    FormStyle := fsStayOnTop;
    Position := poDesigned;
    BoundsRect := Screen.PrimaryMonitor.BoundsRect;
    Screen.Cursor := crNone;
    Cursor := crNone;
  end
  else
  begin
    BorderStyle := bsSizeable;
    Position := poScreenCenter;
    Width := 1100;
    Height := 750;
    WindowState := wsMaximized;
  end;

  FView := TSlideView.Create(Self);
  FView.Parent := Self;
  FView.Align := alClient;
  FView.OnFadedOut := VideoFadedOut;

  FVideoHost := TPanel.Create(Self);
  FVideoHost.Parent := Self;
  FVideoHost.Align := alClient;
  FVideoHost.BevelOuter := bvNone;
  FVideoHost.Color := clBlack;
  FVideoHost.ParentBackground := False;
  FVideoHost.Visible := False;

  FPlayer := TWindowsMediaPlayer.Create(Self);
  FPlayer.Parent := FVideoHost;
  FPlayer.Align := alClient;
  FPlayer.OnPlayStateChange := PlayerStateChange;
  FPlayer.OnError := PlayerError;
  FPlayer.OnDoubleClick := PlayerDoubleClick;
  FPlayer.OnMouseUp := PlayerMouseUp;
  FPlayer.uiMode := 'none';
  FPlayer.enableContextMenu := False;
  FPlayer.settings.autoStart := True;

  FStatus := TLabel.Create(Self);
  FStatus.Parent := Self;
  FStatus.Font.Size := 24;
  FStatus.Font.Color := clSilver;
  FStatus.Transparent := True;
  FStatus.AutoSize := True;
  FStatus.Visible := False;

  FPauseBar := TPanel.Create(Self);
  FPauseBar.Parent := Self;
  FPauseBar.BevelOuter := bvNone;
  FPauseBar.ParentBackground := False;
  FPauseBar.Color := $303030;
  FPauseBar.Font.Size := 16;
  FPauseBar.Font.Color := clWhite;
  FPauseBar.Height := 48;
  FPauseBar.Visible := False;

  FSoundBar := TPanel.Create(Self);
  FSoundBar.Parent := Self;
  FSoundBar.BevelOuter := bvNone;
  FSoundBar.ParentBackground := False;
  FSoundBar.Color := $303030;
  FSoundBar.Font.Size := 16;
  FSoundBar.Font.Color := clWhite;
  FSoundBar.Height := 48;
  FSoundBar.Visible := False;
  FSoundTimer := TTimer.Create(Self);
  FSoundTimer.Enabled := False;
  FSoundTimer.Interval := 2000;
  FSoundTimer.OnTimer := SoundTimerTick;

  // the information dialog is a form of its own (MyScreenSaver_InfoDialog.dfm); its controls get the events here
  FInfoForm := TInfoForm.Create(Self);
  FInfoForm.PopupParent := Self;
  FInfoForm.OnClose := InfoFormClose;
  if FMode = vmScreenSaver then
    FInfoForm.FormStyle := fsStayOnTop;   // above the full-screen screensaver
  FInfoText := FInfoForm.memText;
  FInfoText.OnDblClick := InfoDblClick;
  FSepText := FInfoForm.bvlText;
  FSepButtons := FInfoForm.bvlButtons;
  FCacheLabel := FInfoForm.lblCache;
  FOpenCacheBtn := FInfoForm.btnOpenCache;
  FOpenCacheBtn.OnClick := OpenCacheClick;
  FClearShownBtn := FInfoForm.btnClearShown;
  FClearShownBtn.OnClick := ClearShownClick;
  FClearAllBtn := FInfoForm.btnClearAll;
  FClearAllBtn.OnClick := ClearAllClick;
  FShareBtn := FInfoForm.btnShare;
  FShareBtn.OnClick := ShareButtonClick;
  FDeleteBtn := FInfoForm.btnDelete;
  FDeleteBtn.OnClick := DeleteButtonClick;
  FCloseBtn := FInfoForm.btnClose;
  FCloseBtn.OnClick := CloseButtonClick;

  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.OnTimer := TimerTick;
  FNoticeTimer := TTimer.Create(Self);
  FNoticeTimer.Enabled := False;
  FNoticeTimer.Interval := 500;
  FNoticeTimer.OnTimer := NoticeTimerTick;
  if FMode = vmStandalone then
  begin
    GetCursorPos(FPointerPos);
    FPointerMoved := GetTickCount64;
    FPointerTimer := TTimer.Create(Self);
    FPointerTimer.Interval := 100;
    FPointerTimer.OnTimer := PointerTimerTick;   // enabled at once: the pointer is hidden when it rests
  end;

  Application.OnMessage := AppMessage;
  OnCatalogCacheReset := CacheResetNotice;
  StartScan;
end;

{ ShowCursor counts the calls and hides the pointer over all windows of this thread (the video window and the
  dialogs as well), so every hide is paired with a show. }
procedure TViewerForm.HidePointer(AHide: Boolean);
begin
  if AHide = FPointerHidden then
    Exit;
  ShowCursor(not AHide);
  FPointerHidden := AHide;
end;

{ The standalone viewer: the pointer is hidden 1 second after it stopped moving and shown again when it moves. It is
  always visible while a dialog is open (the information dialog, a question, the settings...). }
procedure TViewerForm.PointerTimerTick(Sender: TObject);
var
  vPt: TPoint;
begin
  GetCursorPos(vPt);
  if (vPt.X <> FPointerPos.X) or (vPt.Y <> FPointerPos.Y) then
  begin
    FPointerPos := vPt;
    FPointerMoved := GetTickCount64;
    HidePointer(False);
  end
  else if FBusy or FInfoShown then
  begin
    FPointerMoved := GetTickCount64;   // it is hidden 1 second after the dialog is closed
    HidePointer(False);
  end
  else if GetTickCount64 - FPointerMoved >= 1000 then
    HidePointer(True);
end;

destructor TViewerForm.Destroy;
begin
  HidePointer(False);
  GViewer := nil;
  OnCatalogCacheReset := nil;
  FreeAndNil(FOverlay);
  Application.OnMessage := nil;
  // stop the background threads before the unit finalization frees their shared data
  StopScan;
  FreeAndNil(FBlankForms);
  FreeAndNil(FHistory);
  inherited;
end;

{ The standalone viewer must have its own button in the taskbar. The window handle is created while the
  form is being built, before it is the main form of the application, so VCL makes the window an owned
  one without a button: it is made a normal top-level window here. (The screensaver has no button.) }
procedure TViewerForm.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  if FMode = vmStandalone then
  begin
    Params.WndParent := 0;
    Params.ExStyle := Params.ExStyle or WS_EX_APPWINDOW;
  end;
end;

procedure TViewerForm.DoShow;
begin
  inherited;
  ShowAccelerators(Self);   // the underlined letters of the buttons of the information dialog
  GetCursorPos(FStartPt);
  if FMode = vmScreenSaver then
    CreateBlankForms
  else if Settings.FullScreen then
    SetFullScreen(True);
  if not FTimer.Enabled then
  begin
    ShowMessage(L('Загрузка списка файлов...', 'Loading the file list...'));
    FTimer.Interval := 300;
    FTimer.Enabled := True;
    FHasCurrent := False;
  end;
end;

procedure TViewerForm.CreateBlankForms;
var
  i: Integer;
  vForm: TForm;
begin
  for i := 0 to Screen.MonitorCount - 1 do
  begin
    if Screen.Monitors[i] = Screen.PrimaryMonitor then
      Continue;
    vForm := TForm.CreateNew(Self);
    vForm.BorderStyle := bsNone;
    vForm.FormStyle := fsStayOnTop;
    vForm.Color := clBlack;
    vForm.Position := poDesigned;
    vForm.BoundsRect := Screen.Monitors[i].BoundsRect;
    vForm.Cursor := crNone;
    vForm.Show;
    FBlankForms.Add(vForm);
  end;
end;

procedure TViewerForm.StartScan;
begin
  FCatalog := TMediaCatalog.Create;
  FScan := TScanThread.Create(FCatalog);
  FQuick := TQuickSampler.Create(FCatalog);
  FIndexer := TMetaIndexer.Create(FCatalog);
  StartLocationDetection;
end;

{ The cache had no version or another one: it was deleted and is built again. The message box is centered
  over the viewer window (the whole screen). }
procedure TViewerForm.CacheResetNotice;
begin
  // not at once: the scan thread reports it while the window may still be under construction
  FNoticeTimer.Enabled := True;
end;

procedure TViewerForm.NoticeTimerTick(Sender: TObject);
begin
  if not Showing or FBusy then
    Exit;   // try again later
  FNoticeTimer.Enabled := False;
  FBusy := True;
  try
    Application.MessageBox(PChar(L('Формат кэша каталога изменился (нет номера версии или другая версия).' + #13#10 +
      'Кэш очищен и будет создан заново: папки сканируются снова, это может занять время.',
      'The format of the catalog cache has changed (no version number or another version).' + #13#10 +
      'The cache was cleared and is being rebuilt: the folders are scanned again, this may take a while.')),
      PChar(L('Кэш', 'Cache')), MB_OK or MB_ICONINFORMATION);
  finally
    FBusy := False;
  end;
end;

procedure TViewerForm.StopScan;
begin
  // ask all threads to stop first, then wait for them
  if FIndexer <> nil then
    FIndexer.Terminate;
  if FQuick <> nil then
    FQuick.Terminate;
  if FScan <> nil then
    FScan.Terminate;
  if FIndexer <> nil then
  begin
    FIndexer.Terminate;
    FIndexer.WaitFor;
    FreeAndNil(FIndexer);
  end;
  if FQuick <> nil then
  begin
    FQuick.Terminate;
    FQuick.WaitFor;
    FreeAndNil(FQuick);
  end;
  if FScan <> nil then
  begin
    FScan.Terminate;
    FScan.WaitFor;
    FreeAndNil(FScan);
  end;
  FreeAndNil(FCatalog);
end;

{ ---- input ---- }

procedure TViewerForm.AppMessage(var Msg: TMsg; var Handled: Boolean);
var
  vPt: TPoint;
  vOnViewer: Boolean;
begin
  if FBusy then
    Exit;
  if FMode = vmStandalone then
    if (Msg.hwnd <> Handle) and not IsChild(Handle, Msg.hwnd) and
      not (FInfoShown and ((Msg.hwnd = FInfoForm.Handle) or IsChild(FInfoForm.Handle, Msg.hwnd))) then
      Exit;

  case Msg.message of
    WM_KEYDOWN:
      begin
        // Ctrl+A / Ctrl+C work on the info text (without a selection Ctrl+C copies everything)
        if FInfoShown and (GetKeyState(VK_CONTROL) < 0) then
        begin
          if Msg.wParam = Ord('A') then
          begin
            FInfoText.SelectAll;
            Handled := True;
            Exit;
          end;
          if (Msg.wParam = Ord('C')) or (Msg.wParam = VK_INSERT) then
          begin
            if FInfoText.SelLength > 0 then
              FInfoText.CopyToClipboard
            else
              Clipboard.AsText := FInfoText.Text;
            Handled := True;
            Exit;
          end;
        end;
        Handled := HandleKey(Word(Msg.wParam), (Msg.lParam and $40000000) <> 0);
      end;
    WM_LBUTTONDOWN, WM_RBUTTONDOWN, WM_MBUTTONDOWN:
      if FMode = vmScreenSaver then
      begin
        if not FInfoShown then
          Close;
      end
      else if (Msg.message = WM_LBUTTONDOWN) and not FInfoShown then
      begin
        // a double click = two presses close in time and place (the window class of the video may not send WM_LBUTTONDBLCLK)
        vOnViewer := (Msg.hwnd = Handle) or IsChild(Handle, Msg.hwnd);
        if vOnViewer then
        begin
          if (FLastDownTick <> 0) and (GetTickCount64 - FLastDownTick <= GetDoubleClickTime) and
            (Abs(Msg.pt.X - FLastDownPos.X) <= GetSystemMetrics(SM_CXDOUBLECLK)) and
            (Abs(Msg.pt.Y - FLastDownPos.Y) <= GetSystemMetrics(SM_CYDOUBLECLK)) then
          begin
            FLastDownTick := 0;
            DoubleClickToggle;
          end
          else
          begin
            FLastDownTick := GetTickCount64;
            FLastDownPos := Msg.pt;
          end;
        end;
      end;
    WM_LBUTTONDBLCLK:
      if (FMode = vmStandalone) and not FInfoShown and ((Msg.hwnd = Handle) or IsChild(Handle, Msg.hwnd)) then
      begin
        FLastDownTick := 0;
        DoubleClickToggle;
      end;
    WM_RBUTTONUP:
      if (FMode = vmStandalone) and not FInfoShown and ((Msg.hwnd = Handle) or IsChild(Handle, Msg.hwnd)) then
      begin
        RequestContextMenu;
        Handled := True;
      end;
    WM_MOUSEMOVE:
      if (FMode = vmScreenSaver) and not FInfoShown then
      begin
        GetCursorPos(vPt);
        if (Abs(vPt.X - FStartPt.X) > 8) or (Abs(vPt.Y - FStartPt.Y) > 8) then
          Close;
      end;
  end;
end;

function TViewerForm.HandleKey(AKey: Word; ARepeat: Boolean): Boolean;
begin
  Result := True;
  // the information dialog: S = Share, D = Delete, C = Close (also Alt+S / Alt+D / Alt+C: the underlined letters of the
  // captions, "&Share"); Ctrl+C copies the text and is handled before, other combinations with Ctrl / Alt are not shortcuts
  if FInfoShown and (GetKeyState(VK_CONTROL) >= 0) and (GetKeyState(VK_MENU) >= 0) and
    ((AKey = Ord('S')) or (AKey = Ord('D')) or (AKey = Ord('C'))) then
  begin
    if not ARepeat then
      case AKey of
        Ord('S'): ShareButtonClick(FShareBtn);
        Ord('D'): if FDeleteBtn.Enabled then DeleteButtonClick(FDeleteBtn);
        Ord('C'): CloseButtonClick(FCloseBtn);
      end;
    Exit;
  end;
  case AKey of
    VK_ESCAPE:
      if FInfoShown then
        HideInfo   // Esc closes the information dialog only
      else if FMode = vmStandalone then
      begin
        if not ARepeat then
          ConfirmExit;   // the viewer asks before it closes
      end
      else
        Close;
    VK_F11:
      if FMode = vmStandalone then
      begin
        if not ARepeat then
          ToggleFullScreen;   // remembered
      end
      else
        Close;   // the screensaver ends on any key
    VK_SPACE:
      if not ARepeat then
        TogglePause;
    Ord('I'):
      if not ARepeat then
        ToggleInfo;
    Ord('S'):
      if not ARepeat then
        ToggleSound;   // the sound of the videos on / off, remembered; in the screensaver mode too (it does not end it)
    Ord('C'):
      if (FMode = vmStandalone) and not ARepeat then
        OpenSettings
      else
        Result := FMode = vmStandalone;
    VK_LEFT:
      begin
        FUserNav := True;
        FGoingBack := True;
        GoPrev;
      end;
    VK_RIGHT:
      begin
        FUserNav := True;
        GoNext;
      end;
    VK_SHIFT, VK_CONTROL, VK_MENU:
      Result := False;
  else
    if FMode = vmScreenSaver then
      Close
    else
      Result := False;
  end;
end;

{ ---- navigation ---- }

{ A video that was skipped (too large, cannot be played, did not start in time) is counted as shown. Otherwise its
  counter stays 0 and the even random order (level 0) picks it again and again: when all photos were shown
  once, only such videos are left at level 0 and the screen stays black. }
procedure TViewerForm.MarkVideoSkipped(AUnplayable: Boolean);
begin
  FVideoStarting := False;
  Inc(FVideoFailRun);
  if AUnplayable and FHasCurrent and (FCurrentItem.Kind = mkVideo) then
    ReportUnplayable(FCurrentItem.Location);   // unplayable.txt (a video that is only too large is not listed)
  if FHasCurrent and (FCurrentItem.Kind = mkVideo) and not FCurrentMarked then
  begin
    MarkShown(FCurrentItem.Location);
    FCurrentMarked := True;
  end;
end;

procedure TViewerForm.TimerTick(Sender: TObject);
begin
  FUserNav := False;
  if FVideoStarting then
    MarkVideoSkipped(True);   // the start watchdog fired: the video never played
  FTimer.Enabled := False;
  GoNext;
end;

procedure TViewerForm.ArmTimer;
begin
  FTimer.Enabled := False;
  if FPaused or FInfoShown then
    Exit;
  FTimer.Interval := Cardinal(Max(1, Settings.SlideSeconds) * 1000);
  FTimer.Enabled := True;
end;

{ The file on the screen goes to the register of the shown files when it was shown completely (the photo is
  not fading in any more, the video is visible) and the slideshow switches to another file. }
procedure TViewerForm.MarkCurrentShown;
begin
  if FHasCurrent and FCurrentShown and not FCurrentMarked and (FPendingVideo = '') and not FView.Fading then
  begin
    MarkShown(FCurrentItem.Location);
    FCurrentMarked := True;
  end;
end;

{ The files shown in the previous runs (history.cache) are put in front of the history, so the key "back"
  goes over them: as soon as the catalog is loaded (the files are found in it by their paths). }
procedure TViewerForm.RestoreHistory;
var
  vLocs: TArray<string>;
  vLoc: string;
  vItem: TMediaItem;
  vRestored: TList<TMediaItem>;
  vWas: Integer;
begin
  if FHistoryRestored then
    Exit;
  if Settings.HistorySize <= 0 then
  begin
    FHistoryRestored := True;
    Exit;
  end;
  if not FCatalog.Ready then
    Exit;   // later
  FHistoryRestored := True;
  vLocs := LoadHistoryLocations(Settings.HistorySize);
  vRestored := TList<TMediaItem>.Create;
  try
    for vLoc in vLocs do
      if FCatalog.TryGetItem(vLoc, vItem) and ItemAllowed(vItem) then
        vRestored.Add(vItem);
    if vRestored.Count = 0 then
      Exit;
    vWas := Integer(FHistory.Count);
    FHistory.InsertRange(0, vRestored);
    if vWas = 0 then
      FHistPos := Integer(vRestored.Count)   // nothing is shown yet: "back" starts at the last restored file
    else
      Inc(FHistPos, vRestored.Count);
  finally
    vRestored.Free;
  end;
end;

{ Full screen of the standalone viewer: the caption and the frame are removed and the window gets the whole monitor
  (it covers the taskbar); the window is not recreated, so the video player keeps playing. }
procedure TViewerForm.SetFullScreen(AOn: Boolean);
var
  vStyle: NativeInt;
  vMon: TMonitor;
begin
  if (FMode <> vmStandalone) or (AOn = FFullScreen) or not HandleAllocated then
    Exit;
  vStyle := GetWindowLongPtr(Handle, GWL_STYLE);
  if AOn then
  begin
    FSavedPlacement.length := SizeOf(FSavedPlacement);
    GetWindowPlacement(Handle, FSavedPlacement);
    if IsZoomed(Handle) then
      ShowWindow(Handle, SW_SHOWNORMAL);
    vMon := Monitor;
    SetWindowLongPtr(Handle, GWL_STYLE, vStyle and not (WS_CAPTION or WS_THICKFRAME));
    SetWindowPos(Handle, HWND_TOP, vMon.Left, vMon.Top, vMon.Width, vMon.Height,
      SWP_FRAMECHANGED or SWP_NOOWNERZORDER);
  end
  else
  begin
    SetWindowLongPtr(Handle, GWL_STYLE, vStyle or WS_CAPTION or WS_THICKFRAME);
    if FSavedPlacement.length = SizeOf(FSavedPlacement) then
      SetWindowPlacement(Handle, FSavedPlacement);
    SetWindowPos(Handle, 0, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOOWNERZORDER or SWP_FRAMECHANGED);
  end;
  FFullScreen := AOn;
end;

{ Esc in the standalone viewer: a question with three buttons: Quit (the default, Enter), Continue, Pause. }
procedure TViewerForm.ConfirmExit;
var
  vChoice: TExitChoice;
begin
  // the slideshow stands still while the question is open: the files do not change and the video does not play
  FPaused := True;   // also keeps the end of a video from starting the next file
  FTimer.Enabled := False;
  if FHasCurrent and (FCurrentItem.Kind = mkVideo) then
    FPlayer.controls.pause;
  FBusy := True;   // the keys belong to the question
  try
    vChoice := AskExitChoice(L('Закрыть приложение?', 'Close the application?'), Caption);
  finally
    FBusy := False;
  end;
  if vChoice = ecQuit then
  begin
    Close;
    Exit;
  end;
  if vChoice = ecPause then
  begin
    // the slideshow stays on hold (as after Space): the "Paused" badge is shown, Space goes on
    FPaused := True;
    FTimer.Enabled := False;
    SetPauseBar(True);
    Exit;
  end;
  FPaused := False;   // "Continue": the slideshow goes on, also when it was paused by Space before the question
  SetPauseBar(False);
  if FHasCurrent and (FCurrentItem.Kind = mkVideo) then
  begin
    FPlayer.controls.play;
    FTimer.Interval := 6 * 60 * 60 * 1000;   // the safety net of a video, as in StartVideo
    FTimer.Enabled := True;
  end
  else
    ArmTimer;
end;

procedure TViewerForm.GoNext;
var
  vItem: TMediaItem;
  vTry: Integer;
begin
  RestoreHistory;
  FAppendHistory := False;
  MarkCurrentShown;
  HideInfo(False);   // ShowCurrent starts the timer / the player of the new file
  FPaused := False;
  SetPauseBar(False);
  FStatus.Visible := False;
  if FHistPos < FHistory.Count - 1 then
  begin
    Inc(FHistPos);
    ShowCurrent;
    Exit;
  end;
  if not PickMedia(FCatalog, vItem) then
  begin
    if FCatalog.Scanning then
      ShowMessage(L('Загрузка списка файлов...', 'Loading the file list...'))
    else if not HasEnabledCollection then
      ShowMessage(L('Медиаколлекции не определены', 'No media collections are defined'))
    else
      ShowMessage(L('Нет доступных медиафайлов', 'No media files available'));
    FTimer.Interval := Cardinal(IfThen(FCatalog.Scanning, 200, 1500));
    FTimer.Enabled := True;
    Exit;
  end;
  // several videos in a row did not play: show photos (a video is still tried now and then)
  if (FVideoFailRun >= 3) and (Random(10) <> 0) then
  begin
    for vTry := 1 to 30 do
    begin
      if (vItem.Kind <> mkVideo) or not PickMedia(FCatalog, vItem) then
        Break;
    end;
    if vItem.Kind = mkVideo then
    begin
      // only unplayed videos are left at the current level of the even random order: let the photos in
      SetShownLevel(ShownLevel + 1);
      for vTry := 1 to 30 do
        if (vItem.Kind <> mkVideo) or not PickMedia(FCatalog, vItem) then
          Break;
    end;
  end;
  FHistory.Add(vItem);
  FAppendHistory := Settings.HistorySize > 0;   // written to history.cache when it is really shown
  if FHistory.Count > Settings.HistorySize + 1 then
    FHistory.DeleteRange(0, FHistory.Count - (Settings.HistorySize + 1));
  FHistPos := Integer(FHistory.Count) - 1;
  ShowCurrent;
end;

procedure TViewerForm.GoPrev;
begin
  RestoreHistory;
  FAppendHistory := False;
  if FHistPos <= 0 then
    Exit;
  MarkCurrentShown;
  HideInfo(False);   // ShowCurrent starts the timer / the player of the new file
  FPaused := False;
  SetPauseBar(False);
  FStatus.Visible := False;
  Dec(FHistPos);
  ShowCurrent;
end;

procedure TViewerForm.ShowMessage(const AText: string);
begin
  if FOverlay <> nil then
    FOverlay.HideOverlay;
  FPlayer.controls.stop;
  FVideoHost.Visible := False;
  FPendingVideo := '';
  FView.Clear;
  FSoundBar.Visible := False;
  FStatus.Caption := AText;
  CenterStatus;
  FStatus.Visible := True;
  FStatus.BringToFront;
end;

procedure TViewerForm.CenterStatus;
begin
  FStatus.Left := (ClientWidth - FStatus.Width) div 2;
  FStatus.Top := (ClientHeight - FStatus.Height) div 2;
end;

procedure TViewerForm.SetPauseBar(AVisible: Boolean);
begin
  if AVisible then
  begin
    FPauseBar.Caption := L('Пауза', 'Paused');
    FPauseBar.Width := 220;
    FPauseBar.Left := (ClientWidth - FPauseBar.Width) div 2;
    FPauseBar.Top := ClientHeight - FPauseBar.Height - 40;
    FPauseBar.Visible := True;
    FPauseBar.BringToFront;
  end
  else
    FPauseBar.Visible := False;
  if FSoundBar <> nil then
    UpdateSoundBar;   // it stands above the pause badge
end;

{ The badge at the bottom: "Sound is off" while a video is visible and the sound is off, or the short notice after
  the key S. It is not shown with the information dialog; above the pause badge when that is shown. }
procedure TViewerForm.UpdateSoundBar;
var
  vText: string;
begin
  vText := FSoundNotice;
  if (vText = '') and FHasCurrent and (FCurrentItem.Kind = mkVideo) and FCurrentShown and Settings.SilentVideo then
    vText := L('Звук выключен', 'Sound is off');
  if FInfoShown or (vText = '') then
  begin
    FSoundBar.Visible := False;
    Exit;
  end;
  FSoundBar.Caption := vText;
  Canvas.Font.Assign(FSoundBar.Font);
  FSoundBar.Width := Canvas.TextWidth(vText) + 60;
  FSoundBar.Left := (ClientWidth - FSoundBar.Width) div 2;
  FSoundBar.Top := ClientHeight - FSoundBar.Height - 40;
  if FPauseBar.Visible then
    FSoundBar.Top := FPauseBar.Top - FSoundBar.Height - 8;
  FSoundBar.Visible := True;
  FSoundBar.BringToFront;
end;

{ The key S: the videos play with or without sound (the setting "Play videos silently"), remembered. }
procedure TViewerForm.ToggleSound;
begin
  Settings.SilentVideo := not Settings.SilentVideo;
  Settings.Save;
  if FHasCurrent and (FCurrentItem.Kind = mkVideo) and not FWaitingOpen then
    FPlayer.settings.mute := Settings.SilentVideo;
  FSoundTimer.Enabled := False;
  if FHasCurrent and (FCurrentItem.Kind = mkVideo) and FCurrentShown then
    FSoundNotice := ''   // a video is playing: the badge "Sound is off" is there while it is muted and gone when it is on
  else
  begin
    // no video on the screen: a short notice, so that the key is seen to work
    FSoundNotice := IfThen(Settings.SilentVideo,
      L('Звук при показе видео выключен', 'Sound for playing videos is turned off'),
      L('Звук при показе видео включён', 'Sound for playing videos is turned on'));
    FSoundTimer.Enabled := True;
  end;
  UpdateSoundBar;
end;

procedure TViewerForm.SoundTimerTick(Sender: TObject);
begin
  FSoundTimer.Enabled := False;
  FSoundNotice := '';
  UpdateSoundBar;
end;

function TViewerForm.HasEnabledCollection: Boolean;
var
  vColl: TMediaCollection;
begin
  Result := False;
  for vColl in Settings.Collections do
    if vColl.Enabled then
      Exit(True);
end;

procedure TViewerForm.ShowCurrent;
var
  vItem: TMediaItem;
  vPath: string;
begin
  FPendingVideo := '';
  FWaitingOpen := False;
  FVideoStarting := False;
  vItem := FHistory[FHistPos];
  FTimer.Enabled := False;
  FPlayer.controls.stop;
  Screen.Cursor := TCursor(IfThen(FMode = vmScreenSaver, crNone, crHourGlass));
  try
    vPath := EnsureLocalFile(vItem);
  finally
    if FMode = vmStandalone then
      Screen.Cursor := crDefault;
  end;
  if (vPath = '') or not FileExists(vPath) then
  begin
    MarkShown(vItem.Location);   // counted, so that the even random order does not pick it again and again
    Inc(FFailures);
    FHistory.Delete(FHistPos);
    Dec(FHistPos);
    FTimer.Interval := Cardinal(IfThen(FFailures > MaxFailures, 3000, 10));
    FTimer.Enabled := True;
    Exit;
  end;
  try
    if vItem.Kind = mkPhoto then
      ShowPhoto(vPath, vItem)
    else
    begin
      CommitCurrent(vItem, vPath);
      ShowVideo(vPath);
    end;
    FFailures := 0;
  except
    MarkShown(vItem.Location);   // a file that cannot be shown is counted too
    ReportUnplayable(vItem.Location);
    Inc(FFailures);
    FHistory.Delete(FHistPos);
    Dec(FHistPos);
    FTimer.Interval := Cardinal(IfThen(FFailures > MaxFailures, 3000, 10));
    FTimer.Enabled := True;
  end;
end;

{ FCurrentItem / FCurrentPath always describe what is on the screen (the information dialog, the share
  and delete actions and the overlay use them): they are set only when the file is really being shown. }
procedure TViewerForm.CommitCurrent(const AItem: TMediaItem; const APath: string);
begin
  FPrevItem := FCurrentItem;
  FPrevPath := FCurrentPath;
  FCurrentItem := AItem;
  FCurrentPath := APath;
  FHasCurrent := True;
  FCurrentMarked := False;
  if FAppendHistory then
  begin
    AppendHistoryLocation(AItem.Location);   // a new file in the history (not one that "back" returned to)
    FAppendHistory := False;
  end;
  FCurrentShown := AItem.Kind = mkPhoto;   // a video counts when it becomes visible (StartVideo / CheckVideoSize)
  UpdateSoundBar;
end;

{ The running transition was cancelled: the old photo is on the screen again. It is the current file, and the
  history position goes back to it, so the cancelled one is shown again when the slideshow goes on. }
procedure TViewerForm.BackToPrevious;
var
  d: Integer;

  function Found(AIdx: Integer): Boolean;
  begin
    Result := (AIdx >= 0) and (AIdx < Integer(FHistory.Count)) and
      SameText(FHistory[AIdx].Location, FCurrentItem.Location);
    if Result then
      FHistPos := AIdx;
  end;

begin
  FCurrentItem := FPrevItem;
  FCurrentPath := FPrevPath;
  FCurrentShown := True;
  FCurrentMarked := True;   // it was counted when the slideshow left it
  for d := 0 to Integer(FHistory.Count) do
    if Found(FHistPos - d) or Found(FHistPos + d) then
      Exit;
end;

procedure TViewerForm.ShowPhoto(const APath: string; const AItem: TMediaItem);
var
  vOrient, vMs: Integer;
  vPic: TPicture;
  vEffect: TTransitionEffect;
  vDir: TSlideDirection;
begin
  vOrient := 0;
  if MatchText(LowerCase(ExtractFileExt(APath)), ['.jpg', '.jpeg', '.jfif']) then
    vOrient := ReadExif(APath).Orientation;
  FSkips := 0;
  vMs := TransitionLength;
  vEffect := Settings.Transition;
  if vEffect = teRandom then
    vEffect := TTransitionEffect(Ord(teFade) + Random(4));   // cross-fade, black, slide or wipe
  if FGoingBack then
    vDir := sdBackward
  else
    vDir := sdForward;
  FGoingBack := False;
  vPic := TPicture.Create;
  try
    LoadOrientedPicture(vPic, APath, vOrient);
    FVideoHost.Visible := False;
    FView.Visible := True;
    CommitCurrent(AItem, APath);
    FView.ShowPicture(vPic, vEffect, vMs, vDir);
  finally
    vPic.Free;
  end;
  ArmTimer;
  UpdateOverlay;
end;

{ A transition is never longer than half of the slide; the arrow keys use a short one. }
function TViewerForm.TransitionLength: Integer;
begin
  Result := Min(Settings.TransitionMs, Settings.SlideSeconds * 500);
  if FUserNav then
    Result := Min(Result, 250);
end;

{ A photo fades to black before the video starts (the video window cannot be blended). }
procedure TViewerForm.ShowVideo(const APath: string);
begin
  UpdateOverlay;   // the file name is shown at once, also when the video turns out not to be playable
  if (Settings.Transition <> teNone) and FView.Visible and FView.HasPicture and not FVideoHost.Visible then
  begin
    FPendingVideo := APath;
    FView.FadeOut(TransitionLength div 2);
  end
  else
    StartVideo(APath);
end;

procedure TViewerForm.VideoFadedOut(Sender: TObject);
var
  vPath: string;
begin
  if FPendingVideo = '' then
    Exit;   // the slide was changed meanwhile
  vPath := FPendingVideo;
  FPendingVideo := '';
  StartVideo(vPath);
end;

procedure TViewerForm.StartVideo(const APath: string);
begin
  FView.Clear;
  FVideoHost.Visible := True;
  // With the size check the video starts hidden and muted; its size is known only when it plays
  // (see CheckVideoSize): a too large video is stopped and skipped, the others become visible.
  FWaitingOpen := Settings.SkipLargeVideos;
  FCurrentShown := not FWaitingOpen;
  UpdateSoundBar;
  FPlayer.Visible := not FWaitingOpen;
  FPlayer.settings.mute := FWaitingOpen or Settings.SilentVideo;
  FPlayer.settings.autoStart := True;
  FPlayer.URL := APath;
  FPlayer.controls.play;
  // Watchdog: the screen is black until the video plays. A file WMP cannot play (missing codec) may raise
  // neither an error nor "ended", so if "playing" is not reported in time the next file is chosen.
  // Once it plays (PlayerStateChange) the timer becomes the 6 hour safety net; the next file is chosen when playback ends.
  FVideoStarting := True;
  FTimer.Enabled := False;
  FTimer.Interval := VideoStartTimeoutMs;
  FTimer.Enabled := not (FPaused or FInfoShown);
end;

{ Scales the video to the window keeping the aspect ratio (WMP shows it in its native size otherwise). }
procedure TViewerForm.FitVideo;
var
  vW, vH, vDispW, vDispH: Integer;
  vScale: Double;
begin
  if (FPlayer = nil) or (FVideoHost = nil) or not FVideoHost.Visible then
    Exit;
  if FPlayer.currentMedia = nil then
    Exit;
  vW := FPlayer.currentMedia.imageSourceWidth;
  vH := FPlayer.currentMedia.imageSourceHeight;
  if (vW <= 0) or (vH <= 0) then
    Exit;
  vScale := Min(FVideoHost.ClientWidth / vW, FVideoHost.ClientHeight / vH);
  vDispW := Max(1, Integer(Round(vW * vScale)));
  vDispH := Max(1, Integer(Round(vH * vScale)));
  FPlayer.Align := alNone;
  FPlayer.stretchToFit := True;
  FPlayer.SetBounds((FVideoHost.ClientWidth - vDispW) div 2, (FVideoHost.ClientHeight - vDispH) div 2,
    vDispW, vDispH);
end;

procedure TViewerForm.Resize;
begin
  inherited;
  FitVideo;
  if FStatus <> nil then
    CenterStatus;
  if (FPauseBar <> nil) and FPauseBar.Visible then
    SetPauseBar(True);
  if FSoundBar <> nil then
    UpdateSoundBar;
  if FOverlay <> nil then
    FOverlay.Refit;
end;

{ The video plays (its size is known now): a video with more pixels than the screen is stopped and
  skipped, the others become visible and get their sound. }
function TViewerForm.CheckVideoSize: Boolean;
var
  vW, vH: Integer;
begin
  Result := True;
  if not FWaitingOpen then
    Exit;
  FWaitingOpen := False;
  if FPlayer.currentMedia <> nil then
  begin
    vW := FPlayer.currentMedia.imageSourceWidth;
    vH := FPlayer.currentMedia.imageSourceHeight;
    if (vW > 0) and (vH > 0) and (Int64(vW) * vH > Int64(Monitor.Width) * Monitor.Height) then
    begin
      Result := False;   // too large: skipped
      MarkVideoSkipped(False);
      FPlayer.controls.stop;
      Inc(FSkips);
      if (FHistPos >= 0) and (FHistPos < FHistory.Count) then
      begin
        FHistory.Delete(FHistPos);
        Dec(FHistPos);
      end;
      FTimer.Enabled := False;
      FTimer.Interval := Cardinal(IfThen(FSkips > MaxFailures, 3000, 20));
      FTimer.Enabled := True;
      Exit;
    end;
  end;
  FSkips := 0;
  FCurrentShown := True;
  UpdateSoundBar;
  FPlayer.settings.mute := Settings.SilentVideo;
  FPlayer.Visible := True;
  FitVideo;
end;

procedure TViewerForm.PlayerStateChange(ASender: TObject; ANewState: Integer);
begin
  // 3 = wmppsPlaying: the size of the video is known
  if ANewState = 3 then
  begin
    if CheckVideoSize then
    begin
      FitVideo;
      UpdateOverlay;   // the duration and the size of the video are known now
      FVideoFailRun := 0;
      if FVideoStarting then
      begin
        FVideoStarting := False;   // it plays: the watchdog is replaced by the safety net timer
        FTimer.Enabled := False;
        FTimer.Interval := 6 * 60 * 60 * 1000;
        FTimer.Enabled := not (FPaused or FInfoShown);
      end;
    end
    else
      FVideoStarting := False;   // too large: CheckVideoSize armed the timer for the next file
  end;
  // 8 = wmppsMediaEnded
  if (ANewState = 8) and not FPaused and not FInfoShown then
  begin
    FTimer.Enabled := False;
    FTimer.Interval := 50;
    FTimer.Enabled := True;
  end;
end;

procedure TViewerForm.PlayerError(Sender: TObject);
begin
  if FVideoStarting or FWaitingOpen then
    MarkVideoSkipped(True);   // it cannot be played
  if FHasCurrent and not FPaused then
  begin
    FTimer.Enabled := False;
    FTimer.Interval := 50;
    FTimer.Enabled := True;
  end;
end;

{ ---- pause / info / share ---- }

procedure TViewerForm.TogglePause;
begin
  if FInfoShown then
  begin
    HideInfo;
    Exit;
  end;
  FPaused := not FPaused;
  if FPaused then
  begin
    FTimer.Enabled := False;
    if FCurrentItem.Kind = mkVideo then
      FPlayer.controls.pause;
    SetPauseBar(True);
  end
  else
  begin
    SetPauseBar(False);
    if FCurrentItem.Kind = mkVideo then
    begin
      FPlayer.controls.play;
      FTimer.Interval := 6 * 60 * 60 * 1000;
      FTimer.Enabled := True;
    end
    else
      ArmTimer;
  end;
end;

procedure TViewerForm.ToggleInfo;
begin
  if FInfoShown then
  begin
    HideInfo;
    Exit;
  end;
  if not FHasCurrent then
    Exit;
  // a video that is not visible yet (fading in from the previous photo / size check) is not "on the screen"
  if (FPendingVideo <> '') or FWaitingOpen then
    Exit;
  // a photo that is still fading in is not on the screen yet: the transition is cancelled, the information
  // is shown for the photo that is fading out (a transition from black is finished instead)
  if FView.CancelTransition then
    BackToPrevious;
  FInfoShown := True;
  if FOverlay <> nil then
    FOverlay.HideOverlay;
  FTimer.Enabled := False;
  if FCurrentItem.Kind = mkVideo then
    FPlayer.controls.pause;
  FStatus.Visible := False;
  SetPauseBar(False);
  ShowInfoPanel(BuildInfo);
end;

{ Double click selects the value of the clicked line (everything after the "Caption:" part). }
procedure TViewerForm.InfoDblClick(Sender: TObject);
var
  vPt: TPoint;
  vIdx, vCum, vLen, vLine, vColon, vVal, i: Integer;
  vText: string;
begin
  vPt := FInfoText.ScreenToClient(Mouse.CursorPos);
  vIdx := LoWord(FInfoText.Perform(EM_CHARFROMPOS, 0, MakeLong(Word(vPt.X), Word(vPt.Y))));
  vCum := 0;
  vLine := -1;
  for i := 0 to FInfoText.Lines.Count - 1 do
  begin
    vLen := Length(FInfoText.Lines[i]);
    if vIdx <= vCum + vLen then
    begin
      vLine := i;
      Break;
    end;
    vCum := vCum + vLen + 2;   // CRLF
  end;
  if vLine < 0 then
    Exit;
  vText := FInfoText.Lines[vLine];
  if Trim(vText) = '' then
    Exit;
  vColon := Pos(':', vText);
  vVal := 1;
  if vColon > 0 then
  begin
    vVal := vColon + 1;
    while (vVal <= Length(vText)) and (vText[vVal] = ' ') do
      Inc(vVal);
  end;
  FInfoText.SelStart := vCum + vVal - 1;
  FInfoText.SelLength := Length(TrimRight(vText)) - (vVal - 1);
end;

{ Shows the information dialog: the texts of its controls, the size from its content (Arrange of MyScreenSaver_InfoDialog), the
  position (in the middle of the viewer the first time, later where the user left it), and the focus on the text. }
procedure TViewerForm.ShowInfoPanel(const AText: string);
begin
  FInfoText.Font.Name := Settings.InfoFontName;   // configurable
  FInfoText.Font.Size := Settings.InfoFontSize;
  // three buttons below the text: Share (the share dialog with the actions), Delete (only for the files
  // of this computer or of the network) and Close at the right edge
  FShareBtn.Caption := L('Поделиться... (&S)', '&Share...');   // &: the underlined letter, Alt+S
  FDeleteBtn.Caption := L('Удалить (&D)', '&Delete');
  FDeleteBtn.Enabled := FCurrentItem.SourceKind in [skLocal, skNetwork];
  FCloseBtn.Caption := L('Закрыть (&C)', '&Close');
  FCacheLabel.Caption := CacheStateText;
  FOpenCacheBtn.Caption := L('Открыть кэш', 'Open Cache');
  FClearShownBtn.Caption := L('Сбросить показанные', 'Clear shown');
  FClearAllBtn.Caption := L('Очистить всё', 'Clear all');
  FInfoForm.Arrange(AText, ClientWidth - 2 * 16 - 80);
  FInfoForm.Caption := L('Информация', 'Information');
  ShowAccelerators(FInfoForm);
  if FInfoPosSet and (Screen.MonitorFromPoint(Point(FInfoPos.X + FInfoForm.Width div 2, FInfoPos.Y + FInfoForm.Height div 2),
    mdNull) <> nil) then
  begin
    FInfoForm.Position := poDesigned;
    FInfoForm.Left := FInfoPos.X;
    FInfoForm.Top := FInfoPos.Y;
  end
  else
    FInfoForm.Position := poOwnerFormCenter;
  FInfoForm.Show;
  if FMode = vmScreenSaver then
    Screen.Cursor := crDefault;   // the mouse is needed to select text
  FInfoText.SelStart := 0;
  FInfoText.SelLength := 0;
  if FInfoText.CanFocus then
    FInfoText.SetFocus;
end;

{ The close button of the caption of the information dialog: the same as the button Close. }
procedure TViewerForm.InfoFormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  HideInfo;
end;

{ Closes the information dialog. AResume = True (a plain close): the slideshow goes on (a photo gets its full time again,
  a video continues). AResume = False: the caller shows another file at once (GoNext, GoPrev, after the delete), so the
  timer / the player are NOT touched here: the new file starts them itself, after it is on the screen. }
procedure TViewerForm.HideInfo(AResume: Boolean);
begin
  if not FInfoShown then
    Exit;
  FInfoShown := False;
  FInfoPos := Point(FInfoForm.Left, FInfoForm.Top);   // remembered for the next time
  FInfoPosSet := True;
  FInfoForm.Hide;
  UpdateSoundBar;
  UpdateOverlay;
  if FMode = vmScreenSaver then
  begin
    Screen.Cursor := crNone;
    GetCursorPos(FStartPt);
  end;
  if CanFocus then
    SetFocus;
  FPaused := False;
  if not AResume then
    Exit;
  if FCurrentItem.Kind = mkVideo then
  begin
    FPlayer.controls.play;
    FTimer.Interval := 6 * 60 * 60 * 1000;
    FTimer.Enabled := True;
  end
  else
    ArmTimer;
end;

{ The text of the selected fields of the current file: for the information dialog (AOverlay = False) or for
  the overlay over the image (AOverlay = True). }
function TViewerForm.BuildFieldText(AOverlay: Boolean): string;
var
  vSl: TStringList;
  vExif: TExifInfo;
  vSize: Int64;
  vMeta: TMediaMeta;
  vPlace: string;
  vExifHeader: Boolean;
  vTags: TArray<Integer>;
  vTexts: TArray<string>;
  vCustom: TArray<TInfoCustomTag>;
  i, vK: Integer;

  function FieldOn(const AId: string): Boolean;
  begin
    if AOverlay then
      Result := OverlayFieldOn(AId)
    else
      Result := InfoFieldOn(AId);
  end;

  function CustomOn(const ATag: TInfoCustomTag): Boolean;
  begin
    if AOverlay then
      Result := ATag.Overlay
    else
      Result := ATag.Enabled;
  end;

  procedure AddLine(const ACaption, AValue: string);
  begin
    if AValue = '' then
      Exit;
    if AOverlay then
    begin
      if Settings.OverlayShowNames then
        vSl.Add(ACaption + ': ' + AValue)
      else
        vSl.Add(AValue);
    end
    else
      vSl.Add(Format('%-18s %s', [ACaption + ':', AValue]));
  end;

  { a built-in field, only if it is switched on in the settings }
  procedure Add(const AId, AValue: string);
  begin
    if FieldOn(AId) then
      AddLine(InfoFieldTitle(AId), AValue);
  end;

  { the same for the EXIF block; in the information dialog its header is printed before the first line }
  procedure AddExif(const AId, AValue: string);
  begin
    if (AValue = '') or not FieldOn(AId) then
      Exit;
    if not AOverlay and not vExifHeader then
    begin
      vSl.Add('');
      vSl.Add('--- EXIF ---');
      vExifHeader := True;
    end;
    AddLine(InfoFieldTitle(AId), AValue);
  end;

begin
  vSl := TStringList.Create;
  try
    vExifHeader := False;
    Add('file', FCurrentItem.DisplayName);
    Add('collection', FCurrentItem.Collection);
    Add('location', FCurrentItem.Location);
    if (FCurrentPath <> '') and FileExists(FCurrentPath) then
    begin
      vSize := TFile.GetSize(FCurrentPath);
      Add('size', Format('%s (%d %s)', [FormatFloat('#,##0.0', vSize / 1048576) + L(' МБ', ' MB'), vSize, L('байт', 'bytes')]));
      Add('created', DateTimeToStr(TFile.GetCreationTime(FCurrentPath)));
      Add('modified', DateTimeToStr(TFile.GetLastWriteTime(FCurrentPath)));
    end;
    if FCurrentItem.Kind = mkPhoto then
    begin
      Add('type', L('Фотография', 'Photo'));
      if FView.PictureWidth > 0 then
        Add('resolution', Format('%d x %d', [FView.PictureWidth, FView.PictureHeight]));
      vExif := ReadExif(FCurrentPath);
      if vExif.Valid then
      begin
        AddExif('make', vExif.Make);
        AddExif('camera', vExif.Model);
        AddExif('lens', vExif.Lens);
        AddExif('tagsxp', vExif.XPKeywords);
        if not SameText(vExif.Keywords, vExif.XPKeywords) then
          AddExif('tagsiptc', vExif.Keywords);
        if vExif.HasDate then
          AddExif('datetaken', DateTimeToStr(vExif.DateTaken));
        AddExif('exposure', vExif.Exposure);
        AddExif('aperture', vExif.FNumber);
        AddExif('iso', vExif.ISO);
        AddExif('focal', vExif.FocalLength);
        if vExif.HasGps then
        begin
          AddExif('gps', Format('%.6f, %.6f', [vExif.Lat, vExif.Lon], TFormatSettings.Invariant));
          if FieldOn('place') then
          begin
            if AOverlay then
            begin
              // the overlay never waits for the internet: the name is taken from the cache, or it is
              // requested in the background and the overlay is updated when it has arrived
              if CachedPlace(FCurrentItem, vExif.Lat, vExif.Lon, vPlace) then
                AddExif('place', vPlace)
              else
                StartPlaceLookup(vExif.Lat, vExif.Lon, FCurrentItem);
            end
            else
            begin
              if not CachedPlace(FCurrentItem, vExif.Lat, vExif.Lon, vPlace) then
              begin
                Screen.Cursor := crHourGlass;
                try
                  vPlace := ReverseGeocode(vExif.Lat, vExif.Lon, LanguageCode(CurrentLanguage));
                finally
                  Screen.Cursor := TCursor(IfThen(FMode = vmScreenSaver, crNone, crDefault));
                end;
              end;
              if vPlace = '' then
                vPlace := L('(не удалось определить — нет интернета?)', '(could not be determined — no internet?)');
              AddExif('place', vPlace);
            end;
          end;
        end;
      end;
      // own EXIF tags chosen in the settings
      vCustom := Settings.CustomTags.ToArray;
      SetLength(vTags, 0);
      for i := 0 to Integer(High(vCustom)) do
        if CustomOn(vCustom[i]) then
        begin
          SetLength(vTags, Length(vTags) + 1);
          vTags[High(vTags)] := vCustom[i].Tag;
        end;
      if Length(vTags) > 0 then
      begin
        vTexts := ReadExifTagTexts(FCurrentPath, vTags);
        i := 0;
        for vK := 0 to Integer(High(vCustom)) do
          if CustomOn(vCustom[vK]) then
          begin
            if vTexts[i] <> '' then
            begin
              if not AOverlay and not vExifHeader then
              begin
                vSl.Add('');
                vSl.Add('--- EXIF ---');
                vExifHeader := True;
              end;
              if vCustom[vK].Caption <> '' then
                AddLine(vCustom[vK].Caption, vTexts[i])
              else
                AddLine(Format('0x%.4X', [vCustom[vK].Tag]), vTexts[i]);
            end;
            Inc(i);
          end;
      end;
    end
    else
    begin
      Add('type', L('Видео', 'Video'));
      if FPlayer.currentMedia <> nil then
      begin
        Add('duration', FPlayer.currentMedia.durationString);
        if FPlayer.currentMedia.imageSourceWidth > 0 then
          Add('resolution', Format('%d x %d', [FPlayer.currentMedia.imageSourceWidth,
            FPlayer.currentMedia.imageSourceHeight]));
      end;
      vMeta := GetMediaMeta(FCurrentItem);
      if vMeta.HasDate then
        Add('datefile', DateTimeToStr(vMeta.Date));
    end;
    Result := vSl.Text;
  finally
    vSl.Free;
  end;
end;

function TViewerForm.BuildInfo: string;
begin
  Result := BuildFieldText(False);
end;

function TViewerForm.OverlayConfigured: Boolean;
var
  vTag: TInfoCustomTag;
begin
  Result := Settings.OverlayFields.Count > 0;
  if not Result then
    for vTag in Settings.CustomTags do
      if vTag.Overlay then
        Exit(True);
end;

{ Shows (or hides) the overlay for the current file. }
procedure TViewerForm.UpdateOverlay;
var
  vText: string;
begin
  if FHasCurrent and not FInfoShown and OverlayConfigured then
    vText := Trim(BuildFieldText(True))
  else
    vText := '';
  if vText = '' then
  begin
    if FOverlay <> nil then
      FOverlay.HideOverlay;
    Exit;
  end;
  if FOverlay = nil then
    FOverlay := TOverlayWindow.CreateOverlay(Self, FMode = vmScreenSaver);
  FOverlay.ShowText(vText);
end;

{ The place name for the overlay is requested in the background; the overlay is updated when it arrives. }
{ The place name from the places cache (places.cache, loaded in memory). No internet access. }
function TViewerForm.CachedPlace(const AItem: TMediaItem; ALat, ALon: Double; out APlace: string): Boolean;
begin
  Result := TryGetCachedGeocode(ALat, ALon, LanguageCode(CurrentLanguage), APlace);
end;

procedure TViewerForm.StartPlaceLookup(ALat, ALon: Double; const AItem: TMediaItem);
var
  vLang: string;
begin
  vLang := LanguageCode(CurrentLanguage);
  TThread.CreateAnonymousThread(
    procedure
    var
      vPlace: string;
    begin
      vPlace := ReverseGeocode(ALat, ALon, vLang);   // fills the cache
      TThread.Queue(nil,
        procedure
        begin
          if (GViewer <> nil) and GViewer.FHasCurrent and (GViewer.FCurrentItem.Location = AItem.Location) then
            GViewer.UpdateOverlay;
        end);
    end).Start;
end;

procedure TViewerForm.WMMove(var Msg: TWMMove);
begin
  inherited;
  if FOverlay <> nil then
    FOverlay.Refit;
end;

{ One line: the catalog cache (files, indexed date/GPS, shown register, file size, scan state). }
function TViewerForm.CacheStateText: string;
var
  vSt: TCacheStatus;
begin
  vSt := GetCacheStatus(FCatalog);
  Result := Format(L('Кэш: файлов %.0n, метаданные %.0n, показано %.0n, %.1f МБ, %s',
    'Cache: %.0n files, metadata %.0n, shown %.0n, %.1f MB, %s'),
    [vSt.Files * 1.0, vSt.WithMeta * 1.0, vSt.Shown * 1.0, vSt.FileBytes / (1024 * 1024),
     IfThen(vSt.Scanning, L('идёт обновление', 'updating'), L('актуален', 'up to date'))]);
end;

{ Opens the folder with the cache files in Explorer. }
procedure TViewerForm.OpenCacheClick(Sender: TObject);
begin
  ShellExecute(0, 'open', PChar(ExtractFilePath(TAppSettings.ConfigPath)), nil, nil, SW_SHOWNORMAL);
end;

{ A new round of the random order: no file counts as shown. }
procedure TViewerForm.ClearShownClick(Sender: TObject);
begin
  ResetShown;
  FCacheLabel.Caption := CacheStateText;
end;

{ Deletes the whole cache (file list, date/GPS, shown register) and scans the folders again. }
procedure TViewerForm.ClearAllClick(Sender: TObject);
begin
  FBusy := True;
  try
    if not AskYesNo(L('Очистить весь кэш (список файлов, дата и GPS, показанные) и просканировать ' +
      'папки заново?', 'Clear the whole cache (file list, date and GPS, shown files) and scan the folders again?'),
      L('Кэш', 'Cache'), False) then
      Exit;
  finally
    FBusy := False;
  end;
  StopScan;
  ClearCacheData;
  StartScan;
  FCacheLabel.Caption := CacheStateText;
end;

{ The only button of the information dialog: the share dialog with the actions that are possible for the file. }
procedure TViewerForm.ShareButtonClick(Sender: TObject);
var
  vActions, vDisabled: TShareActions;
  vAction: TShareAction;
  vChosen: Boolean;
begin
  vActions := [];
  vDisabled := [];
  if (FCurrentPath <> '') and FileExists(FCurrentPath) then
    vActions := vActions + [saEmail, saTelegram, saWhatsApp, saFacebook];
  vActions := vActions + [saCopyImage, saCopyPath, saCopyName];
  if not ((FCurrentItem.Kind = mkPhoto) and FView.HasPicture) then
    Include(vDisabled, saCopyImage);   // "Copy image" is shown, but only a photo can be copied (not a video)
  FBusy := True;
  try
    if FInfoShown then
      vChosen := ShowShareDialog(FInfoForm, FCurrentItem.DisplayName, vActions, vDisabled, vAction)
    else
      vChosen := ShowShareDialog(Self, FCurrentItem.DisplayName, vActions, vDisabled, vAction);
  finally
    FBusy := False;
  end;
  if vChosen then
    PerformShareAction(vAction);
  // the keyboard stays on the text, so Space / I / arrows work as before
  if FInfoShown and FInfoText.CanFocus then
    FInfoText.SetFocus;
end;

procedure TViewerForm.DeleteButtonClick(Sender: TObject);
begin
  DeleteCurrentFile;
  if FInfoShown and FInfoText.CanFocus then   // cancelled: the keyboard stays on the text
    FInfoText.SetFocus;
end;

procedure TViewerForm.CloseButtonClick(Sender: TObject);
begin
  HideInfo;   // the same as the I key: the slideshow goes on
end;

procedure TViewerForm.PerformShareAction(AAction: TShareAction);
begin
  case AAction of
    saEmail, saTelegram, saWhatsApp, saFacebook:
      begin
        FBusy := True;
        try
          try
            ShareFile(TShareTarget(Ord(AAction)), FCurrentPath);
          except
            on E: Exception do
              Application.MessageBox(PChar(E.Message), PChar(L('Поделиться', 'Share')), MB_OK or MB_ICONWARNING);
          end;
        finally
          FBusy := False;
        end;
      end;
    saCopyImage:
      if not FView.CopyPictureToClipboard then
        MessageBeep(MB_ICONASTERISK);
    saCopyPath:
      Clipboard.AsText := FCurrentItem.Location;
    saCopyName:
      Clipboard.AsText := FCurrentItem.DisplayName;
  end;
end;

{ Deletes the shown file (to the Recycle Bin; a file on a network share is deleted for good) and goes on. }
procedure TViewerForm.DeleteCurrentFile;
var
  vItem: TMediaItem;
  vMsg, vBuf: string;
  vOp: TSHFileOpStruct;
  i: Integer;
begin
  if not FHasCurrent or not (FCurrentItem.SourceKind in [skLocal, skNetwork]) then
    Exit;
  vItem := FCurrentItem;
  if vItem.SourceKind = skNetwork then
    vMsg := L('Файл будет удалён без возможности восстановления.', 'The file will be deleted permanently.')
  else
    vMsg := L('Файл будет перемещён в корзину.', 'The file will be moved to the Recycle Bin.');
  FBusy := True;
  try
    if not AskYesNo(L('Удалить файл?', 'Delete the file?') + #13#10#13#10 + vItem.Location +
      #13#10#13#10 + vMsg, L('Удаление', 'Delete'), False) then
      Exit;
  finally
    FBusy := False;
  end;
  if vItem.Kind = mkVideo then
  begin
    FPlayer.controls.stop;   // release the file
    FPlayer.URL := '';
  end;
  vBuf := vItem.Location + #0;   // the list of the files ends with a double zero
  FillChar(vOp, SizeOf(vOp), 0);
  vOp.Wnd := Handle;
  vOp.wFunc := FO_DELETE;
  vOp.pFrom := PChar(vBuf);
  vOp.fFlags := FOF_ALLOWUNDO or FOF_NOCONFIRMATION or FOF_SILENT or FOF_NOERRORUI;
  if (SHFileOperation(vOp) <> 0) or vOp.fAnyOperationsAborted or FileExists(vItem.Location) then
  begin
    FBusy := True;
    try
      Application.MessageBox(PChar(L('Не удалось удалить файл.', 'The file could not be deleted.')),
        PChar(L('Удаление', 'Delete')), MB_OK or MB_ICONWARNING);
    finally
      FBusy := False;
    end;
    Exit;
  end;
  // forget the file: the catalog and the history (it can be there several times)
  FCatalog.Remove(vItem.Location);
  for i := Integer(FHistory.Count) - 1 downto 0 do
    if SameText(FHistory[i].Location, vItem.Location) then
    begin
      FHistory.Delete(i);
      if i <= FHistPos then
        Dec(FHistPos);
    end;
  HideInfo(False);   // not for the deleted file: GoNext starts the timer / the player of the next one
  GoNext;
end;

{ F11 and the double click: the standalone window goes to / comes back from the full screen; the choice is remembered. }
procedure TViewerForm.ToggleFullScreen;
begin
  if FMode <> vmStandalone then
    Exit;
  SetFullScreen(not FFullScreen);
  Settings.FullScreen := FFullScreen;
  Settings.Save;
end;

{ The message filter and the events of the video player can both report the same double click: the second is ignored. }
procedure TViewerForm.DoubleClickToggle;
begin
  if (FMode <> vmStandalone) or FBusy or FInfoShown then
    Exit;
  if GetTickCount64 - FLastToggleTick < 500 then
    Exit;
  FLastToggleTick := GetTickCount64;
  ToggleFullScreen;
end;

procedure TViewerForm.PlayerDoubleClick(ASender: TObject; nButton, nShiftState: Smallint; fX, fY: Integer);
begin
  if nButton = 1 then
    DoubleClickToggle;
end;

procedure TViewerForm.PlayerMouseUp(ASender: TObject; nButton, nShiftState: Smallint; fX, fY: Integer);
begin
  if nButton = 2 then
    RequestContextMenu;
end;

{ The right click (the standalone viewer): the menu is opened from a posted message, not from the message filter. }
procedure TViewerForm.RequestContextMenu;
begin
  if (FMode <> vmStandalone) or FBusy or FInfoShown then
    Exit;
  if GetTickCount64 - FLastMenuTick < 300 then
    Exit;   // reported twice (message filter + player)
  FLastMenuTick := GetTickCount64;
  PostMessage(Handle, WM_SHOWVIEWERMENU, 0, 0);
end;

procedure TViewerForm.WMShowViewerMenu(var Msg: TMessage);
begin
  ShowContextMenu;
end;

function TViewerForm.AddMenuItem(const ACaption: string; ACommand: Integer; AEnabled, AChecked: Boolean): TMenuItem;
begin
  Result := TMenuItem.Create(FPopup);
  Result.Caption := ACaption;
  Result.Tag := ACommand;
  Result.Enabled := AEnabled;
  Result.Checked := AChecked;
  if ACaption <> '-' then
    Result.OnClick := ContextMenuClick;
  FPopup.Items.Add(Result);
end;

{ The menu repeats the keys of the viewer (the key is written after the caption). }
procedure TViewerForm.ShowContextMenu;
var
  vPt: TPoint;
  vHasFile, vCanDelete: Boolean;
begin
  if (FMode <> vmStandalone) or FBusy or FInfoShown then
    Exit;
  if FPopup = nil then
    FPopup := TPopupMenu.Create(Self);
  FPopup.Items.Clear;
  vHasFile := FHasCurrent and (FPendingVideo = '') and not FWaitingOpen;
  vCanDelete := vHasFile and (FCurrentItem.SourceKind in [skLocal, skNetwork]);
  AddMenuItem(IfThen(FPaused, L('Продолжить', 'Resume'), L('Пауза', 'Pause')) + #9 + 'Space', cmPause);
  AddMenuItem(L('Назад', 'Previous') + #9 + L('Стрелка влево', 'Left'), cmPrev, FHistPos > 0);
  AddMenuItem(L('Вперёд', 'Next') + #9 + L('Стрелка вправо', 'Right'), cmNext);
  AddMenuItem('-', 0);
  AddMenuItem(L('Информация...', 'Information...') + #9 + 'I', cmInfo, vHasFile);
  AddMenuItem(L('Звук видео', 'Video sound') + #9 + 'S', cmSound, True, not Settings.SilentVideo);
  AddMenuItem(L('Полный экран', 'Full screen') + #9 + 'F11', cmFullScreen, True, FFullScreen);
  AddMenuItem(L('Настройки...', 'Settings...') + #9 + 'C', cmSettings);
  AddMenuItem('-', 0);
  AddMenuItem(L('Поделиться...', 'Share...'), cmShare, vHasFile);
  AddMenuItem(L('Удалить файл...', 'Delete file...'), cmDelete, vCanDelete);
  AddMenuItem('-', 0);
  AddMenuItem(L('Открыть список непроигрываемых файлов', 'Open the list of unplayable files'), cmUnplayable,
    FileExists(UnplayableListPath));
  AddMenuItem(L('Открыть папку кэша', 'Open the cache folder'), cmCacheFolder);
  AddMenuItem('-', 0);
  AddMenuItem(L('Выход', 'Exit') + #9 + 'Esc', cmExit);
  GetCursorPos(vPt);
  HidePointer(False);
  FBusy := True;   // the keys and the mouse belong to the menu; the command runs after it closes
  try
    FPopup.Popup(vPt.X, vPt.Y);
  finally
    FBusy := False;
  end;
end;

procedure TViewerForm.ContextMenuClick(Sender: TObject);
begin
  case (Sender as TComponent).Tag of
    cmPause:
      TogglePause;
    cmPrev:
      begin
        FUserNav := True;
        FGoingBack := True;
        GoPrev;
      end;
    cmNext:
      begin
        FUserNav := True;
        GoNext;
      end;
    cmInfo:
      ToggleInfo;
    cmSound:
      ToggleSound;
    cmFullScreen:
      ToggleFullScreen;
    cmSettings:
      OpenSettings;
    cmShare, cmDelete:
      begin
        // the actions of the information dialog: the slideshow stands still while it is open
        if not FInfoShown then
          ToggleInfo;
        if FInfoShown then
        begin
          if (Sender as TComponent).Tag = cmShare then
            ShareButtonClick(FShareBtn)
          else if FDeleteBtn.Enabled then
            DeleteButtonClick(FDeleteBtn);
        end;
      end;
    cmUnplayable:
      ShellExecute(0, 'open', PChar(UnplayableListPath), nil, nil, SW_SHOWNORMAL);
    cmCacheFolder:
      OpenCacheClick(nil);
    cmExit:
      Close;
  end;
end;

{ The system goes to sleep or hibernates: the viewer / screensaver ends at once, whatever is open (a question, the
  settings, the information dialog: their message loops end with the application). }
procedure TViewerForm.WMPowerBroadcast(var Msg: TMessage);
begin
  if (Msg.WParam = PbtApmSuspend) or (Msg.WParam = PbtApmStandby) then
  begin
    Application.Terminate;
    Msg.Result := 1;
  end
  else
    inherited;
end;

procedure TViewerForm.OpenSettings;
begin
  FBusy := True;
  try
    FTimer.Enabled := False;
    if ShowSettingsDialog then
    begin
      StopScan;
      StartScan;
      SetFullScreen(Settings.FullScreen);   // the option may have been changed
    end;
  finally
    FBusy := False;
  end;
  if FHasCurrent then
    ArmTimer
  else
  begin
    FTimer.Interval := 300;
    FTimer.Enabled := True;
  end;
end;

end.
