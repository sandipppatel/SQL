CREATE PROCEDURE [Usp_Delete_PriorityMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete PriorityMaster for individual 
	--Parameters	: Exec [Usp_Delete_PriorityMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@PriorityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PriorityMaster WITH (NOLOCK)
				WHERE PriorityID = @PriorityID
				)
		BEGIN
			DELETE
			FROM PriorityMaster
			WHERE PriorityID = @PriorityID

			SET @ID = @PriorityID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

