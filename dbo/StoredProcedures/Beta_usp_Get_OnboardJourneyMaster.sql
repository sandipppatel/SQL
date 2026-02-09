CREATE PROCEDURE [Beta_usp_Get_OnboardJourneyMaster]
	-- =============================================
	-- Author: Nikita Shah/Haresh Kyada
	-- Create date	: 04/09/2017
	-- =============================================
	@CompanyID int=0
	,@OnboardJourneyID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT OnboardJourneyID
			,JourneyTitle
			,CompanyID
		FROM OnboardJourneyMaster WITH (NOLOCK)
		WHERE OnboardJourneyID = @OnboardJourneyID AND CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

