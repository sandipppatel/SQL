

CREATE PROCEDURE [Beta_usp_Get_OnboardingCommonChecklistHeadingMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: OnboardingCommonChecklistHeadingMaster for individual ActionID
	--Parameters	: Exec [Beta_usp_Get_OnboardingCommonChecklistHeadingMaster] @OnboardingCommonChecklistHeadingNameMasterID	=1
	-- =============================================
	@CompanyID tinyint=1
	,@OnboardingCommonChecklistHeadingNameMasterID	 INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT OnboardingCommonChecklistHeadingNameMasterID	
			,OnboardingCommonChecklistHeadingName
			,CompanyID
		FROM OnboardingCommonChecklistHeadingMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 @OnboardingCommonChecklistHeadingNameMasterID = @OnboardingCommonChecklistHeadingNameMasterID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

