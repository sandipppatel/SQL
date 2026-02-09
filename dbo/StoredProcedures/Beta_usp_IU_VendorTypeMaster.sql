

CREATE PROCEDURE [Beta_usp_IU_VendorTypeMaster]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017

	-- Description	: Insert or update VendorTypeMaster for individual 
	/*Parameters	: Exec [Usp_IU_VendorTypeMaster] 1,N'Primary'
*/
	-- =============================================
	@VendorTypeID INT = 0
	,@VendorTypeText VARCHAR(25) = NULL
	,@CompanyID TINYINT=NULL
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
					INSERT INTO [dbo].VendorTypeMaster (VendorTypeText,CompanyID)
					VALUES (@VendorTypeText,@CompanyID)

					SET @ID = IDENT_CURRENT('VendorTypeMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].VendorTypeMaster
						SET VendorTypeText = @VendorTypeText
							,CompanyID=@CompanyID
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

