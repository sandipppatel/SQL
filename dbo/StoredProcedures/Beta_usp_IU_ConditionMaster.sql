


CREATE PROCEDURE [Beta_usp_IU_ConditionMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 09-09-2019
	-- Description	: Insert or update ConditionMaster for individual 
	-- Parameters	: Exec [Beta_usp_IU_ConditionMaster] 1,N'Contingent'
	-- =============================================
@ConditionID INT=0
,@ConditionText VARCHAR(30)=null
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@ConditionText<>'' and @ConditionText is not null)
		BEGIN

			IF ( @ConditionID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM ConditionMaster  WITH (NOLOCK) 
						WHERE ConditionID = @ConditionID
						)
					)
			BEGIN
				INSERT INTO [dbo].ConditionMaster (ConditionText,CompanyID)
				VALUES (RTRIM(LTRIM(@ConditionText)),@CompanyID)

				SET @ID = IDENT_CURRENT('ConditionMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ConditionMaster
				SET ConditionText = RTRIM(LTRIM(@ConditionText))				
				WHERE ConditionID = @ConditionID

				SET @ID = @ConditionID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

