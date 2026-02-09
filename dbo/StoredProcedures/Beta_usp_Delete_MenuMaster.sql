

CREATE PROCEDURE [Beta_usp_Delete_MenuMaster]
	@MenuID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM MenuMaster
				WHERE MenuID = @MenuID
				)
		BEGIN
			DELETE
			FROM MenuMaster
			WHERE MenuID = @MenuID

			SET @ID = @MenuID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

