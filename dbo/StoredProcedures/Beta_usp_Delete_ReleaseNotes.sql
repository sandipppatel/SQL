CREATE PROCEDURE [Beta_usp_Delete_ReleaseNotes]
	-- =============================================
	@ReleaseID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ReleaseNotes WITH (NOLOCK)
				WHERE ReleaseID = @ReleaseID
				)
		BEGIN
			DELETE
			FROM ReleaseNotes
			WHERE  ReleaseID = @ReleaseID

			SET @ID = @ReleaseID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

