// HarbourBuilder compatibility subset (FiveTech Software, MIT).
// Native HarbourRust backend; see HARBOURBUILDER_LICENSE and FIX06.md.
#include "hbclass.ch"

CLASS TControl
   DATA hCpp
   ACCESS nLeft     INLINE UI_GetProp( ::hCpp, "nLeft" )
   ASSIGN nLeft( n ) INLINE UI_SetProp( ::hCpp, "nLeft", n )
   ACCESS nTop      INLINE UI_GetProp( ::hCpp, "nTop" )
   ASSIGN nTop( n ) INLINE UI_SetProp( ::hCpp, "nTop", n )
   ACCESS nWidth    INLINE UI_GetProp( ::hCpp, "nWidth" )
   ASSIGN nWidth( n ) INLINE UI_SetProp( ::hCpp, "nWidth", n )
   ACCESS nHeight   INLINE UI_GetProp( ::hCpp, "nHeight" )
   ASSIGN nHeight( n ) INLINE UI_SetProp( ::hCpp, "nHeight", n )
   ACCESS lVisible INLINE UI_GetProp( ::hCpp, "lVisible" )
   ASSIGN lVisible( l ) INLINE UI_SetProp( ::hCpp, "lVisible", l )
   METHOD SetFocus() INLINE HrGuiFocus( ::hCpp )
   METHOD SetText( c ) INLINE UI_SetProp( ::hCpp, "cText", c )
   METHOD IsValid() INLINE HrGuiIsAlive( ::hCpp )
   METHOD OnClick( b ) INLINE UI_OnEvent( ::hCpp, "OnClick", b )
   METHOD OnChange( b ) INLINE UI_OnEvent( ::hCpp, "OnChange", b )
   ACCESS cText INLINE UI_GetProp( ::hCpp, "cText" )
   ASSIGN cText( c ) INLINE UI_SetProp( ::hCpp, "cText", c )
   ACCESS lEnabled INLINE UI_GetProp( ::hCpp, "lEnabled" )
   ASSIGN lEnabled( l ) INLINE UI_SetProp( ::hCpp, "lEnabled", l )
ENDCLASS

CLASS TForm INHERIT TControl
   ACCESS cTitle INLINE UI_GetProp( ::hCpp, "cText" )
   ASSIGN cTitle( c ) INLINE UI_SetProp( ::hCpp, "cText", c )
   METHOD New( cTitle, nWidth, nHeight ) CONSTRUCTOR
   METHOD NewPrivate( cTitle, nWidth, nHeight )
   METHOD Activate()
   METHOD Center() INLINE UI_FormCenter( ::hCpp )
   METHOD End( nResult ) INLINE HrGuiEndModal( ::hCpp, nResult )
   METHOD ShowModal()
   METHOD ModalResult()
   ACCESS nModalResult    INLINE UI_FormResult( ::hCpp )
   METHOD Show()
   METHOD Hide()
   METHOD Close()
   METHOD Destroy()
   METHOD Maximize() INLINE UI_FormMaximize( ::hCpp )
   METHOD AutoLayout() INLINE UI_FormAutoLayout( ::hCpp )
   METHOD CreateMenu() INLINE UI_MenuBarCreate( ::hCpp )
#ifdef HR_DBF_DATASOURCE_CONTROLS
   METHOD RefreshFromDB( oSource )
#ifdef HR_DBF_DATASOURCE_POST
   DATA cDbEditStamp INIT ""
#ifdef HR_DBF_DATASOURCE_SYNC
   DATA lDataSourceBound INIT .F.
#endif
   METHOD SaveToDB( oSource )
#endif
#endif
ENDCLASS

METHOD New( cTitle, nWidth, nHeight ) CLASS TForm
   ::hCpp := UI_FormNew( cTitle, nWidth, nHeight )
RETURN Self

// Internal transient forms whose handles never escape the library.
METHOD NewPrivate( cTitle, nWidth, nHeight ) CLASS TForm
   ::hCpp := HrGuiPrivateFormNew( cTitle, nWidth, nHeight )
RETURN Self

METHOD Activate() CLASS TForm
   UI_FormRun( ::hCpp )
RETURN Self

METHOD Show() CLASS TForm
   UI_FormShow( ::hCpp )
RETURN Self

METHOD Hide() CLASS TForm
   UI_FormHide( ::hCpp )
RETURN Self

METHOD Close() CLASS TForm
   UI_FormClose( ::hCpp )
RETURN Self

METHOD Destroy() CLASS TForm
   UI_FormDestroy( ::hCpp )
RETURN Self

#ifdef HR_DBF_DATASOURCE_CONTROLS
// Borrow the source for this call only, as in TBrowse:LoadFromDataSource.
METHOD RefreshFromDB( oSource ) CLASS TForm
   LOCAL nPrevious := 0
#ifdef HR_DBF_DATASOURCE_POST
   LOCAL nResult := -1
#ifdef HR_DBF_DATASOURCE_SYNC
   IF ::lDataSourceBound
      RETURN -1
   ENDIF
#endif
   nPrevious := Int(oSource:EnterDataArea())
   ::cDbEditStamp := ""
   // Capture before the refresh; if navigation occurs in an event, the
   // subsequent save will reject the mismatched record/binding.
   IF nPrevious > 0
      ::cDbEditStamp := HrDbEditStamp( ::hCpp )
   ENDIF
   nResult := HrDbRefreshBound( ::hCpp, nPrevious )
   IF nResult < 0
      ::cDbEditStamp := ""
   ENDIF
RETURN nResult
#else
   nPrevious := Int(oSource:EnterDataArea())
RETURN HrDbRefreshBound( ::hCpp, nPrevious )
#endif
#ifdef HR_DBF_DATASOURCE_POST
// Explicit, record-bound save. No retained object reference or event cycle.
METHOD SaveToDB( oSource ) CLASS TForm
   LOCAL cExpected := HB_CStr(::cDbEditStamp)
   LOCAL nResult := -1
#ifdef HR_DBF_DATASOURCE_SYNC
   IF ::lDataSourceBound
      RETURN -1
   ENDIF
#endif
   IF ::hCpp != NIL
      nResult := oSource:PostFormControls( Int(::hCpp), HB_CStr(cExpected) )
   ENDIF
   ::cDbEditStamp := ""
RETURN nResult
#endif
#endif

CLASS TLabel INHERIT TControl
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TLabel
   ::hCpp := UI_LabelNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TEdit INHERIT TControl
   ACCESS Value INLINE UI_GetProp( ::hCpp, "cText" )
   ASSIGN Value( c ) INLINE UI_SetProp( ::hCpp, "cText", c )
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TEdit
   ::hCpp := UI_EditNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TMemo INHERIT TControl
   ACCESS Value INLINE UI_GetProp( ::hCpp, "cText" )
   ASSIGN Value( c ) INLINE UI_SetProp( ::hCpp, "cText", c )
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TMemo
   ::hCpp := UI_MemoNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TButton INHERIT TControl
   ACCESS nButtonStyle INLINE UI_GetProp( ::hCpp, "nButtonStyle" )
   ASSIGN nButtonStyle( n ) INLINE UI_SetProp( ::hCpp, "nButtonStyle", n )
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TButton
   ::hCpp := UI_ButtonNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TCheckBox INHERIT TControl
   ACCESS lChecked INLINE UI_GetProp( ::hCpp, "lChecked" )
   ASSIGN lChecked( l ) INLINE UI_SetProp( ::hCpp, "lChecked", l )
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TCheckBox
   ::hCpp := UI_CheckBoxNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TRadioButton INHERIT TControl
   ACCESS lChecked INLINE UI_GetProp( ::hCpp, "lChecked" )
   ASSIGN lChecked( l ) INLINE UI_SetProp( ::hCpp, "lChecked", l )
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TRadioButton
   ::hCpp := UI_RadioButtonNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TGroupBox INHERIT TControl
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TGroupBox
   ::hCpp := UI_GroupBoxNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TComboBox INHERIT TControl
   ACCESS Value INLINE UI_GetProp( ::hCpp, "nItemIndex" )
   ASSIGN Value( n ) INLINE UI_SetProp( ::hCpp, "nItemIndex", n )
   METHOD AddItem( cItem )
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
   METHOD Clear() INLINE HrGuiComboClear( ::hCpp )
   METHOD Item( nIndex ) INLINE UI_ComboGetItem( ::hCpp, nIndex )
   METHOD SetIndex( nIndex ) INLINE UI_ComboSetIndex( ::hCpp, nIndex )
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TComboBox
   ::hCpp := UI_ComboBoxNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TListBox INHERIT TControl
   ACCESS Value INLINE UI_GetProp( ::hCpp, "nItemIndex" )
   ASSIGN Value( n ) INLINE UI_SetProp( ::hCpp, "nItemIndex", n )
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TListBox
   ::hCpp := UI_ListBoxNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TBrowse INHERIT TControl
#ifdef HR_DBF_DATASOURCE_VIEWS
   DATA lBrowseSourceBound INIT .F.
#endif
#ifdef HR_DBF_BROWSE
   METHOD LoadDbf( oTable )
#ifdef HR_DBF_DATASOURCE_GUI
   METHOD LoadFromDataSource( oSource )
#endif
#endif
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   METHOD EditDbCell(oSource, nRow, nCol, xValue)
   METHOD PromptDbCell(oSource, nCol)
#endif
#ifdef HR_DBF_DATASOURCE_VIRTUAL_CRUD
   METHOD AppendDbRecord(oSource)
   METHOD SaveDbRecord(oSource)
   METHOD DeleteDbRecord(oSource)
   METHOD RecallDbRecord(oSource)
#endif
   METHOD Refresh()
   METHOD BeginUpdate() INLINE HrGuiBrowseUpdate( ::hCpp, .T. )
   METHOD EndUpdate() INLINE HrGuiBrowseUpdate( ::hCpp, .F. )
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   METHOD NewVirtual( oParent, nLeft, nTop, nWidth, nHeight )
#endif
   METHOD AddColumn( cTitle, cData, nWidth, nAlign ) INLINE UI_BrowseAddCol( ::hCpp, cTitle, cData, nWidth, nAlign )
   METHOD ColCount() INLINE UI_BrowseColCount( ::hCpp )
   METHOD RowCount() INLINE HrGuiBrowseRowCount( ::hCpp )
   METHOD Clear() INLINE HrGuiBrowseClear( ::hCpp )
   METHOD Selected() INLINE HrGuiBrowseGetSelected( ::hCpp )
   METHOD Select( nRow ) INLINE HrGuiBrowseSelect( ::hCpp, nRow )
   METHOD SetHeader( nCol, cText ) INLINE HrGuiBrowseSetHeader( ::hCpp, nCol, cText )
   METHOD GetCell( nRow, nCol ) INLINE UI_BrowseGetCell( ::hCpp, nRow, nCol )
   METHOD SetCell( nRow, nCol, xValue ) INLINE UI_BrowseSetCell( ::hCpp, nRow, nCol, xValue )
   METHOD SetColProp( nCol, cProp, xValue ) INLINE UI_BrowseSetColProp( ::hCpp, nCol, cProp, xValue )
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TBrowse
   ::hCpp := UI_BrowseNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

#ifdef HR_DBF_DATASOURCE_VIRTUAL
METHOD NewVirtual( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TBrowse
   ::hCpp := UI_VirtualBrowseNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self
#endif

CLASS TListView INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TListView
   ::hCpp := UI_ListViewNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TTreeView INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TTreeView
   ::hCpp := UI_TreeViewNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TDateTimePicker INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TDateTimePicker
   ::hCpp := UI_DateTimePickerNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TMonthCalendar INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TMonthCalendar
   ::hCpp := UI_MonthCalendarNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

METHOD AddItem( cItem ) CLASS TComboBox
   UI_ComboAddItem( ::hCpp, cItem )
RETURN Self

#ifdef HR_DBF_BROWSE
METHOD LoadDbf( oTable ) CLASS TBrowse
   LOCAL nPrevious := 0
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF ::lBrowseSourceBound
      RETURN -1
   ENDIF
#endif
   nPrevious := Int(oTable:EnterArea())
RETURN HrDbBrowseLoadBound(::hCpp, nPrevious)

#ifdef HR_DBF_DATASOURCE_GUI
// Explicit, borrowed source: no retained control/source reference or cycle.
METHOD LoadFromDataSource( oSource ) CLASS TBrowse
   LOCAL nPrevious := 0
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF ::lBrowseSourceBound
      RETURN -1
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF oSource:IsSnapshot()
      RETURN oSource:LoadSnapshotView(Int(::hCpp))
   ENDIF
#endif
#endif
   nPrevious := Int(oSource:EnterDataArea())
RETURN HrDbBrowseLoadBound(::hCpp, nPrevious)
#endif
#endif

METHOD Refresh() CLASS TBrowse
   UI_BrowseRefresh( ::hCpp )
RETURN Self

METHOD ShowModal() CLASS TForm
RETURN UI_FormShowModal( ::hCpp )

METHOD ModalResult() CLASS TForm
RETURN UI_FormResult( ::hCpp )

CLASS TBitBtn INHERIT TControl
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TBitBtn
   ::hCpp := UI_BitBtnNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TSpeedButton INHERIT TControl
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TSpeedButton
   ::hCpp := UI_SpeedBtnNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TRichEdit INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TRichEdit
   ::hCpp := UI_RichEditNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TDBGrid INHERIT TControl
#ifdef HR_DBF_DATASOURCE_VIEWS
   DATA lGridSourceBound INIT .F.
#endif
#ifdef HR_DBF_BROWSE
   METHOD LoadDbf( oTable )
#ifdef HR_DBF_DATASOURCE_GUI
   METHOD LoadFromDataSource( oSource )
#endif
#endif
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   METHOD NewVirtual( oParent, nLeft, nTop, nWidth, nHeight )
#endif
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   METHOD EditDbCell(oSource, nRow, nCol, xValue)
   METHOD PromptDbCell(oSource, nCol)
#endif
#ifdef HR_DBF_DATASOURCE_VIRTUAL_CRUD
   METHOD AppendDbRecord(oSource)
   METHOD SaveDbRecord(oSource)
   METHOD DeleteDbRecord(oSource)
   METHOD RecallDbRecord(oSource)
#endif
   METHOD Refresh()
   // DBGrid and Browse use the same native kind/column/cell ABI.
   METHOD BeginUpdate() INLINE HrGuiBrowseUpdate( ::hCpp, .T. )
   METHOD EndUpdate() INLINE HrGuiBrowseUpdate( ::hCpp, .F. )
   METHOD AddColumn( cTitle, cData, nWidth, nAlign ) INLINE UI_BrowseAddCol( ::hCpp, cTitle, cData, nWidth, nAlign )
   METHOD ColCount() INLINE UI_BrowseColCount( ::hCpp )
   METHOD RowCount() INLINE HrGuiBrowseRowCount( ::hCpp )
   METHOD Clear() INLINE HrGuiBrowseClear( ::hCpp )
   METHOD Selected() INLINE HrGuiBrowseGetSelected( ::hCpp )
   METHOD Select( nRow ) INLINE HrGuiBrowseSelect( ::hCpp, nRow )
   METHOD SetHeader( nCol, cText ) INLINE HrGuiBrowseSetHeader( ::hCpp, nCol, cText )
   METHOD GetCell( nRow, nCol ) INLINE UI_BrowseGetCell( ::hCpp, nRow, nCol )
   METHOD SetCell( nRow, nCol, xValue ) INLINE UI_BrowseSetCell( ::hCpp, nRow, nCol, xValue )
   METHOD SetColProp( nCol, cProp, xValue ) INLINE UI_BrowseSetColProp( ::hCpp, nCol, cProp, xValue )
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TDBGrid
   ::hCpp := UI_DBGridNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

#ifdef HR_DBF_DATASOURCE_VIRTUAL
METHOD NewVirtual( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TDBGrid
   ::hCpp := UI_VirtualBrowseNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self
#endif

#ifdef HR_DBF_BROWSE
METHOD LoadDbf( oTable ) CLASS TDBGrid
   LOCAL nPrevious := 0
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF ::lGridSourceBound
      RETURN -1
   ENDIF
#endif
   nPrevious := Int(oTable:EnterArea())
RETURN HrDbBrowseLoadBound(::hCpp, nPrevious)

#ifdef HR_DBF_DATASOURCE_GUI
// Explicit, borrowed source: no retained control/source reference or cycle.
METHOD LoadFromDataSource( oSource ) CLASS TDBGrid
   LOCAL nPrevious := 0
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF ::lGridSourceBound
      RETURN -1
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF oSource:IsSnapshot()
      RETURN oSource:LoadSnapshotView(Int(::hCpp))
   ENDIF
#endif
#endif
   nPrevious := Int(oSource:EnterDataArea())
RETURN HrDbBrowseLoadBound(::hCpp, nPrevious)
#endif
#endif

METHOD Refresh() CLASS TDBGrid
   UI_BrowseRefresh( ::hCpp )
RETURN Self

CLASS TProgressBar INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TProgressBar
   ::hCpp := UI_ProgressBarNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TImage INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TImage
   ::hCpp := UI_ImageNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TShape INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TShape
   ::hCpp := UI_ShapeNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TBevel INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TBevel
   ::hCpp := UI_BevelNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TTabControl2 INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TTabControl2
   ::hCpp := UI_TabControlNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

// Experimental adapters for V0003. Native API is tested separately.
CLASS TStringGrid INHERIT TControl
   ACCESS nColCount INLINE UI_GetProp( ::hCpp, "nColCount" )
   ACCESS nRowCount INLINE UI_GetProp( ::hCpp, "nRowCount" )
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight, nCols, nRows ) CONSTRUCTOR
   METHOD SetCell( nCol, nRow, cText ) INLINE UI_GridSetCell( ::hCpp, nCol - 1, nRow - 1, cText )
   METHOD GetCell( nCol, nRow ) INLINE UI_GridGetCell( ::hCpp, nCol - 1, nRow - 1 )
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight, nCols, nRows ) CLASS TStringGrid
   ::hCpp := UI_StringGridNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight, nCols, nRows )
RETURN Self

CLASS TMaskEdit INHERIT TControl
   ACCESS cEditMask INLINE UI_GetProp( ::hCpp, "cEditMask" )
   ASSIGN cEditMask( c ) INLINE UI_SetProp( ::hCpp, "cEditMask", c )
   METHOD New( oParent, cMask, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
   METHOD Valid() INLINE HrGuiMaskValid( ::hCpp )
ENDCLASS

METHOD New( oParent, cMask, nLeft, nTop, nWidth, nHeight ) CLASS TMaskEdit
   ::hCpp := UI_MaskEditNew( oParent:hCpp, cMask, nLeft, nTop, nWidth, nHeight )
RETURN Self

CLASS TFolder INHERIT TTabControl2
   METHOD AddPage( cLabel ) INLINE HrGuiTabAdd( ::hCpp, cLabel )
   METHOD SelectPage( nPage ) INLINE UI_TabControlSetSel( ::hCpp, nPage - 1 )
   METHOD Attach( oControl, nPage ) INLINE UI_SetCtrlOwner( oControl:hCpp, ::hCpp, nPage - 1 )
ENDCLASS


// V0004: panel contenedor nativo, adaptador de clase experimental.
CLASS TPanel INHERIT TControl
   METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent, nLeft, nTop, nWidth, nHeight ) CLASS TPanel
   ::hCpp := UI_PanelNew( oParent:hCpp, nLeft, nTop, nWidth, nHeight )
RETURN Self

// Password edit uses the same native control for masked and visible text.
CLASS TPasswordEdit INHERIT TEdit
   METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CONSTRUCTOR
   METHOD TogglePassword() INLINE HrGuiPasswordVisibility( ::hCpp, 2 )
   METHOD HidePassword() INLINE HrGuiPasswordVisibility( ::hCpp, 0 )
   METHOD Clear()
ENDCLASS

METHOD New( oParent, cText, nLeft, nTop, nWidth, nHeight ) CLASS TPasswordEdit
   ::hCpp := UI_PasswordEditNew( oParent:hCpp, cText, nLeft, nTop, nWidth, nHeight )
RETURN Self

METHOD Clear() CLASS TPasswordEdit
   HrGuiPasswordVisibility( ::hCpp, 0 )
   UI_SetProp( ::hCpp, "cText", "" )
RETURN Self

// Menu and timer controls: native backend adaptation of HarbourBuilder.
// TMainMenu is a nonvisual component attached to its form. The native
// handle for its operations is the owning form id, not a second HWND.
CLASS TMainMenu INHERIT TControl
   METHOD New( oParent ) CONSTRUCTOR
ENDCLASS

METHOD New( oParent ) CLASS TMainMenu
   ::hCpp := oParent:hCpp
   // The parent may be inferred as TControl. The native API validates
   // that this shared handle belongs to a live form.
   UI_MenuBarCreate( ::hCpp )
RETURN Self

CLASS TMenuPopup INHERIT TControl
   DATA nForm INIT 0
   METHOD New( oParent, cCaption ) CONSTRUCTOR
   METHOD AddSeparator() INLINE UI_MenuSepAdd( Int(::nForm), ::hCpp )
ENDCLASS

METHOD New( oParent, cCaption ) CLASS TMenuPopup
   ::nForm := Int(oParent:hCpp)
   ::hCpp := UI_MenuPopupAdd( oParent:hCpp, cCaption )
RETURN Self

CLASS TTimer INHERIT TControl
   METHOD New( oParent, nInterval ) CONSTRUCTOR
   METHOD RestartTimer() INLINE UI_SetProp( ::hCpp, "lEnabled", .T. )
   METHOD StopTimer() INLINE UI_SetProp( ::hCpp, "lEnabled", .F. )
ENDCLASS

METHOD New( oParent, nInterval ) CLASS TTimer
   ::hCpp := UI_TimerNew( oParent:hCpp, nInterval )
RETURN Self

// Hybrid H01: shared login composition. Authentication is currently a
// deny-only policy until a typed authentication interface is implemented.
CLASS TLogin FROM TForm
   DATA oUser
   DATA oPass
   DATA oRemember
   DATA cMode INIT "NATIVE"
   DATA nPort INIT 8080
   METHOD RunWeb()
   DATA cRememberFile INIT "harbourrust-login.json"
   DATA nAttempts INIT 0
   DATA nMaxAttempts INIT 3
   DATA lShowPassword INIT .F.
   DATA lRememberUser INIT .F.
   DATA lRecovery INIT .F.
   DATA lDoubleAuth INIT .F.
   DATA lMicrosoft INIT .F.
   DATA lGoogle INIT .F.
   DATA lEmail INIT .F.
   DATA lWhatsApp INIT .F.
   DATA lSMS INIT .F.
   DATA lAuthenticator INIT .F.
   METHOD Run()
   METHOD Submit()
   METHOD RememberChanged()
   METHOD SaveRemembered()
   METHOD Recover()

ENDCLASS

METHOD Run() CLASS TLogin
   LOCAL oLabel, oAccept, oCancel, oReveal, oRecovery, nResult := 0
   IF ::cMode == "WEB"
      RETURN ::RunWeb()
   ENDIF
   IF ::cMode != "NATIVE"
      RETURN 0
   ENDIF
   IF !::IsValid()
      RETURN 0
   ENDIF
   ::nAttempts := 0
   oLabel := TLabel():New( Self, "Usuario", 20, 20, 100, 25 )
   ::oUser := TEdit():New( Self, "", 125, 20, 240, 28 )
   oLabel := TLabel():New( Self, "Clave", 20, 65, 100, 25 )
   ::oPass := TPasswordEdit():New( Self, "", 125, 65, 240, 28 )
   IF ::lShowPassword
      oReveal := TButton():New( Self, "Ver / ocultar clave", 125, 100, 240, 28 )
      UI_OnEvent( oReveal:hCpp, "OnClick", {|| ::oPass:TogglePassword(), 0} )
   ENDIF
   IF ::lRememberUser
      ::oRemember := TCheckBox():New( Self, "Recordar usuario", 125, 133, 240, 25 )
      IF HrGuiRememberUser( ::cRememberFile, ::oUser:hCpp, 0 ) == 1
         ::oRemember:lChecked := .T.
      ENDIF
      UI_OnEvent( ::oRemember:hCpp, "OnClick", {|| ::RememberChanged(), 0} )
   ENDIF
   oAccept := TButton():New( Self, "Ingresar", 125, 170, 110, 32 )
   oCancel := TButton():New( Self, "Cancelar", 245, 170, 120, 32 )
   UI_OnEvent( oAccept:hCpp, "OnClick", {|| ::Submit(), 0} )
   UI_OnEvent( oCancel:hCpp, "OnClick", {|| ::End(0), 0} )
   IF ::lRecovery
      oRecovery := TButton():New( Self, "Olvide mi clave", 125, 208, 240, 28 )
      UI_OnEvent( oRecovery:hCpp, "OnClick", {|| ::Recover(), 0} )
   ENDIF
   ::Center()
   nResult := ::ShowModal()
RETURN nResult

METHOD Submit() CLASS TLogin
   // Fail closed: no credential validator is installed in H01.
   ::SaveRemembered()
   ::oPass:Clear()
   ::nAttempts := Int(::nAttempts) + 1
   MsgStop("Credenciales incorrectas")
   IF Int(::nAttempts) >= Int(::nMaxAttempts)
      ::End(0)
   ENDIF
RETURN 0


METHOD RememberChanged() CLASS TLogin
   IF !::oRemember:lChecked
      HrGuiRememberUser( ::cRememberFile, ::oUser:hCpp, 2 )
   ENDIF
RETURN 0

METHOD SaveRemembered() CLASS TLogin
   IF ::lRememberUser
      IF ::oRemember:lChecked
         IF HrGuiRememberUser( ::cRememberFile, ::oUser:hCpp, 1 ) != 1
            MsgStop("No se pudo guardar el usuario")
         ENDIF
      ELSE
         ::RememberChanged()
      ENDIF
   ENDIF
RETURN 0

// H01C: recovery UI only. No account lookup, token issuance or reset.
METHOD Recover() CLASS TLogin
   LOCAL oDlg, nResult := 0
   ::oPass:Clear()
   oDlg := TLoginRecovery():New( "Recuperar clave", 440, 300 )
   nResult := oDlg:Run()
RETURN 0

CLASS TLoginRecovery FROM TForm
   DATA oIdentity
   METHOD Run()
   METHOD RequestCode()
ENDCLASS

METHOD Run() CLASS TLoginRecovery
   LOCAL oLabel, oEmail, oWhats, oSMS, oCancel, nResult := 0
   IF !::IsValid()
      RETURN 0
   ENDIF
   oLabel := TLabel():New( Self, "Usuario o correo registrado", 20, 20, 390, 25 )
   ::oIdentity := TEdit():New( Self, "", 20, 50, 380, 28 )
   oLabel := TLabel():New( Self, "Medios de recuperacion (sin configurar)", 20, 90, 390, 25 )
   oEmail := TButton():New( Self, "Correo", 20, 125, 120, 32 )
   oWhats := TButton():New( Self, "WhatsApp", 150, 125, 120, 32 )
   oSMS := TButton():New( Self, "SMS", 280, 125, 120, 32 )
   UI_OnEvent( oEmail:hCpp, "OnClick", {|| ::RequestCode(), 0} )
   UI_OnEvent( oWhats:hCpp, "OnClick", {|| ::RequestCode(), 0} )
   UI_OnEvent( oSMS:hCpp, "OnClick", {|| ::RequestCode(), 0} )
   oCancel := TButton():New( Self, "Volver", 280, 180, 120, 32 )
   UI_OnEvent( oCancel:hCpp, "OnClick", {|| ::End(0), 0} )
   ::Center()
   nResult := ::ShowModal()
RETURN nResult

METHOD RequestCode() CLASS TLoginRecovery
   MsgStop("Servicio de recuperacion no configurado. No se envio ningun codigo.")
RETURN 0

// H02A: localhost-only HTTP preview. No credentials leave the browser.
METHOD RunWeb() CLASS TLogin
   LOCAL nFlags := 0, nResult := 0
   IF ::lShowPassword
      nFlags := nFlags + 1
   ENDIF
   IF ::lRememberUser
      nFlags := nFlags + 2
   ENDIF
   IF ::lRecovery
      nFlags := nFlags + 4
   ENDIF
   ? "HarbourRust H02A - http://127.0.0.1:"
   ? ::nPort
   nResult := HrGuiWebServe( Int(::nPort), nFlags )
RETURN nResult

#ifdef HR_DBF_DATASOURCE_CELL_EDIT
METHOD EditDbCell(oSource, nRow, nCol, xValue) CLASS TBrowse
   LOCAL xScalar := NIL
   xScalar := xValue
   IF ValType(nRow) != "N" .OR. ValType(nCol) != "N"
      RETURN -1
   ENDIF
   IF Int(nRow) != nRow .OR. Int(nCol) != nCol
      RETURN -1
   ENDIF
   IF ValType(xScalar) == "C"
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), HB_CStr(xScalar))
   ELSEIF ValType(xScalar) == "L"
      IF xScalar == .T.
         RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), .T.)
      ENDIF
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), .F.)
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   ELSEIF ValType(xScalar) == "N"
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), xScalar)
   ELSEIF ValType(xScalar) == "D"
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), DToS(xScalar))
#endif
   ENDIF
RETURN -1

METHOD PromptDbCell(oSource, nCol) CLASS TBrowse
   IF ValType(nCol) != "N"
      RETURN -1
   ENDIF
   IF Int(nCol) != nCol
      RETURN -1
   ENDIF
RETURN oSource:PromptViewCell(Int(::hCpp), Int(::Selected()), Int(nCol))
#endif

#ifdef HR_DBF_DATASOURCE_CELL_EDIT
METHOD EditDbCell(oSource, nRow, nCol, xValue) CLASS TDBGrid
   LOCAL xScalar := NIL
   xScalar := xValue
   IF ValType(nRow) != "N" .OR. ValType(nCol) != "N"
      RETURN -1
   ENDIF
   IF Int(nRow) != nRow .OR. Int(nCol) != nCol
      RETURN -1
   ENDIF
   IF ValType(xScalar) == "C"
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), HB_CStr(xScalar))
   ELSEIF ValType(xScalar) == "L"
      IF xScalar == .T.
         RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), .T.)
      ENDIF
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), .F.)
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   ELSEIF ValType(xScalar) == "N"
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), xScalar)
   ELSEIF ValType(xScalar) == "D"
      RETURN oSource:WriteViewCell(Int(::hCpp), Int(nRow), Int(nCol), DToS(xScalar))
#endif
   ENDIF
RETURN -1

METHOD PromptDbCell(oSource, nCol) CLASS TDBGrid
   IF ValType(nCol) != "N"
      RETURN -1
   ENDIF
   IF Int(nCol) != nCol
      RETURN -1
   ENDIF
RETURN oSource:PromptViewCell(Int(::hCpp), Int(::Selected()), Int(nCol))
#endif

#ifdef HR_DBF_DATASOURCE_VIRTUAL_CRUD
// The view is only an entry point; TDataSource owns record validation,
// navigation, mutation and refresh for both native controls.
METHOD AppendDbRecord(oSource) CLASS TBrowse
RETURN oSource:AppendViewRecord(Int(::hCpp))

METHOD SaveDbRecord(oSource) CLASS TBrowse
RETURN oSource:SaveViewRecord(Int(::hCpp))

METHOD DeleteDbRecord(oSource) CLASS TBrowse
RETURN oSource:DeleteViewRecord(Int(::hCpp))

METHOD RecallDbRecord(oSource) CLASS TBrowse
RETURN oSource:RecallViewRecord(Int(::hCpp))

METHOD AppendDbRecord(oSource) CLASS TDBGrid
RETURN oSource:AppendViewRecord(Int(::hCpp))

METHOD SaveDbRecord(oSource) CLASS TDBGrid
RETURN oSource:SaveViewRecord(Int(::hCpp))

METHOD DeleteDbRecord(oSource) CLASS TDBGrid
RETURN oSource:DeleteViewRecord(Int(::hCpp))

METHOD RecallDbRecord(oSource) CLASS TDBGrid
RETURN oSource:RecallViewRecord(Int(::hCpp))
#endif
