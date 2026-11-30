$PBExportHeader$u_budget_cat.sru
$PBExportComments$Tab Page for Budget Categories
forward
global type u_budget_cat from UserObject
end type
type dw_cat2 from datawindow within u_budget_cat
end type
type dw_cat1 from datawindow within u_budget_cat
end type
type st_cat2 from u_statictext within u_budget_cat
end type
type st_cat1 from u_statictext within u_budget_cat
end type
type em_year from editmask within u_budget_cat
end type
type st_year from u_statictext within u_budget_cat
end type
type gb_1 from groupbox within u_budget_cat
end type
end forward

global type u_budget_cat from UserObject
int Width=2597
int Height=969
boolean Border=true
long BackColor=82889382
long PictureMaskColor=553648127
long TabTextColor=33554432
long TabBackColor=82889382
string PictureName="custom089!"
string PowerTipText="Budget Categories"
dw_cat2 dw_cat2
dw_cat1 dw_cat1
st_cat2 st_cat2
st_cat1 st_cat1
em_year em_year
st_year st_year
gb_1 gb_1
end type
global u_budget_cat u_budget_cat

type variables
boolean ib_changed
end variables

forward prototypes
public subroutine of_retrieve_dddw ()
public function integer of_get_year ()
public function boolean of_valid ()
public subroutine of_set (boolean ab_enabled)
public function string of_get_cat_display (datawindow adw)
public function string of_get_category (datawindow adw)
end prototypes

public subroutine of_retrieve_dddw ();datawindowchild ldwc_child1, ldwc_child2

/*  Get the reference to the child datawindows  */
dw_cat1.GetChild ( "exp_cat", ldwc_child1 ) 
dw_cat2.GetChild ( "exp_cat", ldwc_child2 ) 

ldwc_child1.SetTransObject ( SQLCA ) 
ldwc_child2.SetTransObject ( SQLCA ) 

/*  Retrieve the data into the child datawindows  */
dw_cat1.InsertRow ( 0 ) 
ldwc_child1.Retrieve ( ) 

dw_cat2.InsertRow ( 0 ) 
ldwc_child2.Retrieve ( ) 

/*  Set the spin control to the current year  */
em_year.text = String ( Year(Today()) , "####" ) 
end subroutine

public function integer of_get_year ();/*  Get the year selected  */
Return Integer (em_year.text)
end function

public function boolean of_valid ();/*  Is all the data on this tab valid?  */
If of_get_year ( ) > 0 &
And (of_get_category (dw_cat1) <> " " And of_get_category (dw_cat1) <> "") & 
And (of_get_category (dw_cat2) <> " " And of_get_category (dw_cat2) <> "") Then 
	Return TRUE
Else
	Return FALSE
End If 
end function

public subroutine of_set (boolean ab_enabled);/*  Enable / Disable this TabPage  */
this.Enabled = ab_enabled
end subroutine

public function string of_get_cat_display (datawindow adw);string ls_cat
int li_pos

/*  Get the display value for the category  */
ls_cat = adw.Describe ( "Evaluate('LookUpDisplay ( exp_cat )', 1)" )

/*  Double-Up on any ampersands (&) in the display value,
    so that they are preserved by the datawindow  */
li_pos = Pos ( ls_cat, "&", 1 )
If li_pos > 0 Then ls_cat = Replace ( ls_cat, li_pos, 1, "&&" ) 

Return ls_cat
end function

public function string of_get_category (datawindow adw);/*  Get the category text  */
Return adw.GetText ( )
end function

on u_budget_cat.create
this.dw_cat2=create dw_cat2
this.dw_cat1=create dw_cat1
this.st_cat2=create st_cat2
this.st_cat1=create st_cat1
this.em_year=create em_year
this.st_year=create st_year
this.gb_1=create gb_1
this.Control[]={ this.dw_cat2,&
this.dw_cat1,&
this.st_cat2,&
this.st_cat1,&
this.em_year,&
this.st_year,&
this.gb_1}
end on

on u_budget_cat.destroy
destroy(this.dw_cat2)
destroy(this.dw_cat1)
destroy(this.st_cat2)
destroy(this.st_cat1)
destroy(this.em_year)
destroy(this.st_year)
destroy(this.gb_1)
end on

event constructor;/*  Setup the Tab Pages  */
of_retrieve_dddw ( ) 

/*  These tabs should be disabled initially  */
w_budget_maint.tab_1.uo_spread.of_set ( FALSE ) 
w_budget_maint.tab_1.uo_detail.of_set ( FALSE ) 
end event

type dw_cat2 from datawindow within u_budget_cat
int X=947
int Y=501
int Width=1098
int Height=93
int TabOrder=40
string DataObject="d_budget_cat2_select"
boolean Border=false
boolean LiveScroll=true
end type

event itemchanged;ib_changed = TRUE

/*  When all the correct data is entered, then
	 enable the next tab page  */
If of_valid ( ) Then 
	w_budget_maint.tab_1.uo_spread.of_set ( TRUE ) 
Else
	w_budget_maint.tab_1.uo_spread.of_set ( FALSE ) 
End If 
end event

type dw_cat1 from datawindow within u_budget_cat
int X=947
int Y=389
int Width=1098
int Height=117
int TabOrder=30
string DataObject="d_budget_cat1_select"
boolean Border=false
boolean LiveScroll=true
end type

event itemchanged;ib_changed = TRUE

/*  When all the correct data is entered, then
    enable the next tab page  */
If of_valid ( ) Then 
	w_budget_maint.tab_1.uo_spread.of_set ( TRUE ) 
Else
	w_budget_maint.tab_1.uo_spread.of_set ( FALSE ) 
End If 
end event

type st_cat2 from u_statictext within u_budget_cat
int X=417
int Y=501
int Width=426
int Height=61
string Text="Budget Category 2:"
Alignment Alignment=Right!
end type

type st_cat1 from u_statictext within u_budget_cat
int X=366
int Y=389
int Width=471
int Height=53
string Text="Budget Category 1:"
Alignment Alignment=Right!
end type

type em_year from editmask within u_budget_cat
int X=974
int Y=261
int Width=330
int Height=101
int TabOrder=20
Alignment Alignment=Right!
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

event modified;ib_changed = TRUE

/*  When all the correct data is entered, then
    enable the next tab page  */
If of_valid ( ) Then 
	w_budget_maint.tab_1.uo_spread.of_set ( TRUE ) 
Else
	w_budget_maint.tab_1.uo_spread.of_set ( FALSE ) 
End If 
end event

type st_year from u_statictext within u_budget_cat
int X=513
int Y=289
int Width=316
int Height=57
string Text="Budget Year:"
Alignment Alignment=Right!
end type

type gb_1 from groupbox within u_budget_cat
int X=257
int Y=185
int Width=1971
int Height=473
int TabOrder=10
string Text="Budget Categorization"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

