

CREATE PROCEDURE [Beta_usp_Get_SkillLevelMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: SkillLevelMaster for individual SkillLevelID
	--Parameters	: Exec [Usp_Get_SkillLevelMaster] @SkillLevelID=1
	-- =============================================
	@CompanyID tinyint=1
	,@SkillLevelID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillLevelID
			,SkillLevelName
		FROM SkillLevelMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 SkillLevelID = @SkillLevelID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

