$PBExportHeader$w_expense_vs_budget.srw
$PBExportComments$Display expenses against budget on a month-to-month analysis
forward
global type w_expense_vs_budget from w_sheet_ancestor
end type
type em_year from editmask within w_expense_vs_budget
end type
type cb_retrieve from u_commandbutton within w_expense_vs_budget
end type
type st_year from statictext within w_expense_vs_budget
end type
end forward

global type w_expense_vs_budget from w_sheet_ancestor
int X=197
int Y=301
int Width=2844
int Height=1353
boolean TitleBar=true
string Title="Budget vs. Expense Analysis by Month"
long BackColor=79741120
string Icon="CTAB.ICO"
em_year em_year
cb_retrieve cb_retrieve
st_year st_year
end type
global w_expense_vs_budget w_expense_vs_budget

type variables
end variables

event open;call w_sheet_ancestor::open;/*  Set the spin control to the current year  */
em_year.text = string ( Year ( Today () ) , "####" ) 
/*  Set the title to reflect the change  */
this.title = "Budget vs. Expense Analysis for " + em_year.text 
end event

on w_expense_vs_budget.create
int iCurrent
call w_sheet_ancestor::create
this.em_year=create em_year
this.cb_retrieve=create cb_retrieve
this.st_year=create st_year
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=em_year
this.Control[iCurrent+2]=cb_retrieve
this.Control[iCurrent+3]=st_year
end on

on w_expense_vs_budget.destroy
call w_sheet_ancestor::destroy
destroy(this.em_year)
destroy(this.cb_retrieve)
destroy(this.st_year)
end on

event ct_print;call w_sheet_ancestor::ct_print;/*  Print the datawindow  */
dw_1.Print ( ) 
end event

event ct_menu_enable;call w_sheet_ancestor::ct_menu_enable;/*  Enable / Disable Menu Options  */
im_curr_menu.m_tools.m_copytoclipboard.enabled = ab_state
end event

type dw_1 from w_sheet_ancestor`dw_1 within w_expense_vs_budget
int X=19
int Y=141
int Width=2597
int Height=917
int TabOrder=40
string DataObject="d_expense_vs_budget"
boolean HScrollBar=true
boolean VScrollBar=true
boolean HSplitScroll=true
end type

type em_year from editmask within w_expense_vs_budget
int X=243
int Y=17
int Width=289
int Height=85
int TabOrder=30
Alignment Alignment=Center!
BorderStyle BorderStyle=StyleLowered!
string Mask="####"
boolean Spin=true
double Increment=1
string MinMax="1990~~2050"
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type cb_retrieve from u_commandbutton within w_expense_vs_budget
int X=668
int Y=17
int TabOrder=10
string Text="Retrieve"
end type

event clicked;call u_commandbutton::clicked;long ll_num_rows

/*  Switch the dataobject depending on the connected database.
    The datawindow SQL has DBMS-Specific syntax  */
CHOOSE CASE Lower ( Left ( SQLCA.DBMS, 3 ) )
	CASE "syb", "syc", "syt"
		dw_1.DataObject = "d_expense_vs_budget_syb"

	CASE "ora", "or7" 
		dw_1.DataObject = "d_expense_vs_budget_or7"

	CASE "inf", "in5" 
		dw_1.DataObject = "d_expense_vs_budget_inf"

	CASE "odb"
		dw_1.DataObject = "d_expense_vs_budget"
END CHOOSE

dw_1.SetTransObject ( SQLCA ) 
dw_1.SetReDraw ( FALSE )

/*  Adjust the H-Split scroll bar  */
dw_1.Object.DataWindow.HorizontalScrollSplit=975
dw_1.Object.DataWindow.HorizontalScrollPosition2=975

/*  Change the title to reflect the current year  */
Parent.title = "Budget vs. Expense Analysis for " + em_year.text 

/*  Retrieve the data  */
ll_num_rows = dw_1.Retrieve ( Integer (em_year.text) )

/*  Check the retrieve results  */
If  ll_num_rows = 0 Then
    MessageBox ( "Retrieve Error", "No data found for year selected") 
    Return
ElseIf ll_num_rows < 0 Then
    MessageBox ( "Retrieve Error", "Contact your DBA") 
    Close ( Parent ) 
    Return
End If 

dw_1.SetReDraw ( TRUE )
end event

type st_year from statictext within w_expense_vs_budget
int X=51
int Y=29
int Width=183
int Height=73
boolean Enabled=false
boolean BringToTop=true
string Text="Year:"
Alignment Alignment=Center!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

