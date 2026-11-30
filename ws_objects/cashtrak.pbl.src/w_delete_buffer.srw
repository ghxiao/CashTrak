$PBExportHeader$w_delete_buffer.srw
$PBExportComments$Display deleted rows available for restoration
forward
global type w_delete_buffer from w_for_center
end type
type st_wait from u_statictext within w_delete_buffer
end type
type st_instruct from u_statictext within w_delete_buffer
end type
type cb_ok from u_ok within w_delete_buffer
end type
type cb_cancel from u_cancel within w_delete_buffer
end type
type dw_deleted from datawindow within w_delete_buffer
end type
end forward

global type w_delete_buffer from w_for_center
int Width=2501
int Height=1061
boolean TitleBar=true
string Title="Restore Deleted Rows"
st_wait st_wait
st_instruct st_instruct
cb_ok cb_ok
cb_cancel cb_cancel
dw_deleted dw_deleted
end type
global w_delete_buffer w_delete_buffer

type variables
datawindow idw_passed_dw
end variables

on w_delete_buffer.create
int iCurrent
call w_for_center::create
this.st_wait=create st_wait
this.st_instruct=create st_instruct
this.cb_ok=create cb_ok
this.cb_cancel=create cb_cancel
this.dw_deleted=create dw_deleted
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=st_wait
this.Control[iCurrent+2]=st_instruct
this.Control[iCurrent+3]=cb_ok
this.Control[iCurrent+4]=cb_cancel
this.Control[iCurrent+5]=dw_deleted
end on

on w_delete_buffer.destroy
call w_for_center::destroy
destroy(this.st_wait)
destroy(this.st_instruct)
destroy(this.cb_ok)
destroy(this.cb_cancel)
destroy(this.dw_deleted)
end on

event open;call w_for_center::open;SetPointer ( HourGlass! ) 

/*  Get the passed datawindow  */
idw_passed_dw = Message.PowerObjectParm

/*  Set this datawindow to the same dataobject  */
dw_deleted.DataObject = idw_passed_dw.DataObject 

/*  Only show the detail band  */
dw_deleted.Modify ( "DataWindow.Header.Height=1 " + & 
               	  "DataWindow.Footer.Height=1 " + & 
                	  "DataWindow.Summary.Height=1" )

/*  Copy the Delete Buffer rows from the passed datawindow
    to this datawindow  */
idw_passed_dw.RowsCopy ( 1, idw_passed_dw.DeletedCount ( ) , Delete!, dw_deleted, & 
	    1, Primary! )
end event

type st_wait from u_statictext within w_delete_buffer
int X=947
int Y=869
int Width=919
boolean Visible=false
string Text="Please wait while restoring deleted rows ..."
end type

type st_instruct from u_statictext within w_delete_buffer
int X=46
int Y=17
int Width=2327
string Text="Highlight all the rows you wish to ~"un-delete~" and click OK"
end type

type cb_ok from u_ok within w_delete_buffer
int X=33
int Y=853
int TabOrder=20
end type

event clicked;long ll_rows, ll_restored
int li_i, li_j

/*  Set the hourglass and display a "Please Wait" message  */
SetPointer ( HourGlass! ) 
st_wait.visible = TRUE

ll_rows = dw_deleted.RowCount ( ) 

/*  Loop thru all the rows in this datawindow.  If the row
    has been selected ( highlighted ) then move it from
    the delete buffer of the passed datawindow to the 
    primary buffer of the passed datawindow.  */
FOR li_i = 1 to ll_rows

	/*  li_j keeps track of the delete buffer which
	    is constantly changing with each RowsMove call  */
	li_j++

	If dw_deleted.IsSelected ( li_i ) Then 
		idw_passed_dw.RowsMove ( li_j, li_j, Delete!, idw_passed_dw, & 
		idw_passed_dw.RowCount( )+ 1, Primary! )
		idw_passed_dw.ScrolltoRow ( idw_passed_dw.RowCount( )+ 1 ) 
		ll_restored++
		li_j --
	End If

NEXT

/*  Return the number of rows restored  */
CloseWithReturn ( Parent, ll_restored ) 
end event

type cb_cancel from u_cancel within w_delete_buffer
int X=371
int Y=853
int TabOrder=30
end type

event clicked;/*  Return 0 rows restored  */
CloseWithReturn ( Parent, 0 ) 
end event

type dw_deleted from datawindow within w_delete_buffer
int X=55
int Y=93
int Width=2323
int Height=709
int TabOrder=10
BorderStyle BorderStyle=StyleLowered!
boolean HScrollBar=true
boolean VScrollBar=true
boolean LiveScroll=true
end type

event clicked;/*  If a row is clicked and not highlighted, then highlight
    If a row is clicked and is highlighted, then un-highlight  */
If row > 0 Then 
	If IsSelected ( row ) Then 
		this.SelectRow ( row, FALSE ) 
	Else 
		this.SelectRow ( row, TRUE ) 
	End If 
End If 
end event

