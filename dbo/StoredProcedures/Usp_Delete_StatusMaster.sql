CREATE PROCEDURE [Usp_Delete_StatusMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete StatusMaster for individual 
	--Parameters	: Exec [Usp_Delete_StatusMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@StatusID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM StatusMaster WITH (NOLOCK)
				WHERE StatusID = @StatusID
				)
		BEGIN
			DELETE
			FROM StatusMaster
			WHERE StatusID = @StatusID

			SET @ID = @StatusID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

