
CREATE PROCEDURE [Usp_AI_Get_CandidatePortalName] 
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/9/2023
-- Description: Get Candidate Portal from CandidateID.
-- Parameters: Exec [Usp_AI_Get_CandidatePortalName] @CandidateID 
-- =============================================

@CandidateID INT = NULL 

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;


		SELECT [PortalName] 
		FROM [CandidatePortal] WITH (NOLOCK)
		WHERE CandidateID = @CandidateID

    
		SET NOCOUNT OFF;


	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

