


CREATE PROCEDURE [Usp_SC_Get_CRA_BySelectionID]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 05- DEC 2022
-- Description	: Get CRA Details by Selection ID
-- =============================================
@SelectionID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		SELECT 
			EmailBody AS CRAContent,
			SEC.CreatedDate,
			SEC.CRAStatus
		FROM  EmailToCandidate EC WITH(NOLOCK)
		INNER JOIN SelectionEmailToCandidateTxn SEC
			 ON SEC.EmailToCandidateID = EC.EmailToCandidateID
		WHERE SEC.SelectionID=@SelectionID 
							
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

