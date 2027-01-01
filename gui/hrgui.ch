// HarbourRust GUI declarativa: manejadores nativos Win64.
// Las coordenadas @ son fila, columna en pixeles; SIZE es ancho, alto.
// Este encabezado no sustituye el adaptador experimental de objetos hbbuilder.ch.
#ifndef __HRGUI_CH__
#define __HRGUI_CH__

#define HR_THEME_DASHBOARD 5
#define HR_BUTTON_PRIMARY 0
#define HR_BUTTON_SECONDARY 1
#define HR_BUTTON_DANGER 2

#xcommand DEFINE WINDOW <o> TITLE <t> SIZE <w>, <h> => <o> := UI_FormNew( <t>, <w>, <h> )
#xcommand DEFINE DIALOG <o> TITLE <t> SIZE <w>, <h> => <o> := UI_FormNew( <t>, <w>, <h> )
#xcommand DEFINE FORM <o> TITLE <t> SIZE <w>, <h> => <o> := UI_FormNew( <t>, <w>, <h> )
#xcommand SET THEME OF <o> TO <t> => GuiFormTheme( <o>, <t> )

#xcommand @ <y>, <x> SAY <t> OF <p> SIZE <w>, <h> => UI_LabelNew( <p>, <t>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> SAY <o> PROMPT <t> OF <p> SIZE <w>, <h> => <o> := Int( UI_LabelNew( <p>, <t>, <x>, <y>, <w>, <h> ) )

// VAR provides the initial value; READ GET explicitly retrieves edited text.
// VALUE also accepts a literal. No implicit live variable binding.
#xcommand @ <y>, <x> GET <o> VAR <t> OF <p> SIZE <w>, <h> => <o> := Int( UI_EditNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> GET <o> VALUE <t> OF <p> SIZE <w>, <h> => <o> := Int( UI_EditNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
// REVEAL adds a button beside the original masked edit, not a second GET.
#xcommand @ <y>, <x> GET <o> VAR <t> PASSWORD REVEAL OF <p> SIZE <w>, <h> => <o> := Int( UI_PasswordEditNew( <p>, <t>, <x>, <y>, <w>, <h> ) ) ; HrGuiBindReveal( <o>, UI_ButtonNew( <p>, "Mostrar", (<x>)+(<w>)+8, <y>, 106, <h> ) )
#xcommand @ <y>, <x> GET <o> VALUE <t> PASSWORD REVEAL OF <p> SIZE <w>, <h> => <o> := Int( UI_PasswordEditNew( <p>, <t>, <x>, <y>, <w>, <h> ) ) ; HrGuiBindReveal( <o>, UI_ButtonNew( <p>, "Mostrar", (<x>)+(<w>)+8, <y>, 106, <h> ) )
#xcommand @ <y>, <x> GET <o> VAR <t> PASSWORD OF <p> SIZE <w>, <h> => <o> := Int( UI_PasswordEditNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> GET <o> VALUE <t> PASSWORD OF <p> SIZE <w>, <h> => <o> := Int( UI_PasswordEditNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
#xcommand READ GET <o> INTO <v> => <v> := HB_CStr( UI_GetProp( <o>, "cText" ) )

// Named buttons retain the old native call result by default (including NIL).
// HANDLE explicitly converts to an integer for a numeric STATIC control slot.
#xcommand @ <y>, <x> BUTTON <t> OF <p> SIZE <w>, <h> ACTION <a> => UI_OnEvent( UI_ButtonNew( <p>, <t>, <x>, <y>, <w>, <h> ), "OnClick", {|| <a>} )
#xcommand @ <y>, <x> BUTTON <o> PROMPT <t> OF <p> SIZE <w>, <h> ACTION <a> => <o> := UI_ButtonNew( <p>, <t>, <x>, <y>, <w>, <h> ) ; UI_OnEvent( <o>, "OnClick", {|| <a>} )
#xcommand @ <y>, <x> BUTTON <o> PROMPT <t> OF <p> SIZE <w>, <h> HANDLE ACTION <a> => <o> := Int( UI_ButtonNew( <p>, <t>, <x>, <y>, <w>, <h> ) ) ; UI_OnEvent( <o>, "OnClick", {|| <a>} )

#xcommand @ <y>, <x> GROUPBOX <t> OF <p> SIZE <w>, <h> => UI_GroupBoxNew( <p>, <t>, <x>, <y>, <w>, <h> )
#xcommand @ <y>, <x> GROUPBOX <o> PROMPT <t> OF <p> SIZE <w>, <h> => <o> := Int( UI_GroupBoxNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> COMBOBOX <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_ComboBoxNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> COMBOBOX <o> OF <p> SIZE <w>, <h> ON CHANGE <a> => <o> := Int( UI_ComboBoxNew( <p>, <x>, <y>, <w>, <h> ) ) ; UI_OnEvent( <o>, "OnChange", {|| <a>} )
#xcommand @ <y>, <x> BROWSE <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_BrowseNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand ADD COLUMN <t> OF <o> DATA <d> WIDTH <w> ALIGN <a> => UI_BrowseAddCol( <o>, <t>, <d>, <w>, <a> )

#xcommand DEFINE MENUBAR OF <p> => UI_MenuBarCreate( <p> )
#xcommand DEFINE POPUP <o> PROMPT <t> OF <p> => <o> := UI_MenuPopupAdd( <p>, <t> )
#xcommand MENUITEM <t> OF <o> IN <p> ACTION <a> => UI_MenuItemAddEx( <p>, <o>, <t>, {|| <a>} )
#xcommand MENUSEPARATOR OF <o> IN <p> => UI_MenuSepAdd( <p>, <o> )
#xcommand DEFINE TIMER <o> INTERVAL <n> OF <p> ACTION <a> => <o> := UI_TimerNew( <p>, <n> ) ; UI_OnEvent( <o>, "OnTimer", {|| <a>} )

// Other native controls using the same row/column and SIZE conventions.
#xcommand @ <y>, <x> MEMO <o> VAR <t> OF <p> SIZE <w>, <h> => <o> := Int( UI_MemoNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> CHECKBOX <o> PROMPT <t> OF <p> SIZE <w>, <h> => <o> := Int( UI_CheckBoxNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> RADIOBUTTON <o> PROMPT <t> OF <p> SIZE <w>, <h> => <o> := Int( UI_RadioButtonNew( <p>, <t>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> LISTBOX <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_ListBoxNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> LISTVIEW <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_ListViewNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> DBGRID <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_DBGridNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> TREEVIEW <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_TreeViewNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> FOLDER <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_TabControlNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> PROGRESSBAR <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_ProgressBarNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> DATETIMEPICKER <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_DateTimePickerNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> MONTHCALENDAR <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_MonthCalendarNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> PANEL <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_PanelNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> IMAGE <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_ImageNew( <p>, <x>, <y>, <w>, <h> ) )
#xcommand @ <y>, <x> WEBVIEW <o> OF <p> SIZE <w>, <h> => <o> := Int( UI_WebViewNew( <p>, <x>, <y>, <w>, <h> ) )

// Runtime operations for callbacks. These aliases preserve argument/return
// semantics; native APIs remain usable by programs that prefer them.
#define ControlGet UI_GetProp
#define ControlSet UI_SetProp
#define ControlFocus HrGuiFocus
#define PasswordVisibility HrGuiPasswordVisibility
#define EndDialog HrGuiEndModal
#define CloseWindow UI_FormClose
#define ComboClear HrGuiComboClear
#define ComboAddItem UI_ComboAddItem
#define ComboGetItem UI_ComboGetItem
#define ComboSetIndex UI_ComboSetIndex
#define BrowseClear HrGuiBrowseClear
#define BrowseGetSelected HrGuiBrowseGetSelected
#define BrowseSelect HrGuiBrowseSelect
#define BrowseSetHeader HrGuiBrowseSetHeader
#define BrowseAddColumn UI_BrowseAddCol
#define BrowseColCount UI_BrowseColCount
#define BrowseGetCell UI_BrowseGetCell
#define BrowseSetCell UI_BrowseSetCell
#define BrowseSetColProp UI_BrowseSetColProp
#endif
