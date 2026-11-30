$PBExportHeader$w_account_maint.srw
$PBExportComments$Maintain Account Detail
forward
global type w_account_maint from w_updateable_sheet_ancestor
end type
end forward

global type w_account_maint from w_updateable_sheet_ancestor
int X=65
int Y=537
int Width=2762
int Height=909
boolean TitleBar=true
string Title="Code Table Maintenance For "
string Icon="CODES.ICO"
end type
global w_account_maint w_account_maint

type variables
string is_code_argument
int ii_last_chk=0, ii_last_sav=0
int ii_last_cc=0, ii_last_loan=0
end variables

forward prototypes
public function string wf_max_watcom (string as_acct)
public function string wf_max_sybase (string as_acct)
public function string wf_max_oracle (string as_acct)
public function string wf_max_informix (string as_acct)
public function string wf_max (string as_acct)
end prototypes

public function string wf_max_watcom (string as_acct);/*  Perform the WatCom-specific SQL to
    extract the largest value used to date  */
string ls_max

SELECT max(check_codes.code_value )  
  INTO :ls_max
  FROM check_codes  
 WHERE ( check_codes.code_category = 'ACCT' ) 
   AND ( substr(check_codes.code_value, 1, 2) = :as_acct ) ;

Return ls_max
end function

public function string wf_max_sybase (string as_acct);/*  Perform the Sybase-specific SQL to
    extract the largest value used to date  */
string ls_max
 
SELECT max(check_codes.code_value )  
  INTO :ls_max
  FROM check_codes  
 WHERE ( check_codes.code_category = 'ACCT' ) 
   AND ( substring(check_codes.code_value, 1, 2) = :as_acct ) ;
 
Return ls_max
end function

public function string wf_max_oracle (string as_acct);/*  Perform the Oracle-specific SQL to
    extract the largest value used to date  */
string ls_max

SELECT max(check_codes.code_value )  
  INTO :ls_max
  FROM check_codes  
 WHERE ( check_codes.code_category = 'ACCT' ) 
   AND ( substr(check_codes.code_value, 1, 2) = :as_acct ) ;
 
Return ls_max
end function

public function string wf_max_informix (string as_acct);/*  Perform the Informix-specific SQL to
    extract the largest value used to date  */ 
string ls_max

SELECT max(check_codes.code_value )  
  INTO :ls_max
  FROM check_codes  
 WHERE ( check_codes.code_category = 'ACCT' ) 
   AND ( check_codes.code_value [1,2] = :as_acct )
	GROUP BY check_codes.code_category ;
  
Return ls_max
end function

public function string wf_max (string as_acct);/*  Call the appropriate function,
    depending on the connected DBMS, to extract the
    largest value used to date  */
string ls_max
int li_last_num

CHOOSE CASE Left ( Lower ( SQLCA.DBMS), 3 ) 

	CASE "odb" 
		ls_max = wf_max_watcom ( as_acct ) 

	CASE "syb", "syc" 
		ls_max = wf_max_sybase ( as_acct ) 

	CASE "ora", "or7" 
		ls_max = wf_max_oracle ( as_acct )
 
	CASE "inf", "in5"
		ls_max = wf_max_informix ( as_acct ) 

END CHOOSE

Return String ( ls_max ) 
end function

event open;call w_updateable_sheet_ancestor::open;/*  Get the passed parameter  */
is_code_argument = Left ( Message.StringParm, 4 ) 

/*  Modify the title to reflect the option chosen
    and call the event to retrieve the data  */
this.Title = this.Title + &
		Mid ( Message.StringParm, 6, Len ( Message.StringParm ) - 5 )

this.Event ct_retrieve ( ) 
end event

event ct_delete;long ll_count
int li_rc
string ls_curr_code

il_curr_row = dw_1.GetRow ( ) 

/*  Get the description of the current item  */
is_desc = dw_1.GetItemString ( il_curr_row, "code_display" ) 
ls_curr_code = dw_1.GetItemString ( il_curr_row, "code_value" ) 

/*  Make sure there are no activity items attached to this
    account.  This is the foreign key to the check detail.  */
SELECT  count(check_detail.account_code)  
  INTO  :ll_count
  FROM check_detail  
 WHERE check_detail.account_code = :ls_curr_code  ;

If	ll_count > 0 Then
	/*  Activity is attached, cannot delete this item  */
	li_rc = MessageBox ( "Referential Integrity Error", is_desc + " has activity items.~n" + &
		"You must delete these items or ~"Purge to History~" " + &
		"before~ndeleting the account definition!", &
		StopSign!, Ok! ) 
	Return 
Else
 	/*  No activity, call the ancestor code to delete  */
	CALL super::ct_delete
End If 

end event

on resize;/*  Resize the datawindow whenever the window's size changes  */
dw_1.Resize ( dw_1.Width, this.WorkSpaceHeight ( ) - dw_1.y - 20 )
end on

on ct_retrieve;call w_updateable_sheet_ancestor::ct_retrieve;/*  Retrieve the data for the
    specific code type  */
dw_1.Retrieve ( is_code_argument )
end on

on ct_insert;call w_updateable_sheet_ancestor::ct_insert;/*  Set the code category automatically  */
dw_1.SetItem ( il_new_row , "code_category", is_code_argument )
end on

on w_account_maint.create
call w_updateable_sheet_ancestor::create
end on

on w_account_maint.destroy
call w_updateable_sheet_ancestor::destroy
end on

event ct_menu_enable;call w_updateable_sheet_ancestor::ct_menu_enable;/*  Enable or Disable applicable menu items  */
im_curr_menu.m_maintain.m_sort.enabled = ab_state
im_curr_menu.m_maintain.m_filter.enabled = ab_state
end event

type dw_1 from w_updateable_sheet_ancestor`dw_1 within w_account_maint
int X=1
int Y=1
int Width=2679
int Height=673
string DataObject="d_accounts"
BorderStyle BorderStyle=StyleRaised!
boolean HScrollBar=false
end type

event dw_1::itemchanged;call w_updateable_sheet_ancestor`dw_1::itemchanged;string ls_set_value, ls_last_value
int li_last_num=0

/*  For each type of account, get the highest number entered to date.
    Increment by 1 and create a new code.  */
If dwo.Name = "code_value" Then 

	 CHOOSE CASE data 

		CASE "Checking"
			ls_last_value = wf_max ( 'CH' ) 
			If	SQLCA.SqlCode = 0 Then
				li_last_num = Integer ( Mid(ls_last_value, 4, Len (ls_last_value) - 3 ))
			End If
			/*  Compare the last number in the database to the last number
			    used this session and take the higher of the two  */
			If	ii_last_chk < li_last_num Then ii_last_chk = li_last_num
			ii_last_chk++
			ls_set_value = "CHK" + string (ii_last_chk, "00" )

		CASE "Savings"
			ls_last_value = wf_max ( 'SA' ) 
			If SQLCA.SqlCode = 0 Then 
				li_last_num = Integer ( Mid(ls_last_value, 4, Len (ls_last_value) - 3 ))
			End If
			/*  Compare the last number in the database to the last number
			    used this session and take the higher of the two  */
			If ii_last_sav < li_last_num Then ii_last_sav = li_last_num
			ii_last_sav++
			ls_set_value = "SAV" + string (ii_last_sav, "00" )

		CASE "Credit Card"
			ls_last_value = wf_max ( 'CC' ) 
			If SQLCA.SqlCode = 0 Then 
				li_last_num = Integer ( Mid(ls_last_value, 3, Len (ls_last_value) - 2 ))
			End If
			/*  Compare the last number in the database to the last number
			    used this session and take the higher of the two  */
			If ii_last_cc < li_last_num Then	ii_last_cc = li_last_num
			ii_last_cc++
			ls_set_value = "CC" + string (ii_last_cc, "00" )

		CASE "Loan"
			ls_last_value = wf_max ( 'LO' ) 
			If SQLCA.SqlCode = 0 Then 
				li_last_num = Integer ( Mid(ls_last_value, 5, Len (ls_last_value) - 4 ))
			End If
			/*  Compare the last number in the database to the last number
			    used this session and take the higher of the two  */
			If ii_last_loan < li_last_num Then ii_last_loan = li_last_num
			ii_last_loan++
			ls_set_value = "LOAN" + string (ii_last_loan, "00" )

	END CHOOSE

	this.SetItem ( this.GetRow(), "code_value", ls_set_value )
	Return 2
	
End If
end event

event dw_1::itemerror;call w_updateable_sheet_ancestor`dw_1::itemerror;/*  The value in this column is being programmatically set,
    so bypass any validation error messages  */
If dwo.Name = "code_value" Then 
	Return 2
End If
end event

