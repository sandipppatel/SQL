

CREATE PROCEDURE  [Usp_SC_JobSeeker_GetAll_CandidateMiscellaneousLinksTxn] 
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 25-09-2022
-- Description:	Get all miscellanous links
-- EXEC Usp_SC_JobSeeker_GetAll_CandidateMiscellaneousLinksTxn 9346
-- =============================================
@CandidateID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		 SELECT
			cml.CandidateMiscellaneousLinksTxnID,
			cml.CandidateID,
			cml.WebLink,
			cml.CompanyID
		 FROM CandidateMiscellaneousLinksTxn cml WITH(NOLOCK)
			WHERE cml.CandidateID = @CandidateID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

