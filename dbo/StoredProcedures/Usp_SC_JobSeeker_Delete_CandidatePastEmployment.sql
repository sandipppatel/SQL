

CREATE PROCEDURE  [Usp_SC_JobSeeker_Delete_CandidatePastEmployment]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Delete the past employment
-- =============================================

@CandidatePastEmploymentID INT=0
,@CandidateID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		
		IF(@CandidateID>0)
			BEGIN
				DELETE FROM CandidatePastEmployment					
				WHERE CandidatePastEmploymentID=@CandidatePastEmploymentID AND CandidateID=@CandidateID
				SET @ID=@CandidatePastEmploymentID
			END				
		SELECT @ID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

