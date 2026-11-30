$PBExportHeader$w_expenses_by_month.srw
$PBExportComments$Expense Analysis by Month
forward
global type w_expenses_by_month from w_sheet_ancestor
end type
type em_year from editmask within w_expenses_by_month
end type
type cb_retrieve from u_commandbutton within w_expenses_by_month
end type
type st_year from u_statictext within w_expenses_by_month
end type
end forward

global type w_expenses_by_month from w_sheet_ancestor
int X=197
int Y=301
int Width=2812
int Height=1321
boolean TitleBar=true
string Title="Expenses Analysis by Month"
long BackColor=79741120
string Icon="CTAB.ICO"
em_year em_year
cb_retrieve cb_retrieve
st_year st_year
end type
global w_expenses_by_month w_expenses_by_month

type variables

end variables

event open;call w_sheet_ancestor::open;/*  Set the spin control to the current year  */
em_year.text = string ( Year ( Today () ) , "####" ) 
/*  Set the title to reflect the change  */
this.title = "Month-to-Month Analysis for " + em_year.text 
end event

on w_expenses_by_month.create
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

on w_expenses_by_month.destroy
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

type dw_1 from w_sheet_ancestor`dw_1 within w_expenses_by_month
int X=19
int Y=141
int Width=2611
int Height=917
int TabOrder=30
string DataObject="d_expenses_by_month"
boolean HScrollBar=true
boolean VScrollBar=true
boolean HSplitScroll=true
end type

type em_year from editmask within w_expenses_by_month
int X=243
int Y=17
int Width=289
int Height=85
int TabOrder=20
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

type cb_retrieve from u_commandbutton within w_expenses_by_month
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
		dw_1.DataObject = "d_expenses_by_month_syb"

	CASE "ora", "or7" 
		dw_1.DataObject = "d_expenses_by_month_or7"

	CASE "inf", "in5" 
		dw_1.DataObject = "d_expenses_by_month_inf"

	CASE "odb"
		dw_1.DataObject = "d_expenses_by_month"
END CHOOSE

dw_1.SetTransObject ( SQLCA ) 
dw_1.SetReDraw ( FALSE )

/*  Adjust the H-Split scroll bar  */
dw_1.Object.DataWindow.HorizontalScrollSplit=650
dw_1.Object.DataWindow.HorizontalScrollPosition2=650

/*  Change the title to reflect the current year  */
Parent.title = "Month-to-Month Analysis for " + em_year.text 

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

type st_year from u_statictext within w_expenses_by_month
int X=46
int Y=37
int Width=206
int Height=61
string Text="Year:"
end type

