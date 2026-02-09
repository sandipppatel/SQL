

CREATE PROCEDURE [Beta_usp_Get_SkillTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: SkillTypeMaster for individual SkillTypeID
	--Parameters	: Exec [Usp_Get_SkillTypeMaster] @SkillTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@SkillTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillTypeID
			,SkillTypeText
		FROM SkillTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 SkillTypeID = @SkillTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

