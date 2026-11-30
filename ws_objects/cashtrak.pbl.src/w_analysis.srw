$PBExportHeader$w_analysis.srw
$PBExportComments$Show Summary of Expenses
forward
global type w_analysis from w_sheet_ancestor
end type
type st_from from u_statictext within w_analysis
end type
type st_thru from u_statictext within w_analysis
end type
type cb_retrieve from u_commandbutton within w_analysis
end type
type uo_start from u_ddcal within w_analysis
end type
type uo_end from u_ddcal within w_analysis
end type
end forward

global type w_analysis from w_sheet_ancestor
int Width=2747
int Height=1432
boolean TitleBar=true
string Title="Expense Analysis"
string Icon="CT_GRAPH.ICO"
st_from st_from
st_thru st_thru
cb_retrieve cb_retrieve
uo_start uo_start
uo_end uo_end
end type
global w_analysis w_analysis

type variables
s_graph_drilldown istr_graph_drilldown
end variables

on w_analysis.create
int iCurrent
call w_sheet_ancestor::create
this.st_from=create st_from
this.st_thru=create st_thru
this.cb_retrieve=create cb_retrieve
this.uo_start=create uo_start
this.uo_end=create uo_end
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=st_from
this.Control[iCurrent+2]=st_thru
this.Control[iCurrent+3]=cb_retrieve
this.Control[iCurrent+4]=uo_start
this.Control[iCurrent+5]=uo_end
end on

on w_analysis.destroy
call w_sheet_ancestor::destroy
destroy(this.st_from)
destroy(this.st_thru)
destroy(this.cb_retrieve)
destroy(this.uo_start)
destroy(this.uo_end)
end on

event open;call w_sheet_ancestor::open;/*  Change the datawindow object based on passed parm  */
If  Left ( Message.StringParm, 1 ) = "G" Then
    dw_1.DataObject = "d_analysis_graph"
    dw_1.vscrollbar = FALSE
    dw_1.hscrollbar = FALSE
End If

/*  Always display this window in the same
    position in the mdi client area  */
this.x = 1 
this.y = 1
end event

type dw_print from w_sheet_ancestor`dw_print within w_analysis
int X=2153
int Y=1200
end type

type dw_1 from w_sheet_ancestor`dw_1 within w_analysis
int X=14
int Y=212
int Width=2546
int Height=1092
int TabOrder=0
boolean Visible=false
string DataObject="d_analysis_data"
boolean Border=false
BorderStyle BorderStyle=StyleBox!
boolean VScrollBar=true
end type

event dw_1::clicked;call w_sheet_ancestor`dw_1::clicked;grObjectType	lgo_clicked_object
int li_category, li_series, li_i

/*  Clicking on the graph will explode to a detail graph.
    Don't do this if the datawindow is not the graph
    datawindow object.  */
If  this.DataObject <> "d_analysis_graph" Then
    Return
End If

/*  Determine where the user clicked on the graph.  */
lgo_clicked_object = this.ObjectAtPointer ( "gr_1",  li_series, li_category )

/*  Determine which category was clicked on and
    open the graph details for the clicked category  */
If	lgo_clicked_object = TypeCategory! Or lgo_clicked_object = TypeData! Then
	/*  Explode the pie to indicate the choice  */	
	this.SetDataPieExplode ( "gr_1", li_series, li_category, 20 ) 
	/*  Set the structure to pass to the detail graph  */
	istr_graph_drilldown.category = this.CategoryName ( "gr_1", li_category )
	/*  Set a reference to this window  */
	istr_graph_drilldown.lw_parent = Parent

	/*  This is very fast, so cause a dummy loop so that the user
	    can actually see the pie explode  */
	FOR li_i = 1 to 1000
	NEXT 

	/*  Open the detail graph, or if already open,
	    just pass in the new information  */
	If Not IsValid ( w_graph_detail ) Then 
		OpenSheetWithParm ( w_graph_detail, istr_graph_drilldown, w_acct_mgr_frame, 0, Original! ) 
	Else
		w_graph_detail.of_set_data ( istr_graph_drilldown ) 
		w_graph_detail.BringToTop = TRUE 
	End If

Else
	/*  User didn't click on the pie  */
	MessageBox ( Parent.Title, "Click on a category to see details")
End If
end event

type st_from from u_statictext within w_analysis
int X=174
int Y=12
int Width=283
string Text="From Date"
end type

type st_thru from u_statictext within w_analysis
int X=1042
int Y=12
int Width=279
string Text="Thru Date"
end type

type cb_retrieve from u_commandbutton within w_analysis
int X=1947
int Y=84
int Width=343
int TabOrder=40
string Text="&Retrieve"
end type

on clicked;call super::clicked;long ll_num_rows

/*  Get the dates returned from the dropdown calendar  */
istr_graph_drilldown.start_date = uo_start.return_sel_date()
istr_graph_drilldown.end_date = uo_end.return_sel_date()

/*  Change the window title to reflect the date range  */
Parent.title = "Expense Analysis - " + "from " + & 
		String ( istr_graph_drilldown.start_date, "mm/dd/yy" ) + &
		" to " + &
		String ( istr_graph_drilldown.end_date, "mm/dd/yy" ) 

/*  Retrieve the data based on the date range chosen  */
dw_1.SetTransObject ( SQLCA ) 
ll_num_rows = dw_1.Retrieve ( istr_graph_drilldown.start_date, &
										istr_graph_drilldown.end_date )

/*  Check the retrieve results  */
If ll_num_rows = 0 Then
	MessageBox ( "Retrieve Error", "No data found for dates selected") 
	Return
ElseIf ll_num_rows < 0 Then
	MessageBox ( "Retrieve Error", "Contact your DBA") 
	Close ( Parent ) 
	Return
End If 

/*  Show the datawindow  */
dw_1.visible = TRUE
end on

type uo_start from u_ddcal within w_analysis
int X=50
int Y=88
int Width=773
int TabOrder=10
long BackColor=79741120
end type

on uo_start.destroy
call u_ddcal::destroy
end on

type uo_end from u_ddcal within w_analysis
int X=887
int Y=88
int Width=773
int TabOrder=30
long BackColor=79741120
end type

on uo_end.destroy
call u_ddcal::destroy
end on

