

CREATE PROCEDURE [Usp_SC_APP_JobSeeker_U_Email]
-- =============================================
-- Author:		Toseef Khilji
-- Create date: 07-Dec-2023
-- Description:	Update job seeker email 
-- EXEC Usp_SC_APP_JobSeeker_U_Email 12140,'s-1@ujs.com', 's-1@js.com'
-- =============================================
-- DECLARE
@CandidateID AS INT = NULL,
@NewEmail AS VARCHAR(255) = NULL,
@CurrentEmail AS VARCHAR(255) = NULL,
@TalentChannelID INT = 2
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		EXEC TalentArbor.dbo.Usp_SC_APP_JobSeeker_U_Email
        @CandidateID = @CandidateID,
        @NewEmail = @NewEmail,
        @CurrentEmail = @CurrentEmail,
        @TalentChannelID = @TalentChannelID
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
         SELECT *
        FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
	END CATCH;
SET NOCOUNT OFF;
END

GO

