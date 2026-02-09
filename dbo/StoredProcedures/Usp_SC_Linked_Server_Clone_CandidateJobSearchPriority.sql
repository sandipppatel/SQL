


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateJobSearchPriority]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CJSP_LinkID UNIQUEIDENTIFIER = NULL,
@CJSP_JobSearchPriorityID INT = NULL ,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;

		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID  AND CompanyID=@CompanyID
		-- ================================================================================
		-- Candidate Job Search Priority
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CJSP_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
						FROM CandidateJobSearchPriority WITH (NOLOCK)
						WHERE CandidateID = @CandidateID)
							BEGIN
								INSERT INTO CandidateJobSearchPriority (CompanyID, LinkID, CandidateID, JobSearchPriorityID)
								VALUES (@CompanyID, @CJSP_LinkID, @CandidateID, @CJSP_JobSearchPriorityID);
							END;
						ELSE					
							BEGIN
								UPDATE CandidateJobSearchPriority
								SET JobSearchPriorityID = @CJSP_JobSearchPriorityID
								   ,LinkID = @CJSP_LinkID
								WHERE CandidateID = @CandidateID;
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

