$PBExportHeader$w_about.srw
$PBExportComments$An "About this Application" Response Window
forward
global type w_about from w_for_center
end type
type st_author from u_statictext within w_about
end type
type cb_ok from u_ok within w_about
end type
type p_cashtrak from picture within w_about
end type
type p_icon from picture within w_about
end type
type st_version from statictext within w_about
end type
type mle_disclaim from multilineedit within w_about
end type
end forward

global type w_about from w_for_center
int Width=2071
int Height=916
boolean TitleBar=true
string Title="About"
long BackColor=79748288
st_author st_author
cb_ok cb_ok
p_cashtrak p_cashtrak
p_icon p_icon
st_version st_version
mle_disclaim mle_disclaim
end type
global w_about w_about

on w_about.create
int iCurrent
call super::create
this.st_author=create st_author
this.cb_ok=create cb_ok
this.p_cashtrak=create p_cashtrak
this.p_icon=create p_icon
this.st_version=create st_version
this.mle_disclaim=create mle_disclaim
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.st_author
this.Control[iCurrent+2]=this.cb_ok
this.Control[iCurrent+3]=this.p_cashtrak
this.Control[iCurrent+4]=this.p_icon
this.Control[iCurrent+5]=this.st_version
this.Control[iCurrent+6]=this.mle_disclaim
end on

on w_about.destroy
call super::destroy
destroy(this.st_author)
destroy(this.cb_ok)
destroy(this.p_cashtrak)
destroy(this.p_icon)
destroy(this.st_version)
destroy(this.mle_disclaim)
end on

event open;call super::open;mle_disclaim.Text = &
"This sample application source code (~"Code~") is provided to " + &
"you as is, without any warranty, and is only intended to help " + &
"facilitate your development efforts.  Neither Powersoft nor its " + &
"suppliers are liable for Code content and you assume full " + &
"responsibility for Code use.  The selling of Code by you, or the " + &
"distribution of Code by you to a third party, is strictly prohibited."
end event

type st_author from u_statictext within w_about
int X=27
int Y=428
int Width=1138
int Height=112
string Text="Written by Jane Cantz Powersoft Companion Products"
long TextColor=33554687
boolean Italic=true
end type

type cb_ok from u_ok within w_about
int X=421
int Y=680
int TabOrder=10
end type

type p_cashtrak from picture within w_about
int X=27
int Y=20
int Width=1138
int Height=384
string PictureName="ct_about.bmp"
boolean FocusRectangle=false
boolean OriginalSize=true
end type

type p_icon from picture within w_about
int X=146
int Y=56
int Width=219
int Height=192
boolean BringToTop=true
string PictureName="cashtrak.bmp"
boolean Border=true
BorderStyle BorderStyle=StyleLowered!
boolean FocusRectangle=false
end type

type st_version from statictext within w_about
int X=27
int Y=552
int Width=1138
int Height=72
boolean Enabled=false
string Text="Version III / PB 6.5"
Alignment Alignment=Center!
boolean FocusRectangle=false
long TextColor=8388608
long BackColor=79741120
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type mle_disclaim from multilineedit within w_about
int X=1202
int Y=36
int Width=699
int Height=716
boolean BringToTop=true
boolean Border=false
boolean AutoVScroll=true
boolean DisplayOnly=true
long TextColor=33554432
long BackColor=79741120
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

