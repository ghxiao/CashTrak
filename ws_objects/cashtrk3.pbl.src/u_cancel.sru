$PBExportHeader$u_cancel.sru
$PBExportComments$Standard Cancel command button
forward
global type u_cancel from commandbutton
end type
end forward

global type u_cancel from commandbutton
int Width=311
int Height=85
int TabOrder=1
string Text="Cancel"
boolean Cancel=true
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type
global u_cancel u_cancel

on clicked;Close ( Parent )
end on

