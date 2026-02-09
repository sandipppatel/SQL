CREATE PROCEDURE [uspErrorHandling] 
/*
	Author	: Nehal & Haresh & Nikita
	Created ON	: 01-09-2015
	Description	: Error Handling SP, It is called to most of SP for Error Handling.
	Parameters	: ----------------------
*/
AS
Begin
-- Declaration statements
DECLARE @Error_Number int
DECLARE @Error_Message varchar(4000)
DECLARE @Error_Severity int
DECLARE @Error_State int
DECLARE @Error_Procedure varchar(200)
DECLARE @Error_Line int
DECLARE @UserName varchar(200)
DECLARE @HostName varchar(200)
DECLARE @Time_Stamp datetime

-- Initialize variables
SELECT @Error_Number = isnull(error_number(),0),
@Error_Message = isnull(error_message(),'NULL Message'),
@Error_Severity = isnull(error_severity(),0),
@Error_State = isnull(error_state(),1),
@Error_Line = isnull(error_line(), 0),
@Error_Procedure = isnull(error_procedure(),''),
@UserName = SUSER_SNAME(),
@HostName = HOST_NAME(),
@Time_Stamp = GETDATE();

-- Insert into the dbo.ErrorHandling table
INSERT INTO dbo.ErrorHandling 
			(Er_Number,
			 Er_Message, 
			 Er_Severity, 
			 Er_State, 
			 Er_Line,
			 Er_Procedure, 
			 UName, 
			 HName,
			 Time_Stamp)

SELECT @Error_Number,
		   @Error_Message,
		   @Error_Severity,
		   @Error_State,
		   @Error_Line, 
		   @Error_Procedure,
		   @UserName,
		   @HostName,
		   @Time_Stamp 

End

GO

