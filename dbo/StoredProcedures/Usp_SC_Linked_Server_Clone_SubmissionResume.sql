


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_SubmissionResume]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@SR_LinkID UNIQUEIDENTIFIER = NULL,
@SR_FileContent VARBINARY(MAX) = NULL,
@SR_FileType VARCHAR(255) = NULL,
@SR_FileExtension VARCHAR(10) = NULL,  
@SR_FileName VARCHAR(300) = NULL,
@SR_IsActive BIT=0,
@CompanyID INT =1    

AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		DECLARE @ID INT=0
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		-- ================================================================================
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@SR_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
							FROM SubmissionResume WITH (NOLOCK)
							WHERE LinkID = @SR_LinkID AND CandidateID=@CandidateID)
							BEGIN
								INSERT INTO SubmissionResume (CandidateID,FileName,FileExtension,FileType,FileContent
								,CompanyID,IsActive,LinkID)
								VALUES (@CandidateID,@SR_FileName,@SR_FileExtension,@SR_FileType,@SR_FileContent
								,@CompanyID,@SR_IsActive,@SR_LinkID);								
							END;
						ELSE					
							BEGIN
								UPDATE SubmissionResume
								SET FileName = @SR_FileName
									,FileExtension= @SR_FileExtension
									,FileContent=@SR_FileContent
									,FileType= @SR_FileType	
									,CandidateID=@CandidateID
									,IsActive=@SR_IsActive
								WHERE LinkID = @SR_LinkID AND CandidateID=@CandidateID
								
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

