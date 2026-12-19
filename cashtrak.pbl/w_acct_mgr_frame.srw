//objectcomments Account Manager MDI Frame
forward
global type w_acct_mgr_frame from Window
end type
type mdi_1 from mdiclient within w_acct_mgr_frame
end type
type mditbb_1 from tabbedbar within w_acct_mgr_frame
end type
type mdirbb_1 from ribbonbar within w_acct_mgr_frame
end type
type rbb_workbench from ribbonbar within w_acct_mgr_frame
end type
end forward

global type w_acct_mgr_frame from Window
int X=1
int Y=1
int Width=1093
int Height=825
boolean TitleBar=true
string Title="CashTrak 账户管理"
string MenuName="m_frame_menu"
boolean ControlMenu=true
boolean MinBox=true
boolean MaxBox=true
boolean Resizable=true
WindowState WindowState=maximized!
WindowType WindowType=mdi!
boolean TabbedView=true
boolean MaximizeAllTabbedSheets=true
boolean ToolBarVisible=false
event ct_testopen ( )
event ct_resetmenu ( )
event ue_ribbon_context ( )
mdi_1 mdi_1
mditbb_1 mditbb_1
mdirbb_1 mdirbb_1
rbb_workbench rbb_workbench
end type
global w_acct_mgr_frame w_acct_mgr_frame

type variables
w_check_detail iw_sheets_open []
s_accounts istr_acct_statements []
w_statement iw_statement
w_demo_overview iw_overview
boolean ib_classic_menu
ud_recurring iud_recurring
ud_checks_due iud_checks_due
end variables

forward prototypes
public subroutine of_calc_recurring ()
public function integer of_open_account (string as_account)
public subroutine of_open_overview ()
public subroutine of_ribbon_layout ()
public subroutine of_ribbon_command (string as_command)
public subroutine of_show_classic_menu (boolean ab_show)
private subroutine of_enable_ribbon_button (string as_tag, boolean ab_enabled)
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

this.SetMicroHelp ( "正在检查到期事项…" )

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
	this.SetMicroHelp ( "有新的到期事项。" )

	/*  Enable the menu option  */
	lm_curr_menu.m_posting.m_activitydue.enabled = TRUE
Else
	/*  Disable the menu option  */
	lm_curr_menu.m_posting.m_activitydue.enabled = FALSE
	this.SetMicroHelp ( "就绪" )
End If 
end subroutine

public function integer of_open_account (string as_account);long ll_index, ll_last, ll_slot
string ls_arg
w_statement lw_statement

IF IsNull(as_account) THEN RETURN -1
as_account = Trim(as_account)
IF as_account = "" THEN RETURN -1

ll_last = UpperBound(istr_acct_statements)
ll_slot = ll_last + 1
FOR ll_index = 1 TO ll_last
    lw_statement = istr_acct_statements[ll_index].acct_window
    IF IsValid(lw_statement) THEN
        IF istr_acct_statements[ll_index].acct_type = as_account THEN
            iw_statement = lw_statement
            lw_statement.BringToTop = TRUE
            lw_statement.SetFocus()
            RETURN 1
        END IF
    ELSE
        ll_slot = ll_index
    END IF
NEXT

ls_arg = as_account + "~t" + as_account
IF OpenSheetWithParm(lw_statement, ls_arg, this, 0, Original!) <> 1 THEN RETURN -1
istr_acct_statements[ll_slot].acct_type = as_account
istr_acct_statements[ll_slot].acct_window = lw_statement
iw_statement = lw_statement
RETURN 1
end function

public subroutine of_open_overview ();
IF IsValid(iw_overview) THEN
    iw_overview.BringToTop = TRUE
    iw_overview.SetFocus()
ELSE
    OpenSheet(iw_overview, this, 0, Original!)
END IF
end subroutine

public subroutine of_show_classic_menu (boolean ab_show);m_frame_menu lm_menu
long ll_i

lm_menu = this.MenuID
FOR ll_i = 1 TO UpperBound(lm_menu.Item)
    lm_menu.Item[ll_i].Visible = ab_show
NEXT
ib_classic_menu = ab_show
of_ribbon_layout()
end subroutine

public subroutine of_ribbon_layout ();long ll_ribbon
IF NOT IsValid(rbb_workbench) THEN RETURN
IF NOT rbb_workbench.Visible THEN RETURN

ll_ribbon = rbb_workbench.Height
rbb_workbench.Move(WorkSpaceX(), WorkSpaceY())
rbb_workbench.Width = WorkSpaceWidth()
mdi_1.Move(WorkSpaceX(), WorkSpaceY() + ll_ribbon)
mdi_1.Resize(WorkSpaceWidth(), Max(0, WorkSpaceHeight() - ll_ribbon))
end subroutine

public subroutine of_ribbon_command (string as_command);m_frame_menu lm_menu
window lw_sheet
string ls_account

lm_menu = this.MenuID
CHOOSE CASE as_command
    CASE "overview"
        of_open_overview()
    CASE "accounts"
        lm_menu.m_file.m_open.TriggerEvent(Clicked!)
    CASE "analysis"
        lm_menu.m_information.m_graphformat.TriggerEvent(Clicked!)
    CASE "history"
        lm_menu.m_history.m_displayhistory1.TriggerEvent(Clicked!)
    CASE "payees"
        lm_menu.m_maint.m_payees.TriggerEvent(Clicked!)
    CASE "due"
        IF lm_menu.m_posting.m_activitydue.Enabled THEN &
            lm_menu.m_posting.m_activitydue.TriggerEvent(Clicked!)
    CASE "deposit", "withdrawal", "check"
        ls_account = Left(lm_menu.mf_find_statement(), 2)
        IF ls_account <> "CH" AND ls_account <> "SA" THEN RETURN
        CHOOSE CASE as_command
            CASE "deposit"
                lm_menu.m_posting.m_deposits.TriggerEvent(Clicked!)
            CASE "withdrawal"
                lm_menu.m_posting.m_withdrawals.TriggerEvent(Clicked!)
            CASE "check"
                IF ls_account = "CH" THEN lm_menu.m_posting.m_checks.TriggerEvent(Clicked!)
        END CHOOSE
    CASE "close-sheet"
        lw_sheet = GetActiveSheet()
        IF IsValid(lw_sheet) THEN Close(lw_sheet)
    CASE "classic-menu"
        of_show_classic_menu(NOT ib_classic_menu)
END CHOOSE
end subroutine

private subroutine of_enable_ribbon_button (string as_tag, boolean ab_enabled);ribbonlargebuttonitem lr_button
IF rbb_workbench.GetItemByTag(as_tag, lr_button) = 1 THEN
    IF lr_button.Enabled <> ab_enabled THEN
        lr_button.Enabled = ab_enabled
        rbb_workbench.SetLargeButton(lr_button.ItemHandle, lr_button)
    END IF
END IF
end subroutine

event ue_ribbon_context;ribbonsmallbuttonitem lr_close
m_frame_menu lm_menu
string ls_account
window lw_sheet
IF NOT IsValid(rbb_workbench) THEN RETURN
IF NOT rbb_workbench.Visible THEN RETURN
lm_menu = this.MenuID
ls_account = Left(lm_menu.mf_find_statement(), 2)
of_enable_ribbon_button("deposit", ls_account = "CH" OR ls_account = "SA")
of_enable_ribbon_button("withdrawal", ls_account = "CH" OR ls_account = "SA")
of_enable_ribbon_button("check", ls_account = "CH")
of_enable_ribbon_button("due", lm_menu.m_posting.m_activitydue.Enabled)
lw_sheet = GetActiveSheet()
IF rbb_workbench.GetItemByTag("close-sheet", lr_close) = 1 THEN
    lr_close.Enabled = IsValid(lw_sheet)
    rbb_workbench.SetSmallButton(lr_close.ItemHandle, lr_close)
END IF
end event

event resize;
of_ribbon_layout()
end event

on w_acct_mgr_frame.create
if this.MenuName = "m_frame_menu" then this.MenuID = create m_frame_menu
this.mdi_1=create mdi_1
this.mditbb_1=create mditbb_1
this.mdirbb_1=create mdirbb_1
this.rbb_workbench=create rbb_workbench
this.Control[]={ this.mdi_1,&
this.mditbb_1,&
this.mdirbb_1,&
this.rbb_workbench}
end on

on w_acct_mgr_frame.destroy
if IsValid(MenuID) then destroy(MenuID)
destroy(this.mdi_1)
destroy(this.mditbb_1)
destroy(this.mdirbb_1)
destroy(this.rbb_workbench)
end on

event open;/*  Change the frame title to display the owner's name  */
this.Title = "CashTrak 财务工作台"
IF rbb_workbench.ImportFromXMLFile(GetCurrentDirectory() + "\ui\cashtrak-ribbon.xml") = 1 THEN
    rbb_workbench.Show()
    of_show_classic_menu(FALSE)
END IF

/*  Keep due activities available from the menu without interrupting the demo. */
of_calc_recurring ( )
of_open_overview()
this.Post Event ue_ribbon_context()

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

type rbb_workbench from ribbonbar within w_acct_mgr_frame
int X=0
int Y=0
int Width=3960
int Height=560
boolean AutosizeHeight=false
boolean Visible=false
int TextSize=-10
string FaceName="Microsoft YaHei UI"
event ue_large_command ( long itemhandle )
event ue_small_command ( long itemhandle )
end type

event ue_large_command(long itemhandle);ribbonlargebuttonitem lr_button
IF this.GetLargeButton(itemhandle, lr_button) = 1 THEN Parent.of_ribbon_command(lr_button.Tag)
end event

event ue_small_command(long itemhandle);ribbonsmallbuttonitem lr_button
IF this.GetSmallButton(itemhandle, lr_button) = 1 THEN Parent.of_ribbon_command(lr_button.Tag)
end event
