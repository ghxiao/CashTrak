$PBExportHeader$w_cash_advantage.srw
$PBExportComments$View your personal Financial Statement
forward
global type w_cash_advantage from w_sheet_ancestor
end type
end forward

global type w_cash_advantage from w_sheet_ancestor
int X=576
int Y=392
int Width=2533
int Height=1576
boolean TitleBar=true
string Title="Personal Financial Statement"
long BackColor=1090519039
string Icon="Cashtrak.ico"
end type
global w_cash_advantage w_cash_advantage

on w_cash_advantage.create
call w_sheet_ancestor::create
end on

on w_cash_advantage.destroy
call w_sheet_ancestor::destroy
end on

event open;call super::open;long ll_num_rows
string ls_modstring, ls_first, ls_mi, ls_last

SetPointer ( HourGlass! ) 

/*  Modify the statement title  */
ls_first = ProfileString ( gs_inifile, "address", "firstname", "" )
ls_mi 	= ProfileString ( gs_inifile, "address", "middlei", "" )
ls_last  = ProfileString ( gs_inifile, "address", "lastname", "")
ls_modstring = "statement_title.Text = 'Personal Financial Statement for " + "~r~n" + ls_first + &
			" " + ls_mi + " " + ls_last + "'"
dw_1.Modify ( ls_modstring ) 

/*  Turn off redrawing until the datawindow
    has completed all its calculations  */
dw_1.SetReDraw ( FALSE ) 
/*  Retrieve the data  */
ll_num_rows = dw_1.Retrieve (  )
/*  Refresh the group information  */
dw_1.GroupCalc ( ) 
/*  All done, redraw the datawindow  */
dw_1.SetReDraw ( TRUE )

/*  Check the retrieve results  */
If  ll_num_rows = 0 Then
    MessageBox ( "Retrieve Error", "No data found cash advantage") 
    Return
ElseIf ll_num_rows < 0 Then
    MessageBox ( "Retrieve Error", "Contact your DBA") 
    Close ( this ) 
    Return
End If 
end event

event ct_print;call w_sheet_ancestor::ct_print;/*  Print the datawindow  */
dw_1.Print ( ) 
end event

event resize;call w_sheet_ancestor::resize;/*  Override ancestor resize script.
    Resize the datawindow whenever the window size changes  */
dw_1.Resize ( this.WorkSpaceWidth  ( ), &
              this.WorkSpaceHeight ( ) - dw_1.y )
end event

type dw_1 from w_sheet_ancestor`dw_1 within w_cash_advantage
int X=0
int Y=0
int Width=2432
int Height=1360
string DataObject="d_cash_advantage"
boolean Border=false
BorderStyle BorderStyle=StyleBox!
boolean HScrollBar=true
boolean VScrollBar=true
end type

event dw_1::retrieveend;call w_sheet_ancestor`dw_1::retrieveend;/*  The calculations for this datawindow
    cannot be handled entirely by the datawindow object, 
    so perform some additional calculations after the data is retrieved  */
long ll_rows, ll_i
string ls_acct, ls_prior_acct
decimal {2} ldec_debt_bal, ldec_asset_bal, ldec_amt, ldec_start

/*  Calculate the total debt and asset balances  */
SetPointer ( HourGlass! ) 

ll_rows = this.RowCount ( )

/*  Loop thru all the rows  */
FOR ll_i = 1 to ll_rows
 	/*  Get the account and expense amount  */
	ls_acct = this.GetItemString ( ll_i, "check_detail_account_code" ) 
	ldec_amt  = this.GetItemDecimal ( ll_i, "check_detail_trans_amount" ) 

	If ls_acct <> ls_prior_acct Then
		/*  Account has changed, so get the starting balance  */
		ls_prior_acct = ls_acct
		ldec_start = this.GetItemDecimal ( ll_i, "start_balance" )
		/*  Credit Card and Loans are "Debt" accounts  */
		If Left ( ls_acct, 2 ) = "CC" &
		Or Left ( ls_acct, 2 ) = "LO" Then
			ldec_debt_bal = ldec_debt_bal + ldec_start
		Else
			/*  Checking and Savings are "Asset" accounts  */
			ldec_asset_bal = ldec_asset_bal + ldec_start
		End If
	End If

	If Left ( ls_acct, 2 ) = "CC" &
	Or Left ( ls_acct, 2 ) = "LO" Then
		ldec_debt_bal = ldec_debt_bal + ldec_amt
	Else
		ldec_asset_bal = ldec_asset_bal + ldec_amt
	End If

NEXT 

/*  Set the total debt and asset values  */
this.SetItem ( ll_i - 1, "tot_debt", ldec_debt_bal ) 
this.SetItem ( ll_i - 1, "tot_asset", ldec_asset_bal )
end event

