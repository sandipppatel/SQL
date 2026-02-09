CREATE PROCEDURE [Usp_IU_RefTypeMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 21-01-2016
-- Description	: Insert or update RefTypeMaster for individual 
/*
	Parameters	: Exec [Usp_IU_RefTypeMaster] 1,N'Personal'
*/
-- =============================================
	@RefTypeID INT = 0
	,@RefTypeText VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@RefTypeText <> ''
				AND @RefTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM RefTypeMaster WITH (NOLOCK)
						WHERE RefTypeID = @RefTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].RefTypeMaster (RefTypeText)
				VALUES (@RefTypeText)

				SET @ID = IDENT_CURRENT('RefTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].RefTypeMaster
				SET RefTypeText = @RefTypeText
				WHERE RefTypeID = @RefTypeID

				SET @ID = @RefTypeID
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

