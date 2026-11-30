$PBExportHeader$w_recurring_activity_maint.srw
$PBExportComments$Maintain recurring activity entries
forward
global type w_recurring_activity_maint from w_updateable_sheet_ancestor
end type
end forward

global type w_recurring_activity_maint from w_updateable_sheet_ancestor
int X=357
int Y=545
int Width=2698
int Height=1185
boolean TitleBar=true
string Title="Recurring Activity Maintenance"
string Icon="CODES.ICO"
end type
global w_recurring_activity_maint w_recurring_activity_maint

type variables
string is_code_argument
end variables

forward prototypes
public subroutine wf_change_editstyle (string as_freq)
end prototypes

public subroutine wf_change_editstyle (string as_freq);string ls_mod_string, ls_rc

/*  Turn off redrawing until after modifications  */
this.SetReDraw ( FALSE ) 

/*  Change edit styles depending on the pay frequency  */
CHOOSE CASE as_freq
	CASE "W"						//  Weekly
		ls_mod_string = "pay_date1.Values='Monday	MON/Tuesday	TUE/Wednesday	WED/Thursday	THU/Friday	FRI/' " + &
							 "pay_date1.DDLB.AllowEdit=No pay_date_t.text='Day of Week' pay_date1.width=471"
	
	CASE "M", "B"				//  Monthly/Bi-Monthly
		ls_mod_string = "pay_date1.editmask.mask='##' pay_date2.editmask.mask='##' pay_date_t.text='Day of Month' " + &
 							 "pay_date1.width=174 pay_date1.Values=''"

	CASE "S", "Y"				//  Semi-Annual/Annual
		ls_mod_string = "pay_date1.editmask.mask='##/##' pay_date2.editmask.mask='##/##' " + &
							 "pay_date_t.text='Month/Day' pay_date1.width=174 pay_date1.Values=''"
END CHOOSE

dw_1.modify ( ls_mod_string )

this.SetReDraw ( TRUE ) 
end subroutine

on ct_retrieve;call w_updateable_sheet_ancestor::ct_retrieve;/*  Retrieve the data  */
dw_1.Retrieve ( )
end on

on open;call w_updateable_sheet_ancestor::open;/*  Call the retrieve event  */
this.Event ct_retrieve ( ) 
end on

on resize;/*  Override the ancestor resize script.
    Resize the datawindow whenever the window's size changes  */
dw_1.Resize ( dw_1.Width, this.WorkSpaceHeight ( ) - dw_1.y - 20 ) 
end on

on w_recurring_activity_maint.create
call w_updateable_sheet_ancestor::create
end on

on w_recurring_activity_maint.destroy
call w_updateable_sheet_ancestor::destroy
end on

event ct_delete;/*  Override the ancestor's script  */
il_curr_row = dw_1.GetRow ( ) 

/*  Get the description of the row to be deleted  */
is_desc = dw_1.GetItemString ( il_curr_row, "description" ) 

CALL super::ct_delete
end event

type dw_print from w_updateable_sheet_ancestor`dw_print within w_recurring_activity_maint
int TabOrder=10
end type

type dw_1 from w_updateable_sheet_ancestor`dw_1 within w_recurring_activity_maint
event ct_rowchanged ( )
int Y=25
int Width=2611
int Height=953
int TabOrder=20
string DataObject="d_recurring_activity"
BorderStyle BorderStyle=StyleRaised!
boolean HScrollBar=false
end type

event dw_1::ct_rowchanged;call w_updateable_sheet_ancestor`dw_1::ct_rowchanged;long ll_curr_row

/*  Whenever a row changes, make sure you alter the edit style
    If there are no rows, then Insert a row  */
ll_curr_row = Long ( dw_1.Describe ( "DataWindow.FirstRowOnPage" ) ) 

If dw_1.RowCount () = 0 Then 
	ll_curr_row = dw_1.InsertRow (0) 
	dw_1.ScrollToRow ( ll_curr_row ) 
End If

wf_change_editstyle ( this.GetItemString ( ll_curr_row, "frequency" ) )
end event

event dw_1::rowfocuschanged;call w_updateable_sheet_ancestor`dw_1::rowfocuschanged;/*  Call the event to alter the edit style  */
this.Post Event ct_rowchanged ( ) 
end event

event dw_1::itemchanged;call w_updateable_sheet_ancestor`dw_1::itemchanged;If dwo.Name = "frequency" Then
	wf_change_editstyle ( this.GetText () )
End If
end event

event dw_1::scrollvertical;call w_updateable_sheet_ancestor`dw_1::scrollvertical;/*  Call the event to alter the edit style  */
this.Post Event ct_rowchanged ( ) 
end event

