$PBExportHeader$u_pipe_to_history.sru
$PBExportComments$Non-Visual history pipeline object
forward
global type u_pipe_to_history from pipeline
end type
end forward

global type u_pipe_to_history from pipeline
end type
global u_pipe_to_history u_pipe_to_history

type variables
statictext st_read, st_written, st_errors
singlelineedit sle_pipe_status
end variables

on u_pipe_to_history.create
call pipeline::create
TriggerEvent( this, "constructor" )
end on

on u_pipe_to_history.destroy
call pipeline::destroy
TriggerEvent( this, "destructor" )
end on

on pipestart;int li_rc

li_rc = MessageBox ( "Purge Begin", &
	"About to start purge to history.  Do you want to continue?", &
	Question!, YesNo! ) 

If  li_rc = 2 Then 
	 /*  Cancel the pipeline  */
    this.Cancel ( )
    Return 
End If

SetPointer ( HourGlass! ) 
end on

on pipemeter;SetPointer ( HourGlass! ) 

/*  Set the values read, write, errors during the pipe process  */
st_read.text			=  String ( this.rowsread ) 
st_written.text		=  String ( this.rowswritten ) 
st_errors.text			=  String ( this.rowsinerror ) 
sle_pipe_status.text	=  String ( this.rowswritten )
end on

on pipeend;SetPointer ( Arrow! ) 
end on

