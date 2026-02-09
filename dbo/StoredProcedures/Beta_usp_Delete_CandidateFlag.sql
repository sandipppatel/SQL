--new
CREATE PROCEDURE [Beta_usp_Delete_CandidateFlag]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 04/360/2021
	-- Description	: Delete CandidateFlag for individual 	
	-- =============================================
	@CompanyID TINYINT=0	
	,@CandidateID INT = 0	
	,@FlagID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0

		IF EXISTS (SELECT 1 FROM CandidateFlag WITH(NOLOCK) WHERE CandidateID = @CandidateID 
			AND FlagID=@FlagID
			AND CompanyID=@CompanyID)
			BEGIN
				DELETE FROM CandidateFlag
					WHERE CandidateID = @CandidateID
					AND FlagID=@FlagID
					AND CompanyID=@CompanyID
			SET @ID = 1
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

