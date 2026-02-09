CREATE PROCEDURE [Usp_IU_InterviewReminder]
--========================================================
-- Author		: Nehal
-- Created On	: 01/21/2015
-- Description	: [Usp_IU_InterviewReminder]
/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_InterviewReminder]
				//Will provide you param soon		
*/
--========================================================
	 @InterviewReminderID INT = 0
	,@InterviewID INT = 0
	,@ReminderSendBy INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT

		--IF(@InterviewID <> 0)
			--BEGIN
				IF(NOT EXISTS (SELECT 1 
								FROM [dbo].InterviewReminder 
								WHERE InterviewReminderID = @InterviewReminderID)) 
					BEGIN
						INSERT INTO [dbo].InterviewReminder 
						(
							InterviewID,
							ReminderSendDate,
							ReminderSendBy
						)
						VALUES
						(
							@InterviewID,
							GETDATE(),
							@ReminderSendBy
						)
						SET @ID = IDENT_CURRENT('InterviewReminder')
					END
				ELSE
					BEGIN
						UPDATE [dbo].InterviewReminder
							SET InterviewID = @InterviewID,
								ReminderSendDate = GETDATE(),
								ReminderSendBy = @ReminderSendBy
							WHERE InterviewReminderID = @InterviewReminderID
						SET @ID = @InterviewReminderID
					END
			--END
		Select @ID
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

