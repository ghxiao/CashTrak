$PBExportHeader$u_database.sru
$PBExportComments$The TabPage for Database Connection Options
forward
global type u_database from UserObject
end type
type ddlb_dbms from dropdownlistbox within u_database
end type
type st_dbms from statictext within u_database
end type
type st_database from statictext within u_database
end type
type st_logid from statictext within u_database
end type
type st_logpass from statictext within u_database
end type
type st_server from statictext within u_database
end type
type st_userid from statictext within u_database
end type
type st_pass from statictext within u_database
end type
type st_dbparm from statictext within u_database
end type
type sle_database from singlelineedit within u_database
end type
type sle_logid from singlelineedit within u_database
end type
type sle_logpassword from singlelineedit within u_database
end type
type sle_servername from singlelineedit within u_database
end type
type sle_userid from singlelineedit within u_database
end type
type sle_databasepassword from singlelineedit within u_database
end type
type sle_dbparm from singlelineedit within u_database
end type
type cbx_autocommit from checkbox within u_database
end type
type gb_1 from groupbox within u_database
end type
end forward

global type u_database from UserObject
int Width=2075
int Height=1208
boolean Border=true
long BackColor=82889382
long PictureMaskColor=82889382
long TabTextColor=33554432
long TabBackColor=82889382
string PictureName="databaseprofile!"
string PowerTipText="Set Database Connection Options"
string Text="Database"
ddlb_dbms ddlb_dbms
st_dbms st_dbms
st_database st_database
st_logid st_logid
st_logpass st_logpass
st_server st_server
st_userid st_userid
st_pass st_pass
st_dbparm st_dbparm
sle_database sle_database
sle_logid sle_logid
sle_logpassword sle_logpassword
sle_servername sle_servername
sle_userid sle_userid
sle_databasepassword sle_databasepassword
sle_dbparm sle_dbparm
cbx_autocommit cbx_autocommit
gb_1 gb_1
end type
global u_database u_database

type variables
boolean ib_changed
end variables

forward prototypes
public subroutine of_set_values ()
public subroutine of_update_values ()
end prototypes

public subroutine of_set_values ();s_sqlca_info lstr_sqlca_info

/*  Set the values from the global structure  */
lstr_sqlca_info = gstr_name_address.db_connect

ddlb_dbms.text 					= lstr_sqlca_info.dbms 				
sle_database.text 				= lstr_sqlca_info.database 			
sle_servername.text				= lstr_sqlca_info.servername 		
sle_databasepassword.text		= lstr_sqlca_info.databasepassword
sle_userid.text 					= lstr_sqlca_info.userid
sle_logid.text						= lstr_sqlca_info.logid
sle_logpassword.text				= lstr_sqlca_info.logpassword
sle_dbparm.text					= lstr_sqlca_info.dbparm
cbx_autocommit.checked			= lstr_sqlca_info.autocommit

/*  If nothing has been set, then suggest WatCom  */
If ddlb_dbms.Text = "" Then
	ddlb_dbms.Text = "ODBC"
	sle_dbparm.Text = "ConnectString='DSN=CashTrak;UID=dba;PWD=sql'"
End If
end subroutine

public subroutine of_update_values ();s_sqlca_info lstr_sqlca_info

/*  Set the new values in the local structure  */
lstr_sqlca_info.dbms 				= ddlb_dbms.text			
lstr_sqlca_info.database 			= sle_database.text		
lstr_sqlca_info.servername 		= sle_servername.text
lstr_sqlca_info.databasepassword	= sle_databasepassword.text
lstr_sqlca_info.userid				= sle_userid.text 
lstr_sqlca_info.logid				= sle_logid.text		
lstr_sqlca_info.logpassword		= sle_logpassword.text	
lstr_sqlca_info.dbparm				= sle_dbparm.text
lstr_sqlca_info.autocommit			= cbx_autocommit.checked

w_initialization.istr_name_address.db_connect = lstr_sqlca_info

ib_changed = FALSE

/*  Call the changed routine  */
Parent.Dynamic Event ct_changed ( ) 
end subroutine

event constructor;/*  Set the values in the controls  */
of_set_values ( )
end event

on u_database.create
this.ddlb_dbms=create ddlb_dbms
this.st_dbms=create st_dbms
this.st_database=create st_database
this.st_logid=create st_logid
this.st_logpass=create st_logpass
this.st_server=create st_server
this.st_userid=create st_userid
this.st_pass=create st_pass
this.st_dbparm=create st_dbparm
this.sle_database=create sle_database
this.sle_logid=create sle_logid
this.sle_logpassword=create sle_logpassword
this.sle_servername=create sle_servername
this.sle_userid=create sle_userid
this.sle_databasepassword=create sle_databasepassword
this.sle_dbparm=create sle_dbparm
this.cbx_autocommit=create cbx_autocommit
this.gb_1=create gb_1
this.Control[]={this.ddlb_dbms,&
this.st_dbms,&
this.st_database,&
this.st_logid,&
this.st_logpass,&
this.st_server,&
this.st_userid,&
this.st_pass,&
this.st_dbparm,&
this.sle_database,&
this.sle_logid,&
this.sle_logpassword,&
this.sle_servername,&
this.sle_userid,&
this.sle_databasepassword,&
this.sle_dbparm,&
this.cbx_autocommit,&
this.gb_1}
end on

on u_database.destroy
destroy(this.ddlb_dbms)
destroy(this.st_dbms)
destroy(this.st_database)
destroy(this.st_logid)
destroy(this.st_logpass)
destroy(this.st_server)
destroy(this.st_userid)
destroy(this.st_pass)
destroy(this.st_dbparm)
destroy(this.sle_database)
destroy(this.sle_logid)
destroy(this.sle_logpassword)
destroy(this.sle_servername)
destroy(this.sle_userid)
destroy(this.sle_databasepassword)
destroy(this.sle_dbparm)
destroy(this.cbx_autocommit)
destroy(this.gb_1)
end on

type ddlb_dbms from dropdownlistbox within u_database
int X=800
int Y=192
int Width=791
int Height=308
int TabOrder=20
BorderStyle BorderStyle=StyleLowered!
boolean VScrollBar=true
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
string Item[]={"ODBC - WatCom",&
"Sybase SqlServer",&
"Syc - System 10",&
"O73 - Oracle",&
"Informix"}
end type

event selectionchanged;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

type st_dbms from statictext within u_database
int X=503
int Y=196
int Width=247
int Height=72
boolean Enabled=false
string Text="DBMS"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_database from statictext within u_database
int X=485
int Y=316
int Width=265
int Height=72
boolean Enabled=false
string Text="Database"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_logid from statictext within u_database
int X=503
int Y=408
int Width=247
int Height=72
boolean Enabled=false
string Text="LogId"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_logpass from statictext within u_database
int X=503
int Y=500
int Width=247
int Height=72
boolean Enabled=false
string Text="LogPass"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_server from statictext within u_database
int X=416
int Y=592
int Width=334
int Height=72
boolean Enabled=false
string Text="ServerName"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_userid from statictext within u_database
int X=503
int Y=684
int Width=247
int Height=72
boolean Enabled=false
string Text="UserId"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_pass from statictext within u_database
int X=389
int Y=776
int Width=361
int Height=72
boolean Enabled=false
string Text="DB Password"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type st_dbparm from statictext within u_database
int X=503
int Y=868
int Width=247
int Height=72
boolean Enabled=false
string Text="DBParm"
Alignment Alignment=Right!
boolean FocusRectangle=false
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type sle_database from singlelineedit within u_database
int X=800
int Y=312
int Width=791
int Height=80
int TabOrder=30
BorderStyle BorderStyle=StyleLowered!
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

type sle_logid from singlelineedit within u_database
int X=800
int Y=404
int Width=791
int Height=80
int TabOrder=40
BorderStyle BorderStyle=StyleLowered!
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

type sle_logpassword from singlelineedit within u_database
int X=800
int Y=496
int Width=791
int Height=80
int TabOrder=50
BorderStyle BorderStyle=StyleLowered!
boolean PassWord=true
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

type sle_servername from singlelineedit within u_database
int X=800
int Y=588
int Width=791
int Height=80
int TabOrder=60
BorderStyle BorderStyle=StyleLowered!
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

type sle_userid from singlelineedit within u_database
int X=800
int Y=680
int Width=791
int Height=80
int TabOrder=70
BorderStyle BorderStyle=StyleLowered!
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

type sle_databasepassword from singlelineedit within u_database
int X=800
int Y=772
int Width=791
int Height=80
int TabOrder=80
BorderStyle BorderStyle=StyleLowered!
boolean PassWord=true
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

type sle_dbparm from singlelineedit within u_database
int X=800
int Y=864
int Width=791
int Height=80
int TabOrder=90
BorderStyle BorderStyle=StyleLowered!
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

type cbx_autocommit from checkbox within u_database
int X=498
int Y=964
int Width=366
int Height=72
string Text="Autocommit  "
BorderStyle BorderStyle=StyleLowered!
boolean LeftText=true
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event clicked;/*  Set the changed attribute  */
ib_changed = TRUE
w_initialization.cb_apply.Enabled = TRUE
end event

type gb_1 from groupbox within u_database
int X=297
int Y=92
int Width=1486
int Height=996
int TabOrder=10
string Text="Connection Information"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=67108864
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

