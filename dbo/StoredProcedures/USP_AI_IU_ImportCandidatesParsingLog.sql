CREATE PROCEDURE [USP_AI_IU_ImportCandidatesParsingLog]
-- =============================================
--		Author : Jeevanshu Dua
-- Create date : 10-04-2024
-- Description : Inserts records into the ImportCandidatesParsingLog table and updates an Excel file with the parsing time.
-- Input Parameters:
--      @CandidateID: ID of the candidate (INT)
--      @UserID: ID of the user (INT)
--      @FileName: Name of the Resume
-- =============================================

--Change History
--Sr.No         Name                   Date              CAB ID/Reason                                                              Changes 


@CandidateID INT = 0,
@UserID INT = 0,
@FileName NVARCHAR(255) = Null,
@ParsedBy NVARCHAR(255) = Null
AS
BEGIN
	BEGIN TRY
    -- Disable the count of the number of rows affected by a query
		SET NOCOUNT ON;

		-- Declare and initialize variable for ParsingTime
		DECLARE @ParsingTime DATETIME;
		SET @ParsingTime = GETDATE(); -- Set ParsingTime to current datetime

		-- Insert data into ImportCandidatesParsingLog table
		INSERT INTO ImportCandidatesParsingLog (CandidateID, UserID, FileName, ParsedBy, ParsingTime)
		VALUES (@CandidateID, @UserID, @FileName,@ParsedBy, @ParsingTime);
END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

