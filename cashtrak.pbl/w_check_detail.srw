//objectcomments Check, Deposit, WithDrawal, Payment Detail
forward
global type w_check_detail from w_updateable_sheet_ancestor
end type
type cb_save_deposit from commandbutton within w_check_detail
end type
type cb_close_deposit from commandbutton within w_check_detail
end type
end forward

shared variables
string ss_acct_code
end variables

global type w_check_detail from w_updateable_sheet_ancestor
int X=69
int Width=2757
int Height=1092
boolean TitleBar=true
string Title=""
long BackColor=1090519039
string Icon="NEWCHK.ICO"
cb_save_deposit cb_save_deposit
cb_close_deposit cb_close_deposit
end type
global w_check_detail w_check_detail

type variables
string is_test_neg
s_check_info istr_check_info
int ii_next
string is_color
end variables

forward prototypes
public subroutine wf_modify_name ()
public subroutine wf_refresh_dddws (string as_which_table)
public subroutine wf_change_colors ()
public function w_statement wf_find_acct (string as_sel_acct)
end prototypes

public subroutine wf_modify_name ();/*  Modify the name and address text in the datawindow
    object from the name and address structure  */
string ls_mod_string, ls_line

/*  Set the Initial Insignia  */
ls_mod_string = "initial.Text='" + Left ( gstr_name_address.last_name, 1 ) + "' "

/*  Set the Name line  */
ls_line = gstr_name_address.first_name	+ " " + & 
          gstr_name_address.middle_i	+ " " + &
          gstr_name_address.last_name
ls_mod_string = ls_mod_string + "line1.Text='" + ls_line + "' "

/*  Set the Address line  */
ls_mod_string = ls_mod_string + "line2.Text='" + gstr_name_address.street + "' "

/*  Set the City/State/Zip line  */
ls_line = gstr_name_address.city 	+ ", " + & 
          gstr_name_address.state	+ "  " + & 
          gstr_name_address.zip
ls_mod_string = ls_mod_string + "line3.Text='" + ls_line + "'"

dw_1.Modify ( ls_mod_string )
end subroutine

public subroutine wf_refresh_dddws (string as_which_table);/*  Refresh the DropDownDataWindows with new
    data if any code tables were changes since
    this window was first opened  */
datawindowchild ldwc_to_refresh

/*  Determine which code table (passed on function argument)
    has changed and get a child reference to the DropDownDataWindow  */
CHOOSE CASE as_which_table
	CASE "NAME"
		dw_1.GetChild ( "description", ldwc_to_refresh )
	CASE "EXP1"
		dw_1.GetChild ( "exp_category1",ldwc_to_refresh )
	CASE "EXP2"
		dw_1.GetChild ( "exp_category2", ldwc_to_refresh )
	CASE "ACCT"
		dw_1.GetChild ( "acct_code", ldwc_to_refresh )
END CHOOSE

/*  Re-Retrieve the child datawindow  */
ldwc_to_refresh.SetTransObject ( SQLCA ) 
ldwc_to_refresh.Retrieve ( )
end subroutine

public subroutine wf_change_colors ();/*  Change the background color of all objects on the datawindow
    plus the detail band from the name and address structure  */

dw_1.Object.DataWindow.Detail.Color			= is_color
dw_1.Object.initial.BackGround.Color		= is_color
dw_1.Object.line1.BackGround.Color			= is_color
dw_1.Object.line2.BackGround.Color			= is_color
dw_1.Object.line3.BackGround.Color			= is_color
dw_1.Object.chk_text.BackGround.Color		= is_color
dw_1.Object.trans_txt.BackGround.Color		= is_color
dw_1.Object.dte_txt.BackGround.Color		= is_color
dw_1.Object.title_txt.BackGround.Color		= is_color
dw_1.Object.pay_txt.BackGround.Color		= is_color
dw_1.Object.memo_txt.BackGround.Color		= is_color
dw_1.Object.exp1_txt.BackGround.Color		= is_color
dw_1.Object.exp2_txt.BackGround.Color		= is_color
dw_1.Object.post_txt.BackGround.Color		= is_color
dw_1.Object.tax_exempt.BackGround.Color	= is_color
dw_1.Object.words.BackGround.Color			= is_color
end subroutine

public function w_statement wf_find_acct (string as_sel_acct);/*  Determine if there is an open statement window for
    this account.  If there is, then save the window
    reference in order to refresh its data when this
    window closes.  */
int li_array_size, li_x
w_statement lw_acct_win

/*  Determine the number of open statement windows  */
li_array_size = UpperBound ( w_acct_mgr_frame.istr_acct_statements ) 

SetNull ( lw_acct_win ) 
FOR li_x = 1 to li_array_size
	/*  Is one of the open statements for this account?  */
	If w_acct_mgr_frame.istr_acct_statements[li_x].acct_type = as_sel_acct Then
		lw_acct_win =w_acct_mgr_frame.istr_acct_statements[li_x].acct_window
	End If 
NEXT 

Return lw_acct_win 
end function

on w_check_detail.create
int li_current
call w_updateable_sheet_ancestor::create
this.cb_save_deposit=create cb_save_deposit
this.cb_close_deposit=create cb_close_deposit
li_current=UpperBound(this.Control)
this.Control[li_current + 1]=this.cb_save_deposit
this.Control[li_current + 2]=this.cb_close_deposit
end on

on w_check_detail.destroy
destroy(this.cb_save_deposit)
destroy(this.cb_close_deposit)
call w_updateable_sheet_ancestor::destroy
end on

event closequery;call super::closequery;w_statement lw_acct_win
date ld_post_date
string ls_chk_no, ls_trans_no, ls_desc

/*  Remove this window reference from the window array  */
SetNull ( w_acct_mgr_frame.iw_sheets_open[ii_next] ) 

/*  Find the active account statement, refresh its
    data and then scroll to the changed row  */
If	ib_changed = TRUE Then 
	If dw_1.RowCount () > 0 Then 
		/*  Find the statement window  */
		lw_acct_win = wf_find_acct ( istr_check_info.acct_code ) 
		If IsValid ( lw_acct_win ) Then 
			ld_post_date	= dw_1.GetItemDate    ( dw_1.GetRow(), "posting_date" )
			ls_chk_no		= dw_1.GetItemString  ( dw_1.GetRow(), "check_number" )
			ls_trans_no		= dw_1.GetItemString  ( dw_1.GetRow(), "trans_number" )
			ls_desc			= dw_1.GetItemString  ( dw_1.GetRow(), "description" )
			/*  Call event to retrieve new data  */
			lw_acct_win.Dynamic Event ct_retrieve ( ) 
			/*  Scroll to the changed row  */
			lw_acct_win.wf_find_last_chg ( ld_post_date, ls_chk_no, ls_trans_no, ls_desc ) 
		End If 
	End If
	ib_changed = FALSE
End If 
end event

event open;call w_updateable_sheet_ancestor::open;/*  Save the reference to this window in an array.
    This reference is used to refresh dddw child
    datawindows if code tables are updated  */
ii_next = UpperBound ( w_acct_mgr_frame.iw_sheets_open ) + 1
w_acct_mgr_frame.iw_sheets_open[ii_next] = this 

/*  Get the passed structure  */
istr_check_info = Message.PowerObjectParm

/*  Change the dataobject depending on the posting type passed  */
CHOOSE CASE istr_check_info.post_type
	
	CASE "C"												//  Check
		this.icon = "newchk.ico"
		dw_1.DataObject = "d_check_detail"
		is_color = String ( gstr_name_address.check_background )
	
	CASE "D"												//  Deposit
		this.icon = "deposit.ico"
		dw_1.DataObject = "d_deposit_detail"
		is_color = String(RGB(40, 47, 58))
        this.BackColor = RGB(40, 47, 58)
        cb_save_deposit.Show()
        cb_close_deposit.Show()

	CASE "W"												//  Withdrawal
		this.icon = "withdraw.ico"
		dw_1.DataObject = "d_withdraw_detail"
		is_color = String ( gstr_name_address.withdraw_background )	

	CASE "P"												//  Payment
		this.icon = "payment.ico"
		dw_1.DataObject = "d_payment_detail"
		is_color = String ( gstr_name_address.payment_background )	

END CHOOSE

/*  Change the title to reflect the activity  */
this.Title = istr_check_info.option

dw_1.SetTransObject ( SQLCA )

/*  Change the form's background color  */
wf_change_colors ( ) 

/*  Change the Name & Address on the form  */
wf_modify_name ( ) 

IF istr_check_info.post_type = "D" THEN
    dw_1.Move(80, 58)
    dw_1.Resize(this.WorkSpaceWidth() - 160, 945)
END IF
this.Post Event ct_postopen ( )  
end event

event resize;/*  Override ancestor resize script.
    Resize the datawindow whenever the window's size changes  */
IF istr_check_info.post_type = "D" THEN
    dw_1.Move(80, 58)
    dw_1.Resize(this.WorkSpaceWidth() - 160, 945)
    RETURN
END IF
dw_1.Resize ( this.WorkSpaceWidth  ( ), &
		        this.WorkSpaceHeight ( ) - dw_1.y)
end event

event ct_menu_enable;call w_updateable_sheet_ancestor::ct_menu_enable;/*  Enable / Disable menu options  */
im_curr_menu.m_posting.m_splitpayment.Enabled = ab_state
end event

event ct_split_payment;call w_updateable_sheet_ancestor::ct_split_payment;/*  Take this posting and duplicate an entry in another account.
    For example, if you write a check to pay your creditcard, the
   split will create a payment on your creditcard account  */
string ls_acct_choice
string ls_chk_no, ls_trans_no, ls_post_date, ls_desc
string ls_trans_amount, ls_exp_amount, ls_memo 
long ll_curr_row
decimal {2} lc_trans_amount

ll_curr_row = dw_1.GetRow ()

/*  Open an account choice window for the split account  */
Open ( w_all_accounts ) 

/*  Get the split account chosen  */
ls_acct_choice = Message.StringParm 

/*  Get the description of the account  */
ls_desc = "Split Payment from " + &
		dw_1.Describe ( "Evaluate('LookUpDisplay(acct_code)'," + String ( ll_curr_row ) + ")")

/*  Create the new entry in the split account chosen  */
If ls_acct_choice <> "" Then 
	ls_post_date 		= String ( dw_1.GetItemDate ( ll_curr_row, "posting_date" ), "yyyy-mm-dd" )
	ls_chk_no 			= dw_1.GetItemString ( ll_curr_row, "check_number" )
	ls_trans_no 		= dw_1.GetItemString ( ll_curr_row, "trans_number" )
	ls_memo 				= dw_1.GetItemString ( ll_curr_row, "memo_fld" )
	lc_trans_amount 	= dw_1.GetItemDecimal ( ll_curr_row, "trans_amount" )
	ls_trans_amount 	= String ( lc_trans_amount, "######.00" )

	/*  SQL Insert Statement  */
	INSERT INTO	check_detail  
				 ( account_code,   
					balance_type,   
					exp_category1,   
					exp_category2,   
					posting_date,   
					check_number,   
					trans_number,   
					description,   
					trans_amount,   
					exp_amount,   
					memo_fld,   
					post_type,   
					tax_exempt )  
  VALUES (		:ls_acct_choice,   
       		   'N',   
					'X',   
					'XX',   
					:ls_post_date,   
					:ls_chk_no,   
					:ls_trans_no,   
					:ls_desc,   
					:ls_trans_amount,   
					:ls_trans_amount,   
					:ls_memo,   
					'P',   
					'N' )  ;

	/*  Check the insert results  */
	If SQLCA.SQLCode <> 0 Then 
		MessageBox ( "Attempt to Split Payment Failed", SQLCA.SQLErrText ) 
	End If 

End If
end event

event ct_postopen;call w_updateable_sheet_ancestor::ct_postopen;/*  Show the datawindow after all modifications
    for name/address and color are made  */
dw_1.visible = TRUE
dw_1.SetFocus ( ) 
end event

event ct_filter;/*  Override ancestor script - Can't filter this datawindow  */
MessageBox ( "Filter Error", "Option not available for this window" ) 
end event

event ct_sort;/*  Override ancestor script - Can't filter this datawindow  */
MessageBox ( "Sort Error", "Option not available for this window" ) 
end event

event ct_delete;/*  Override ancestor script  */
il_curr_row = dw_1.GetRow ( ) 

/*  Get the description of the row to be deleted  */
is_desc = dw_1.GetItemString ( il_curr_row, "description" ) 

/*  Call the ancestor script  */
CALL super::ct_delete
end event

event ct_update;/*  Override the ancestor script  */
long ll_row=1
int li_col=1
string ls_column

dw_1.AcceptText ( ) 

/*  Look for required columns that may not have been filled in  */
DO UNTIL ll_row = 0 
	dw_1.FindRequired ( Primary!, ll_row, li_col, ls_column, FALSE ) 
	If ll_row <> 0 Then
		MessageBox ( "Validation Error", ls_column + " cannot be blank", &
			Information!, Ok! ) 
		dw_1.ScrollToRow ( ll_row ) 
		dw_1.SetColumn ( ls_column ) 
		Return
	End If
LOOP

/*  Call the ancestor script  */
Call super::ct_update
end event

event ct_retrieve;call w_updateable_sheet_ancestor::ct_retrieve;long ll_num_rows

/*  Retrieve the detail for the specified arguments  */
ll_num_rows = dw_1.Retrieve (													&
		istr_check_info.acct_code,	istr_check_info.post_date,			&
		istr_check_info.chk_no,		istr_check_info.trans_no,			&
		istr_check_info.descript,	istr_check_info.post_amt )

/*  Check the retrieve results  */
If	ll_num_rows = 0 Then
	MessageBox ( "Retrieve Error", "The item selected was not found.") 
	Return
ElseIf ll_num_rows < 0 Then
	MessageBox ( "Retrieve Error", "Contact your DBA") 
	Return
End If 
end event

event ct_insert;call w_updateable_sheet_ancestor::ct_insert;/*  If no account code is set, then use the
    last account assigned for this form  */
If istr_check_info.acct_code = "" Then
	istr_check_info.acct_code = ss_acct_code
Else
	ss_acct_code = istr_check_info.acct_code 
End If

/*  Set the account code in the new row  */
dw_1.SetItem ( il_new_row, "acct_code", istr_check_info.acct_code ) 
dw_1.SetColumn ( "check_number" ) 

/*  Reset the update status flags in case the user
    cancels this without making any additional changes  */
dw_1.SetItemStatus ( il_new_row, 0, Primary!, NotModified! ) 
dw_1.SetItemStatus ( il_new_row, 0, Primary!, New! ) 
end event

type dw_print from w_updateable_sheet_ancestor`dw_print within w_check_detail
string DataObject="d_check_detail"
end type

type dw_1 from w_updateable_sheet_ancestor`dw_1 within w_check_detail
int X=0
int Y=0
int Width=2683
int Height=960
boolean Visible=false
string DataObject="d_check_detail"
boolean Border=false
BorderStyle BorderStyle=StyleBox!
boolean HScrollBar=false
boolean VScrollBar=false
end type

event dw_1::itemchanged;call w_updateable_sheet_ancestor`dw_1::itemchanged;string ls_column
boolean lb_is_neg
s_check_info lstr_check_info

lb_is_neg = FALSE
ls_column = dwo.Name

/*  Change checks, withdrawals and payments
    amount to be negative, so that calculations
    for the account balance will be done properly.
    This allows the user to create a posting in a
    logical fashion.  */

CHOOSE CASE ls_column

	CASE "trans_amount"
		/*  The user just changed the amount, so reverse the sign
		    and set it back to the column  */
		lstr_check_info = &
			f_change_sign ( Dec(this.GetText()), istr_check_info.acct_code, istr_check_info.post_type )
      is_test_neg = String ( lstr_check_info.post_amt, "-###,###.00" ) 
	   this.SetItem ( row, "exp_amount", lstr_check_info.exp_amt )
      this.SetItem ( row, ls_column, lstr_check_info.post_amt )
	   Return 2 

	CASE "posting_date" 
		/*  Save changed date in the structure for refreshing statements  */
		istr_check_info.post_date = Date ( this.GetText ( ) )

	CASE "check_number" 
		/*  Save changed check # in the structure for refreshing statements  */
		istr_check_info.chk_no = this.GetText ( )

	CASE "trans_number" 
		/*  Save changed trans # in the structure for refreshing statements  */
		istr_check_info.trans_no = this.GetText ( )

	CASE "description" 
		/*  Save changed description in the structure for refreshing statements  */
		istr_check_info.descript = this.GetText ( )

	CASE "acct_code" 
		/*  Save changed account code in the structure for refreshing statements  */
		istr_check_info.acct_code = this.GetText ( )
		ss_acct_code = istr_check_info.acct_code

END CHOOSE
end event

event dw_1::dberror;call w_updateable_sheet_ancestor`dw_1::dberror;/*  If this is a duplicate row, then display
    a descriptive error, instead of the cryptic database error.  */
If sqldbcode = -196 Then 
	MessageBox ( Parent.Title + " Error", "This item has already been entered.")
	Return 1
	/*  Primary Key missing  */
ElseIf sqldbcode = -194 Then 
	MessageBox ( Parent.Title + " Error", "An account must be entered")
	this.SetColumn ( "acct_code" )
	Return 1
End If
end event

type cb_save_deposit from commandbutton within w_check_detail
int X=2050
int Y=1038
int Width=470
int Height=96
int TabOrder=8
boolean Visible=false
int TextSize=-11
string FaceName="Microsoft YaHei UI"
string Text="保存存款"
end type

event clicked;
Parent.ib_changed = FALSE
Parent.Event ct_update()
IF Parent.ib_changed THEN Close(Parent)
end event

type cb_close_deposit from commandbutton within w_check_detail
int X=2535
int Y=1038
int Width=300
int Height=96
int TabOrder=8
boolean Visible=false
int TextSize=-11
string FaceName="Microsoft YaHei UI"
string Text="关闭"
end type

event clicked;
Close(Parent)
end event
