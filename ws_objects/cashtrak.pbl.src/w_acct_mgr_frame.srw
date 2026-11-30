$PBExportHeader$w_acct_mgr_frame.srw
$PBExportComments$Account Manager MDI Frame
forward
global type w_acct_mgr_frame from Window
end type
type mdi_1 from mdiclient within w_acct_mgr_frame
end type
type mditbb_1 from tabbedbar within w_acct_mgr_frame
end type
type mdirbb_1 from ribbonbar within w_acct_mgr_frame
end type
end forward

global type w_acct_mgr_frame from Window
int X=1
int Y=1
int Width=1093
int Height=825
boolean TitleBar=true
string Title="CashTrak Account Manager"
string MenuName="m_frame_menu"
boolean ControlMenu=true
boolean MinBox=true
boolean MaxBox=true
boolean Resizable=true
WindowState WindowState=maximized!
WindowType WindowType=mdihelp!
event ct_testopen ( )
event ct_resetmenu ( )
mdi_1 mdi_1
mditbb_1 mditbb_1
mdirbb_1 mdirbb_1
end type
global w_acct_mgr_frame w_acct_mgr_frame

type variables
w_check_detail iw_sheets_open []
s_accounts istr_acct_statements []
w_statement iw_statement
ud_recurring iud_recurring
ud_checks_due iud_checks_due
end variables

forward prototypes
public subroutine of_calc_recurring ()
end prototypes

event ct_testopen;m_frame_menu lm_curr_menu

/*  This event is fired if the user indicated on
    initial setup that they wanted to view accounts  */
lm_curr_menu = this.menuid
lm_curr_menu.m_maint.m_accounts.TriggerEvent ( Clicked! )
end event

event ct_resetmenu;m_frame_menu lm_menu
w_sheet_ancestor lw_sheet

/*  Get a reference to the active sheet  */
lw_sheet = this.GetActiveSheet ( ) 

/*  If no sheets are open, then disable certain menu options
    that might have been enabled by an open sheet  */
If Not IsValid ( lw_sheet ) Then
	lm_menu = this.MenuId
	lm_menu.m_file.m_print.enabled = FALSE
	lm_menu.m_file.m_printpreview.enabled = FALSE
	lm_menu.m_maintain.m_add.enabled = FALSE
	lm_menu.m_maintain.m_delete.enabled = FALSE
	lm_menu.m_maintain.m_update.enabled = FALSE
	lm_menu.m_maintain.m_undelete.enabled = FALSE
	lm_menu.m_maintain.m_sort.enabled = FALSE
	lm_menu.m_maintain.m_filter.enabled = FALSE
End If
end event

public subroutine of_calc_recurring ();/*  Determine if any recurring payments are now due  */
string ls_pay_date, ls_freq, ls_this_day
long ll_i, ll_max, ll_new
int li_dd, li_mm, li_yy, li_thisdd, li_compmm, li_compyy, li_days, li_times
date ld_comp, ld_high, ld_last, ld_low, ld_post
s_check_info lstr_check_info
m_frame_menu lm_curr_menu

SetPointer ( HourGlass! ) 

this.SetMicroHelp ( "Checking for Activity Due ... " ) 

/*  Create the datastores to hold the recurring activity
    and retrieve the data  */
iud_recurring = CREATE ud_recurring 
iud_checks_due = CREATE ud_checks_due
iud_recurring.SetTransObject ( SQLCA ) 
iud_checks_due.SetTransObject ( SQLCA ) 
/*  Get all recurring payment records  */
iud_recurring.Retrieve ( ) 
ll_max 		= iud_recurring.RowCount ( ) 

/*  Setup the comparison dates  */
ld_comp 		= Today ( )
li_thisdd 	= Day ( Today ( ) )
li_mm 		= Month ( Today ( ) )
li_yy 		= Year (Today ( ) )
li_compmm 	= li_mm
li_compyy 	= li_yy

/*  Loop thru all the rows and determine if a payment is
    due based on today's date  */
FOR ll_i = 1 to ll_max

	li_times = 0
	/*  Get the frequency and first pay date  */
	ls_freq     = iud_recurring.GetItemString ( ll_i, "frequency" )	
	ls_pay_date = iud_recurring.GetItemString ( ll_i, "pay_date1")

	/*  Loop thru this 2 times since some recurring payments, like
	    Bi-Monthly have two paydates  */
	TRY_SECOND:
	li_times++

	/*  Setup the date comparisons based on the frequency of payment  */
	CHOOSE CASE ls_freq

		/*  Weekly frequency  */
		CASE "W"						
			ls_this_day = DayName (Today())
			/*  Weekly is stored as Mon, Tue, etc ...  */
			If Upper ( Left ( DayName (Today()), 3 ) ) <> Upper ( ls_pay_date ) Then 
				Continue
			End IF

		/*  Monthly & Bi-Monthly  */
		CASE "M", "B"				
			If IsNumber ( ls_pay_date ) Then 
				li_dd = Integer ( ls_pay_date )
			Else
				Continue
			End If

			li_compmm 	= li_mm
			li_compyy 	= li_yy
			/*  Monthly/Bi-Monthly is stored as day of month - 
			    Adjust for carryover to next year or next month  */
			If li_thisdd > li_dd and li_thisdd > 15 Then
				li_compmm = li_mm + 1
				If li_compmm > 12 then
					li_compmm = 1
					li_compyy = li_yy + 1
				Else
					li_compyy = li_yy
				End If
			End If

		/*  Semi-Annual & Annual  */
		CASE "S", "Y"				
			/*  Semi-Annual / Annual is stored as month/day.  */
			li_compmm = Integer ( Left ( ls_pay_date, 2 ) )
			li_dd = Integer ( Mid ( ls_pay_date, 4, 2 ) )
			/*  Adjust for carryover into next year  */
			If li_mm > li_compmm Then
				li_compyy = li_yy +1 
			Else
				li_compyy = li_yy 
			End If

	END CHOOSE


	/*  NOW SEE IF THE RECURRING ACTIVITY IS DUE  */

	/*  Get the last date that was posted as a payment  */
	ld_last = iud_recurring.GetItemDate ( ll_i, "last_posting_date" ) 
	/*  Get the number of days to notify before and after due date  */
	li_days = iud_recurring.GetItemNumber ( ll_i, "notification_days" )	

	/*  Now make the comparisons to see if the payment is due  */
	If ls_freq <> "W" Then 
		ld_post = Date ( li_compyy, li_compmm, li_dd )
		ld_high = RelativeDate ( ld_post, li_days ) 
		ld_low = RelativeDate ( ld_post, (li_days * -1) ) 

		If (ld_comp < ld_low) Or (ld_comp > ld_high) Then
			If li_times = 1 and (ls_freq = "S" or ls_freq = "B") Then	
				ls_pay_date = iud_recurring.GetItemString ( ll_i, "pay_date2" )
				/*  For Bi-Monthly and Semi-Annual, Check the second date  */
				GOTO try_second		
			Else
				Continue
			End If 
		End If 

		If (ld_last >= ld_low) Then
			If li_times = 1 and (ls_freq = "S" or ls_freq = "B") Then	
				ls_pay_date = iud_recurring.GetItemString ( ll_i, "pay_date2" )
				/*  For Bi-Monthly and Semi-Annual, Check the second date  */
				GOTO try_second
			Else
				Continue
			End If 
		End If
	End If
	
	If ls_freq = "W" Then
		ld_post = Today ( ) 
		If ld_last = ld_post Then 
			Continue
		End If
	End If
 
	/*  RECURRING PAYMENT IS DUE IF IT DROPS DOWN TO HERE  */

	/*  Add a row to the checks due datawindow and
       add the appropriate data  */
	ll_new = iud_checks_due.InsertRow (0) 
	iud_checks_due.SetItem ( ll_new, "posting_date", ld_post ) 
	iud_checks_due.SetItem ( ll_new, "recurring_row", ll_i ) 
	iud_recurring.SetItem ( ll_i, "last_posting_date", ld_post ) 

	lstr_check_info.acct_code = iud_recurring.GetItemString ( ll_i, "account_code")
	lstr_check_info.post_type = iud_recurring.GetItemString ( ll_i, "post_type")

	iud_checks_due.SetItem ( ll_new, "account_code", lstr_check_info.acct_code)
	iud_checks_due.SetItem ( ll_new, "post_type", lstr_check_info.post_type)
	iud_checks_due.SetItem ( ll_new, "exp_category1", iud_recurring.GetItemString ( ll_i, "exp_category1" ) )
	iud_checks_due.SetItem ( ll_new, "exp_category2", iud_recurring.GetItemString ( ll_i, "exp_category2" ) )
	iud_checks_due.SetItem ( ll_new, "description", iud_recurring.GetItemString ( ll_i, "description" ) )

	lstr_check_info = &
			f_change_sign ( iud_recurring.GetItemDecimal ( ll_i, "trans_amount"), &
				lstr_check_info.acct_code, lstr_check_info.post_type )

	iud_checks_due.SetItem ( ll_new, "trans_amount", lstr_check_info.post_amt )
	iud_checks_due.SetItem ( ll_new, "exp_amount", lstr_check_info.exp_amt ) 

NEXT

/*  Get the menu reference  */
lm_curr_menu = this.menuid

/*  Did any payments show up as due ?  */
If iud_checks_due.RowCount () > 0 Then
	this.SetMicroHelp ( "You have new activity now due." ) 
	If MessageBox ( "Recurring Payments", &
		"You have activity that is now due. You may review the activity now~r" + &
		"or you may select Activity Due from the menu at any time to review later.~r" + &
		"Select 'Yes' to view activity now.", Information!, &
		YesNo!, 2 ) = 1 Then
		/*  Open the Checks Due Sheet  */
		OpenSheet ( w_checks_due, this, 0, Original!)
	End If
	/*  Enable the menu option  */
	lm_curr_menu.m_posting.m_activitydue.enabled = TRUE
Else
	/*  Disable the menu option  */
	lm_curr_menu.m_posting.m_activitydue.enabled = FALSE
	this.SetMicroHelp ( "Ready" ) 
End If 
end subroutine

on w_acct_mgr_frame.create
if this.MenuName = "m_frame_menu" then this.MenuID = create m_frame_menu
this.mdi_1=create mdi_1
this.mditbb_1=create mditbb_1
this.mdirbb_1=create mdirbb_1
this.Control[]={ this.mdi_1,&
this.mditbb_1,&
this.mdirbb_1}
end on

on w_acct_mgr_frame.destroy
if IsValid(MenuID) then destroy(MenuID)
destroy(this.mdi_1)
destroy(this.mditbb_1)
destroy(this.mdirbb_1)
end on

event open;/*  Change the frame title to display the owner's name  */
this.Title = "CashTRACK - Financial Manager for " + &
		gstr_name_address.first_name 	+ " " + &
		gstr_name_address.middle_i 	+ " " + &
		gstr_name_address.last_name

/*  Determine if there is any activity due at this time  */
of_calc_recurring ( ) 

/*  If first time running the app, if the user
    indicated to setup account definitions, 
    then open the Account Maintenance sheet  */
If  gi_first_time = 1 Then
    this.Post Event ct_testopen ( ) 
End If 
end event

event closequery;/*  Destroy the datastores  */
DESTROY iud_checks_due
DESTROY iud_recurring
end event

type mdi_1 from mdiclient within w_acct_mgr_frame
long BackColor=281067712
end type

type mditbb_1 from tabbedbar within w_acct_mgr_frame
int X=0
int Y=0
int Width=0
int Height=104
end type

type mdirbb_1 from ribbonbar within w_acct_mgr_frame
int X=0
int Y=0
int Width=0
int Height=596
end type

