

CREATE PROCEDURE  [Usp_SC_JobSeeker_Delete_CandidateMiscellaneousLinksTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Delete the web link
-- =============================================

@CandidateMiscellaneousLinksTxnID INT=0
,@CandidateID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		
		IF(@CandidateID>0)
			BEGIN
				DELETE FROM CandidateMiscellaneousLinksTxn
				WHERE CandidateMiscellaneousLinksTxnID=@CandidateMiscellaneousLinksTxnID AND CandidateID=@CandidateID
				SET @ID=@CandidateMiscellaneousLinksTxnID
			END				
		SELECT @ID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

