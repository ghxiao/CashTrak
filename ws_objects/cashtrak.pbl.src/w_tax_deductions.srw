$PBExportHeader$w_tax_deductions.srw
$PBExportComments$Tax Deductions
forward
global type w_tax_deductions from w_sheet_ancestor
end type
type em_year from editmask within w_tax_deductions
end type
type cb_retrieve from u_commandbutton within w_tax_deductions
end type
type st_year from u_statictext within w_tax_deductions
end type
end forward

global type w_tax_deductions from w_sheet_ancestor
int X=577
int Y=393
int Width=1788
int Height=1253
boolean TitleBar=true
string Title="Tax Deductions"
long BackColor=79741120
string Icon="1040.ICO"
em_year em_year
cb_retrieve cb_retrieve
st_year st_year
end type
global w_tax_deductions w_tax_deductions

on w_tax_deductions.create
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

on w_tax_deductions.destroy
call w_sheet_ancestor::destroy
destroy(this.em_year)
destroy(this.cb_retrieve)
destroy(this.st_year)
end on

event open;call w_sheet_ancestor::open;/*  Set the spin control to the current year  */
em_year.text = string ( Year(Today()), "####" )
/*  Set the window title to reflect the year  */
this.title = "Tax Deductions for " + em_year.text
end event

event ct_print;call w_sheet_ancestor::ct_print;/*  Print the datawindow  */
dw_1.Print ( ) 
end event

type dw_print from w_sheet_ancestor`dw_print within w_tax_deductions
int X=65
int Y=217
end type

type dw_1 from w_sheet_ancestor`dw_1 within w_tax_deductions
int X=37
int Y=161
int Width=1637
int Height=861
int TabOrder=20
string DataObject="d_tax_deductions"
boolean Border=false
boolean HScrollBar=true
boolean VScrollBar=true
boolean LiveScroll=false
end type

type em_year from editmask within w_tax_deductions
int X=330
int Y=37
int Width=348
int Height=89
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

type cb_retrieve from u_commandbutton within w_tax_deductions
int X=1281
int Y=41
int TabOrder=10
string Text="&Retrieve"
end type

on clicked;call u_commandbutton::clicked;long ll_num_rows

/*  Set the window title to reflect the year  */
Parent.title = "Tax Deductions for " + em_year.text

/*  Retrieve the data for the year   */
ll_num_rows = dw_1.Retrieve ( Integer (em_year.text) )

/*  Check the retrieve results  */
If ll_num_rows = 0 Then
	MessageBox ( "Retrieve Error", "No data found for year selected") 
	Return
ElseIf ll_num_rows < 0 Then
	MessageBox ( "Retrieve Error", "Contact your DBA") 
	Close ( Parent ) 
	Return
End If 
end on

type st_year from u_statictext within w_tax_deductions
int X=37
int Y=41
int Width=252
string Text="Tax Year"
end type

