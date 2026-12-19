//objectcomments A Personal Account Manager Application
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
 integer highdpimode = 4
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
     gs_inifile = "cashtrak-demo.ini"

  CASE Sol2!, Aix!, Hpux!
     gs_inifile = ".cashtrak.ini"

  CASE Macintosh!
     gs_inifile = "CashTrack Preferences"

  CASE ELSE
    MessageBox( "Application: Open", "Unrecognized operating system.~nHalting ..." )
    Halt

END CHOOSE
end subroutine

event open;string ls_database

ApplyTheme("Flat Design Dark (HighDPI)")
dwMessageTitle = "CashTrak 演示"
of_getappini()
gi_first_time = 0
IF NOT FileExists(gs_inifile) THEN
    MessageBox("CashTrak 演示", "缺少 cashtrak-demo.ini。请配置独立的演示数据库。", StopSign!)
    RETURN
END IF
IF NOT f_process_ini() THEN RETURN

CONNECT USING SQLCA;
IF SQLCA.SqlCode <> 0 THEN
    MessageBox("演示数据库连接失败", SQLCA.SqlErrText, StopSign!)
    RETURN
END IF

SELECT datname INTO :ls_database FROM pg_catalog.pg_database
    WHERE datname = current_database() USING SQLCA;
IF SQLCA.SqlCode <> 0 OR IsNull(ls_database) OR ls_database <> "cashtrak_ui_demo" THEN
    MessageBox("CashTrak 演示", "此演示只允许连接 cashtrak_ui_demo。", StopSign!)
    DISCONNECT USING SQLCA;
    RETURN
END IF

Open(w_acct_mgr_frame)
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

