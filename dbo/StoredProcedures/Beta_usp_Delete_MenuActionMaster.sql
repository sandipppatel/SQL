CREATE PROCEDURE [Beta_usp_Delete_MenuActionMaster]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 20-10-20220
	-- =============================================
	@MenuActionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM MenuActionMaster WITH (NOLOCK)
				WHERE MenuActionID = @MenuActionID
				)
		BEGIN
			DELETE
			FROM MenuActionMaster
			WHERE MenuActionID = @MenuActionID

			SET @ID = @MenuActionID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

