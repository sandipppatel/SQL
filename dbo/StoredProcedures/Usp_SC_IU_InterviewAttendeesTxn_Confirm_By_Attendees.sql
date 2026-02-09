
CREATE PROCEDURE [Usp_SC_IU_InterviewAttendeesTxn_Confirm_By_Attendees]

--Author		: Haresh Kyada
--Created On	: 06/08/2022
--Description	: [Usp_SC_IU_Interview_From_Calendar]
--Parameters	: EXEC  [dbo].[Usp_SC_IU_InterviewAttendeesTxn_Confirm_By_Attendees]				

@InterviewAttendeesTxnID INT = 0,
@IsConfirm INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		UPDATE [dbo].InterviewAttendeesTxn
			SET IsConfirm=@IsConfirm			   					   
		WHERE InterviewAttendeesTxnID = @InterviewAttendeesTxnID;
					
		SELECT @InterviewAttendeesTxnID;

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;	
	END CATCH;
END;

GO

