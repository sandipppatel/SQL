

CREATE PROCEDURE [Usp_SC_App_JobSeeker_DeactiveProfile]
-- =============================================
-- Author:		Toseef Khilji
-- Create date: 11-Dec-2023
-- Description:	Deactive job seeker 
-- EXEC Usp_SC_App_JobSeeker_DeactiveProfile 12140,'s-1@ujs.com', 's-1@js.com'
-- =============================================
-- DECLARE
@CandidateID AS INT = NULL,  
@Comment varchar(2000) = NULL,  
@CompanyID AS INT = NULL,
@TalentChannelID INT = 2
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		EXEC TalentArbor.dbo.Usp_SC_App_JobSeeker_DeactiveProfile
        @CandidateID = @CandidateID,
        @Comment = @Comment,
        @CompanyID = @CompanyID,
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

