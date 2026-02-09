CREATE PROCEDURE [Beta_usp_IU_OnboardingCheckListFieldOptions]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Insert or update OnboardingCheckListFieldOptions for individual 
-- Parameters	: Exec [Usp_IU_OnboardingCheckListFieldOptions] 1,N'Assessment',N'Assessment',1
-- =============================================
 @OnboardingCheckListAddFieldOptionID INT=0
,@FieldOptionText VARCHAR(50)= NULL
,@IsActive BIT= 0
,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@FieldOptionText<>'' and @FieldOptionText is not null)
		BEGIN
			IF (@OnboardingCheckListAddFieldOptionID =0 or NOT EXISTS (SELECT 1 FROM OnboardingCheckListFieldOptions WITH(NOLOCK) WHERE OnboardingCheckListAddFieldOptionID = @OnboardingCheckListAddFieldOptionID))
			BEGIN
				INSERT INTO [dbo].OnboardingCheckListFieldOptions (
					FieldOptionText
					,IsActive					
					,CompanyID
					)
				VALUES (
					RTRIM(LTRIM(@FieldOptionText))					
					,@IsActive
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('OnboardingCheckListFieldOptions')
			END
			ELSE
			BEGIN
				UPDATE [dbo].OnboardingCheckListFieldOptions
				SET FieldOptionText = RTRIM(LTRIM(@FieldOptionText))
					,IsActive = @IsActive					
				WHERE OnboardingCheckListAddFieldOptionID = @OnboardingCheckListAddFieldOptionID AND CompanyID=@CompanyID

				SET @ID = @OnboardingCheckListAddFieldOptionID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

