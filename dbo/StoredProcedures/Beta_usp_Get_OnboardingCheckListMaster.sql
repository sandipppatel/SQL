

CREATE PROCEDURE [Beta_usp_Get_OnboardingCheckListMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06/17/2021
	-- Description	: OnboardingCheckListMaster for individual OnboardingCheckListMasterID
	--Parameters	: Exec [Usp_Get_OnboardingCheckListMaster] @OnboardingCheckListMasterID=1
	-- =============================================
	@CompanyID tinyint=1
	,@OnboardingCheckListMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT OnboardingCheckListMasterID
			,OnboardingCheckListName
			,IsActive
			,CreatedDate
			,CreatedBy
			,ModifiedDate
			,ModifiedBy
		FROM OnboardingCheckListMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 OnboardingCheckListMasterID = @OnboardingCheckListMasterID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

