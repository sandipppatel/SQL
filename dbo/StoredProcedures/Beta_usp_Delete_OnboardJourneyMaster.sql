CREATE PROCEDURE [Beta_usp_Delete_OnboardJourneyMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 04-09-2020
	-- =============================================
	@CompanyID INT=0
	,@OnboardJourneyID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM OnboardJourneyMaster WITH (NOLOCK)
				WHERE OnboardJourneyID = @OnboardJourneyID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM OnboardJourneyMaster 
				WHERE OnboardJourneyID = @OnboardJourneyID AND CompanyID=@CompanyID

			SET @ID = @OnboardJourneyID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

