$PBExportHeader$w_graph_detail.srw
$PBExportComments$Show Expense Details Graphically
forward
global type w_graph_detail from w_sheet_ancestor
end type
type dw_detail from datawindow within w_graph_detail
end type
end forward

global type w_graph_detail from w_sheet_ancestor
int X=247
int Y=384
int Width=2519
int Height=1308
long BackColor=79741120
dw_detail dw_detail
end type
global w_graph_detail w_graph_detail

type variables
s_graph_drilldown istr_graph_drilldown
string is_what_code
end variables

forward prototypes
public subroutine of_set_data (s_graph_drilldown astr_graph_drilldown)
end prototypes

public subroutine of_set_data (s_graph_drilldown astr_graph_drilldown);long ll_num_rows

/*  Store new category data in the instance structure  */
istr_graph_drilldown = astr_graph_drilldown

/*  Change the title to reflect new data  */
this.Title = "Expense Detail for Category " + istr_graph_drilldown.category

/*  Category is passed as the display value.  The retrieve
    needs the code value, so select it from the database.  */
SELECT check_codes.code_value  
  INTO :is_what_code  
  FROM check_codes  
 WHERE check_codes.code_display = :istr_graph_drilldown.category   ;

If SQLCA.SqlCode <> 0 Then 
	MessageBox ( "Category Error", SQLCA.SqlErrText ) 
	Return
End If 

/*  Retrieve the data  */
dw_1.SetTransObject ( SQLCA )
ll_num_rows = dw_1.Retrieve ( is_what_code,						   &
										istr_graph_drilldown.start_date, &
										istr_graph_drilldown.end_date )

/*  Check the retrieve results  */
If ll_num_rows = 0 Then
	MessageBox ( "Retrieve Error", "No data found for category selected") 
	Return 
ElseIf ll_num_rows < 0 Then
	MessageBox ( "Retrieve Error", "Contact your DBA") 
	Return
End If 

/*  Show the datawindow  */
dw_1.visible = TRUE
end subroutine

event open;long ll_num_rows

/*  Get the passed category  */
istr_graph_drilldown = Message.PowerObjectParm

/*  Save the menu reference  */
im_curr_menu = w_acct_mgr_frame.menuid

/*  Always open this sheet in relationship to the calling window  */
this.X = istr_graph_drilldown.lw_parent.X + 100
this.Y = istr_graph_drilldown.lw_parent.Y + 100

/*  Refresh the datawindow  */
of_set_data ( istr_graph_drilldown ) 
end event

on w_graph_detail.create
int iCurrent
call w_sheet_ancestor::create
this.dw_detail=create dw_detail
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=dw_detail
end on

on w_graph_detail.destroy
call w_sheet_ancestor::destroy
destroy(this.dw_detail)
end on

type dw_1 from w_sheet_ancestor`dw_1 within w_graph_detail
int X=0
int Y=0
int Width=2450
int Height=1176
string DataObject="d_graph_detail"
boolean Border=false
BorderStyle BorderStyle=StyleBox!
end type

event dw_1::clicked;call w_sheet_ancestor`dw_1::clicked;grObjectType	lgo_clicked_object
string ls_expcat, ls_what_code
int li_category, li_series
long ll_num_rows

/*  Determine where the user clicked on the graph  */
lgo_clicked_object = this.ObjectAtPointer ( "gr_1",  li_series, li_category )

/*  Determine which category was clicked on and open the 
    Graph Details with the data for the category clicked.  */
If lgo_clicked_object	= TypeCategory!  Or lgo_clicked_object = TypeData! Then
	ls_expcat	= this.CategoryName ( "gr_1", li_category )
	/*  Explode the pie slice  */
	this.SetDataPieExplode ( "gr_1", li_series, li_category, 50 ) 

	/*  Change the title for the hidden datawindow  */
	dw_detail.Title = "Actual Expenses for Category " + ls_expcat

	/*  Category is the display value.  The retrieve
	    needs the code value, so select it from the database  */
	SELECT check_codes.code_value  
	 INTO :ls_what_code  
	 FROM check_codes  
	WHERE check_codes.code_display = :ls_expcat   ;

	If SQLCA.SqlCode <> 0 Then 
		MessageBox ( "Category Error", SQLCA.SqlErrText ) 
		Return
	End If 

	/*  Retrieve the detail data  */
	dw_detail.SetTransObject ( SQLCA )
	ll_num_rows = dw_detail.Retrieve (	is_what_code,  			     		&
													ls_what_code,						   &
													istr_graph_drilldown.start_date, &
													istr_graph_drilldown.end_date )
	If ll_num_rows = 0 Then
		MessageBox ( "Retrieve Error", "No data found for category " + ls_expcat) 
		Return 
	ElseIf ll_num_rows < 0 Then
		MessageBox ( "Retrieve Error", "Contact your DBA") 
		Return
	End If 

	/*  Show the hidden datawindow  */
	dw_detail.Show ( ) 
Else
	/*  User didn't click on the pie  */
	MessageBox ( Parent.Title, "Click on a category to see details")
End If
end event

type dw_detail from datawindow within w_graph_detail
int X=96
int Y=144
int Width=2281
int Height=936
int TabOrder=20
boolean Visible=false
boolean BringToTop=true
string DataObject="d_analysis_details"
boolean TitleBar=true
boolean VScrollBar=true
boolean Resizable=true
boolean LiveScroll=true
end type

event buttonclicked;this.Hide ( )
end event

