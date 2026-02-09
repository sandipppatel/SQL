


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateDesiredJobTitleTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CJT_LinkID UNIQUEIDENTIFIER = NULL,
@CJT_JobTitle varchar(300)=NULL,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT,@JobTitleID INT;
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		SELECT  @JobTitleID=JobTitleID FROM JobTitleMAster
		WITH(NOLOCK) WHERE JobTitleText=@CJT_JobTitle
		-- ================================================================================
		-- ================================================================================
		IF(@CandidateID>0 AND @JobTitleID>0)
			BEGIN
				IF (@CJT_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
							FROM CandidateDesiredJobTitleTxn WITH (NOLOCK)
							WHERE LinkID = @CJT_LinkID AND CandidateID=@CandidateID)
							BEGIN
								INSERT INTO CandidateDesiredJobTitleTxn (JobTitleID,CandidateID,LinkID)
								VALUES (@JobTitleID,@CandidateID,@CJT_LinkID );
							END;
						ELSE					
							BEGIN
								UPDATE CandidateDesiredJobTitleTxn
								SET JobTitleID = @JobTitleID	
								WHERE LinkID = @CJT_LinkID AND CandidateID=@CandidateID
							END;
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

