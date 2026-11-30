$PBExportHeader$u_budget_detail.sru
$PBExportComments$Tab Page for Budget Detail
forward
global type u_budget_detail from UserObject
end type
type dw_detail from datawindow within u_budget_detail
end type
end forward

global type u_budget_detail from UserObject
int Width=2890
int Height=1001
long BackColor=82889382
long PictureMaskColor=553648127
long TabTextColor=33554432
long TabBackColor=12632256
string PictureName="listbox!"
string PowerTipText="Budget Items"
string Text="Budget"
dw_detail dw_detail
end type
global u_budget_detail u_budget_detail

type variables
boolean ib_changed
end variables

forward prototypes
public function long of_retrieve ()
public function long of_insert ()
public function long of_delete ()
public function integer of_update ()
public subroutine of_resize ()
public subroutine of_set (boolean ab_enabled)
public subroutine of_filter ()
public function long of_insert_all (s_budget_data astr_budget)
public subroutine of_undelete ()
end prototypes

public function long of_retrieve ();long ll_rows

/*  Retrieve the detail budget data  */
ll_rows = dw_detail.Retrieve ( ) 
/*  Filter the data based on the categories and year selected  */
of_filter ( ) 

Return ll_rows
end function

public function long of_insert ();long ll_row

/*  Insert a new row and scroll to it  */
ll_row = dw_detail.InsertRow ( 0 ) 
dw_detail.ScrollToRow ( ll_row ) 

Return ll_row
end function

public function long of_delete ();/*  Delete the current row  */
Return dw_detail.DeleteRow ( dw_detail.GetRow () ) 
end function

public function integer of_update ();int li_rc

/*  Update the datawindow  */
li_rc = dw_detail.Update ( ) 

/*  Check the update results  */
If li_rc = 1 Then
	COMMIT using SQLCA ;
	/*  Beep for success  */
	Beep ( 1 ) 
	w_acct_mgr_frame.SetMicroHelp ( "DataBase Updated" ) 
Else
	ROLLBACK using SQLCA ;
	w_acct_mgr_frame.SetMicroHelp ( "DataBase Rolled Back" ) 
End If 

Return li_rc
end function

public subroutine of_resize ();/*  Resize this tab if the window size changes  */
this.Resize ( w_budget_maint.width - 50, w_budget_maint.height - 50 ) 

/*  Resize the datawindow to fit within the tab  */
dw_detail.width = this.Width  - 256
dw_detail.height = this.Height - 500
end subroutine

public subroutine of_set (boolean ab_enabled);/*  Enable / Disable this tab  */
this.Enabled = ab_enabled
end subroutine

public subroutine of_filter ();string ls_filter_exp

/*  Filter the datawindow based on the categories and year selected  */
ls_filter_exp = "exp_category1 = '" + w_budget_maint.tab_1.uo_cat.of_get_category ( &
			w_budget_maint.tab_1.uo_cat.dw_cat1 ) + "' AND " + &
					 "exp_category2 = '" + w_budget_maint.tab_1.uo_cat.of_get_category ( &
			w_budget_maint.tab_1.uo_cat.dw_cat2 ) + "' AND " + &
					 "year = " + String ( w_budget_maint.tab_1.uo_cat.of_get_year ( ) )
					 
dw_detail.SetFilter ( ls_filter_exp ) 
dw_detail.Filter ( ) 
end subroutine

public function long of_insert_all (s_budget_data astr_budget);long ll_new_row 

/*  Insert a new row based on data sent from the 'Spread Budget' Tab  */
ll_new_row = dw_detail.InsertRow (0)
dw_detail.SetItem ( ll_new_row, "exp_category1", astr_budget.cat1 ) 
dw_detail.SetItem ( ll_new_row, "exp_category2", astr_budget.cat2 ) 
dw_detail.SetItem ( ll_new_row, "month", astr_budget.month ) 
dw_detail.SetItem ( ll_new_row, "year", astr_budget.year ) 
dw_detail.SetItem ( ll_new_row, "month_budget", astr_budget.mo_amt ) 
dw_detail.SetItem ( ll_new_row, "year_budget", astr_budget.year_amt ) 

Return ll_new_row
end function

public subroutine of_undelete ();long ll_restored
string ls_msg

/*  If there are no deleted rows, then display error and return  */
If dw_detail.DeletedCount ( ) = 0 Then 
	MessageBox ( "Un-Delete Error", "There are no deleted rows", Information!, Ok! ) 
	Return
End If 

/*  Open a window to display the delete buffer  */
OpenWithParm ( w_delete_buffer, dw_detail ) 

/*  Get a count of the rows restored  */
ll_restored = Message.DoubleParm

If ll_restored = 1 Then 
	ls_msg = "1 row was restored" 
Else
	ls_msg = String ( ll_restored ) + " rows were restored" 
End If 

/*  Show the results of the restore  */
MessageBox ( "UnDelete Status", ls_msg, Information!, Ok! ) 
end subroutine

on u_budget_detail.create
this.dw_detail=create dw_detail
this.Control[]={ this.dw_detail}
end on

on u_budget_detail.destroy
destroy(this.dw_detail)
end on

type dw_detail from datawindow within u_budget_detail
int X=69
int Y=173
int Width=2382
int Height=705
int TabOrder=20
string DataObject="d_budget_maint"
BorderStyle BorderStyle=StyleLowered!
boolean HScrollBar=true
boolean VScrollBar=true
boolean LiveScroll=true
end type

event dberror;/*  If this is a duplicate row, then display
    your own error instead of the cryptic database error  */
If SQLDBCode = -196 Then 
	MessageBox ( "Budget Error" + " Error", "This item has already been entered.")
	Return 1
End If
end event

event constructor;dw_detail.SetTransObject ( SQLCA ) 
end event

