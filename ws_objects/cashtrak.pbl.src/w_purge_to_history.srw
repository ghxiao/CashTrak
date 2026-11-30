$PBExportHeader$w_purge_to_history.srw
$PBExportComments$Used to purge items to history using the database pipeline from CASHTRAK.PBL
forward
global type w_purge_to_history from w_for_center
end type
type st_read from u_statictext within w_purge_to_history
end type
type st_written from u_statictext within w_purge_to_history
end type
type st_errors from u_statictext within w_purge_to_history
end type
type st_read_header from u_statictext within w_purge_to_history
end type
type st_write_header from u_statictext within w_purge_to_history
end type
type st_err_header from u_statictext within w_purge_to_history
end type
type sle_pipe_status from singlelineedit within w_purge_to_history
end type
type gb_stats from groupbox within w_purge_to_history
end type
type cb_purge from u_commandbutton within w_purge_to_history
end type
type cb_correct from u_commandbutton within w_purge_to_history
end type
type cb_cancel from u_commandbutton within w_purge_to_history
end type
type st_instruct1 from u_statictext within w_purge_to_history
end type
type st_instruct2 from u_statictext within w_purge_to_history
end type
type st_instruct3 from u_statictext within w_purge_to_history
end type
type dw_acct from datawindow within w_purge_to_history
end type
type dw_1 from datawindow within w_purge_to_history
end type
type cb_close from u_commandbutton within w_purge_to_history
end type
type cb_retrieve from u_commandbutton within w_purge_to_history
end type
type dw_candidates from datawindow within w_purge_to_history
end type
type uo_purge from u_ddcal within w_purge_to_history
end type
end forward

global type w_purge_to_history from w_for_center
int Width=2560
int Height=1548
boolean TitleBar=true
string Title="Purge Activity to History"
st_read st_read
st_written st_written
st_errors st_errors
st_read_header st_read_header
st_write_header st_write_header
st_err_header st_err_header
sle_pipe_status sle_pipe_status
gb_stats gb_stats
cb_purge cb_purge
cb_correct cb_correct
cb_cancel cb_cancel
st_instruct1 st_instruct1
st_instruct2 st_instruct2
st_instruct3 st_instruct3
dw_acct dw_acct
dw_1 dw_1
cb_close cb_close
cb_retrieve cb_retrieve
dw_candidates dw_candidates
uo_purge uo_purge
end type
global w_purge_to_history w_purge_to_history

type variables
u_pipe_to_history iu_pipe
transaction it_source, it_dest
date id_purge_date
string is_sel_acct
end variables

forward prototypes
public subroutine wf_connect ()
end prototypes

public subroutine wf_connect ();/*  Connect to the transactions needed for 
    the Purge Pipeline - Source & Destination  */

/*  Create the source transaction object and populate  */
it_source = CREATE transaction
it_source.DBMS 		= SQLCA.DBMS
it_source.dbParm 		= SQLCA.dbparm
it_source.Database   = SQLCA.Database
it_source.LogID   	= SQLCA.LogID 
it_source.LogPass   	= SQLCA.LogPass 
it_source.ServerName = SQLCA.ServerName
it_source.UserID  	= SQLCA.UserID 
it_source.dbPass 		= SQLCA.dbPass
it_source.AutoCommit = SQLCA.AutoCommit

CONNECT using it_source ; 
If it_source.SqlCode <> 0 Then
	MessageBox ( "Connect Error", it_source.SqlErrText )
End If 

/*  Create the destination transaction object and populate  */
it_dest = CREATE transaction
it_dest.DBMS 			= SQLCA.DBMS
it_dest.dbParm 		= SQLCA.dbparm
it_dest.Database  	= SQLCA.Database
it_dest.LogID   		= SQLCA.LogID 
it_dest.LogPass   	= SQLCA.LogPass 
it_dest.ServerName 	= SQLCA.ServerName
it_dest.UserID  		= SQLCA.UserID 
it_dest.dbPass 		= SQLCA.dbPass
it_dest.AutoCommit 	= SQLCA.AutoCommit

CONNECT using it_dest ; 
If it_dest.SqlCode <> 0 Then
	MessageBox ( "Connect Error", it_dest.SqlErrText )
End If 
end subroutine

event close;call w_for_center::close;/*  Commit the purge activity and destroy the non-visual objects  */

SetPointer ( HourGlass! )

If IsValid ( it_dest ) Then 
	DISCONNECT using it_dest ;
	DISCONNECT using it_source ;
    
	/*  Destroy the non-visual objects  */
	DESTROY iu_pipe
	DESTROY it_dest
	DESTROY it_source

End If
end event

event open;call w_for_center::open;datawindowchild ldwc_child

/*  Get a child datawindow reference to the dddw  */
dw_acct.GetChild ( "pick_account", ldwc_child ) 
ldwc_child.SetTransObject ( SQLCA ) 
dw_acct.InsertRow ( 0 )
/*  Populate the dropdown with a list of accounts  */
ldwc_child.Retrieve ( ) 
end event

on w_purge_to_history.create
int iCurrent
call w_for_center::create
this.st_read=create st_read
this.st_written=create st_written
this.st_errors=create st_errors
this.st_read_header=create st_read_header
this.st_write_header=create st_write_header
this.st_err_header=create st_err_header
this.sle_pipe_status=create sle_pipe_status
this.gb_stats=create gb_stats
this.cb_purge=create cb_purge
this.cb_correct=create cb_correct
this.cb_cancel=create cb_cancel
this.st_instruct1=create st_instruct1
this.st_instruct2=create st_instruct2
this.st_instruct3=create st_instruct3
this.dw_acct=create dw_acct
this.dw_1=create dw_1
this.cb_close=create cb_close
this.cb_retrieve=create cb_retrieve
this.dw_candidates=create dw_candidates
this.uo_purge=create uo_purge
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=st_read
this.Control[iCurrent+2]=st_written
this.Control[iCurrent+3]=st_errors
this.Control[iCurrent+4]=st_read_header
this.Control[iCurrent+5]=st_write_header
this.Control[iCurrent+6]=st_err_header
this.Control[iCurrent+7]=sle_pipe_status
this.Control[iCurrent+8]=gb_stats
this.Control[iCurrent+9]=cb_purge
this.Control[iCurrent+10]=cb_correct
this.Control[iCurrent+11]=cb_cancel
this.Control[iCurrent+12]=st_instruct1
this.Control[iCurrent+13]=st_instruct2
this.Control[iCurrent+14]=st_instruct3
this.Control[iCurrent+15]=dw_acct
this.Control[iCurrent+16]=dw_1
this.Control[iCurrent+17]=cb_close
this.Control[iCurrent+18]=cb_retrieve
this.Control[iCurrent+19]=dw_candidates
this.Control[iCurrent+20]=uo_purge
end on

on w_purge_to_history.destroy
call w_for_center::destroy
destroy(this.st_read)
destroy(this.st_written)
destroy(this.st_errors)
destroy(this.st_read_header)
destroy(this.st_write_header)
destroy(this.st_err_header)
destroy(this.sle_pipe_status)
destroy(this.gb_stats)
destroy(this.cb_purge)
destroy(this.cb_correct)
destroy(this.cb_cancel)
destroy(this.st_instruct1)
destroy(this.st_instruct2)
destroy(this.st_instruct3)
destroy(this.dw_acct)
destroy(this.dw_1)
destroy(this.cb_close)
destroy(this.cb_retrieve)
destroy(this.dw_candidates)
destroy(this.uo_purge)
end on

type st_read from u_statictext within w_purge_to_history
int X=617
int Y=1276
int Width=315
int Height=84
string Text="0"
long TextColor=128
long BackColor=79741120
end type

type st_written from u_statictext within w_purge_to_history
int X=1115
int Y=1276
int Width=352
string Text="0"
long TextColor=128
long BackColor=79741120
end type

type st_errors from u_statictext within w_purge_to_history
int X=1637
int Y=1276
int Width=325
string Text="0"
long TextColor=128
long BackColor=79741120
end type

type st_read_header from u_statictext within w_purge_to_history
int X=617
int Y=1224
int Width=315
int Height=56
string Text="Rows Read"
end type

type st_write_header from u_statictext within w_purge_to_history
int X=1115
int Y=1224
int Width=352
int Height=56
string Text="Rows Written "
end type

type st_err_header from u_statictext within w_purge_to_history
int X=1637
int Y=1224
int Width=325
int Height=56
string Text="Errors"
end type

type sle_pipe_status from singlelineedit within w_purge_to_history
int X=2144
int Y=28
int Width=247
int Height=76
int TabOrder=90
boolean Visible=false
boolean BringToTop=true
BorderStyle BorderStyle=StyleLowered!
boolean AutoHScroll=false
long TextColor=33554432
int TextSize=-8
int Weight=700
string FaceName="Arial"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

on other;
/*  As rows are piped, set a dummy column on the
   'Candidates' datawindow.  Later, rows will be
    deleted from the detail based on the value of
    this column.  */
dw_candidates.SetItem ( Long (sle_pipe_status.text ), "delete_code" , 1 ) 
end on

type gb_stats from groupbox within w_purge_to_history
int X=466
int Y=1152
int Width=1573
int Height=240
string Text="Purge Statistics"
BorderStyle BorderStyle=StyleLowered!
long TextColor=33554432
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

type cb_purge from u_commandbutton within w_purge_to_history
int X=416
int Y=1012
int Width=384
int TabOrder=40
boolean Enabled=false
string Text=" Purge Items "
end type

on clicked;call u_commandbutton::clicked;int li_x, li_rows, li_rc
decimal {2} lc_amt, lc_new_balance, lc_old_balance

SetPointer ( HourGlass! ) 

/*  Get the starting balance for the account before the purge  */
SELECT check_codes.acct_balance  
  INTO :lc_old_balance
  FROM check_codes  
 WHERE ( check_codes.code_category = 'ACCT' ) AND  
       ( check_codes.code_value = :is_sel_acct ) using SQLCA ;

cb_cancel.enabled = TRUE
/*  Start the pipeline  */
iu_pipe.Start ( it_source, it_dest, dw_1, id_purge_date, is_sel_acct )

/*  Commit the destination changes  */
COMMIT using it_dest ;

li_rows = dw_candidates.RowCount ( ) 

lc_new_balance = lc_old_balance

/*  Go thru all the rows in the 'Candidates' datawindow and
    delete them based on the code set during the 'Pipe'  */
FOR li_x=li_rows to 1 STEP -1 
	If dw_candidates.GetItemNumber ( li_x, "delete_code" ) = 1 Then 
		/*  Get the amount associated with the activity item  */
		lc_amt = dw_candidates.GetItemDecimal ( li_x, "trans_amount" ) 
		/*  Adjust the starting balance  */
      lc_new_balance = lc_new_balance + lc_amt
		/*  Delete the row  */
		dw_candidates.DeleteRow ( li_x ) 
	End If 
NEXT 

/*  Update the datawindow for deleted rows  */
li_rc = dw_candidates.Update ( ) 

/*  If the update is successful, then 
    adjust the account's starting balance and
    commit the changes, otherwise rollback  */
If li_rc = 1 Then
	w_acct_mgr_frame.SetMicroHelp ( "DataBase Updated" ) 
	If lc_new_balance <> lc_old_balance Then 
		/*  Set the new starting balance  */
		UPDATE check_codes SET acct_balance = :lc_new_balance
		WHERE ( check_codes.code_category = 'ACCT' ) 
		AND ( check_codes.code_value = :is_sel_acct ) using SQLCA ; 
		MessageBox ( "Account Balance", &
           "Your account starting balance has been changed to " + & 
           String ( lc_new_balance, "$###,###.00" ), Information! ) 
	End If
 
	COMMIT using SQLCA ;
	COMMIT using it_source ;
	COMMIT using it_dest ;
Else
	MessageBox ( "About to RollBack All Changes!", SQLCA.SQLErrText )
	ROLLBACK using SQLCA ;
	ROLLBACK using it_source ;
	ROLLBACK using it_dest ;
End If 

cb_cancel.enabled = FALSE

/*  See if there are any Pipe errors.  If so, allow the user
    to correct them.  */
If Long ( iu_pipe.st_errors.text ) > 0 Then 
	cb_correct.enabled = TRUE
End If 
end on

type cb_correct from u_commandbutton within w_purge_to_history
int X=841
int Y=1012
int Width=384
int TabOrder=50
boolean Enabled=false
string Text="Correct Errors"
end type

on clicked;call u_commandbutton::clicked;/*  Show the corrections datawindow  */
dw_1.visible = TRUE

/*  Pipe the corrected rows  */
iu_pipe.Repair ( it_dest )
end on

type cb_cancel from u_commandbutton within w_purge_to_history
int X=1266
int Y=1012
int Width=384
int TabOrder=60
boolean Enabled=false
string Text=" Cancel Purge "
end type

on clicked;call u_commandbutton::clicked;/*  Cancel the pipeline in progress  */
iu_pipe.Cancel ( )
end on

type st_instruct1 from u_statictext within w_purge_to_history
int X=64
int Y=28
int Width=1010
string Text="1)  Purge items entered on or before this date"
Alignment Alignment=Left!
end type

type st_instruct2 from u_statictext within w_purge_to_history
int X=64
int Y=152
int Width=1029
string Text="2)  Select an account to purge based on date"
Alignment Alignment=Left!
end type

type st_instruct3 from u_statictext within w_purge_to_history
int X=64
int Y=284
int Width=928
string Text="3)  Retrieve items to be purged to history"
Alignment Alignment=Left!
end type

type dw_acct from datawindow within w_purge_to_history
int X=1134
int Y=148
int Width=1079
int Height=80
int TabOrder=20
boolean BringToTop=true
string DataObject="d_account_select"
boolean Border=false
boolean LiveScroll=true
end type

type dw_1 from datawindow within w_purge_to_history
int X=27
int Y=440
int Width=2450
int Height=472
int TabOrder=80
boolean Visible=false
boolean HScrollBar=true
boolean VScrollBar=true
end type

type cb_close from u_commandbutton within w_purge_to_history
int X=1691
int Y=1012
int Width=384
int TabOrder=70
string Text="Close"
boolean Default=true
boolean Cancel=true
end type

on clicked;call u_commandbutton::clicked;/*  Close this window  */
SetPointer ( HourGlass! )
Close ( Parent ) 
end on

type cb_retrieve from u_commandbutton within w_purge_to_history
int X=1161
int Y=280
int Width=658
int Height=80
int TabOrder=30
string Text=" Retrieve Items For Purge "
end type

on clicked;call u_commandbutton::clicked;SetPointer ( HourGlass! ) 

/*  Retrieve 'Candidates' based on data the user entered  */
If uo_purge.sle_date.text = "" Then 
	MessageBox ( "Retrieve Error", "Please choose a purge date" ) 
	uo_purge.SetFocus ( ) 
	Return
Else 
	id_purge_date = uo_purge.return_sel_date ( ) 
End If 

If	dw_acct.GetText ( ) = "" Then 
	MessageBox ( "Retrieve Error", "Please choose an account" ) 
	dw_acct.SetFocus ( ) 
	Return 
Else 
	is_sel_acct = dw_acct.GetText () 
End If 

SetPointer ( HourGlass! ) 

/*  Retrieve the list of candidates for the purge  */
dw_candidates.SetTransObject ( SQLCA ) 
If dw_candidates.Retrieve ( id_purge_date, is_sel_acct ) > 0 Then 
	COMMIT using SQLCA ;		//  Release the transaction

	/*  Connect to the Pipeline transactions  */
	wf_connect ( ) 

	/*  Create the pipeline object and set the statictext pointers  */
	iu_pipe						= CREATE u_pipe_to_history
	iu_pipe.st_read			= st_read
	iu_pipe.st_written		= st_written
	iu_pipe.st_errors			= st_errors
	iu_pipe.sle_pipe_status	= sle_pipe_status

	/*  Set the pipeline's dataobject  */
	iu_pipe.dataobject = "p_purge_to_history" 

	cb_purge.enabled = TRUE
Else
	MessageBox ( "Retrieve Error", "No records match the criteria" ) 
End If
end on

type dw_candidates from datawindow within w_purge_to_history
int X=41
int Y=440
int Width=2450
int Height=524
string DataObject="d_purge_candidates"
boolean TitleBar=true
string Title="Purge Candidates"
boolean HScrollBar=true
boolean VScrollBar=true
boolean LiveScroll=true
end type

type uo_purge from u_ddcal within w_purge_to_history
int X=1157
int Y=20
int TabOrder=10
long BackColor=79416533
end type

on uo_purge.destroy
call u_ddcal::destroy
end on

