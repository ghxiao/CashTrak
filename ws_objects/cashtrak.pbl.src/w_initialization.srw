$PBExportHeader$w_initialization.srw
$PBExportComments$Set INI file values for Name/Address, DB Connection and Color choices.
forward
global type w_initialization from w_for_center
end type
type cb_ok from u_ok within w_initialization
end type
type cb_cancel from u_cancel within w_initialization
end type
type cb_apply from u_commandbutton within w_initialization
end type
type tab_1 from tab within w_initialization
end type
type uo_name from u_name_address within tab_1
end type
type uo_db from u_database within tab_1
end type
type uo_color from u_colors within tab_1
end type
type tab_1 from tab within w_initialization
uo_name uo_name
uo_db uo_db
uo_color uo_color
end type
end forward

global type w_initialization from w_for_center
int Width=2176
int Height=1568
boolean TitleBar=true
string Title="Initialization Information"
string Icon="Asterisk!"
cb_ok cb_ok
cb_cancel cb_cancel
cb_apply cb_apply
tab_1 tab_1
end type
global w_initialization w_initialization

type variables
boolean ib_change_ini
boolean ib_db_changed
s_name_and_address istr_name_address
end variables

forward prototypes
public subroutine wf_create_ini (s_name_and_address astr_name_address)
end prototypes

public subroutine wf_create_ini (s_name_and_address astr_name_address);
/*  This function creates or updates the application INI file.
    The information is taken from the structure containing name
    and address information.  */
int li_file_num
string li_write_string

/*  Open the INI file with Replace option  */
li_file_num = FileOpen ( gs_inifile, LineMode!, Write!, LockReadWrite!, Replace! )

/*  Write the appropriate entries to the file  */
li_write_string = "[Address]"
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "FirstName="		+ astr_name_address.first_name
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "MiddleI="			+ astr_name_address.middle_i
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "LastName="			+ astr_name_address.last_name
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Street="			+ astr_name_address.street
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "City="				+ astr_name_address.city
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "State="				+ astr_name_address.state
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Zip="				+ astr_name_address.zip
FileWrite ( li_file_num, li_write_string ) 

li_write_string = " "		
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "[Colors]"		
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Checks="			+ String (astr_name_address.check_background)
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Deposits="			+ String (astr_name_address.deposit_background)
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Withdraws="		+ String (astr_name_address.withdraw_background)
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Payments="			+ String (astr_name_address.payment_background)
FileWrite ( li_file_num, li_write_string ) 

li_write_string = " "		
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "[DataBase]"		
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "DBMS="					+ astr_name_address.db_connect.dbms
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Database="				+ astr_name_address.db_connect.database
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "UserID=" 				+ astr_name_address.db_connect.userid
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "DatabasePassword="	+ astr_name_address.db_connect.databasepassword
FileWrite ( li_file_num, li_write_string )

li_write_string = "ServerName="			+ astr_name_address.db_connect.servername
FileWrite ( li_file_num, li_write_string )

li_write_string = "LogId="					+ astr_name_address.db_connect.logid
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "LogPassword="			+ astr_name_address.db_connect.logpassword
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "DbParm="				+ astr_name_address.db_connect.dbparm
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "Autocommit="			+ String ( astr_name_address.db_connect.autocommit ) 
FileWrite ( li_file_num, li_write_string ) 

li_write_string = " "		
FileWrite ( li_file_num, li_write_string ) 

li_write_string = "[Options]"		
FileWrite ( li_file_num, li_write_string ) 

/*  Close the INI file  */
FileClose ( li_file_num ) 

/*  Update the structure with new information  */
gstr_name_address = istr_name_address
ib_change_ini = FALSE
end subroutine

on w_initialization.destroy
call w_for_center::destroy
destroy(this.cb_ok)
destroy(this.cb_cancel)
destroy(this.cb_apply)
destroy(this.tab_1)
end on

on w_initialization.create
int iCurrent
call w_for_center::create
this.cb_ok=create cb_ok
this.cb_cancel=create cb_cancel
this.cb_apply=create cb_apply
this.tab_1=create tab_1
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=cb_ok
this.Control[iCurrent+2]=cb_cancel
this.Control[iCurrent+3]=cb_apply
this.Control[iCurrent+4]=tab_1
end on

event closequery;call w_for_center::closequery;/*  Prompt the user if they haven't saved changes  */
int li_rc

If ib_change_ini Then 
	li_rc = MessageBox ( "Closing " + this.title, + &
		"Do you want to save changes?", Question!, YesNoCancel! )
	If li_rc = 1 Then 
		cb_ok.TriggerEvent ( Clicked! ) 
		Return 
	ElseIf li_rc = 2 Then
		Return
	Else 
		Message.ReturnValue = 1
	End If 
End If 
end event

event open;call w_for_center::open;/*  Save an instance of the global structure  */
istr_name_address = gstr_name_address
end event

type cb_ok from u_ok within w_initialization
int X=558
int Y=1284
int TabOrder=20
end type

event clicked;int li_x, li_next, li_rc
w_check_detail lw_this_win

/*  Apply the changes  */
If cb_apply.Enabled = TRUE Then cb_apply.TriggerEvent ( Clicked! ) 

/*  If the user changes something, then update the INI file  */
If ib_change_ini Then wf_create_ini ( istr_name_address ) 

/*  If first time running this app, then display the
    following message.  */
If	gi_first_time = 1 Then
	gi_first_time = MessageBox ( "Thank You", + &
		"Do you wish to setup your accounts now?", Question!, YesNo!)
End If 

/*  Change the frame's title to display the owner's name  */
If IsValid ( w_acct_mgr_frame ) Then 
	w_acct_mgr_frame.Title =	"CashTRACK - Financial Manager for " 	+ &
										gstr_name_address.first_name	+ " " 	+ &
										gstr_name_address.middle_i		+ " " 	+ &
										gstr_name_address.last_name
End If

/*  Determine if any open sheets exist which need
    to have the color changes applied  */
If IsValid (w_acct_mgr_frame) Then 
	/*  Get the number of open sheets  */
	li_next = UpperBound (w_acct_mgr_frame.iw_sheets_open)
	/*  Loop thru the sheets, if a Forms window, then change the color  */
   FOR li_x = 1 to li_next 
		If Not IsNull ( w_acct_mgr_frame.iw_sheets_open[li_x] ) Then
			If ClassName ( w_acct_mgr_frame.iw_sheets_open[li_x] ) = "w_check_detail" Then
				lw_this_win = w_acct_mgr_frame.iw_sheets_open[li_x]

				/*  The color depends on the form type  */
         	CHOOSE CASE lw_this_win.dw_1.DataObject
					CASE "d_check_detail"
						lw_this_win.is_color = String ( gstr_name_address.check_background )
					CASE "d_deposit_detail"
						lw_this_win.is_color = String ( gstr_name_address.deposit_background )
					CASE "d_withdraw_detail"
						lw_this_win.is_color = String ( gstr_name_address.withdraw_background )	
					CASE "d_payment_detail"
						lw_this_win.is_color = String ( gstr_name_address.payment_background )	
				END CHOOSE

				/*  Change the colors  */
				lw_this_win.wf_change_colors ( ) 
				/*  Change the name and address  */
				lw_this_win.wf_modify_name ( ) 

			End If 
		End If
	NEXT
End If 	
	
/*  Set the transaction object  */
SQLCA.DBMS       		= gstr_name_address.db_connect.dbms
SQLCA.Database   		= gstr_name_address.db_connect.database
SQLCA.LogID      		= gstr_name_address.db_connect.logid
SQLCA.LogPass    		= gstr_name_address.db_connect.logpassword
SQLCA.ServerName 		= gstr_name_address.db_connect.servername
SQLCA.UserID     		= gstr_name_address.db_connect.userid
SQLCA.DBPass  			= gstr_name_address.db_connect.databasepassword
SQLCA.DbParm     		= gstr_name_address.db_connect.dbparm
SQLCA.AutoCommit		= gstr_name_address.db_connect.autocommit

/*  Try and connect if the connection info changed  */
If ib_db_changed Then 
	DISCONNECT USING SQLCA ;
	CONNECT USING SQLCA ;

	If SQLCA.SqlCode <> 0 Then
		MessageBox ( "Connect Error", SQLCA.SqlErrText, Information!, Ok! )
		li_rc = MessageBox ( "Database connection unavailable", "Select 'Ok' to try " + &
				"connecting again~nor 'Cancel' to exit the application", Information!, OkCancel!)
		If li_rc = 1 Then  
			Return			//  Connect failed, user wants to retry
		Else 
			Halt Close		//  Connect failed, user doesn't want to retry
		End If
	End If 
End If 

Close ( Parent )
end event

type cb_cancel from u_cancel within w_initialization
int X=896
int Y=1284
int TabOrder=30
end type

type cb_apply from u_commandbutton within w_initialization
int X=1225
int Y=1284
int TabOrder=40
boolean Enabled=false
string Text="&Apply"
end type

event clicked;call u_commandbutton::clicked;/*  Apply changes by calling a function
    on each of the tab pages  */
tab_1.uo_name.of_update_values ( ) 
tab_1.uo_db.of_update_values ( ) 
tab_1.uo_color.of_update_values ( ) 

this.enabled = FALSE
end event

type tab_1 from tab within w_initialization
event ct_changed ( )
int X=14
int Y=16
int Width=2121
int Height=1432
int TabOrder=10
boolean PowerTips=true
Alignment Alignment=Center!
int SelectedTab=1
long BackColor=79741120
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
uo_name uo_name
uo_db uo_db
uo_color uo_color
end type

event ct_changed;/*  Data affecting the INI file has changed  */
ib_change_ini = TRUE

If this.SelectedTab = 2 Then
	/*  Data affecting the database connection has changed  */
	ib_db_changed = TRUE
End If
end event

on tab_1.create
this.uo_name=create uo_name
this.uo_db=create uo_db
this.uo_color=create uo_color
this.Control[]={ this.uo_name,&
this.uo_db,&
this.uo_color}
end on

on tab_1.destroy
destroy(this.uo_name)
destroy(this.uo_db)
destroy(this.uo_color)
end on

type uo_name from u_name_address within tab_1
int X=18
int Y=112
int Width=2085
int Height=1304
boolean Border=false
BorderStyle BorderStyle=StyleBox!
long BackColor=79741120
long TabBackColor=79741120
long PictureMaskColor=12632256
end type

type uo_db from u_database within tab_1
int X=18
int Y=112
int Width=2085
int Height=1304
boolean Border=false
BorderStyle BorderStyle=StyleBox!
long BackColor=79741120
long TabBackColor=79741120
long PictureMaskColor=12632256
string PictureName="DatabaseProfile5!"
end type

type uo_color from u_colors within tab_1
int X=18
int Y=112
int Width=2085
int Height=1304
boolean Border=false
BorderStyle BorderStyle=StyleBox!
long BackColor=79741120
long TabBackColor=79741120
long PictureMaskColor=12632256
end type

