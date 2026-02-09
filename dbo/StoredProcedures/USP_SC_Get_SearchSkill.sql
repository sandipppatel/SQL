
CREATE PROCEDURE [USP_SC_Get_SearchSkill]
-- =============================================
-- Author: Sunil Patel
-- Create date	: 18th May 2022
-- Description	: Search skill
--Parameters	: Exec [USP_SC_Get_SearchSkill] 'acc' 
-- =============================================
@SearchSkill VARCHAR(10)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillName as id
			,SkillName as text
		FROM SkillMaster WITH (NOLOCK)
		WHERE SkillName like '%'+@SearchSkill+'%'
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

