//objectcomments A Calender for use in date selection
forward
global type u_ddcal from UserObject
end type
type p_next from picture within u_ddcal
end type
type p_prev from picture within u_ddcal
end type
type p_ddlb from picture within u_ddcal
end type
type sle_date from singlelineedit within u_ddcal
end type
type dw_cal from datawindow within u_ddcal
end type
end forward

global type u_ddcal from UserObject
int Width=713
int Height=720
long BackColor=82889382
long PictureMaskColor=25166016
long TabTextColor=33554432
long TabBackColor=67108864
p_next p_next
p_prev p_prev
p_ddlb p_ddlb
sle_date sle_date
dw_cal dw_cal
end type
global u_ddcal u_ddcal

type variables
int ii_nday, ii_nmonth, ii_nyear
string is_old_column
string is_dateformat
date id_dateselected
end variables

forward prototypes
public function date return_sel_date ()
public function int days_in_month (int ai_month, int ai_year)
public subroutine draw_month (integer ai_year, integer ai_month)
public subroutine enter_day_numbers (integer ai_startday, integer ai_daysinmonth)
public function int get_month_number (string as_month)
public function string get_month_string (int ai_month)
public subroutine init_cal (date ad_start_date)
public subroutine set_date_format (string as_date_format)
end prototypes

public function date return_sel_date ();/*  Return the date selected  */
Return Date ( sle_date.text ) 
end function

public function int days_in_month (int ai_month, int ai_year);int li_daysinmonth
boolean lb_leapyear

CHOOSE CASE ai_month
	CASE 1, 3, 5, 7, 8, 10, 12
		li_daysinmonth = 31
	CASE 4, 6, 9, 11
		li_daysinmonth = 30
	CASE 2
		If Mod ( ai_year, 100 ) = 0 Then
			lb_leapyear = False
		ElseIf Mod ( ai_year, 4 ) = 0 Then 
			lb_leapyear = True
		Else 
			lb_leapyear = False
		End If
		If lb_leapyear Then
			li_daysinmonth = 29
		Else
			li_daysinmonth = 28
		End If
END CHOOSE

return li_daysinmonth
end function

public subroutine draw_month (integer ai_year, integer ai_month);int li_firstdaynum, li_cell, li_daysinmonth
date ld_firstday
string ls_month, ls_modify, ls_return

SetPointer ( Hourglass! )
dw_cal.SetRedraw ( FALSE )

ii_nmonth = ai_month
ii_nyear = ai_year

li_daysinmonth = days_in_month ( ii_nmonth, ii_nyear )

ld_firstday = Date ( ii_nyear, ii_nmonth, 1 )

li_firstdaynum = DayNumber ( ld_firstday )

li_cell = li_firstdaynum + ii_nday - 1

If is_old_column <> "" Then
	ls_modify = is_old_column + ".border=0"
	ls_return = dw_cal.Modify ( ls_modify )
	If ls_return <> "" Then MessageBox ( "Modify", ls_return )
End If

ls_month = get_month_string ( ii_nmonth ) + " " + String ( ii_nyear )
dw_cal.Modify ( "st_month.text=~"" + ls_month + "~"" )

enter_day_numbers ( li_firstdaynum, li_daysinmonth )

dw_cal.SetItem ( 1, li_cell, String ( ii_nday ) )

ls_modify = "#" + String ( li_cell ) + ".border=5"
ls_return = dw_cal.Modify ( ls_modify )
If ls_return <> "" Then MessageBox ( "Modify", ls_return )

is_old_column = dw_cal.Describe ( "#" + String ( li_cell ) + ".Name" ) 

SetPointer ( Arrow! )
dw_cal.SetRedraw ( TRUE )
end subroutine

public subroutine enter_day_numbers (integer ai_startday, integer ai_daysinmonth);int li_count, li_daycount
string ls_modify, ls_return

FOR li_count = 1 to ai_startday
    dw_cal.SetItem ( 1, li_count, "" )
NEXT

FOR li_count = 1 to ai_daysinmonth
    li_daycount = ai_startday + li_count - 1
    dw_cal.SetItem ( 1, li_daycount, String ( li_count ) )
NEXT

li_daycount = li_daycount + 1

FOR li_count = li_daycount to 42
    dw_cal.SetItem ( 1, li_count, "" )
NEXT

If is_old_column <> "" Then
	ls_modify = is_old_Column + ".border=0"
	ls_return = dw_cal.Modify ( ls_modify )
	If ls_return <> "" Then MessageBox ( "Modify", ls_return )
End If

is_old_column = ""
end subroutine

public function int get_month_number (string as_month);int li_month_number

CHOOSE CASE as_month
	CASE "Jan"
		li_month_number = 1
	CASE "Feb"
		li_month_number = 2
	CASE "Mar"
		li_month_number = 3
	CASE "Apr"
		li_month_number = 4
	CASE "May"
		li_month_number = 5
	CASE "Jun"
		li_month_number = 6
	CASE "Jul"
		li_month_number = 7
	CASE "Aug"
		li_month_number = 8
	CASE "Sep"
		li_month_number = 9
	CASE "Oct"
		li_month_number = 10
	CASE "Nov"
		li_month_number = 11
	CASE "Dec"
		li_month_number = 12
END CHOOSE

return li_month_number
end function

public function string get_month_string (int ai_month);string ls_month

CHOOSE CASE ai_month
	CASE 1
		ls_month = "January"
	CASE 2
		ls_month = "February"
	CASE 3
		ls_month = "March"
	CASE 4
		ls_month = "April"
	CASE 5
		ls_month = "May"
	CASE 6
		ls_month = "June"
	CASE 7
		ls_month = "July"
	CASE 8
		ls_month = "August"
	CASE 9
		ls_month = "September"
	CASE 10
		ls_month = "October"
	CASE 11
		ls_month = "November"
	CASE 12
		ls_month = "December"
END CHOOSE

return ls_month
end function

public subroutine init_cal (date ad_start_date);int li_firstday, li_cell, li_daysinmonth
string ls_month, ls_modify, ls_return
date ld_firstday

dw_cal.InsertRow ( 0 )

ii_nMonth = Month ( ad_start_date )
ii_nYear  = Year  ( ad_start_date )
ii_nDay   = Day   ( ad_start_date )

li_daysinmonth = days_in_month ( ii_nMonth, ii_nYear )

ld_firstday = Date ( ii_nYear, ii_nMonth, 1 )

li_firstday = DayNumber ( ld_firstday )

li_cell = li_firstday + ii_nDay - 1

ls_month = get_month_string ( ii_nMonth ) + " " + String ( ii_nYear )
dw_cal.Modify ( "st_month.text=~"" + ls_month + "~"" )

enter_day_numbers ( li_firstday, li_daysinmonth )

dw_cal.SetItem ( 1, li_cell, String ( Day ( ad_start_date ) ) )

ls_modify = "#" + String ( li_cell ) + ".border=5"
ls_return = dw_cal.Modify ( ls_modify )
If ls_return <> "" Then MessageBox ( "Modify", ls_return )

is_old_column = dw_cal.Describe ( "#" + String ( li_cell ) + ".Name" )
end subroutine

public subroutine set_date_format (string as_date_format);is_dateformat = as_date_format
end subroutine

on u_ddcal.create
this.p_next=create p_next
this.p_prev=create p_prev
this.p_ddlb=create p_ddlb
this.sle_date=create sle_date
this.dw_cal=create dw_cal
this.Control[]={ this.p_next,&
this.p_prev,&
this.p_ddlb,&
this.sle_date,&
this.dw_cal}
end on

on u_ddcal.destroy
destroy(this.p_next)
destroy(this.p_prev)
destroy(this.p_ddlb)
destroy(this.sle_date)
destroy(this.dw_cal)
end on

type p_next from picture within u_ddcal
int X=622
int Y=116
int Width=73
int Height=64
boolean Visible=false
string PictureName="vcrnext.bmp"
boolean OriginalSize=true
end type

on clicked;ii_nMonth = ii_nMonth + 1
If ii_nMonth = 13 Then
	ii_nMonth = 1
	ii_nYear = ii_nYear + 1
End If

draw_month ( ii_nYear, ii_nMonth )
end on

type p_prev from picture within u_ddcal
int X=18
int Y=116
int Width=73
int Height=64
boolean Visible=false
string PictureName="vcrprior.bmp"
boolean OriginalSize=true
end type

on clicked;ii_nMonth = ii_nMonth - 1
If ii_nMonth = 0 Then
	ii_nMonth = 12
	ii_nYear = ii_nYear - 1
End If

draw_month ( ii_nYear, ii_nMonth )
end on

type p_ddlb from picture within u_ddcal
int X=517
int Width=59
int Height=84
string PictureName="ct_ddlb.bmp"
boolean FocusRectangle=false
boolean OriginalSize=true
end type

on clicked;Parent.BringToTop = TRUE

If dw_cal.visible Then
	dw_cal.visible = FALSE
	p_next.visible = FALSE
	p_prev.visible = FALSE
Else
	dw_cal.Reset ( )
	If sle_date.text = "" Then
		init_cal ( today ( ) )
	Else
		init_cal ( Date ( sle_date.text ) )
	End If
	dw_cal.visible = TRUE
	p_next.visible = TRUE
	p_prev.visible = TRUE
End If
end on

type sle_date from singlelineedit within u_ddcal
int Width=521
int Height=88
int TabOrder=10
boolean AutoHScroll=false
long TextColor=33554687
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type

event getfocus;string ls_modify, ls_return

Parent.BringToTop = FALSE
dw_cal.visible = FALSE
p_next.visible = FALSE
p_prev.visible = FALSE

If is_old_column <> "" Then
	ls_modify = is_old_Column + ".font.weight=~"400~""
	ls_return = dw_cal.Modify ( ls_modify )
	If ls_return <> "" Then MessageBox ( "Modify", ls_return )
End If
end event

type dw_cal from datawindow within u_ddcal
int Y=80
int Width=713
int Height=640
int TabOrder=20
boolean Visible=false
string DataObject="d_calendar"
BorderStyle BorderStyle=StyleLowered!
end type

event clicked;string ls_day, ls_modify, ls_return
string ls_clicked_col

If row <> 1 Or dwo.Type <> "column" Then Return

ls_clicked_col = dwo.Name

ls_day = dw_cal.GetItemString ( 1, ls_clicked_col )
If IsNull ( ls_day ) Or ls_day = "" Then Return

ii_nDay = Integer ( ls_day )

dw_cal.SetItem ( 1, ls_clicked_col, ls_day )

ls_modify = ls_clicked_col + ".border=5"
ls_return = dw_cal.Modify ( ls_modify )
If ls_return <> "" Then MessageBox ( "Modify", ls_return )

If is_old_column <> "" Then
	ls_modify = is_old_Column + ".border=0"
	ls_return = dw_cal.Modify ( ls_modify )
	If ls_return <> "" Then MessageBox ( "Modify", ls_return )
End If

is_old_column = ls_clicked_col

sle_date.text = String ( Date ( ii_nyear, ii_nmonth, ii_nday), &
								 is_dateformat )

dw_cal.visible = FALSE
p_next.visible = FALSE
p_prev.visible = FALSE
Parent.BringToTop = FALSE
end event

