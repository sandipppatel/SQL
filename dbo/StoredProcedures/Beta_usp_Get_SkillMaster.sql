

CREATE PROCEDURE [Beta_usp_Get_SkillMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: SkillMaster for individual SkillID
	--Parameters	: Exec [Usp_Get_SkillMaster] @SkillID=1
	-- =============================================
	@CompanyID tinyint=1
	,@SkillID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillID
			,SkillName
		FROM SkillMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 SkillID = @SkillID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

