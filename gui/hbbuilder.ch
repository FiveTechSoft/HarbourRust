// Subconjunto experimental HarbourBuilder para HarbourRust.
// Opciones no incluidas deben producir diagnóstico, no se ignoran.
#xcommand DEFINE FORM <o> TITLE <t> SIZE <w>, <h> => <o> := TForm():New( <t>, <w>, <h> )
#xcommand ACTIVATE FORM <o> => <o>:Activate()
#xcommand @ <y>, <x> SAY <o> PROMPT <t> OF <p> SIZE <w>, <h> => <o> := TLabel():New( <p>, <t>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> GET <o> VAR <t> OF <p> SIZE <w>, <h> => <o> := TEdit():New( <p>, <t>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> BUTTON <o> PROMPT <t> OF <p> SIZE <w>, <h> => <o> := TButton():New( <p>, <t>, <x>, <y>, <w>, <h> )

// Object GUI pilot: include after any modules using the native hrgui.ch.
// Do not mix native and object commands in the same source section.
#xcommand DEFINE DIALOG <o> TITLE <t> SIZE <w>, <h> => <o> := TForm():New( <t>, <w>, <h> )
#xcommand @ <y>, <x> GET <o> VALUE <t> PASSWORD REVEAL OF <p> SIZE <w>, <h> => <o> := TPasswordEdit():New( <p>, <t>, <x>, <y>, <w>, <h> ) ; HrGuiBindReveal( <o>:hCpp, UI_ButtonNew( <p>:hCpp, "Mostrar", (<x>)+(<w>)+8, <y>, 106, <h> ) )
#xcommand @ <y>, <x> GET <o> VAR <t> PASSWORD REVEAL OF <p> SIZE <w>, <h> => <o> := TPasswordEdit():New( <p>, <t>, <x>, <y>, <w>, <h> ) ; HrGuiBindReveal( <o>:hCpp, UI_ButtonNew( <p>:hCpp, "Mostrar", (<x>)+(<w>)+8, <y>, 106, <h> ) )
#xcommand @ <y>, <x> GET <o> VALUE <t> PASSWORD OF <p> SIZE <w>, <h> => <o> := TPasswordEdit():New( <p>, <t>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> GET <o> VALUE <t> OF <p> SIZE <w>, <h> => <o> := TEdit():New( <p>, <t>, <x>, <y>, <w>, <h> )
#xcommand ACTIVATE DIALOG <o> CENTERED RESULT <r> => <o>:Center() ; <r> := <o>:ShowModal()

// Declarative controls owned by the dialog. Direct event registration
// preserves the scoped literal ABI and does not forward captured blocks.
#xcommand SET THEME OF <p> TO <t> => GuiFormTheme( <p>:hCpp, <t> )
#xcommand @ <y>, <x> SAY <t> OF <p> SIZE <w>, <h> => UI_LabelNew( <p>:hCpp, <t>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> GROUPBOX <t> OF <p> SIZE <w>, <h> => UI_GroupBoxNew( <p>:hCpp, <t>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> BUTTON <t> OF <p> SIZE <w>, <h> ACTION <a> => UI_OnEvent( UI_ButtonNew( <p>:hCpp, <t>, <x>, <y>, <w>, <h> ), "OnClick", {|| <a>, 0} )
#xcommand @ <y>, <x> BUTTON <o> PROMPT <t> OF <p> SIZE <w>, <h> ACTION <a> => <o> := TButton():New( <p>, <t>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnClick", {|| <a>, 0} )

// Application shell and modal viewer, following native activation order.
#xcommand DEFINE WINDOW <o> TITLE <t> SIZE <w>, <h> => <o> := TForm():New( <t>, <w>, <h> )
#xcommand ACTIVATE WINDOW <o> CENTERED MAXIMIZED AUTOLAYOUT => <o>:Center() ; <o>:AutoLayout() ; <o>:Maximize() ; <o>:Activate()
#xcommand ACTIVATE DIALOG <o> CENTERED MAXIMIZED AUTOLAYOUT RESULT <r> => <o>:Center() ; <o>:AutoLayout() ; <o>:Maximize() ; <r> := <o>:ShowModal()
#xcommand DEFINE MENUBAR OF <p> => UI_MenuBarCreate( <p>:hCpp )
#xcommand DEFINE POPUP <o> PROMPT <t> OF <p> => <o> := TMenuPopup():New( <p>, <t> )
#xcommand MENUITEM <t> OF <o> IN <p> ACTION <a> => UI_MenuItemAddEx( <p>:hCpp, <o>:hCpp, <t>, {|| <a>, 0} )
#xcommand MENUSEPARATOR OF <o> IN <p> => UI_MenuSepAdd( <p>:hCpp, <o>:hCpp )
#xcommand @ <y>, <x> COMBOBOX <o> OF <p> SIZE <w>, <h> => <o> := TComboBox():New( <p>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> COMBOBOX <o> OF <p> SIZE <w>, <h> ON CHANGE <a> => <o> := TComboBox():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <a>, 0} )
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> => <o> := TBrowse():New( <p>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> => <o> := TDBGrid():New( <p>, <x>, <y>, <w>, <h> )
#xcommand ADD COLUMN <t> OF <o> DATA <d> WIDTH <w> ALIGN <a> => <o>:AddColumn( <t>, <d>, <w>, <a> )
#xcommand DEFINE TIMER <o> INTERVAL <n> OF <p> ACTION <a> => <o> := TTimer():New( <p>, <n> ) ; UI_OnEvent( <o>:hCpp, "OnTimer", {|| <a>, 0} )

// Create an application form derived from TForm rather than a separate wrapper.
#xcommand DEFINE WINDOW <o> CLASS <c> TITLE <t> SIZE <w>, <h> => <o> := <c>():New( <t>, <w>, <h> )
#xcommand DEFINE DIALOG <o> CLASS <c> TITLE <t> SIZE <w>, <h> => <o> := <c>():New( <t>, <w>, <h> )


// Named theme ids, preserving the native ABI and existing numeric commands.
#define HR_THEME_CLASSIC 0
#define HR_THEME_MODERN 1
#define HR_THEME_KMANAGER 2
#define HR_THEME_DARK 3
#define HR_THEME_SYSTEM 4
#define HR_THEME_DASHBOARD 5
#define HR_BUTTON_PRIMARY 0
#define HR_BUTTON_SECONDARY 1
#define HR_BUTTON_DANGER 2

// HarbourBuilder-style nonvisual menu component. ACTION remains a direct
// native registration to preserve the scoped event lifetime contract.
#xcommand DEFINE MENUBAR <o> OF <p> => <o> := TMainMenu():New( <p> )
#xcommand MENUITEM <t> OF <o> ACTION <a> => UI_MenuItemAddEx( Int(<o>:nForm), <o>:hCpp, <t>, {|| <a>, 0} )
#xcommand MENUSEPARATOR OF <o> => <o>:AddSeparator()
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> ON CHANGE <a> => <o> := TBrowse():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <a>, 0} )

#ifdef HR_DBF_DATASOURCE_VIEWS
// Scoped event callbacks live in the application frame. BindBrowse/BindGrid
// is still done after columns; double-click is opt-in for editable DBF.
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
#ifdef HR_DBF_DATASOURCE_DBLCLICK
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> DATASOURCE <s> => <o> := TBrowse():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnBrowseSelection(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnDblClick", {|| <s>:OnViewDblClick(Int(<o>:hCpp)), 0} )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> DATASOURCE <s> => <o> := TDBGrid():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnGridSelection(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnDblClick", {|| <s>:OnViewDblClick(Int(<o>:hCpp)), 0} )
#else
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> DATASOURCE <s> => <o> := TBrowse():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnBrowseSelection(Int(<o>:hCpp)), 0} )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> DATASOURCE <s> => <o> := TDBGrid():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnGridSelection(Int(<o>:hCpp)), 0} )
#endif
#else
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> DATASOURCE <s> => <o> := TBrowse():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnBrowseSelection(Int(<o>:hCpp)), 0} )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> DATASOURCE <s> => <o> := TDBGrid():New( <p>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnGridSelection(Int(<o>:hCpp)), 0} )
#endif
#endif

#ifdef HR_DBF_DATASOURCE_VIRTUAL
// Scoped callbacks live with the form. VIRTUAL cell editing is opt-in.
#ifdef HR_DBF_DATASOURCE_VIRTUAL_EDIT
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
#ifdef HR_DBF_DATASOURCE_DBLCLICK
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TBrowse():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnBrowseSelection(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnDblClick", {|| <s>:OnViewDblClick(Int(<o>:hCpp)), 0} )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TDBGrid():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnGridSelection(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnDblClick", {|| <s>:OnViewDblClick(Int(<o>:hCpp)), 0} )
#else
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TBrowse():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnBrowseSelection(Int(<o>:hCpp)), 0} )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TDBGrid():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnGridSelection(Int(<o>:hCpp)), 0} )
#endif
#else
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TBrowse():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnBrowseSelection(Int(<o>:hCpp)), 0} )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TDBGrid():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnGridSelection(Int(<o>:hCpp)), 0} )
#endif
#else
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TBrowse():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnBrowseSelection(Int(<o>:hCpp)), 0} )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> VIRTUAL DATASOURCE <s> => <o> := TDBGrid():NewVirtual( <p>, <x>, <y>, <w>, <h> ) ; HrGuiVirtualProvider( <o>:hCpp, {|| <s>:OnVirtualCell(Int(<o>:hCpp)), 0} ) ; UI_OnEvent( <o>:hCpp, "OnChange", {|| <s>:OnGridSelection(Int(<o>:hCpp)), 0} )
#endif
#endif
