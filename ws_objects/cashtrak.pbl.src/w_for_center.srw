$PBExportHeader$w_for_center.srw
$PBExportComments$Ancestor to response windows.  Has window centering logic.
forward
global type w_for_center from Window
end type
end forward

global type w_for_center from Window
int X=1
int Y=1
int Width=823
int Height=633
boolean TitleBar=true
string Title="Untitled"
long BackColor=79741120
boolean ControlMenu=true
ToolBarAlignment ToolBarAlignment=AlignAtLeft!
WindowType WindowType=response!
end type
global w_for_center w_for_center

forward prototypes
public function integer of_center_window ()
end prototypes

public function integer of_center_window ();environment lenv_current
int li_screen_height, li_screen_width, li_x, li_y, li_rc = 1

/*  The following code will center the window depending on the resolution  */
If GetEnvironment (lenv_current) = -1 Then
	li_rc = -1
	Return li_rc
Else
	li_screen_height = PixelsToUnits (lenv_current.screenheight, YPixelsToUnits!)
	If li_screen_height > 0 then
		li_screen_width = PixelsToUnits (lenv_current.screenwidth, XPixelsToUnits!)
		If li_screen_width <= 0 Then
			li_rc = -1
			Return li_rc
		End If
	Else
		li_rc = -1
		Return li_rc
	End If
End If

If this.width >= li_screen_width Then
	li_x = 1
Else
	li_x = (li_screen_width / 2) - (this.width / 2)
End If
		
If this.height >= li_screen_height Then
	li_y = 1
Else
	li_y = (li_screen_height / 2) - (this.height / 2)
End If
	
this.x = li_x
this.y = li_y	

return li_rc
end function

event open;/*  Center the window  */
of_center_window ( ) 
end event

on w_for_center.create
end on

on w_for_center.destroy
end on

