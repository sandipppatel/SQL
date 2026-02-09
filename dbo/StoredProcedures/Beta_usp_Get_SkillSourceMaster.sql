CREATE PROCEDURE [Beta_usp_Get_SkillSourceMaster]
	-- =============================================
	-- Author		: Kruti TUR
	-- Create date	: 06-09-2017
	-- Description	: SkillMaster for individual SkillSourceID
	--Parameters	: Exec [Beta_usp_Get_SkillSourceMaster] @SkillSourceID=1
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================

	@SkillSourceID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SkillSourceID
			,ProcessedSkill
		FROM [SkillSource] WITH (NOLOCK)
		WHERE SkillSourceID = @SkillSourceID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

