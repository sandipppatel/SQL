



CREATE PROCEDURE [Beta_Usp_U_UpdateCandidateCallFlag] 
/*
	Author		:	Shailesh Desai 
	Update date	:	18-SEPT-2020
	Description	:	Update Records of EventsInvitation......
 	Parameters	:	Exec [Beta_Usp_U_UpdateCandidateCallFlag] null,null
*/
	@EventCalendarID int = 0,	
	@UserID	int = 0
	
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		UPDATE EventsInvitation 
		SET ISCallDone = 1			
		where EventsCalendarID = @EventCalendarID AND UserID = @UserID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

