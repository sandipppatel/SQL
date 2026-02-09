

CREATE PROCEDURE [Beta_usp_Get_OnboardingRequestMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06/17/2021
	-- Description	: OnboardingRequestMaster for individual OnboardingRequestMasterID
	--Parameters	: Exec [Usp_Get_OnboardingRequestMaster] @OnboardingRequestMasterID=1
	-- =============================================
	@CompanyID tinyint=1
	,@OnboardingRequestMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT OnboardingRequestMasterID
			,[Name] 
			,[Value]
			,[Text] 
			,SPName
			,CreatedBy
			,CreatedOn
			,ModifiedBy
			,ModifiedOn
			,IsActive
			,CompanyID
		FROM OnboardingRequestMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 OnboardingRequestMasterID = @OnboardingRequestMasterID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

