$PBExportHeader$w_print_zoom.srw
$PBExportComments$Print Preview Zoom Options
forward
global type w_print_zoom from w_for_center
end type
type cb_cancel from u_cancel within w_print_zoom
end type
type cb_ok from u_ok within w_print_zoom
end type
type rb_30 from radiobutton within w_print_zoom
end type
type rb_65 from radiobutton within w_print_zoom
end type
type rb_100 from radiobutton within w_print_zoom
end type
type rb_200 from radiobutton within w_print_zoom
end type
type rb_custom from radiobutton within w_print_zoom
end type
type em_custom from editmask within w_print_zoom
end type
type gb_zoom_options from groupbox within w_print_zoom
end type
end forward

shared variables
string ss_select_zoom
end variables

global type w_print_zoom from w_for_center
int Width=1207
int Height=712
boolean TitleBar=true
string Title="Print Zoom Options"
long BackColor=79416533
cb_cancel cb_cancel
cb_ok cb_ok
rb_30 rb_30
rb_65 rb_65
rb_100 rb_100
rb_200 rb_200
rb_custom rb_custom
em_custom em_custom
gb_zoom_options gb_zoom_options
end type
global w_print_zoom w_print_zoom

type variables
string is_select_zoom
end variables

event open;call super::open;/*  Set the zoom from previous session  */
If ss_select_zoom > "" Then
	CHOOSE CASE ss_select_zoom 
		CASE '200'
			rb_200.checked = TRUE
		CASE '100'
			rb_100.checked = TRUE
		CASE '65'
			rb_65.checked = TRUE
		CASE '30'
			rb_30.checked = TRUE
		CASE ELSE
			rb_custom.checked = TRUE
			em_custom.text = ss_select_zoom
	END CHOOSE 
Else 
	/*  Set the spin control to a default value  */
	em_custom.text = "65"
	/*  Check the default radiobutton  */
	rb_100.checked = TRUE
End If
end event

on w_print_zoom.create
int iCurrent
call super::create
this.cb_cancel=create cb_cancel
this.cb_ok=create cb_ok
this.rb_30=create rb_30
this.rb_65=create rb_65
this.rb_100=create rb_100
this.rb_200=create rb_200
this.rb_custom=create rb_custom
this.em_custom=create em_custom
this.gb_zoom_options=create gb_zoom_options
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.cb_cancel
this.Control[iCurrent+2]=this.cb_ok
this.Control[iCurrent+3]=this.rb_30
this.Control[iCurrent+4]=this.rb_65
this.Control[iCurrent+5]=this.rb_100
this.Control[iCurrent+6]=this.rb_200
this.Control[iCurrent+7]=this.rb_custom
this.Control[iCurrent+8]=this.em_custom
this.Control[iCurrent+9]=this.gb_zoom_options
end on

on w_print_zoom.destroy
call super::destroy
destroy(this.cb_cancel)
destroy(this.cb_ok)
destroy(this.rb_30)
destroy(this.rb_65)
destroy(this.rb_100)
destroy(this.rb_200)
destroy(this.rb_custom)
destroy(this.em_custom)
destroy(this.gb_zoom_options)
end on

type cb_cancel from u_cancel within w_print_zoom
int X=818
int Y=140
int TabOrder=80
end type

on clicked;/*  Return the default zoom  */
CloseWithReturn ( Parent, "100" ) 
end on

type cb_ok from u_ok within w_print_zoom
int X=814
int Y=48
int TabOrder=70
end type

event clicked;/*  Get the zoom value depending on the 
    radio button checked  */
If rb_200.checked = TRUE Then
	ss_select_zoom = rb_200.tag
ElseIf rb_100.checked = TRUE Then
	ss_select_zoom = rb_100.tag
ElseIf rb_65.checked = TRUE Then
	ss_select_zoom = rb_65.tag
ElseIf rb_30.checked = TRUE Then
	ss_select_zoom = rb_30.tag
ElseIf rb_custom.checked = TRUE Then
	ss_select_zoom = em_custom.text
Else	 
	ss_select_zoom = rb_100.tag
End If 

/*  Return the chosen zoom value  */
CloseWithReturn ( Parent, ss_select_zoom ) 
end event

type rb_30 from radiobutton within w_print_zoom
int X=119
int Y=360
int Width=293
int Height=72
int TabOrder=40
string Tag="30"
string Text="&30%"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_65 from radiobutton within w_print_zoom
int X=119
int Y=276
int Width=375
int Height=72
int TabOrder=30
string Tag="65"
string Text="&65%"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_100 from radiobutton within w_print_zoom
int X=119
int Y=192
int Width=329
int Height=72
int TabOrder=20
string Tag="100"
string Text="&100%"
BorderStyle BorderStyle=StyleLowered!
boolean Checked=true
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_200 from radiobutton within w_print_zoom
int X=119
int Y=108
int Width=329
int Height=72
int TabOrder=10
string Tag="200"
string Text="&200%"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type rb_custom from radiobutton within w_print_zoom
int X=119
int Y=444
int Width=270
int Height=72
int TabOrder=50
string Text="Custom"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type em_custom from editmask within w_print_zoom
int X=407
int Y=436
int Width=238
int Height=88
int TabOrder=60
BorderStyle BorderStyle=StyleLowered!
string Mask="###"
boolean Spin=true
double Increment=5
string MinMax="20~~300"
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

on getfocus;/*  If the user tabs into the spin control,
  then automatically check the custom radiobutton  */
rb_custom.checked = TRUE
end on

type gb_zoom_options from groupbox within w_print_zoom
int X=55
int Y=16
int Width=704
int Height=556
string Text="Magnification"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

