//objectcomments Ancestor to all sheet windows
forward
global type w_sheet_ancestor from Window
end type
type dw_print from datawindow within w_sheet_ancestor
end type
type dw_1 from datawindow within w_sheet_ancestor
end type
end forward

global type w_sheet_ancestor from Window
int X=1070
int Y=477
int Width=2615
int Height=1593
boolean TitleBar=true
string Title="Untitled"
long BackColor=67108864
boolean ControlMenu=false
boolean MinBox=true
boolean MaxBox=true
boolean Resizable=true
boolean ToolBarVisible=true
ToolBarAlignment ToolBarAlignment=AlignAtLeft!
event ct_print ( )
event ct_menu_enable ( boolean ab_state )
dw_print dw_print
dw_1 dw_1
end type
global w_sheet_ancestor w_sheet_ancestor

type variables
m_frame_menu im_curr_menu
end variables

event ct_menu_enable;/*  Enable / Disable Menu Options  */
im_curr_menu.m_maintain.m_add.enabled = Not ab_state
im_curr_menu.m_maintain.m_delete.enabled = Not ab_state
im_curr_menu.m_maintain.m_undelete.enabled = Not ab_state
im_curr_menu.m_maintain.m_update.enabled = Not ab_state
im_curr_menu.m_file.m_close.enabled = ab_state
end event

on w_sheet_ancestor.create
this.dw_print=create dw_print
this.dw_1=create dw_1
this.Control[]={ this.dw_print,&
this.dw_1}
end on

on w_sheet_ancestor.destroy
destroy(this.dw_print)
destroy(this.dw_1)
end on

event open;/*  Always put the toolbar on top  */
this.ToolBarAlignment = AlignAtTop!
/*  Save the menu reference  */
im_curr_menu = w_acct_mgr_frame.menuid

/*  Set the transaction object  */
dw_1.SetTransObject ( SQLCA ) 
end event

event resize;/*  Resize the datawindow whenever the window's size changes  */
dw_1.Resize ( this.WorkSpaceWidth  ( ) - dw_1.x - 20 , &
              this.WorkSpaceHeight ( ) - dw_1.y - 20 )
end event

event activate;/*  When the window is activated, enable menu options  */
this.Event ct_menu_enable ( TRUE )
w_acct_mgr_frame.Post Event ue_ribbon_context()
end event

event deactivate;/*  When the window is deactivated, disable menu options  */
this.Event ct_menu_enable ( FALSE ) 
end event

event close;/*  Send a message to the frame, if there are no open
    sheets, the frame needs to reset some menu options  */
w_acct_mgr_frame.Post Event ct_resetmenu ( )
w_acct_mgr_frame.Post Event ue_ribbon_context()
end event

type dw_print from datawindow within w_sheet_ancestor
int X=837
int Y=313
int Width=494
int Height=361
int TabOrder=20
boolean Visible=false
boolean LiveScroll=true
end type

type dw_1 from datawindow within w_sheet_ancestor
int X=110
int Y=57
int Width=494
int Height=361
int TabOrder=10
boolean LiveScroll=true
end type

