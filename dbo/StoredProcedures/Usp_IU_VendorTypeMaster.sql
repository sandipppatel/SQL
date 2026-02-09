CREATE PROCEDURE [Usp_IU_VendorTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Insert or update VendorTypeMaster for individual 
	/*Parameters	: Exec [Usp_IU_VendorTypeMaster] 1,N'Primary'
*/
	-- =============================================
	@VendorTypeID INT = 0
	,@VendorTypeText VARCHAR(25) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@VendorTypeText<>''
			AND @VendorTypeText is not null)
			BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM VendorTypeMaster WITH (NOLOCK)
						WHERE VendorTypeID = @VendorTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].VendorTypeMaster (VendorTypeText)
				VALUES (@VendorTypeText)

				SET @ID = IDENT_CURRENT('VendorTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].VendorTypeMaster
				SET VendorTypeText = @VendorTypeText
				WHERE VendorTypeID = @VendorTypeID

				SET @ID = @VendorTypeID
			END

			SELECT @ID
			END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

