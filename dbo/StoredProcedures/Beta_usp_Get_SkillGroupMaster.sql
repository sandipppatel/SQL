

CREATE PROCEDURE [Beta_usp_Get_SkillGroupMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: SkillGroupMaster for individual SkillGroupID
	--Parameters	: Exec [Usp_Get_SkillGroupMaster] @SkillGroupID=1
	-- =============================================
	@CompanyID tinyint=1
	,@SkillGroupID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillGroupID
			,SkillGroupName
		FROM SkillGroupMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 SkillGroupID = @SkillGroupID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

