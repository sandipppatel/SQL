

CREATE PROCEDURE [Beta_usp_IU_PhoneTypeMaster]
	-- =============================================
	-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	-- Description	: Insert or update PhoneTypeMaster for individual 
	/*Parameters	: Exec [Usp_IU_PhoneTypeMaster] 
*/
	-- =============================================
	@PhoneTypeID INT = 0
	,@PhoneTypeText VARCHAR(20) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@PhoneTypeText <> ''
				AND @PhoneTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM PhoneTypeMaster WITH (NOLOCK)
						WHERE PhoneTypeID = @PhoneTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].PhoneTypeMaster (PhoneTypeText,CompanyID )
				VALUES (@PhoneTypeText,@CompanyID )

				SET @ID = IDENT_CURRENT('PhoneTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].PhoneTypeMaster
					SET PhoneTypeText = @PhoneTypeText
						,CompanyID=@CompanyID
				WHERE PhoneTypeID = @PhoneTypeID

				SET @ID = @PhoneTypeID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

