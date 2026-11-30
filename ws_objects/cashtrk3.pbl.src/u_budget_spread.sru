$PBExportHeader$u_budget_spread.sru
$PBExportComments$Tab Page for Budget Spread
forward
global type u_budget_spread from UserObject
end type
type cb_view from u_commandbutton within u_budget_spread
end type
type st_year from statictext within u_budget_spread
end type
type cb_add from u_commandbutton within u_budget_spread
end type
type dw_budget_display2 from datawindow within u_budget_spread
end type
type st_info from statictext within u_budget_spread
end type
type cb_spread from u_commandbutton within u_budget_spread
end type
type em_amt from editmask within u_budget_spread
end type
type st_mobudget from u_statictext within u_budget_spread
end type
type em_months from editmask within u_budget_spread
end type
type st_months from u_statictext within u_budget_spread
end type
type st_start from u_statictext within u_budget_spread
end type
type em_start from editmask within u_budget_spread
end type
type dw_budget_display1 from datawindow within u_budget_spread
end type
type gb_1 from groupbox within u_budget_spread
end type
end forward

global type u_budget_spread from UserObject
int Width=2642
int Height=988
long BackColor=82889382
long PictureMaskColor=553648127
long TabTextColor=33554432
long TabBackColor=12632256
string PictureName="listbox!"
string PowerTipText="Budget Items"
string Text="Budget"
cb_view cb_view
st_year st_year
cb_add cb_add
dw_budget_display2 dw_budget_display2
st_info st_info
cb_spread cb_spread
em_amt em_amt
st_mobudget st_mobudget
em_months em_months
st_months st_months
st_start st_start
em_start em_start
dw_budget_display1 dw_budget_display1
gb_1 gb_1
end type
global u_budget_spread u_budget_spread

type variables
boolean ib_changed
int ii_start, ii_total
int ii_year
string is_cat1
string is_cat2
end variables

forward prototypes
public subroutine of_insert ()
public subroutine of_set_title ()
public subroutine of_set (boolean ab_enabled)
end prototypes

public subroutine of_insert ();long ll_row

/*  Reset the editmask controls  */
em_amt.text = ".00"
em_months.text = "12" 
em_start.text = "01"

/*  Reset the budget spread datawindows  */
dw_budget_display1.Reset ( ) 
dw_budget_display2.Reset ( ) 

/*  Insert new rows into the budget spread dws  */
ll_row = dw_budget_display1.InsertRow (0)
dw_budget_display1.ScrollToRow ( ll_row ) 

ll_row = dw_budget_display2.InsertRow (0)
dw_budget_display2.ScrollToRow ( ll_row ) 
end subroutine

public subroutine of_set_title ();/*  Set the titles using data from tab 1  */
gb_1.Text = "Spread Options for " + &
				w_budget_maint.tab_1.uo_cat.of_get_cat_display ( w_budget_maint.tab_1.uo_cat.dw_cat1 ) + &
				" / " + & 
				w_budget_maint.tab_1.uo_cat.of_get_cat_display ( w_budget_maint.tab_1.uo_cat.dw_cat2 ) 
	
st_year.Text = String ( w_budget_maint.tab_1.uo_cat.of_get_year ( ) )
end subroutine

public subroutine of_set (boolean ab_enabled);/*  Enable / Disable this tab  */
this.Enabled = ab_enabled
end subroutine

on u_budget_spread.create
this.cb_view=create cb_view
this.st_year=create st_year
this.cb_add=create cb_add
this.dw_budget_display2=create dw_budget_display2
this.st_info=create st_info
this.cb_spread=create cb_spread
this.em_amt=create em_amt
this.st_mobudget=create st_mobudget
this.em_months=create em_months
this.st_months=create st_months
this.st_start=create st_start
this.em_start=create em_start
this.dw_budget_display1=create dw_budget_display1
this.gb_1=create gb_1
this.Control[]={ this.cb_view,&
this.st_year,&
this.cb_add,&
this.dw_budget_display2,&
this.st_info,&
this.cb_spread,&
this.em_amt,&
this.st_mobudget,&
this.em_months,&
this.st_months,&
this.st_start,&
this.em_start,&
this.dw_budget_display1,&
this.gb_1}
end on

on u_budget_spread.destroy
destroy(this.cb_view)
destroy(this.st_year)
destroy(this.cb_add)
destroy(this.dw_budget_display2)
destroy(this.st_info)
destroy(this.cb_spread)
destroy(this.em_amt)
destroy(this.st_mobudget)
destroy(this.em_months)
destroy(this.st_months)
destroy(this.st_start)
destroy(this.em_start)
destroy(this.dw_budget_display1)
destroy(this.gb_1)
end on

event constructor;/*  Setup the Tab  */
of_insert ( ) 
of_set_title ( ) 
end event

type cb_view from u_commandbutton within u_budget_spread
int X=1376
int Y=728
int Width=507
int TabOrder=80
string Text="&View Current Entries"
end type

event clicked;call super::clicked;/*  Retrieve data for the detail tab  */
w_budget_maint.tab_1.uo_detail.of_set ( TRUE )
w_budget_maint.tab_1.uo_detail.of_retrieve ( ) 
/*  Select the tab  */
w_budget_maint.tab_1.SelectedTab = 3
end event

type st_year from statictext within u_budget_spread
int X=2158
int Y=180
int Width=219
int Height=72
boolean Enabled=false
string Text="none"
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type cb_add from u_commandbutton within u_budget_spread
int X=896
int Y=728
int Width=448
int TabOrder=70
boolean Enabled=false
boolean BringToTop=true
string Text="&Add to Budgets"
end type

event clicked;call super::clicked;decimal {2} ldc_amt, ldc_year
int li_i, li_year
long ll_new_row
string ls_colname
w_budget_maint ls_parent
s_budget_data lstr_budget

/*  Get a reference to the window this is on  */
ls_parent = w_acct_mgr_frame.GetActiveSheet ( )

/*  Get the categories and year chosen in tab 1  */
lstr_budget.cat1 = ls_parent.tab_1.uo_cat.of_get_category ( ls_parent.tab_1.uo_cat.dw_cat1 ) 
lstr_budget.cat2 = ls_parent.tab_1.uo_cat.of_get_category ( ls_parent.tab_1.uo_cat.dw_cat2 ) 
li_year = ls_parent.tab_1.uo_cat.of_get_year ( ) 

/*  Get the monthly amounts spread over the year  */
FOR li_i = ii_start to ii_total 
	
	/*  The column names are c1,c2,c3, etc...  */
   ls_colname = "c" + String (li_i) 

	/*  The year is split over two datawindows - 6 months each  */
	If li_i > 6 Then 
		ldc_amt = dw_budget_display2.GetItemDecimal ( 1, ls_colname )
	Else
		ldc_amt = dw_budget_display1.GetItemDecimal ( 1, ls_colname )
	End If
	
	lstr_budget.year_amt = ldc_year + ldc_amt
	lstr_budget.mo_amt = ldc_amt
	lstr_budget.month = li_i
	lstr_budget.year = li_year

	/*  Insert the amounts into the detail budget  */
	If ldc_amt <> 0 Then 
		ls_parent.tab_1.uo_detail.of_insert_all ( lstr_budget ) 
	End If

NEXT

/*  Update the budget detail  */
ls_parent.tab_1.uo_detail.of_update ( )

ib_changed = FALSE

w_budget_maint.tab_1.uo_detail.of_set ( TRUE ) 
end event

type dw_budget_display2 from datawindow within u_budget_spread
int X=539
int Y=552
int Width=1413
int Height=144
int TabOrder=50
string DataObject="d_budget_display2"
boolean Border=false
boolean LiveScroll=true
end type

event itemchanged;/*  Set changed flag  */
ib_changed = TRUE
end event

type st_info from statictext within u_budget_spread
int X=229
int Y=336
int Width=2071
int Height=80
boolean Enabled=false
boolean BringToTop=true
string Text="This is a preview of how the budget will be spread.  You may make individual changes here."
Alignment Alignment=Center!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=79741120
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type cb_spread from u_commandbutton within u_budget_spread
int X=535
int Y=728
int Width=325
int TabOrder=60
boolean BringToTop=true
string Text="&Spread"
end type

event clicked;call super::clicked;decimal {2} ldc_amt
decimal {0} ldc_num_months, ldc_start
int li_num_months, li_i
long ll_row1, ll_row2
string ls_colname

/*  Setup the spread datawindows  */
dw_budget_display1.Reset ( ) 
ll_row1 = dw_budget_display1.InsertRow (0)
dw_budget_display1.ScrollToRow ( ll_row1 ) 

dw_budget_display2.Reset ( ) 
ll_row2 = dw_budget_display2.InsertRow (0)
dw_budget_display2.ScrollToRow ( ll_row2 ) 

/*  Get the spread data  */
em_amt.GetData ( ldc_amt ) 
em_months.GetData ( ldc_num_months )
li_num_months = ldc_num_months
em_start.GetData ( ldc_start )
ii_start = ldc_start

/*  Spread the values across the months chosen  */
ii_total = li_num_months + ii_start - 1

If ii_total > 12 Then 
	MessageBox ( "Spread Error", "Number of months extends beyond December. " + & 
					 "Please adjust.", StopSign!, Ok! ) 
	Return
End If 

FOR li_i = ii_start to ii_total 
	
	/*  The year is split over two datawindows - 6 months each
	    Column names are c1,c2,c3, etc...  */
   ls_colname = "c" + String (li_i) 
	If li_i > 6 Then
		dw_budget_display2.SetItem ( 1, ls_colname, ldc_amt )
	Else
		dw_budget_display1.SetItem ( 1, ls_colname, ldc_amt )
	End If

NEXT
	
ib_changed = TRUE
cb_add.Enabled = TRUE

w_budget_maint.tab_1.uo_detail.of_set ( TRUE ) 
end event

type em_amt from editmask within u_budget_spread
int X=539
int Y=164
int Width=311
int Height=100
int TabOrder=10
BorderStyle BorderStyle=StyleLowered!
string Mask="###,###.00"
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_mobudget from u_statictext within u_budget_spread
int X=297
int Y=140
int Width=219
int Height=160
string Text="Monthly Budget Amount:"
Alignment Alignment=Left!
end type

type em_months from editmask within u_budget_spread
int X=1243
int Y=164
int Width=256
int Height=100
int TabOrder=20
Alignment Alignment=Center!
BorderStyle BorderStyle=StyleLowered!
string Mask="##"
boolean Spin=true
double Increment=1
string MinMax="1~~12"
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_months from u_statictext within u_budget_spread
int X=987
int Y=188
int Height=52
string Text="# Months:"
Alignment Alignment=Left!
end type

type st_start from u_statictext within u_budget_spread
int X=1614
int Y=168
int Width=197
int Height=108
string Text="Starting with:"
end type

type em_start from editmask within u_budget_spread
int X=1838
int Y=164
int Width=293
int Height=100
int TabOrder=30
Alignment Alignment=Center!
BorderStyle BorderStyle=StyleLowered!
string Mask="##"
boolean Spin=true
string DisplayData="Jan	1/Feb	2/Mar	3/Apr	4/May	5/Jun	6/Jul	7/Aug	8/Sep	9/Oct	10/Nov	11/Dec	12/"
double Increment=1
string MinMax="1~~1"
boolean UseCodeTable=true
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type dw_budget_display1 from datawindow within u_budget_spread
int X=539
int Y=416
int Width=1413
int Height=144
int TabOrder=40
string DataObject="d_budget_display1"
boolean Border=false
boolean LiveScroll=true
end type

event itemchanged;/*  Set the changed flag  */
ib_changed = TRUE
end event

type gb_1 from groupbox within u_budget_spread
int X=123
int Y=56
int Width=2295
int Height=832
string Text="Spread Options"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

