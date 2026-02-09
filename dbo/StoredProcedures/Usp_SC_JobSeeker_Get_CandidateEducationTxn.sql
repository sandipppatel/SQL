
CREATE PROCEDURE  [Usp_SC_JobSeeker_Get_CandidateEducationTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16 SEPT 2022
-- Description	: Get  candidate education 
-- =============================================
@CandidateEducationTxnID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		SELECT CET.CandidateEducationTxnID
			,CET.CandidateID
			,CET.SchoolName
			,CET.DegreeName
			,CET.AreaOfStudy
			,CET.Description
			,CET.StartDate
			,CET.EndDate
			,CET.Address
		FROM  CandidateEducationTxn CET WITH(NOLOCK)
			WHERE CET.CandidateEducationTxnID=@CandidateEducationTxnID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

