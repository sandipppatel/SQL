CREATE PROCEDURE [usp_IU_MarriageStatusTypeMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 21-01-2016
-- Description	: Insert or update MarriageStatusTypeMaster for individual 
/*
	Parameters	: Exec [Usp_IU_MarriageStatusTypeMaster]
					@MarriageStatusTypeID=1
					,@MarriageStatusTypeText=N'Divorced'
*/
-- =============================================
@MarriageStatusTypeID INT = 0
,@MarriageStatusTypeText VARCHAR(20) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@MarriageStatusTypeText <> ''
				AND @MarriageStatusTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM MarriageStatusTypeMaster WITH (NOLOCK)
						WHERE MarriageStatusTypeID = @MarriageStatusTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].MarriageStatusTypeMaster (MarriageStatusTypeText)
				VALUES (@MarriageStatusTypeText)

				SET @ID = IDENT_CURRENT('MarriageStatusTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].MarriageStatusTypeMaster
				SET MarriageStatusTypeText = @MarriageStatusTypeText
				WHERE MarriageStatusTypeID = @MarriageStatusTypeID

				SET @ID = @MarriageStatusTypeID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

