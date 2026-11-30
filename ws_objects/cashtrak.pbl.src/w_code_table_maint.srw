$PBExportHeader$w_code_table_maint.srw
$PBExportComments$Maintain System Codes
forward
global type w_code_table_maint from w_updateable_sheet_ancestor
end type
end forward

global type w_code_table_maint from w_updateable_sheet_ancestor
int X=357
int Y=545
int Width=1957
int Height=917
boolean TitleBar=true
string Title="Code Table Maintenance For "
string Icon="CODES.ICO"
end type
global w_code_table_maint w_code_table_maint

type variables
string is_code_argument
end variables

on open;call w_updateable_sheet_ancestor::open;/*  Get the passed argument  */
is_code_argument = Left ( Message.StringParm, 4 ) 

/*  Modify the title to reflect the option chosen
    and retrieve the data  */
this.Title = this.Title + 	Mid ( Message.StringParm, 6, Len ( Message.StringParm ) - 5 )

this.Event ct_retrieve ( ) 
end on

event ct_delete;/*  Override the ancestor's script  */
long ll_count
int li_rc
string ls_curr_code

il_curr_row = dw_1.GetRow ( ) 

/*  Get the description of the row to be deleted  */
is_desc = dw_1.GetItemString ( il_curr_row, "code_display" ) 
ls_curr_code = dw_1.GetItemString ( il_curr_row, "code_value" ) 

/*  Check to see if there is activity for this expense
    category.  If so, then warn the user, but they may 
    still choose to delete.  */
CHOOSE CASE is_code_argument 

	CASE "EXP1" 
       SELECT count(check_detail.exp_category1)  
         INTO :ll_count
         FROM check_detail  
        WHERE check_detail.exp_category1 = :ls_curr_code  ;

	CASE "EXP2" 
       SELECT count(check_detail.exp_category2)  
         INTO :ll_count
         FROM check_detail  
        WHERE check_detail.exp_category2 = :ls_curr_code  ;

END CHOOSE

If	ll_count > 0 Then 
	li_rc = MessageBox ( "Referential Integrity Violation","There are detail records attached to this code." + &
	" Do you still want to delete this item?", Question!, YesNo! ) 
	If li_rc = 1 Then
		/*  Call the ancestor's delete script  */
		CALL super::ct_delete
	Else		/*  Don't delete  */
		Return 
	End If
Else	
	/*  No activity attached  */
	CALL super::ct_delete
End If 
end event

on resize;/*  Override the ancestor resize script.
   Resize the datawindow whenever the window's size changes  */
dw_1.Resize ( dw_1.Width, this.WorkSpaceHeight ( ) - dw_1.y - 20 ) 
end on

on ct_retrieve;call w_updateable_sheet_ancestor::ct_retrieve;/*  Retrieve the data for the passed argument  */
dw_1.Retrieve ( is_code_argument )
end on

on ct_update;call w_updateable_sheet_ancestor::ct_update;/*  Determine if any dddws need to be refreshed
    with changed data  */
int li_next, li_x
w_check_detail lw_this_win

/*  Get the number if Forms sheets open  */
li_next = UpperBound (w_acct_mgr_frame.iw_sheets_open)

/*  Loop thru the array looking for open sheets
    of the Forms class  */
FOR li_x = 1 to li_next 
	If Not IsNull ( w_acct_mgr_frame.iw_sheets_open[li_x] ) Then
		If ClassName ( w_acct_mgr_frame.iw_sheets_open[li_x] ) = "w_check_detail" Then
			lw_this_win = w_acct_mgr_frame.iw_sheets_open[li_x]
			/*  Found an open sheet, refresh the dropdowndatawindows  */
			lw_this_win.wf_refresh_dddws (is_code_argument) 
		End If 
	End If
NEXT
end on

on ct_insert;call w_updateable_sheet_ancestor::ct_insert;/*  Set the code category  */
dw_1.SetItem ( il_new_row , "code_category", is_code_argument )
end on

on w_code_table_maint.create
call w_updateable_sheet_ancestor::create
end on

on w_code_table_maint.destroy
call w_updateable_sheet_ancestor::destroy
end on

event ct_menu_enable;call w_updateable_sheet_ancestor::ct_menu_enable;/*  Enable / Disable Menu Options  */
im_curr_menu.m_maintain.m_sort.enabled = ab_state
im_curr_menu.m_maintain.m_filter.enabled = ab_state
end event

type dw_print from w_updateable_sheet_ancestor`dw_print within w_code_table_maint
int TabOrder=10
end type

type dw_1 from w_updateable_sheet_ancestor`dw_1 within w_code_table_maint

int Y=25
int Width=1861
int Height=665
int TabOrder=20
string DataObject="d_code_table_maint"
BorderStyle BorderStyle=StyleRaised!
boolean HScrollBar=false
end type

