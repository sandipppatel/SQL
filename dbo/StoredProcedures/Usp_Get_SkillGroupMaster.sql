CREATE PROCEDURE [Usp_Get_SkillGroupMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: SkillGroupMaster for individual SkillGroupID
	--Parameters	: Exec [Usp_Get_SkillGroupMaster] @SkillGroupID=1
	-- =============================================
	@SkillGroupID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillGroupID
			,SkillGroupName
		FROM SkillGroupMaster WITH (NOLOCK)
		WHERE SkillGroupID = @SkillGroupID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

