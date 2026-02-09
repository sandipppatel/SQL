CREATE PROCEDURE [Usp_Get_SkillMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: SkillMaster for individual SkillID
	--Parameters	: Exec [Usp_Get_SkillMaster] @SkillID=1
	-- =============================================
	@SkillID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillID
			,SkillName
		FROM SkillMaster WITH (NOLOCK)
		WHERE SkillID = @SkillID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

