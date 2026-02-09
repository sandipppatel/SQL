
CREATE PROCEDURE  [Usp_SC_JobSeeker_Detete_Education]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: DELETE job seeker Education
/*
Name		Date		Descrition
Suchit		26-09-22	Candiadte Id Added
*/
-- =============================================

@CandidateEducationTxnID INT=0,
@CandidateID INT = 0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		 
		IF(@CandidateEducationTxnID>0)
			BEGIN
				DELETE FROM CandidateEducationtxn
				WHERE CandidateEducationTxnID=@CandidateEducationTxnID AND CandidateID = @CandidateID 				
			END
	SELECT @CandidateEducationTxnID;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

