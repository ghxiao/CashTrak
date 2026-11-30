$PBExportHeader$u_ok.sru
$PBExportComments$Standard OK command button
forward
global type u_ok from commandbutton
end type
end forward

global type u_ok from commandbutton
int Width=311
int Height=85
int TabOrder=1
string Text="OK"
boolean Default=true
int TextSize=-8
int Weight=400
string FaceName="MS Sans Serif"
FontFamily FontFamily=Swiss!
FontPitch FontPitch=Variable!
end type
global u_ok u_ok

on clicked;Close ( Parent ) 
end on

