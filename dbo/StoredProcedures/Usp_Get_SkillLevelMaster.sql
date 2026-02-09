CREATE PROCEDURE [Usp_Get_SkillLevelMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: SkillLevelMaster for individual SkillLevelID
	--Parameters	: Exec [Usp_Get_SkillLevelMaster] @SkillLevelID=1
	-- =============================================
	@SkillLevelID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillLevelID
			,SkillLevelName
		FROM SkillLevelMaster WITH (NOLOCK)
		WHERE SkillLevelID = @SkillLevelID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

