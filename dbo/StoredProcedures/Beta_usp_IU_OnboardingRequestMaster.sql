


CREATE PROCEDURE [Beta_usp_IU_OnboardingRequestMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16/06/2021
-- Description	: Insert or update OnboardingRequestMaster
-- =============================================

@OnboardingRequestMasterID int=0,
@Name varchar(100)=NULL,
@Value varchar(100)=NULL,
@Text varchar(100) =NULL,
@SPName varchar(100)=NULL,
@IsActive bit=0
,@CreatedOrModifiedBy int = 0
,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
			IF (@OnboardingRequestMasterID = 0 OR NOT EXISTS (SELECT 1 FROM OnboardingRequestMaster WITH(NOLOCK) WHERE OnboardingRequestMasterID = @OnboardingRequestMasterID))
				BEGIN
					INSERT INTO [dbo].OnboardingRequestMaster (					
							Name
							,Value
							,Text
							,SPName
							,CreatedBy
							,CreatedOn
							,IsActive
							,CompanyID								
						)
					VALUES (
							@Name
							,@Value
							,@Text
							,@SPName
							,@CreatedOrModifiedBy
							,GETDATE()
							,@IsActive
							,@CompanyID
						)
					SET @ID = IDENT_CURRENT('OnboardingRequestMaster')
				END
			ELSE
			BEGIN
				UPDATE [dbo].OnboardingRequestMaster
				SET  Name=@Name
							,Value=@Value
							,Text=@Text
							,SPName=@SPName
							,ModifiedBy=@CreatedOrModifiedBy
							,ModifiedOn=GETDATE()
							,IsActive=@IsActive				
				WHERE OnboardingRequestMasterID= @OnboardingRequestMasterID
				AND CompanyID=@CompanyID
				SET @ID = @OnboardingRequestMasterID
			END
		
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

