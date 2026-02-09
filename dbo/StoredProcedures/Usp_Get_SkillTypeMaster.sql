CREATE PROCEDURE [Usp_Get_SkillTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: SkillTypeMaster for individual SkillTypeID
	--Parameters	: Exec [Usp_Get_SkillTypeMaster] @SkillTypeID=1
	-- =============================================
	@SkillTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillTypeID
			,SkillTypeText
		FROM SkillTypeMaster WITH (NOLOCK)
		WHERE SkillTypeID = @SkillTypeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

