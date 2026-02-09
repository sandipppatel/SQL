

CREATE PROCEDURE  [Usp_SC_JobSeeker_IU_VideoResumeTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19 SEPT 2022
-- Description	: Delete  candidate Video Resume Txn
-- =============================================
@CandidateVideoResumeTxnID INT=0
,@CandidateID INT=0
,@VideoUrl VARCHAR(500)=NULL
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		IF(@CandidateID>0)
			BEGIN
				IF(@CandidateVideoResumeTxnID=0 AND @VideoUrl IS NOT NULL)
					BEGIN
						INSERT INTO CandidateVideoResumeTxn(CandidateID,VideoUrl)
						VALUES(@CandidateID,@VideoUrl)
						SET @ID=IDENT_CURRENT('CandidateVideoResumeTxn');
					END
				ELSE
					BEGIN
						UPDATE CandidateVideoResumeTxn 
							SET VideoUrl=@VideoUrl
						WHERE CandidateVideoResumeTxnID=@CandidateVideoResumeTxnID AND CandidateID=@CandidateID
						SET @ID=@CandidateVideoResumeTxnID
					END
			END		
			SELECT @ID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

