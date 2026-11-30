$PBExportHeader$w_history.srw
$PBExportComments$Display items purged to history
forward
global type w_history from w_sheet_ancestor
end type
end forward

global type w_history from w_sheet_ancestor
int X=133
int Y=337
int Width=2657
int Height=1245
boolean TitleBar=true
string Title="Account Activity Purged to History"
long BackColor=79741120
string Icon="CASHTRAK.ICO"
end type
global w_history w_history

event ct_sort;call w_sheet_ancestor::ct_sort;/*  Display a sort dialog and sort the datawindow  */
string ls_sort_arg

SetNull ( ls_sort_arg )

If dw_1.SetSort ( ls_sort_arg ) > 0 Then
	dw_1.Sort ( )
End If 
end event

event ct_filter;call w_sheet_ancestor::ct_filter;/*  Display a filter dialog and filter the datawindow  */
string ls_filter_arg

SetNull ( ls_filter_arg )

If dw_1.SetFilter ( ls_filter_arg ) > 0 Then
	dw_1.Filter ( )
End If 
end event

event open;call w_sheet_ancestor::open;/*  Retrieve the data  */
dw_1.Retrieve ( ) 
end event

on w_history.create
call w_sheet_ancestor::create
end on

on w_history.destroy
call w_sheet_ancestor::destroy
end on

event ct_print;call w_sheet_ancestor::ct_print;/*  Print the datawindow  */
dw_1.Print ( ) 
end event

event ct_menu_enable;call w_sheet_ancestor::ct_menu_enable;/*  Enable / Disable Menu Options  */
im_curr_menu.m_maintain.m_sort.enabled = ab_state
im_curr_menu.m_maintain.m_filter.enabled = ab_state
end event

type dw_1 from w_sheet_ancestor`dw_1 within w_history
int X=23
int Y=21
int Width=2497
int Height=993
string DataObject="d_history"
boolean Border=false
BorderStyle BorderStyle=StyleBox!
boolean HScrollBar=true
boolean VScrollBar=true
end type

