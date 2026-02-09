
CREATE PROCEDURE [usp_Delete_CandidateFlag]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-01-2016
	-- Description	: Delete CandidateFlag for individual 
	--Parameters	: Exec [usp_Delete_CandidateFlag] @CandidateFlagID=0
	-- =============================================
	@CandidateFlagID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (SELECT 1 FROM CandidateFlag WITH(NOLOCK) WHERE CandidateFlagID = @CandidateFlagID)
			BEGIN
				DELETE FROM CandidateFlag
					WHERE @CandidateFlagID = CandidateFlagID
			SET @ID = @CandidateFlagID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

