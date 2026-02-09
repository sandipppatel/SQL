

CREATE PROCEDURE [Beta_usp_IU_OnboardingCheckListMaster]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Insert or update OnboardingCheckListMaster for individual 
-- Parameters	: Exec [Usp_IU_OnboardingCheckListMaster] 1,N'Assessment',N'Assessment',1
-- =============================================
 @OnboardingCheckListMasterID INT=0
,@OnboardingCheckListName VARCHAR(50)= NULL
,@IsActive BIT= 0
,@CreatedByOrModifiedBy INT=0
,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@OnboardingCheckListName<>'' and @OnboardingCheckListName is not null)
			BEGIN
				IF (@OnboardingCheckListMasterID =0 or NOT EXISTS (SELECT 1 FROM OnboardingCheckListMaster WITH(NOLOCK) WHERE OnboardingCheckListMasterID = @OnboardingCheckListMasterID))
					BEGIN
						INSERT INTO [dbo].OnboardingCheckListMaster (
							OnboardingCheckListName
							,IsActive
							,CreatedDate
							,CreatedBy
							,CompanyID
							)
						VALUES (
							RTRIM(LTRIM(@OnboardingCheckListName))					
							,@IsActive
							,GETDATE()
							,@CreatedByOrModifiedBy
							,@CompanyID
							)

						SET @ID = IDENT_CURRENT('OnboardingCheckListMaster')
					END
			ELSE
				BEGIN
					UPDATE [dbo].OnboardingCheckListMaster
					SET OnboardingCheckListName = RTRIM(LTRIM(@OnboardingCheckListName))
						,IsActive = @IsActive
						,ModifiedDate =GETDATE()
						,ModifiedBy=@CreatedByOrModifiedBy
					
					WHERE OnboardingCheckListMasterID = @OnboardingCheckListMasterID AND CompanyID=@CompanyID

					SET @ID = @OnboardingCheckListMasterID
				END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

