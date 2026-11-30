$PBExportHeader$u_name_address.sru
$PBExportComments$The TabPage for Name & Address entry
forward
global type u_name_address from UserObject
end type
type sle_first from singlelineedit within u_name_address
end type
type sle_middle from singlelineedit within u_name_address
end type
type sle_last from singlelineedit within u_name_address
end type
type sle_city from singlelineedit within u_name_address
end type
type sle_street from singlelineedit within u_name_address
end type
type sle_state from singlelineedit within u_name_address
end type
type sle_zip from singlelineedit within u_name_address
end type
type gb_name from groupbox within u_name_address
end type
type gb_street from groupbox within u_name_address
end type
type gb_city from groupbox within u_name_address
end type
end forward

global type u_name_address from UserObject
int Width=2309
int Height=1241
boolean Border=true
long BackColor=82889382
long PictureMaskColor=82889382
long TabTextColor=33554432
long TabBackColor=82889382
string PictureName="custom025!"
string PowerTipText="Set Name && Address"
string Text="Name & Address"
sle_first sle_first
sle_middle sle_middle
sle_last sle_last
sle_city sle_city
sle_street sle_street
sle_state sle_state
sle_zip sle_zip
gb_name gb_name
gb_street gb_street
gb_city gb_city
end type
global u_name_address u_name_address

type variables
boolean ib_changed
end variables

forward prototypes
public subroutine of_set_values ()
public subroutine of_update_values ()
end prototypes

public subroutine of_set_values ();/*  Populate the SLEs with the structure info  */
sle_first.text			= gstr_name_address.first_name	
sle_middle.text		= gstr_name_address.middle_i
sle_last.text			= gstr_name_address.last_name
sle_street.text		= gstr_name_address.street
sle_city.text			= gstr_name_address.city	
sle_state.text			= gstr_name_address.state
sle_zip.text			= gstr_name_address.zip

sle_first.SetFocus ( ) 
end subroutine

public subroutine of_update_values ();/*  Populate the instance structure info  */
w_initialization.istr_name_address.first_name	= sle_first.text	
w_initialization.istr_name_address.middle_i		= sle_middle.text
w_initialization.istr_name_address.last_name		= sle_last.text
w_initialization.istr_name_address.street			= sle_street.text
w_initialization.istr_name_address.city			= sle_city.text
w_initialization.istr_name_address.state			= sle_state.text
w_initialization.istr_name_address.zip				= sle_zip.text

/*  Call the changed event  */
Parent.Dynamic Event ct_changed ( ) 
end subroutine

on u_name_address.create
this.sle_first=create sle_first
this.sle_middle=create sle_middle
this.sle_last=create sle_last
this.sle_city=create sle_city
this.sle_street=create sle_street
this.sle_state=create sle_state
this.sle_zip=create sle_zip
this.gb_name=create gb_name
this.gb_street=create gb_street
this.gb_city=create gb_city
this.Control[]={ this.sle_first,&
this.sle_middle,&
this.sle_last,&
this.sle_city,&
this.sle_street,&
this.sle_state,&
this.sle_zip,&
this.gb_name,&
this.gb_street,&
this.gb_city}
end on

on u_name_address.destroy
destroy(this.sle_first)
destroy(this.sle_middle)
destroy(this.sle_last)
destroy(this.sle_city)
destroy(this.sle_street)
destroy(this.sle_state)
destroy(this.sle_zip)
destroy(this.gb_name)
destroy(this.gb_street)
destroy(this.gb_city)
end on

event constructor;/*  Set the values in the controls  */
of_set_values ( ) 
end event

type sle_first from singlelineedit within u_name_address
int X=321
int Y=249
int Width=663
int Height=89
int TabOrder=10
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event modified;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

event getfocus;/*  Highlight the current text  */
this.SelectText ( 1, Len ( this.Text ) ) 
end event

type sle_middle from singlelineedit within u_name_address
int X=1006
int Y=249
int Width=110
int Height=89
int TabOrder=20
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event modified;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

event getfocus;/*  Highlight the current text  */
this.SelectText ( 1, Len ( this.Text ) ) 
end event

type sle_last from singlelineedit within u_name_address
int X=1139
int Y=249
int Width=622
int Height=89
int TabOrder=30
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event modified;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

event getfocus;/*  Highlight the current text  */
this.SelectText ( 1, Len ( this.Text ) ) 
end event

type sle_city from singlelineedit within u_name_address
int X=321
int Y=765
int Width=787
int Height=89
int TabOrder=50
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event modified;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

event getfocus;/*  Highlight the current text  */
this.SelectText ( 1, Len ( this.Text ) ) 
end event

type sle_street from singlelineedit within u_name_address
int X=325
int Y=509
int Width=1436
int Height=89
int TabOrder=40
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event modified;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

event getfocus;/*  Highlight the current text  */
this.SelectText ( 1, Len ( this.Text ) ) 
end event

type sle_state from singlelineedit within u_name_address
int X=1130
int Y=765
int Width=170
int Height=89
int TabOrder=60
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event modified;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

event getfocus;/*  Highlight the current text  */
this.SelectText ( 1, Len ( this.Text ) ) 
end event

type sle_zip from singlelineedit within u_name_address
int X=1322
int Y=765
int Width=444
int Height=89
int TabOrder=70
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event modified;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

event getfocus;/*  Highlight the current text  */
this.SelectText ( 1, Len ( this.Text ) ) 
end event

type gb_name from groupbox within u_name_address
int X=247
int Y=165
int Width=1587
int Height=229
string Text="Your Name (First, MI, Last)"
BorderStyle BorderStyle=StyleRaised!
long TextColor=33554687
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type gb_street from groupbox within u_name_address
int X=247
int Y=421
int Width=1587
int Height=229
string Text="Street Address"
BorderStyle BorderStyle=StyleRaised!
long TextColor=33554687
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type gb_city from groupbox within u_name_address
int X=247
int Y=677
int Width=1587
int Height=229
string Text="City, State, Zip"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

