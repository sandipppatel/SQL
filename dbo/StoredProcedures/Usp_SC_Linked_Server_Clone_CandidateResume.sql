
CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateResume]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CRR_LinkID UNIQUEIDENTIFIER = NULL,					
@CR_ResumeLabel VARCHAR(100)=NULL,
@CR_ResumeContent VARCHAR(MAX)=NULL,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID			
		-- ================================================================================
		--CandidateAlternatePointOfContact
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CRR_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	1
								FROM CandidateResume WITH (NOLOCK)
								WHERE LinkID = @CRR_LinkID AND CandidateID=@CandidateID)
							BEGIN
								INSERT INTO CandidateResume (ResumeLabel, ResumeContent,CreatedDate, CandidateID,LinkID,CompanyID)
									VALUES (@CR_ResumeLabel, @CR_ResumeContent, GETDATE(), @CandidateID,@CRR_LinkID,@CompanyID);
							END;
						ELSE					
							BEGIN
								UPDATE CandidateResume
								SET ResumeLabel = @CR_ResumeLabel
								   ,ResumeContent = @CR_ResumeContent								   
								WHERE CandidateID = @CandidateID AND LinkID=@CRR_LinkID;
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

