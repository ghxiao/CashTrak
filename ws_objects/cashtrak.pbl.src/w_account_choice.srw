$PBExportHeader$w_account_choice.srw
$PBExportComments$A pick window for account selection
forward
global type w_account_choice from w_for_center
end type
type cb_cancel from u_cancel within w_account_choice
end type
type cb_ok from u_ok within w_account_choice
end type
type p_focusindicator from picture within w_account_choice
end type
type tv_accounts from treeview within w_account_choice
end type
end forward

global type w_account_choice from w_for_center
int X=315
int Y=612
int Width=2080
int Height=1020
boolean TitleBar=true
string Title="Open Accounts"
long BackColor=79416533
event ct_postopen ( )
cb_cancel cb_cancel
cb_ok cb_ok
p_focusindicator p_focusindicator
tv_accounts tv_accounts
end type
global w_account_choice w_account_choice

type variables
int ii_x=1

/*  Datastore holds account definitions  */
datastore ids_accts

CONSTANT int II_SELECTED = 2
CONSTANT int II_DESELECTED = 1
end variables

forward prototypes
public function w_statement wf_find_open_sheet (string as_acct_choice)
public function long of_buildtree ()
public function integer of_openacct (string as_choice)
end prototypes

event ct_postopen;/*  If this event is received, then an error 
	 occured during window open  */
Close ( This ) 
end event

public function w_statement wf_find_open_sheet (string as_acct_choice);/*  This function will determine if a statement sheet for this account
    is already open.  If so, then return a reference to the open 
    sheet.  This prevents opening multiple instances of the same
    account, but allowing multiple instances of the class.  */
int li_array_size
w_statement lw_statement

/*  Determine the number of open statement sheets  */
li_array_size = UpperBound ( w_acct_mgr_frame.istr_acct_statements ) 

/*  Search for a statement sheet for the current account  */
FOR ii_x = 1 to li_array_size
	If	w_acct_mgr_frame.istr_acct_statements[ii_x].acct_type = as_acct_choice Then
		/*  The current account is already open  */
		lw_statement = w_acct_mgr_frame.istr_acct_statements[ii_x].acct_window
		ii_x = 9999
	Else 
		/*  The current account is not already open  */
		SetNull ( lw_statement ) 
	End If 
NEXT 

Return lw_statement
end function

public function long of_buildtree ();int li_picture
long ll_i, ll_rows, ll_type
string ls_accttype, ls_acctcode, ls_priortype
treeviewitem ltvi_item

ll_rows = ids_accts.RowCount ( )
ids_accts.Sort ( ) 

/*  Populate the treeview with the account data from the datastore  */
FOR ll_i = 1 to ll_rows
	ls_acctcode = ids_accts.Object.Code_Value.Current[ll_i]
	ls_accttype = Left ( ls_acctcode, 2 ) 
	
	If ls_accttype <> ls_priortype Then
		/*  Add a parent item for the type of account  */
		CHOOSE CASE ls_accttype
			CASE "CH"
				ltvi_item.Label = "Checking"
				li_picture = 1
			CASE "CC"
				ltvi_item.Label = "Credit Card"
				li_picture = 2
			CASE "LO"
				ltvi_item.Label = "Loan"
				li_picture = 3
			CASE "SA"
				ltvi_item.Label = "Savings"
				li_picture = 4
		END CHOOSE
		
		ltvi_item.PictureIndex = 5
		ltvi_item.SelectedPictureIndex = 5
		ltvi_item.StatePictureIndex = 0
		ltvi_item.Level = 1
		tv_accounts.ExpandAll ( ll_type ) 
		ll_type = tv_accounts.InsertItemLast ( 0, ltvi_item  )
		ls_priortype = ls_accttype
	End If
	
	/*  Add the account item  */
	ltvi_item.Label = ids_accts.Object.Code_Display.Current[ll_i]
	ltvi_item.PictureIndex = li_picture
	ltvi_item.SelectedPictureIndex = li_picture
	ltvi_item.StatePictureIndex = II_DESELECTED
	ltvi_item.Level = 2
	ltvi_item.Data = ls_acctcode
	tv_accounts.InsertItemSort ( ll_type, ltvi_item  )
	
NEXT

Return ll_rows
end function

public function integer of_openacct (string as_choice);/*  Get a reference to the statement window, if 
	    this account is already open  */
w_acct_mgr_frame.iw_statement = wf_find_open_sheet ( as_choice ) 

/*  If this account is already open, then activate the sheet and close this  */
If	IsValid ( w_acct_mgr_frame.iw_statement ) Then 
	w_acct_mgr_frame.iw_statement.BringToTop = TRUE 
Else
	/*  Set up the information in the array of statement windows  */
	w_acct_mgr_frame.istr_acct_statements[ii_x].acct_type = as_choice

	CHOOSE CASE Left ( as_choice, 2 ) 
		CASE "CH"			// CHECKING
			as_choice = as_choice + "~tChecking Account"
		CASE "SA"			// SAVINGS
			as_choice = as_choice + "~tSavings Account"
		CASE "CC"			// CREDIT CARD
			as_choice = as_choice + "~tCredit Card"
		CASE "LO"			// LOAN
			as_choice = as_choice + "~tLoan Account"
	END CHOOSE

	/*  Open a specific instance of this account statement  */
	OpenSheetWithParm ( w_acct_mgr_frame.istr_acct_statements[ii_x].acct_window, &
		as_choice,  "w_statement",  &
		w_acct_mgr_frame, 0, Original!)

	/*  Set this window as the current statement and close this  */
	w_acct_mgr_frame.iw_statement = w_acct_mgr_frame.istr_acct_statements[ii_x].acct_window
End If 

Return 1
end function

event open;call super::open;string ls_acctarg, ls_accttype
long ll_rc
 
/*  Get the arguments passed from the Menu Choice  */
ls_acctarg = Trim ( Left ( Message.StringParm, 2 ) )
ls_accttype = Mid ( Message.StringParm, 4 ) 

/*  Create a datastore to hold account information from the database  */
ids_accts = CREATE datastore
ids_accts.DataObject = "d_accounts"
If ids_accts.SetTransObject ( SQLCA ) <> 1 Then
	/*  Error, unable to associate transaction object  */
	MessageBox ( "Account Error", "Unable to establish transaction object (SetTransObject)" + &
			" in open event of w_account_choice")
	this.Event ct_postopen ( ) 
	Return
End If

/*  Retrieve the account names of this type  */ 
ids_accts.SetTransObject ( SQLCA ) 
ll_rc = ids_accts.Retrieve ( "ACCT" ) 

If	ll_rc = 0 Then
	/*  Error, no accounts of this type, close the window down  */	
	MessageBox ( "Account Error", "You have no " + ls_accttype + " accounts defined." )
	this.Event ct_postopen ( ) 
	Return
ElseIf ll_rc <= 0 Then
	/*  Error, retrieve failed, close the window down  */
	MessageBox ( "Account Error", "Retrieve failed with return code: " + String ( ll_rc ) + &
			" in open event of w_account_choice" )
	this.Event ct_postopen ( ) 
	Return
End If

/*  Populate the treeview control  */
of_BuildTree ( ) 
end event

on w_account_choice.create
int iCurrent
call w_for_center::create
this.cb_cancel=create cb_cancel
this.cb_ok=create cb_ok
this.p_focusindicator=create p_focusindicator
this.tv_accounts=create tv_accounts
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=cb_cancel
this.Control[iCurrent+2]=cb_ok
this.Control[iCurrent+3]=p_focusindicator
this.Control[iCurrent+4]=tv_accounts
end on

on w_account_choice.destroy
call w_for_center::destroy
destroy(this.cb_cancel)
destroy(this.cb_ok)
destroy(this.p_focusindicator)
destroy(this.tv_accounts)
end on

event close;call super::close;/*  Clean-up and close window */
DESTROY ids_accts
end event

type cb_cancel from u_cancel within w_account_choice
int X=1687
int Y=148
int TabOrder=10
end type

type cb_ok from u_ok within w_account_choice
int X=1687
int Y=44
int TabOrder=20
end type

event clicked;long ll_item, ll_child
treeviewitem ltvi_item, ltvi_child

/*  Find the root of the tree  */
ll_item = tv_accounts.FindItem ( RootTreeItem!, 0 )

DO WHILE ll_item > 0 
	/*  Find all the child tree items  */
	tv_accounts.GetItem ( ll_item, ltvi_item )
	If ltvi_item.Level = 1 Then
		ll_child = tv_accounts.FindItem ( ChildTreeItem!, ll_item )
		DO WHILE ll_child > 0 
			tv_accounts.GetItem ( ll_child, ltvi_child )
			/*  The item is selected based on its StatePictureIndex  */
			If ltvi_child.StatePictureIndex = II_SELECTED Then
				/*  Account if selected, open the statement window  */	
				of_OpenAcct ( String ( ltvi_child.Data ) )
			End If
			ll_child = tv_accounts.FindItem ( NextTreeItem!, ll_child )
		LOOP
	End If
	
	ll_item = tv_accounts.FindItem ( NextTreeItem!, ll_item )
LOOP

Close ( Parent )
end event

type p_focusindicator from picture within w_account_choice
int X=1842
int Y=456
int Width=87
int Height=76
boolean Visible=false
string PictureName="ctpoint.bmp"
boolean FocusRectangle=false
boolean OriginalSize=true
end type

type tv_accounts from treeview within w_account_choice
int X=32
int Y=40
int Width=1595
int Height=844
int TabOrder=21
boolean BringToTop=true
BorderStyle BorderStyle=StyleLowered!
boolean LinesAtRoot=true
string PictureName[]={"FormatDollar!",&
"Cascade!",&
"Custom089!",&
"Custom058!",&
"Custom092!"}
long PictureMaskColor=12632256
string StatePictureName[]={"blank.bmp",&
"chkmark.bmp"}
long StatePictureMaskColor=12632256
long TextColor=33554432
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event clicked;treeviewitem ltvi_item

If handle <= 0 Then Return

this.GetItem ( handle, ltvi_item ) 

/*  Toggle the StatePictureIndex to indicate selection  */
If ltvi_item.Level = 2 Then
	If ltvi_item.StatePictureIndex = II_SELECTED Then
		ltvi_item.StatePictureIndex = II_DESELECTED	
	Else
		ltvi_item.StatePictureIndex = II_SELECTED	
	End If
	this.SetItem ( handle, ltvi_item )
End If
end event

