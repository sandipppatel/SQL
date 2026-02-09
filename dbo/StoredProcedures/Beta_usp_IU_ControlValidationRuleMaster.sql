CREATE PROCEDURE [Beta_usp_IU_ControlValidationRuleMaster]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Insert or update ControlValidationRuleMaster for individual 
-- =============================================
 @ControlValidationRuleMasterID INT=0
,@Name VARCHAR(20)= NULL
,@Rule nvarchar(max) =NULL
,@ErrorMessage nvarchar(100)= NULL
,@CompanyID tinyint=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@Name<>'' and @Name is not null)
		BEGIN
			IF (@ControlValidationRuleMasterID =0 or NOT EXISTS (SELECT 1 FROM ControlValidationRuleMaster WITH(NOLOCK) WHERE ControlValidationRuleMasterID = @ControlValidationRuleMasterID))
			BEGIN
				INSERT INTO [dbo].ControlValidationRuleMaster (
					Name
					,[Rule]
					,ErrorMessage					
					,CompanyID
					)
				VALUES (
					RTRIM(LTRIM(@Name))					
					,@Rule
					,@ErrorMessage
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('ControlValidationRuleMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ControlValidationRuleMaster
				SET Name = RTRIM(LTRIM(@Name))
					,[rule]=@rule
					,ErrorMessage=@ErrorMessage
					WHERE ControlValidationRuleMasterID = @ControlValidationRuleMasterID AND CompanyID=@CompanyID
				SET @ID = @ControlValidationRuleMasterID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

