CREATE PROCEDURE [usp_IU_SkillCatCount] 
-- =============================================
-- Author:		Deepali & Sandip 
-- Create date: 11 Oct 2021
-- Description:	Skill Category insert
-- Perematers : EXEC [dbo].[usp_IU_SkillCatCount] 
-- =============================================
	-- Add the parameters for the stored procedure here
	@RequirementID INT = 0,
	@SkillID INT = 0,
	@SkillList VARCHAR(110) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @SS NVARCHAR(1000) = N'INSERT INTO [dbo].[SkillCatMaster]
			   ([RequirementID]
			   ,[SkillID] 
			   ,[Category1]
			   ,[Category2]
			   ,[Category3]
			   ,[Category4]
			   ,[Category5]
			   ,[Category6]
			   ,[Category7]
			   ,[Category8]
			   ,[Category9]
			   ,[Category10]
			   ,[Category11]
			   ,[Category12]
			   ,[Category13]
			   ,[Category14]
			   ,[Category15]
			   ,[Category16])
		 VALUES
			   ('+ LTRIM(STR(@RequirementID)) + ',' + LTRIM(STR(@SkillID)) + ',' +
			   @SkillList + ')'

		--Print @SS
		EXECUTE SP_EXECUTESQL @SS
	
		SET NOCOUNT OFF;
	END TRY
    BEGIN CATCH
        EXEC dbo.Usperrorhandling;
    END CATCH;
END

GO

