
CREATE PROCEDURE [Usp_AI_Get_CandidateEMailVerifyStatus]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/9/2023
-- Description: Get EMailVerifyStatus for Candidate from CandidateID 
-- Parameters: Exec [Usp_AI_Get_EMailVerifyStatus] @CandidateID
-- =============================================
@CandidateID   INT = NULL 

AS
BEGIN
BEGIN TRY
SET NOCOUNT ON;


     SELECT [ModifiedDate], [VerifiedByEmail] 
     FROM CandidateMaster WIth (NOLOCK) WHERE CandidateID = @CandidateID 

    
SET NOCOUNT OFF;

END TRY

BEGIN CATCH
    EXEC dbo.uspErrorHandling
END CATCH;
END

GO

