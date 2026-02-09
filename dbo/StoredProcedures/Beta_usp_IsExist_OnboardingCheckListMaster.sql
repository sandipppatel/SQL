

CREATE PROCEDURE [Beta_usp_IsExist_OnboardingCheckListMaster]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Insert or update OnboardingCheckListMaster for individual 
-- Parameters	: Exec [Beta_usp_IsExist_OnboardingCheckListMaster] 1,N'Assessment',N'Assessment',1
-- =============================================
 @OnboardingCheckListMasterID INT=0
,@OnboardingCheckListName VARCHAR(50)= NULL
,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		IF(@OnboardingCheckListName<>'' and @OnboardingCheckListName is not null)
			BEGIN
				SELECT @ID=OnboardingCheckListMasterID FROM OnboardingCheckListMaster WITH(NOLOCK) 
				WHERE OnboardingCheckListMasterID <> @OnboardingCheckListMasterID AND OnboardingCheckListName=@OnboardingCheckListName
			END
		SELECT @ID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

