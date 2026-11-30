$PBExportHeader$w_budget_maint.srw
$PBExportComments$Maintain budget data table
forward
global type w_budget_maint from w_updateable_sheet_ancestor
end type
type tab_1 from tab within w_budget_maint
end type
type uo_cat from u_budget_cat within tab_1
end type
type uo_spread from u_budget_spread within tab_1
end type
type uo_detail from u_budget_detail within tab_1
end type
type tab_1 from tab within w_budget_maint
uo_cat uo_cat
uo_spread uo_spread
uo_detail uo_detail
end type
end forward

global type w_budget_maint from w_updateable_sheet_ancestor
int Width=2780
int Height=1353
boolean TitleBar=true
string Title="Budget Maintenance"
tab_1 tab_1
end type
global w_budget_maint w_budget_maint

type variables
end variables

on w_budget_maint.create
int iCurrent
call w_updateable_sheet_ancestor::create
this.tab_1=create tab_1
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=tab_1
end on

on w_budget_maint.destroy
call w_updateable_sheet_ancestor::destroy
destroy(this.tab_1)
end on

event resize;/*  Override the ancestor resize script
    Resize the tab control  */
tab_1.Resize ( this.WorkSpaceWidth  ( ) - tab_1.x - 20, &
		         this.WorkSpaceHeight ( ) - tab_1.y - 20 )

/*  Call a function on the tab control to
    resize the datawindow on the tab  */
tab_1.uo_detail.of_resize ( ) 
end event

event closequery;/*  Prompt the user if they have not yet saved changes  */
int li_rc

tab_1.uo_detail.dw_detail.AcceptText ( ) 

If	tab_1.uo_detail.dw_detail.ModifiedCount ( ) > 0 &
Or	tab_1.uo_detail.dw_detail.DeletedCount ( ) > 0 &
Or tab_1.uo_spread.ib_changed = TRUE Then
	li_rc = MessageBox ( "Closing " + this.title, + &
		"Do you want to save changes?", Question!, YesNoCancel! )
	If	li_rc = 1 Then 
		this.Event ct_update ( )
		Return
	ElseIf li_rc = 2 Then
		Return
	Else 
		Message.ReturnValue = 1
	End If 
End If 
end event

event ct_delete;/*  Call a tab function to delete the row  */
tab_1.uo_detail.of_delete ( )
end event

event ct_insert;/*  Call a tab function to insert a row  */
tab_1.uo_detail.of_insert ( )
end event

event ct_undelete;/*  Call a tab function to undelete rows  */
tab_1.uo_detail.of_undelete ( )
end event

event ct_update;/*  Call a tab function to update  */
tab_1.uo_detail.of_update ( )
end event

event ct_menu_enable;/*  Enable/Disable menu options  */
im_curr_menu.m_file.m_close.enabled = ab_state
im_curr_menu.m_maintain.m_update.enabled = ab_state
end event

type dw_print from w_updateable_sheet_ancestor`dw_print within w_budget_maint
int TabOrder=30
end type

type dw_1 from w_updateable_sheet_ancestor`dw_1 within w_budget_maint
int Y=45
boolean Visible=false
end type

type tab_1 from tab within w_budget_maint
int X=19
int Y=17
int Width=2583
int Height=1049
int TabOrder=20
boolean BringToTop=true
boolean PowerTips=true
boolean FixedWidth=true
Alignment Alignment=Center!
int SelectedTab=1
long BackColor=82889382
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
uo_cat uo_cat
uo_spread uo_spread
uo_detail uo_detail
end type

on tab_1.create
this.uo_cat=create uo_cat
this.uo_spread=create uo_spread
this.uo_detail=create uo_detail
this.Control[]={ this.uo_cat,&
this.uo_spread,&
this.uo_detail}
end on

on tab_1.destroy
destroy(this.uo_cat)
destroy(this.uo_spread)
destroy(this.uo_detail)
end on

event selectionchanged;/*  User switched tabs  */
CHOOSE CASE this.SelectedTab

	/*  Categories Tab  */
	CASE 1
		/*  Disable menu options  */
		im_curr_menu.m_maintain.m_add.enabled = FALSE
		im_curr_menu.m_maintain.m_delete.enabled = FALSE

	/*  Spread Budgets Tab  */
	CASE 2
		/*  Change the text in the tab and disable menu options  */
		tab_1.uo_spread.of_set_title ( ) 
		im_curr_menu.m_maintain.m_add.enabled = FALSE
		im_curr_menu.m_maintain.m_delete.enabled = FALSE

	/*  Details Tab  */
	CASE 3
		/*  Enable menu options  */
		im_curr_menu.m_maintain.m_add.enabled = TRUE
		im_curr_menu.m_maintain.m_delete.enabled = TRUE

END CHOOSE
end event

type uo_cat from u_budget_cat within tab_1
int X=19
int Y=113
int Width=2547
int Height=921
boolean Border=false
BorderStyle BorderStyle=StyleBox!
string Text="Categories"
long TabTextColor=33554687
long PictureMaskColor=12632256
end type

type uo_spread from u_budget_spread within tab_1
int X=19
int Y=113
int Width=2547
int Height=921
string Text="Spread Budget"
long TabBackColor=82889382
long TabTextColor=33554687
long PictureMaskColor=12632256
string PictureName="Custom060!"
end type

type uo_detail from u_budget_detail within tab_1
int X=19
int Y=113
int Width=2547
int Height=921
string Text="Details"
long TabBackColor=82889382
long TabTextColor=33554687
long PictureMaskColor=12632256
string PictureName="Custom090!"
end type

