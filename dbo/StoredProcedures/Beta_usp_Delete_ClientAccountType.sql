

CREATE PROCEDURE [Beta_usp_Delete_ClientAccountType]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Delete ClientAccountType for individual 
	--Parameters	: Exec [Usp_Delete_ClientAccountType] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ClientAccountTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ClientAccountType WITH (NOLOCK)
				WHERE ClientAccountTypeID = @ClientAccountTypeID
				)
		BEGIN
			DELETE
			FROM ClientAccountType
			WHERE ClientAccountTypeID = @ClientAccountTypeID

			SET @ID = @ClientAccountTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

