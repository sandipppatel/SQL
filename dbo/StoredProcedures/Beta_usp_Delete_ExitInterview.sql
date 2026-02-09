CREATE PROCEDURE [Beta_usp_Delete_ExitInterview]
--=================================================================
        --Author        :    Kruti Tur
        --Created ON.    :   02-Nov-2023
        --Parameter        : EXEC [Beta_usp_Delete_ExitInterview] 1
--=================================================================
	@CandidateID INT = 0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
 DELETE FROM [ExitInterviewInfo] WHERE CandidateID = @CandidateID
		
 
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

