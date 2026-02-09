CREATE PROCEDURE [usp_IU_PayRateTypeMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 21-01-2016
-- Description	: Insert or update PayRateTypeMaster for individual 
/*
	Parameters	: Exec [Usp_IU_PayRateTypeMaster] 
					@PayRateTypeID=1
					,@PayRateTypeText=N'Hourly'
*/
-- =============================================
	@PayRateTypeID INT = 0
	,@PayRateTypeText VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@PayRateTypeText <> ''
				AND @PayRateTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM PayRateTypeMaster WITH (NOLOCK)
						WHERE PayRateTypeID = @PayRateTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].PayRateTypeMaster (PayRateTypeText)
				VALUES (@PayRateTypeText)

				SET @ID = IDENT_CURRENT('PayRateTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].PayRateTypeMaster
				SET PayRateTypeText = @PayRateTypeText
				WHERE PayRateTypeID = @PayRateTypeID

				SET @ID = @PayRateTypeID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

