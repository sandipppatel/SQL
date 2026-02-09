

CREATE PROCEDURE [Beta_usp_Delete_PhoneTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete PhoneTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_PhoneTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@PhoneTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PhoneTypeMaster WITH (NOLOCK)
				WHERE PhoneTypeID = @PhoneTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM PhoneTypeMaster
			WHERE PhoneTypeID = @PhoneTypeID AND CompanyID=@CompanyID

			SET @ID = @PhoneTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

