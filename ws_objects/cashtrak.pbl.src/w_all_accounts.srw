$PBExportHeader$w_all_accounts.srw
$PBExportComments$An account selection window to choose an account for split payments
forward
global type w_all_accounts from w_for_center
end type
type dw_accts from datawindow within w_all_accounts
end type
type cb_ok from u_ok within w_all_accounts
end type
type cb_cancel from u_cancel within w_all_accounts
end type
type p_focusindicator from picture within w_all_accounts
end type
end forward

global type w_all_accounts from w_for_center
int Width=1797
int Height=676
boolean TitleBar=true
string Title="Choose Account"
event ct_postopen ( )
dw_accts dw_accts
cb_ok cb_ok
cb_cancel cb_cancel
p_focusindicator p_focusindicator
end type
global w_all_accounts w_all_accounts

event ct_postopen;call w_for_center::ct_postopen;CloseWithReturn ( This, "" ) 
end event

event open;call super::open;int li_rc

/*  Retrieve all the account definitions  */
dw_accts.SetTransObject ( SQLCA ) 
li_rc = dw_accts.Retrieve ( ) 

If	li_rc = 0 Then 
	/*  If there are no accounts, then close down  */
	MessageBox ( "Account Error", "You have no accounts defined.")
	this.Post Event ct_postopen ( ) 
	Return
End If 

dw_accts.SetRowFocusIndicator ( p_focusindicator, 9, 4 ) 
end event

on w_all_accounts.create
int iCurrent
call super::create
this.dw_accts=create dw_accts
this.cb_ok=create cb_ok
this.cb_cancel=create cb_cancel
this.p_focusindicator=create p_focusindicator
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.dw_accts
this.Control[iCurrent+2]=this.cb_ok
this.Control[iCurrent+3]=this.cb_cancel
this.Control[iCurrent+4]=this.p_focusindicator
end on

on w_all_accounts.destroy
call super::destroy
destroy(this.dw_accts)
destroy(this.cb_ok)
destroy(this.cb_cancel)
destroy(this.p_focusindicator)
end on

type dw_accts from datawindow within w_all_accounts
int X=37
int Y=40
int Width=1353
int Height=516
int TabOrder=20
string DataObject="d_all_accounts"
BorderStyle BorderStyle=StyleLowered!
boolean VScrollBar=true
boolean LiveScroll=true
end type

on doubleclicked;/*  DoubleClicked acts the same as clicking OK  */
cb_ok.TriggerEvent ( Clicked! ) 
end on

type cb_ok from u_ok within w_all_accounts
int X=1426
int Y=48
int TabOrder=30
end type

event clicked;/*  Return the chosen account to the requesting sheet  */
CloseWithReturn ( Parent, dw_accts.GetItemString ( dw_accts.GetRow(), "code_value" ) )
end event

type cb_cancel from u_cancel within w_all_accounts
int X=1426
int Y=172
int TabOrder=10
end type

on clicked;/*  Return without an account  */
CloseWithReturn ( Parent, "" )
end on

type p_focusindicator from picture within w_all_accounts
int X=1856
int Y=464
int Width=87
int Height=76
boolean Visible=false
string PictureName="ctpoint.bmp"
boolean FocusRectangle=false
end type

