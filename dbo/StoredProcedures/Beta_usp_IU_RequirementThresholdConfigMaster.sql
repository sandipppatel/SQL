

CREATE PROCEDURE [dbo].[Beta_usp_IU_RequirementThresholdConfigMaster]
	-- =============================================
	-- Author		: Drashti Patel
	-- Create date	: 09/12/2017
	-- Description	: Insert or update RequirementThresholdConfigMaster  
	/* Parameters	: Exec [Usp_IU_RequirementThresholdConfigMaster] @CityID=1,@CityName=N'Abbeville',@StateID=3*/
	-- =============================================
	 @RequirementThresholdConfigMasterID INT=0
	,@CountryID INT = 0
	,@ThresholdValue numeric(18, 2) = NULL
	,@EffectiveDate datetime = NULL
	,@CompanyID INT = NULL
	,@IsActive INT = 0
	,@ModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@CountryID > 0 
			AND @ThresholdValue IS NOT NULL 
			AND @ThresholdValue<>0)
			BEGIN		
				IF (@RequirementThresholdConfigMasterID=0 AND NOT EXISTS (SELECT 1 FROM RequirementThresholdConfigMaster WITH(NOLOCK) WHERE CountryID = @CountryID And CompanyID=@CompanyID AND IsActive =1 ))
					BEGIN
						INSERT INTO [dbo].[RequirementThresholdConfigMaster]
						      ([CountryID]
						      ,[ThresholdValue]
							  ,[EffectiveDate]
						      ,[IsActive]
						      ,[CompanyID])
						VALUES
							 (@CountryID
							 ,@ThresholdValue
							 ,@EffectiveDate
							 ,@IsActive
							 ,@CompanyID)

						SET @ID = IDENT_CURRENT('RequirementThresholdConfigMaster')
					END
				ELSE
					BEGIN
						UPDATE [dbo].[RequirementThresholdConfigMaster]
						  SET [CountryID] = @CountryID
						     ,[ThresholdValue] = @ThresholdValue
							 ,[EffectiveDate] = @EffectiveDate
						     ,[IsActive] = @IsActive
						     ,[CompanyID] = @CompanyID
						WHERE RequirementThresholdConfigMasterID = @RequirementThresholdConfigMasterID
					SET @ID = @RequirementThresholdConfigMasterID
				END		
				
				IF(@ID>0)
				BEGIN
					INSERT INTO [dbo].[RequirementThresholdConfigLog]
					      ([RequirementThresholdConfigMasterID]
						  ,[ThresholdValue]
						  ,[EffectiveDate]
					      ,[ModifiedBy]
					      ,[ModifiedDate])
					VALUES
					      (@ID
						  ,@ThresholdValue
						  ,@EffectiveDate
					      ,@ModifiedBy
					      ,GETDATE())
				END
			END
	SELECT @ID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

