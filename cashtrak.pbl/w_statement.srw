//objectcomments Checking, Savings, Credit Card, Loan Statements
forward
global type w_statement from w_updateable_sheet_ancestor
end type
type cb_deposit from commandbutton within w_statement
end type
type st_title from statictext within w_statement
end type
end forward

type ws_acct_detail from structure
    string acct_name
    string acct_num
    decimal {2} acct_balance
end type

global type w_statement from w_updateable_sheet_ancestor
int X=50
int Y=336
int Width=2898
int Height=1164
boolean TitleBar=true
string Title=""
long BackColor=16316403
boolean ToolBarVisible=false
string Icon="DOCUMENT.ICO"
event ct_resort ( )
cb_deposit cb_deposit
st_title st_title
end type
global w_statement w_statement

type variables
long il_row_mod = 0
s_check_info istr_check_detail
decimal {2} ic_start_balance
end variables

forward prototypes
public subroutine wf_null_window (string as_acct)
public function ws_acct_detail wf_get_acct_name (string as_acct_code_arg)
public subroutine wf_find_last_chg (date ad_post_date, string as_chk_no, string as_trans_no, string as_desc)
end prototypes

event ct_resort;call w_updateable_sheet_ancestor::ct_resort;long curr_row 
date ld_post_date
string ls_chkno, ls_transno, ls_desc

curr_row = dw_1.GetRow ( ) 

/*  Get the values of the current row.  These will be used to 
    find that same row, after the datawindow has been sorted  */
ld_post_date	= dw_1.GetItemDate   ( curr_row, "posting_date" )
ls_chkno			= dw_1.GetItemString ( curr_row, "check_number" )
ls_transno		= dw_1.GetItemString ( curr_row, "trans_number" ) 
ls_desc			= dw_1.GetItemString ( curr_row, "description" ) 

/*  Sort the datawindow  */
dw_1.SetSort ( "posting_date A, check_number A, trans_number A, description A" )
dw_1.Sort ( )

/*  Find the original row and scroll to it  */
wf_find_last_chg ( ld_post_date, ls_chkno, ls_transno, ls_desc ) 
end event

public subroutine wf_null_window (string as_acct);int li_array_size, li_x

/*  Determine the number of open statement windows  */
li_array_size = UpperBound ( w_acct_mgr_frame.istr_acct_statements ) 

FOR li_x = 1 to li_array_size
	If w_acct_mgr_frame.istr_acct_statements[li_x].acct_type = as_acct Then
		/*  If an open window matches the passed account, then null the
		    window reference - it is closing  */
		SetNull ( w_acct_mgr_frame.istr_acct_statements[li_x].acct_type )
    End If 
NEXT 
end subroutine

public function ws_acct_detail wf_get_acct_name (string as_acct_code_arg);ws_acct_detail lstr_detail
string ls_win_title

/*  Get the name of the selected account and
    the starting balance from the database  */
SELECT	check_codes.code_display,
			check_codes.acct_number, 
			check_codes.acct_balance  
  INTO 	:lstr_detail.acct_name,
			:lstr_detail.acct_num,
			:lstr_detail.acct_balance
  FROM   check_codes 
 WHERE 	( check_codes.code_category = 'ACCT' ) 
   AND 	( check_codes.code_value = :as_acct_code_arg )   ;

If SQLCA.SqlCode <> 0 Then
	Messagebox ( "Account Name Error", SQLCA.SqlErrText ) 
	SetNull ( ls_win_title ) 
End If

/*  Set an appropriate icon for the window when minimized
    based on the type of account  */
CHOOSE CASE Left ( as_acct_code_arg, 2 ) 
	CASE "CH" 
		this.icon = "check.ico"
	CASE "SA" 
		this.icon = "save.ico"
	CASE "CC" 
		this.icon = "cc.ico"
	CASE "LO" 
		this.icon = "loan.ico"
END CHOOSE

Return lstr_detail
end function

public subroutine wf_find_last_chg (date ad_post_date, string as_chk_no, string as_trans_no, string as_desc);string ls_find_exp 
long ll_found_row

/*  Find the last row that was changed,
    scroll to it and highlight  */

/*  Create the Find expression  */
ls_find_exp = "posting_date = Date(~"" + String ( ad_post_date, "mm/dd/yy") + "~")" + &
				" and check_number = ~""		+ as_chk_no		+ "~"" +	&
				" and trans_number = ~""		+ as_trans_no	+ "~"" +	&
				" and description = ~""			+ as_desc		+ "~""

ll_found_row = dw_1.Find ( ls_find_exp, 1, dw_1.RowCount ( ) ) 

dw_1.ScrollToRow ( ll_found_row ) 
dw_1.SelectRow ( 0, FALSE ) 
dw_1.SelectRow ( ll_found_row, TRUE )
end subroutine

event open;call super::open;ws_acct_detail lstr_detail
string ls_rtn_code, ls_acct_text
long ll_currrow, ll_scrollrow
int	li_len

this.Post Event ct_postopen ( ) 

/*  Get the passed argument  */
li_len = Pos ( Message.StringParm, "~t", 1 ) - 1 
istr_check_detail.acct_code = Trim ( Left ( Message.StringParm, li_len ) )

/*  The format for the amount column is different depending on 
    depending on account type  */
If	Left ( istr_check_detail.acct_code, 3 ) = "CHK"	&
Or	Left ( istr_check_detail.acct_code, 3 ) = "LOA" Then 
	dw_1.SetFormat ( "trans_amount", "$###,##0.00;($###,##0.00);zero;null" )
	dw_print.SetFormat ( "trans_amount", "+$###,##0.00;$###,##0.00;zero;null" )
End If 

/*  Get the account name and starting balance  */
lstr_detail = wf_get_acct_name ( istr_check_detail.acct_code )

/*  Set the window title to reflect the account chosen  */
If IsNull ( lstr_detail.acct_name ) Then
	this.Title = this.Title + &
		Mid ( Message.StringParm, 4, Len ( Message.StringParm ) - 2 )
Else
	this.Title = lstr_detail.acct_name
End If 

st_title.Text = this.Title
IF Left(istr_check_detail.acct_code, 2) = "CH" OR Left(istr_check_detail.acct_code, 2) = "SA" THEN cb_deposit.Show()
ic_start_balance = lstr_detail.acct_balance

/*  Put the account number in the statement datawindow  */
dw_1.Object.acct_num.Text = lstr_detail.acct_num
dw_print.Object.acct_num.Text = lstr_detail.acct_num

/*  Retrieve the data  */
this.Event ct_retrieve ( ) 

/*  Position at the bottom of the statement, plus a little ( 10 items )  */
ll_currrow = dw_1.RowCount ( )
IF ll_currrow > 9 THEN
	ll_scrollrow = ll_currrow - 9 
ELSE
	ll_scrollrow = 1
END IF
dw_1.SelectRow ( ll_currrow, TRUE )
dw_1.ScrollToRow ( ll_scrollrow )

/*  Setup the print datawindow using shared data  */
dw_1.ShareData ( dw_print ) 
end event

event resize;/*  Override the ancestor's resize script
    Resize the datawindow whenever the window's size changes  */
dw_print.Resize ( this.WorkSpaceWidth  ( ), this.WorkSpaceHeight ( ) - dw_print.y)
dw_1.Move(st_title.X, st_title.Y + st_title.Height + 24)
dw_1.Resize(this.WorkSpaceWidth() - 160, this.WorkSpaceHeight() - dw_1.y - 26)
cb_deposit.Move(this.WorkSpaceWidth() - 610, 49)
st_title.Width = this.WorkSpaceWidth() - 795
end event

on close;call w_updateable_sheet_ancestor::close;/*  Call the function to remove this window
    reference from the display  */
wf_null_window ( istr_check_detail.acct_code )
end on

event ct_delete;/*  Override the ancestor script  */
decimal {2} ld_chg_value
dwitemstatus ldws_status

il_curr_row = dw_1.GetRow ( ) 

/*  Get the description of the row to be deleted  */
is_desc = dw_1.GetItemString ( il_curr_row, "description" ) 

/*  Now call the ancestor script  */
CALL super::ct_delete

/*  Reset the value in the first row.   This will
    force the balances to be recalculated just as
    though the an itemchanged had occured.  */
If dw_1.RowCount ( ) > 0 Then
	/*  Preserve the item status  */
	ldws_status = dw_1.GetItemStatus ( 1, 0, Primary! )
	/*  Get the value  */
	ld_chg_value = dw_1.GetItemDecimal ( 1, "trans_amount" ) 
	/*  Set the value  */
	dw_1.SetItem ( 1, "trans_amount", ld_chg_value ) 
	/*  Restore the item status  */
	dw_1.SetItemStatus ( 1, 0, Primary!, ldws_status ) 
End If 
end event

event ct_retrieve;call w_updateable_sheet_ancestor::ct_retrieve;long ll_num_rows

/*  Prompt the user if they have not yet saved their changes  */
dw_1.AcceptText ( ) 

If dw_1.ModifiedCount ( ) > 0 &
Or dw_1.DeletedCount ( ) > 0 Then
	this.Event ct_update ( ) 
End If 

/*  Retrieve the data for the selected account  */
ll_num_rows = dw_1.Retrieve ( istr_check_detail.acct_code )

/*  Check the retrieve results  */
If  ll_num_rows = 0 Then
    MessageBox ( "Retrieve Error", "No data found for account selected") 
    Return
ElseIf ll_num_rows < 0 Then
    MessageBox ( "Retrieve Error", "Contact your DBA") 
    this.SetFocus ( )	
End If 
end event

on ct_update;call w_updateable_sheet_ancestor::ct_update;w_acct_mgr_frame.SetMicroHelp ( "Ready" ) 
end on

event ct_insert;/*  An insert here means you have to know what type of activity
    the user desires, do popup a menu to ask for the posting type  */
im_curr_menu.m_posting.PopMenu ( PointerX(), PointerY () ) 
end event

on w_statement.create
int li_current
call super::create
this.cb_deposit=create cb_deposit
this.st_title=create st_title
li_current=UpperBound(this.Control)
this.Control[li_current + 1]=this.cb_deposit
this.Control[li_current + 2]=this.st_title
end on

on w_statement.destroy
destroy(this.cb_deposit)
destroy(this.st_title)
call super::destroy
end on

event ct_undelete;call w_updateable_sheet_ancestor::ct_undelete;/*  Resort the data and scroll to
    the last row changed  */
this.Post Event ct_resort ( ) 
end event

event ct_print;call w_updateable_sheet_ancestor::ct_print;/*  Print the datawindow  */
dw_print.Print ( ) 
end event

event ct_menu_enable;call w_updateable_sheet_ancestor::ct_menu_enable;/*  Enable / Disable Menu Options  */
im_curr_menu.m_file.m_print.enabled = ab_state
im_curr_menu.m_file.m_printpreview.enabled = ab_state
im_curr_menu.m_maintain.m_sort.enabled = ab_state
im_curr_menu.m_maintain.m_filter.enabled = ab_state
end event

type dw_print from w_updateable_sheet_ancestor`dw_print within w_statement
int X=0
int Y=0
int Width=2784
int Height=1088
string DataObject="d_statement_print"
boolean HScrollBar=true
boolean VScrollBar=true
end type

type dw_1 from w_updateable_sheet_ancestor`dw_1 within w_statement
int X=80
int Y=222
int Width=2843
int Height=880
string DataObject="d_statement"
boolean Border=false
boolean HScrollBar=true
BorderStyle BorderStyle=StyleBox!
end type

event dw_1::doubleclicked;call w_updateable_sheet_ancestor`dw_1::doubleclicked;il_curr_row = dw_1.GetRow ( )

/*  Set the passing structure to values from the clicked row  */
istr_check_detail.post_date	= dw_1.GetItemDate     ( il_curr_row, "posting_date" )
istr_check_detail.chk_no		= dw_1.GetItemString	  ( il_curr_row, "check_number" )
istr_check_detail.trans_no		= dw_1.GetItemString	  ( il_curr_row, "trans_number" )
istr_check_detail.descript		= dw_1.GetItemString	  ( il_curr_row, "description" )
istr_check_detail.post_amt		= dw_1.GetItemDecimal  ( il_curr_row, "trans_amount" )
istr_check_detail.post_type	= dw_1.GetItemString	  ( il_curr_row, "post_type" )

/*  Prepare the title of the detail window  */
CHOOSE CASE istr_check_detail.post_type
	CASE "C" 
		istr_check_detail.option = "Check Detail"
	CASE "D" 
		istr_check_detail.option = "Deposit Detail"
	CASE "W" 
		istr_check_detail.option = "Withdrawal Detail"
	CASE "P" 
		istr_check_detail.option = "Payment Detail"
END CHOOSE

/*  Open the detail for the row selected and retrieve the row  */
OpenSheetWithParm ( w_check_detail, istr_check_detail, &
						 w_acct_mgr_frame, 0, Original!)

w_check_detail.Event ct_retrieve ( ) 
end event

event dw_1::clicked;call w_updateable_sheet_ancestor`dw_1::clicked;/*  Highlight the clicked row  */
If row > 0 Then
	this.SelectRow ( 0, FALSE )
	this.SelectRow ( row, TRUE )
End If
end event

event dw_1::itemchanged;call w_updateable_sheet_ancestor`dw_1::itemchanged;decimal {2} lc_chg_amt

CHOOSE CASE dwo.Name 

	CASE "posting_date" 
		/*  When the date changes, resequence the data  */
		Parent.Post Event ct_resort ( ) 

	CASE "trans_amount"
		/*  When the amount changes, also update the 'Exp_Amount'
		    which is used for analysis  */
		lc_chg_amt = Dec ( this.GetText () ) 
		If  Left ( istr_check_detail.acct_code, 2 ) = "CC" 	&
		And istr_check_detail.post_type = "C" Then
			 this.SetItem ( row, "exp_amount", lc_chg_amt )
		Else 
			 this.SetItem ( row, "exp_amount", lc_chg_amt * -1 )
		End If 

END CHOOSE
end event

type cb_deposit from commandbutton within w_statement
int X=2240
int Y=49
int Width=530
int Height=96
int TabOrder=8
boolean Visible=false
int TextSize=-11
string FaceName="Microsoft YaHei UI"
string Text="＋ 新增存款"
end type

event clicked;
m_frame_menu lm_menu
lm_menu = w_acct_mgr_frame.MenuID
lm_menu.m_posting.m_deposits.TriggerEvent(Clicked!)
end event

type st_title from statictext within w_statement
int X=80
int Y=28
int Width=2100
int Height=170
long BackColor=16316403
long TextColor=3025172
int TextSize=-22
int Weight=700
string FaceName="Microsoft YaHei UI"
end type
