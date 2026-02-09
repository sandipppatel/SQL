CREATE PROCEDURE [Usp_Delete_SkillGroupMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Delete SkillGroupMaster for individual 
	--Parameters	: Exec [Usp_Delete_SkillGroupMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@SkillGroupID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM SkillGroupMaster WITH (NOLOCK)
				WHERE SkillGroupID = @SkillGroupID
				)
		BEGIN
			DELETE
			FROM SkillGroupMaster
			WHERE SkillGroupID = @SkillGroupID

			SET @ID = @SkillGroupID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

