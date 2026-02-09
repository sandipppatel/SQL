

CREATE PROCEDURE  [Usp_SC_JobSeeker_IU_CandidateMiscellaneousLinksTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Insert or Update job seeker web link
-- =============================================

@CandidateID INT=0
,@WebLink VARCHAR(500)
,@CompanyID INT=1
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		
		IF(@CandidateID>0)
			BEGIN
				INSERT INTO CandidateMiscellaneousLinksTxn(CandidateID,WebLink,CompanyID)
				VALUES(@CandidateID,@WebLink,@CompanyID)
				SET  @ID=IDENT_CURRENT('CandidateMiscellaneousLinksTxn')
			END				
		SELECT @ID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

