//objectcomments Shows recurring activity that has come due for posting selection
forward
global type w_checks_due from w_updateable_sheet_ancestor
end type
end forward

global type w_checks_due from w_updateable_sheet_ancestor
int Width=2907
int Height=752
boolean TitleBar=true
string Title="Checks Due"
string Icon="Question!"
end type
global w_checks_due w_checks_due

event ct_update;long ll_rows, ll_i
boolean lb_is_due

ll_rows = dw_1.RowCount () 

/*  Loop thru all the rows and set the row update status
    based on the "pay_it" checkbox choice".
    This will cause the checks due to be entered as 
    activity in the account statement upon update  */
FOR ll_i = 1 to ll_rows
	/*  'Pay-It' checkbox is unchecked  */
	If dw_1.GetItemString ( ll_i, "pay_it" ) <> "Y" Then
		dw_1.SetItemStatus ( ll_i, 0, Primary!, NotModified!) 
		w_acct_mgr_frame.iud_recurring.SetItemStatus ( dw_1.GetItemNumber ( ll_i, "recurring_row"), &
			0, Primary!, NotModified!)
	Else
		/*  'Pay-It' checkbox is checked  */
		dw_1.SetItemStatus ( ll_i, 0, Primary!, NewModified!) 
		lb_is_due = TRUE
		w_acct_mgr_frame.iud_recurring.SetItemStatus ( dw_1.GetItemNumber ( ll_i, "recurring_row"), &
			0, Primary!, DataModified!)
	End If
NEXT

/*  Update the datawindow, thus creating the account entries  */
If dw_1.Update ( ) = 1 Then 
	If w_acct_mgr_frame.iud_recurring.Update () = 1 Then 
		Commit using SQLCA;
   	w_acct_mgr_frame.SetMicroHelp ( "DataBase Updated" ) 
	Else
		ROLLBACK using SQLCA ;
    	w_acct_mgr_frame.SetMicroHelp ( "DataBase Rolled Back" ) 
	End If
Else
    ROLLBACK using SQLCA ;
    w_acct_mgr_frame.SetMicroHelp ( "DataBase Rolled Back" ) 
End If 

/*  Enable / Disable the menu option  */
im_curr_menu.m_posting.m_activitydue.enabled = lb_is_due
w_acct_mgr_frame.Post Event ue_ribbon_context()
end event

event open;call w_updateable_sheet_ancestor::open;/*  Share the data with the datastore  */
w_acct_mgr_frame.iud_checks_due.ShareData ( dw_1 ) 
end event

event closequery;long ll_rows, ll_i
int li_rc

ll_rows = dw_1.RowCount () 
 
dw_1.AcceptText ( ) 

FOR ll_i = 1 to ll_rows
	/*  Make sure that the update status flags are properly set  */
	If dw_1.GetItemString ( ll_i, "pay_it" ) <> "Y" Then
		dw_1.SetItemStatus ( ll_i, 0, Primary!, NotModified! ) 
		w_acct_mgr_frame.iud_recurring.SetItemStatus ( dw_1.GetItemNumber ( ll_i, "recurring_row") , &
			0, Primary!, NotModified!)
	End If
NEXT

/*  Prompt the user if they have not yet saved changes  */
If	dw_1.ModifiedCount ( ) > 0 Or dw_1.DeletedCount ( ) > 0 Then
	li_rc = MessageBox ( "Closing " + this.title, + &
		"Do you want to save changes?", Question!, YesNoCancel! )
	If	li_rc = 1 Then 
		this.Event ct_update ( ) 
	ElseIf li_rc = 2 Then
		ib_changed = FALSE
		Return
	Else 
		Message.ReturnValue = 1
	End If 
End If 
end event

on w_checks_due.create
call super::create
end on

on w_checks_due.destroy
call super::destroy
end on

event ct_menu_enable;call super::ct_menu_enable;/*  Enable / Disable menu options  */
im_curr_menu.m_maintain.m_add.enabled = Not ab_state
im_curr_menu.m_maintain.m_delete.enabled = Not ab_state
im_curr_menu.m_maintain.m_undelete.enabled = Not ab_state
im_curr_menu.m_maintain.m_sort.enabled = Not ab_state
im_curr_menu.m_maintain.m_filter.enabled = Not ab_state
end event

type dw_print from w_updateable_sheet_ancestor`dw_print within w_checks_due
int X=658
int Y=1032
end type

type dw_1 from w_updateable_sheet_ancestor`dw_1 within w_checks_due
int Y=16
int Width=2807
int Height=564
string DataObject="d_checks_due"
boolean Border=false
BorderStyle BorderStyle=StyleBox!
boolean LiveScroll=false
end type

event dw_1::itemchanged;call w_updateable_sheet_ancestor`dw_1::itemchanged;s_check_info lstr_check_info

If dwo.Name = "trans_amount" Then
	/*  Reverse the sign to reflect its true value  */
	lstr_check_info = &
			f_change_sign ( Dec ( this.GetText ( ) ),  &
								 this.GetItemString ( this.GetRow ( ), "account_code" ), &
								 this.GetItemString ( this.GetRow ( ), "post_type" ) )
	this.SetItem ( this.GetRow ( ), "exp_amount", lstr_check_info.exp_amt ) 
	this.SetItem ( this.GetRow ( ), "trans_amount", lstr_check_info.post_amt ) 
	Return 2

End If 
end event

