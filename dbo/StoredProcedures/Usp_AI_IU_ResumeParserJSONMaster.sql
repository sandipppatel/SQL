CREATE PROCEDURE [dbo].[Usp_AI_IU_ResumeParserJSONMaster]
	-- =============================================
	-- Author       : Anugrah Shrivastava.
	-- Create date	: 20 January 2023
	-- Description	: Stores parsed JSON data from Resume Parser.
	-- Parameters	: Exec [dbo].[Usp_AI_IU_ResumeParserJSONMaster]
	-- =============================================   
	@CandidateID INT =  NULL,
	@UserId INT = 0,
	@ParsedBy VARCHAR(10) = NULL,
	@JSONData NVARCHAR(MAX) = NULL,
	@ResumeName VARCHAR(200) = NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
 
    IF (@CandidateID IS NOT NULL)
		BEGIN 
			IF EXISTS(SELECT 1 FROM ResumeParserJSONMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID)
				BEGIN
					Update ResumeParserJSONMaster SET UserId = @UserId, JSONData = @JSONData
					WHERE CandidateID = @CandidateID
				END
			ELSE
				BEGIN
					INSERT INTO ResumeParserJSONMaster (CandidateID,
														CreatedDate,
														UserID,
														ParsedBy,
														JSONData,
														ResumeName
														)
												VALUES (
														@CandidateID,
														GETDATE(),
														@UserId,
														@ParsedBy,
														@JSONData,
														@ResumeName
														)
				END
		END
	ELSE IF (@ResumeName IS NOT NULL)
		BEGIN
			IF EXISTS(SELECT 1 FROM ResumeParserJSONMaster WITH(NOLOCK) WHERE ResumeName = @ResumeName)
				BEGIN
					Update ResumeParserJSONMaster SET UserId = @UserId, JSONData = @JSONData
					WHERE ResumeName = @ResumeName
				END
			ELSE
				BEGIN
					INSERT INTO ResumeParserJSONMaster(CandidateID,
														CreatedDate,
														UserID,
														ParsedBy,
														JSONData,
														ResumeName
														)
												VALUES(
														@CandidateID,
														GETDATE(),
														@UserId,
														@ParsedBy,
														@JSONData,
														@ResumeName
														)
				END
		END
		

	
	SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

