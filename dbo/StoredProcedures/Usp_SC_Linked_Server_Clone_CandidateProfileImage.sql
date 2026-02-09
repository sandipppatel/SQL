


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateProfileImage]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CPI_LinkID AS UNIQUEIDENTIFIER = NULL,
@CPI_FileName VARCHAR(300) = NULL,
@CPI_FileExtension VARCHAR(10) = NULL,
@CPI_FileType VARCHAR(255) = NULL,
@CPI_FileContent VARBINARY(MAX) = NULL,
@CPI_FilePath VARCHAR(MAX) = NULL,
@CompanyID INT =1  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		-- ================================================================================
		-- Candidate Profile Image
		-- ================================================================================
		IF(@CandidateID>0)
			BEGIN
				IF (@CPI_FileContent IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1
							CandidateID
							FROM CandidateProfileImage WITH (NOLOCK)
							WHERE CandidateID = @CandidateID )
							BEGIN
								INSERT INTO CandidateProfileImage (CompanyID, LinkID, CandidateID,				FileName,	FileExtension, FileType, FileContent,FilePath, CreatedDate)
								VALUES (1, @CPI_LinkID, @CandidateID, @CPI_FileName, @CPI_FileExtension,	@CPI_FileType, @CPI_FileContent, @CPI_FilePath, GETDATE());
							END;
						ELSE					
							BEGIN
								UPDATE CandidateProfileImage
								SET FileName = @CPI_FileName
								   ,FileExtension = @CPI_FileExtension
								   ,FileType = @CPI_FileType
								   ,FileContent = @CPI_FileContent
								   ,FilePath = @CPI_FilePath
								   ,LinkID = @CPI_LinkID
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

