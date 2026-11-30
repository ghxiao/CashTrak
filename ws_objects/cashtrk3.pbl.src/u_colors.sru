$PBExportHeader$u_colors.sru
$PBExportComments$The TabPage for Customizing Colors
forward
global type u_colors from UserObject
end type
type dw_colors from datawindow within u_colors
end type
type cb_reset from u_commandbutton within u_colors
end type
type st_all from statictext within u_colors
end type
type st_loans from statictext within u_colors
end type
type st_withdraw from statictext within u_colors
end type
type st_deposits from statictext within u_colors
end type
type st_checks from statictext within u_colors
end type
type rb_all from radiobutton within u_colors
end type
type rb_loan from radiobutton within u_colors
end type
type rb_withdraw from radiobutton within u_colors
end type
type rb_deposits from radiobutton within u_colors
end type
type rb_checks from radiobutton within u_colors
end type
type gb_1 from groupbox within u_colors
end type
end forward

global type u_colors from UserObject
int Width=2099
int Height=1197
boolean Border=true
long BackColor=82889382
long PictureMaskColor=82889382
long TabTextColor=33554432
long TabBackColor=82889382
string PictureName="preferences!"
string PowerTipText="Customize Forms Background Colors"
string Text="Customize"
dw_colors dw_colors
cb_reset cb_reset
st_all st_all
st_loans st_loans
st_withdraw st_withdraw
st_deposits st_deposits
st_checks st_checks
rb_all rb_all
rb_loan rb_loan
rb_withdraw rb_withdraw
rb_deposits rb_deposits
rb_checks rb_checks
gb_1 gb_1
end type
global u_colors u_colors

type variables
boolean ib_changed
end variables

forward prototypes
public subroutine of_set_values ()
public subroutine of_update_values ()
end prototypes

public subroutine of_set_values ();/*  Get the user's chosen colors  */
st_checks.BackColor		= gstr_name_address.check_background
st_deposits.BackColor	= gstr_name_address.deposit_background
st_withdraw.BackColor	= gstr_name_address.withdraw_background
st_loans.BackColor		= gstr_name_address.payment_background
end subroutine

public subroutine of_update_values ();/*  Update the global structure with the user's choices  */
w_initialization.istr_name_address.check_background		= st_checks.BackColor
w_initialization.istr_name_address.deposit_background		= st_deposits.BackColor
w_initialization.istr_name_address.withdraw_background	= st_withdraw.BackColor
w_initialization.istr_name_address.payment_background		= st_loans.BackColor

/*  Call the event to indicate a change  */
Parent.Dynamic Event ct_changed ( ) 
end subroutine

event constructor;/*  Get the user's chosen colors  */
of_set_values ( ) 
end event

on u_colors.create
this.dw_colors=create dw_colors
this.cb_reset=create cb_reset
this.st_all=create st_all
this.st_loans=create st_loans
this.st_withdraw=create st_withdraw
this.st_deposits=create st_deposits
this.st_checks=create st_checks
this.rb_all=create rb_all
this.rb_loan=create rb_loan
this.rb_withdraw=create rb_withdraw
this.rb_deposits=create rb_deposits
this.rb_checks=create rb_checks
this.gb_1=create gb_1
this.Control[]={ this.dw_colors,&
this.cb_reset,&
this.st_all,&
this.st_loans,&
this.st_withdraw,&
this.st_deposits,&
this.st_checks,&
this.rb_all,&
this.rb_loan,&
this.rb_withdraw,&
this.rb_deposits,&
this.rb_checks,&
this.gb_1}
end on

on u_colors.destroy
destroy(this.dw_colors)
destroy(this.cb_reset)
destroy(this.st_all)
destroy(this.st_loans)
destroy(this.st_withdraw)
destroy(this.st_deposits)
destroy(this.st_checks)
destroy(this.rb_all)
destroy(this.rb_loan)
destroy(this.rb_withdraw)
destroy(this.rb_deposits)
destroy(this.rb_checks)
destroy(this.gb_1)
end on

type dw_colors from datawindow within u_colors
int X=1253
int Y=257
int Width=586
int Height=629
int TabOrder=60
string DataObject="d_colors"
boolean Border=false
boolean LiveScroll=true
end type

event clicked;long ll_clicked_color

ll_clicked_color = this.GetItemNumber ( row, "color_value" ) 

CHOOSE CASE TRUE
		
	CASE	rb_checks.Checked 
		st_checks.BackColor 		= ll_clicked_color
			
	CASE	rb_deposits.Checked
		st_deposits.BackColor 	= ll_clicked_color
			
	CASE	rb_withdraw.Checked
		st_withdraw.BackColor 	= ll_clicked_color
			
	CASE	rb_loan.Checked
		st_loans.BackColor 		= ll_clicked_color
			
	CASE	rb_all.Checked
		st_checks.BackColor 		= ll_clicked_color
		st_deposits.BackColor 	= ll_clicked_color
		st_withdraw.BackColor 	= ll_clicked_color
		st_loans.BackColor 		= ll_clicked_color
			
END CHOOSE

ib_changed = TRUE 

w_initialization.cb_apply.Enabled = TRUE
end event

type cb_reset from u_commandbutton within u_colors
int X=865
int Y=965
int TabOrder=70
string Text="&Reset"
end type

event clicked;call super::clicked;/*  Reset the colors to default values  */
st_checks.backcolor		= Long ( "16777175" ) 
st_deposits.backcolor	= Long ( "15921906" ) 
st_withdraw.backcolor	= Long ( "15269887" )
st_loans.backcolor		= Long ( "15925234" )  

ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

type st_all from statictext within u_colors
int X=691
int Y=725
int Width=389
int Height=81
boolean Enabled=false
boolean Border=true
BorderStyle BorderStyle=StyleLowered!
string Text="Sample Text"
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

type st_loans from statictext within u_colors
int X=691
int Y=625
int Width=389
int Height=81
boolean Enabled=false
boolean Border=true
BorderStyle BorderStyle=StyleLowered!
string Text="Sample Text"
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

type st_withdraw from statictext within u_colors
int X=691
int Y=525
int Width=389
int Height=81
boolean Enabled=false
boolean Border=true
BorderStyle BorderStyle=StyleLowered!
string Text="Sample Text"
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

type st_deposits from statictext within u_colors
int X=691
int Y=425
int Width=389
int Height=81
boolean Enabled=false
boolean Border=true
BorderStyle BorderStyle=StyleLowered!
string Text="Sample Text"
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

type st_checks from statictext within u_colors
int X=691
int Y=325
int Width=389
int Height=81
boolean Enabled=false
boolean Border=true
BorderStyle BorderStyle=StyleLowered!
string Text="Sample Text"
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

type rb_all from radiobutton within u_colors
int X=229
int Y=729
int Width=330
int Height=73
int TabOrder=50
string Text="All Forms"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_loan from radiobutton within u_colors
int X=229
int Y=629
int Width=247
int Height=73
int TabOrder=40
string Text="Loans"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_withdraw from radiobutton within u_colors
int X=229
int Y=529
int Width=394
int Height=73
int TabOrder=30
string Text="Withdrawals"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_deposits from radiobutton within u_colors
int X=229
int Y=429
int Width=375
int Height=73
int TabOrder=20
string Text="Deposits"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_checks from radiobutton within u_colors
int X=229
int Y=329
int Width=247
int Height=73
int TabOrder=10
string Text="Checks"
BorderStyle BorderStyle=StyleLowered!
boolean Checked=true
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type gb_1 from groupbox within u_colors
int X=151
int Y=181
int Width=1783
int Height=761
string Text="Color Selection"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

