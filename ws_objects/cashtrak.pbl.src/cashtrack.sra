$PBExportHeader$cashtrack.sra
$PBExportComments$A Personal Account Manager Application
forward
global transaction sqlca
global dynamicdescriptionarea sqlda
global dynamicstagingarea sqlsa
global error error
global message message
end forward

global variables
s_name_and_address gstr_name_address
int gi_first_time=1
string gs_inifile
end variables

global type cashtrack from application
 integer highdpimode = 0
string appruntimeversion = "25.1.0.6464"
end type
global cashtrack cashtrack

type prototypes

end prototypes

forward prototypes
public subroutine of_getappini ()
end prototypes

public subroutine of_getappini ();environment luo_env

/*  Get the environment information  */
If GetEnvironment ( luo_env ) <> 1 Then
   MessageBox( "Application: Open", "Unable to get environment information.~nHalting ..." )
    Halt
End If

/*  Set the name of the application INI file  */
CHOOSE CASE luo_env.OsType

  CASE Windows!, WindowsNT!
     gs_inifile = "cashtrak.ini"

  CASE Sol2!, Aix!, Hpux!
     gs_inifile = ".cashtrak.ini"

  CASE Macintosh!
     gs_inifile = "CashTrack Preferences"

  CASE ELSE
    MessageBox( "Application: Open", "Unrecognized operating system.~nHalting ..." )
    Halt

END CHOOSE
end subroutine

event open;int li_rc
string ls_inifile
s_sqlca_info lstr_SQLCA_info
 
SetPointer ( HourGlass! )

dwMessageTitle = "CashTRACK Error"

/*  Determine if this is the first time running this 
	 application  If so, then prompt to setup an INI file  */
of_GetAppIni ( ) 

If	Not FileExists ( gs_inifile ) Then
	li_rc = MessageBox ( "Cannot Find Initialization File", &
		"Do you wish to perform Setup now?", Question!, YesNo!)
	If	li_rc = 1 Then
		/*  Set defaults  */
		gstr_name_address.check_background		= Long ( "16777175" ) 
		gstr_name_address.deposit_background	= Long ( "15921906" ) 
		gstr_name_address.withdraw_background	= Long ( "15269887" )
		gstr_name_address.payment_background	= Long ( "15925234" )

		/*  INI Setup Dialog  */
		Open ( w_initialization )

	Else
		Return
	End If 
End If

gi_first_time = 0

/*  Process the existing INI file  */
If	f_Process_Ini ( ) Then 
		
	/*  Connect to the database  */
	If SQLCA.DbHandle ( ) = 0 Then 
		CONNECT using SQLCA ;
	End If 

	/*  If the connection fails, give the user a
	    chance to enter proper connection information  */
	DO UNTIL SQLCA.SqlCode = 0

		If	SQLCA.SqlCode <> 0 Then
			MessageBox ( "Connect Error", SQLCA.SqlErrText, Information!, Ok! )
			li_rc = MessageBox ( "Database connection unavailable", "Select 'Ok' to try " + &
				"connecting again~nor 'Cancel' to exit the application", Information!, OkCancel!)
			If li_rc = 1 Then  
				Open ( w_initialization ) 
			Else 
				Halt Close 
			End If
		End If 

	LOOP

	/*  Connection was successful, open the MDI Frame  */
	Open ( w_acct_mgr_frame ) 
	
End If
end event

event close;/*  Close the database connection  */
If SQLCA.DbHandle ( ) <> 0 Then  
	DISCONNECT using SQLCA ;    
	If SQLCA.SqlCode <> 0 Then
		MessageBox ( "Disconnect Error", SQLCA.SqlErrText, Information!, Ok! ) 
	End If 
End If
end event

on cashtrack.create
appname = "cashtrack"
message = create message
sqlca = create transaction
sqlda = create dynamicdescriptionarea
sqlsa = create dynamicstagingarea
error = create error
end on

on cashtrack.destroy
destroy( sqlca )
destroy( sqlda )
destroy( sqlsa )
destroy( error )
destroy( message )
end on

