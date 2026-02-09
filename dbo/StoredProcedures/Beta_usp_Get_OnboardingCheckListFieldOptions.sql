CREATE PROCEDURE [Beta_usp_Get_OnboardingCheckListFieldOptions]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06/17/2021
	-- Description	: OnboardingCheckListFieldOptions for individual OnboardingCheckListAddFieldOptionID
	--Parameters	: Exec [Usp_Get_OnboardingCheckListFieldOptions] @OnboardingCheckListAddFieldOptionID=1
	-- =============================================
	@CompanyID tinyint=1
	,@OnboardingCheckListAddFieldOptionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT OnboardingCheckListAddFieldOptionID
			,FieldOptionText
			,IsActive			
		FROM OnboardingCheckListFieldOptions WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 OnboardingCheckListAddFieldOptionID = @OnboardingCheckListAddFieldOptionID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

