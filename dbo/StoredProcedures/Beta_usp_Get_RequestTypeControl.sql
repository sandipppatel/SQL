

CREATE PROCEDURE [Beta_usp_Get_RequestTypeControl]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06/17/2021
	-- Description	: RequestTypeControl for individual RequestTypeControlID
	--Parameters	: Exec [Beta_usp_Get_RequestTypeControl] 1,8,1
	-- =============================================
	@CompanyID tinyint=1
	,@OnboardingCheckListID INT = 0
	,@IsAll BIT=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT RequestTypeControlID,
			RequestMasterListID,
			OnboardingCheckListAddFieldOptionId,
			OnboardingCheckListID,
			RCT.Label,
			Type,
			IsRequired,
			DefaultValue,
			DataKey,
			RCT.IsActive,
			CVR.ControlValidationRuleMasterID,
			RCT.CreatedBy,
			RCT.CreatedOn,
			UpdatedBy,
			UpdatedOn,
			Tooltip,
			MinLength,
			MaxLength,
			ISNULL(SortOrder,0) as SortOrder,
			ISNULL(CVR.[Name], '') AS ValidationRuleName,
			ISNULL(CVR.[Rule], '') AS ValidationRuleFormula,
			ISNULL(CVR.ErrorMessage, '') AS ValidationRuleErrorMessage,
			ORM.SPName,
			COUNT(0) OVER() AS TotalCount ,
			OHM.OnboardingCommonChecklistHeadingNameMasterID	 as OnboardingCommonchecklistHeadingID,
			OnboardingCommonChecklistHeadingName as OnboardingCommonchecklistHeadingName

            FROM [RequestTypeControl] RCT WITH(NOLOCK)
                  LEFT JOIN ControlValidationRuleMaster CVR WITH(NOLOCK) ON RCT.ControlValidationRuleID = CVR.ControlValidationRuleMasterID
				 LEFT JOIN OnboardingRequestMaster ORM WITH(NOLOCK) ON ORM.OnboardingRequestMasterID= RCT.DataKey
				LEFT JOIN OnboardingCommonChecklistHeadingMaster OHM WITH(NOLOCK) ON RCT.OnboardingCommonChecklistHeadingNameMasterID=OHM.OnboardingCommonChecklistHeadingNameMasterID	
			 WHERE RCT.OnboardingCheckListID = @OnboardingCheckListID
                   AND RCT.CompanyID=@CompanyID
				   AND ((@IsAll=1 AND RCT.IsActive=1)OR (@IsAll=0 AND 1=1))
             ORDER BY SortOrder,
                      RCT.[Label]
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

