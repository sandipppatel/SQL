CREATE PROCEDURE [Usp_Delete_SkillMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete SkillMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@SkillID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillMaster WITH (NOLOCK)
				WHERE SkillID = @SkillID
				)
		BEGIN
			DELETE
			FROM SkillMaster
			WHERE SkillID = @SkillID

			SET @ID = @SkillID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

