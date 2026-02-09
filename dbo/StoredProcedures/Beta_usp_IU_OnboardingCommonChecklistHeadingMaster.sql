

CREATE PROCEDURE [Beta_usp_IU_OnboardingCommonChecklistHeadingMaster]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 29 July 2022
-- Description	: Insert or update OnboardingCommonChecklistHeadingMaster for individual 
-- Parameters	: Exec [Beta_Usp_IU_OnboardingCommonChecklistHeadingMaster] 1,N'Assessment',N'Assessment',1
-- =============================================
 @OnboardingCommonChecklistHeadingNameMasterID	 INT=0
,@OnboardingCommonChecklistHeadingName VARCHAR(50)= NULL
,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@OnboardingCommonChecklistHeadingName<>'' and @OnboardingCommonChecklistHeadingName is not null)
		BEGIN
			IF (@OnboardingCommonChecklistHeadingNameMasterID =0 or NOT EXISTS (SELECT 1 FROM OnboardingCommonChecklistHeadingMaster  WHERE @OnboardingCommonChecklistHeadingNameMasterID = @OnboardingCommonChecklistHeadingNameMasterID))
			BEGIN
				INSERT INTO [dbo].OnboardingCommonChecklistHeadingMaster (
					OnboardingCommonChecklistHeadingName
					,CompanyID
					)
				VALUES (
					RTRIM(LTRIM(@OnboardingCommonChecklistHeadingName))
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('OnboardingCommonChecklistHeadingMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].OnboardingCommonChecklistHeadingMaster
				SET OnboardingCommonChecklistHeadingName = RTRIM(LTRIM(@OnboardingCommonChecklistHeadingName))
					,CompanyID=@CompanyID
				WHERE OnboardingCommonChecklistHeadingNameMasterID = @OnboardingCommonChecklistHeadingNameMasterID

				SET @ID = @OnboardingCommonChecklistHeadingNameMasterID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

