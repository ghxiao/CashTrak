$PBExportHeader$w_updateable_sheet_ancestor.srw
$PBExportComments$Ancestor to all Updateable Sheets ... inherited from w_sheet_ancestor
forward
global type w_updateable_sheet_ancestor from w_sheet_ancestor
end type
end forward

global type w_updateable_sheet_ancestor from w_sheet_ancestor
int X=667
int Y=260
int Width=1842
int Height=972
long BackColor=79741120
string Icon="CASHTRAK.ICO"
event ct_insert ( )
event ct_delete ( )
event ct_sort ( )
event ct_filter ( )
event ct_update ( )
event ct_retrieve ( )
event ct_undelete ( )
event ct_postopen ( )
event ct_split_payment ( )
event ct_menu_enable ( boolean ab_state )
end type
global w_updateable_sheet_ancestor w_updateable_sheet_ancestor

type variables
long il_curr_row, il_new_row
string is_desc
boolean ib_changed
end variables

event ct_insert;/*  Insert a new row and scroll to it  */
il_new_row = dw_1.InsertRow ( 0 ) 
dw_1.ScrollToRow ( il_new_row ) 
end event

event ct_delete;int li_rc

If IsNull ( is_desc ) Then is_desc = " "

/*  Prompt the user for confirmation and delete the current row  */
If il_curr_row > 0 Then 
	li_rc = Messagebox ( "Delete Selected", + &
			"Are you sure you wish to delete item ~r~n~"" + is_desc + "~"?", &
			StopSign!, YesNoCancel! )
	If li_rc = 1 Then 
		dw_1.DeleteRow ( il_curr_row ) 
	End If 
End If

/*  Enable / Disable Delete option  */
im_curr_menu.m_maintain.m_undelete.enabled = ( dw_1.DeletedCount ( ) > 0 )
end event

event ct_sort;/*  Display a sort dialog and sort the datawindow  */
string ls_sort_arg

SetNull ( ls_sort_arg )

If	dw_1.SetSort ( ls_sort_arg ) > 0 Then
	dw_1.Sort ( )
End If 
end event

event ct_filter;/*  Display a filter dialog and filter the datawindow  */
string ls_filter_arg

SetNull ( ls_filter_arg )

If dw_1.SetFilter ( ls_filter_arg ) > 0 Then
	dw_1.Filter ( )
End If 
end event

event ct_update;int li_rc

/*  Update the database  */
li_rc = dw_1.Update ( )

/*  Check the update results  */
If li_rc = 1 Then
	COMMIT using SQLCA ;
	ib_changed = TRUE
	/*  Beep for success  */
	Beep ( 1 ) 
	w_acct_mgr_frame.SetMicroHelp ( "DataBase Updated" ) 
Else
	ROLLBACK using SQLCA ;
	w_acct_mgr_frame.SetMicroHelp ( "DataBase Rolled Back" ) 
	ib_changed = FALSE
End If 
end event

event ct_undelete;long ll_restored
string ls_msg

/*  If no deleted rows, show message and get out  */
If	dw_1.DeletedCount ( ) = 0 Then 
	MessageBox ( "Un-Delete Error", "There are no deleted rows", Information!, Ok! ) 
	Return
End If 

/*  Open a window to display the delete buffer  */
OpenWithParm ( w_delete_buffer, dw_1 ) 

/*  Get the count of the rows restored  */
ll_restored = Message.DoubleParm

/*  Show a message  */
If ll_restored = 1 Then 
	ls_msg = "1 row was restored" 
Else
	ls_msg = String ( ll_restored ) + " rows were restored" 
End If 

MessageBox ( "UnDelete Status", ls_msg, Information!, Ok! ) 

/*  Enable / Disable Undelete Menu Option  */
im_curr_menu.m_maintain.m_undelete.enabled = ( dw_1.DeletedCount ( ) > 0 )
end event

event ct_menu_enable;call w_sheet_ancestor::ct_menu_enable;/*  Enable / Disable Menu Options  */
im_curr_menu.m_maintain.m_add.enabled = ab_state
im_curr_menu.m_maintain.m_delete.enabled = ab_state
im_curr_menu.m_maintain.m_update.enabled = ab_state
im_curr_menu.m_file.m_close.enabled = ab_state

/*  Only enable the undelete, if there is something to do  */
If ab_state = TRUE Then
	im_curr_menu.m_maintain.m_undelete.enabled = ( dw_1.DeletedCount ( ) > 0 )
Else
	im_curr_menu.m_maintain.m_undelete.enabled = ab_state
End If
end event

event closequery;/*  Prompt the user to save changes  */
int li_rc

dw_1.AcceptText ( ) 

If dw_1.ModifiedCount ( ) > 0 Or dw_1.DeletedCount ( ) > 0 Then
	li_rc = MessageBox ( "Closing " + this.title, + &
			"Do you want to save changes?", Question!, YesNoCancel! )
	If li_rc = 1 Then 
		this.Event ct_update ( ) 
	ElseIf li_rc = 2 Then
		ib_changed = FALSE
		Return
	Else 
		Message.ReturnValue = 1
	End If 
End If 
end event

on w_updateable_sheet_ancestor.create
call w_sheet_ancestor::create
end on

on w_updateable_sheet_ancestor.destroy
call w_sheet_ancestor::destroy
end on

type dw_print from w_sheet_ancestor`dw_print within w_updateable_sheet_ancestor
int X=969
int Y=124
end type

type dw_1 from w_sheet_ancestor`dw_1 within w_updateable_sheet_ancestor
int X=18
int Y=8
boolean HScrollBar=true
boolean VScrollBar=true
end type

event dw_1::dberror;call w_sheet_ancestor`dw_1::dberror;/*  On certain errors, display your own error
    message instead of the cryptic database message  */
If sqldbcode = -198 Then
	MessageBox ( "CashTRAK Error", "You cannot delete codes when checks are attached.")
	Return 1
ElseIf sqldbcode = -193 Then 
	MessageBox ( "CashTRAK Error", "The primary key for the table is not unique.  Please choose~r~nanother primary key value for this entry")
	Return 1
End If
end event

