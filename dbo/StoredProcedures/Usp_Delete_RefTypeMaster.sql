CREATE PROCEDURE [Usp_Delete_RefTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete RefTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_RefTypeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@RefTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM RefTypeMaster WITH (NOLOCK)
				WHERE RefTypeID = @RefTypeID
				)
		BEGIN
			DELETE
			FROM RefTypeMaster
			WHERE RefTypeID = @RefTypeID

			SET @ID = @RefTypeID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

