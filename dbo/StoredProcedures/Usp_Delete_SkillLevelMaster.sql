CREATE PROCEDURE [Usp_Delete_SkillLevelMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete SkillLevelMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillLevelMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@SkillLevelID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillLevelMaster WITH (NOLOCK)
				WHERE SkillLevelID = @SkillLevelID
				)
		BEGIN
			DELETE
			FROM SkillLevelMaster
			WHERE SkillLevelID = @SkillLevelID

			SET @ID = @SkillLevelID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

