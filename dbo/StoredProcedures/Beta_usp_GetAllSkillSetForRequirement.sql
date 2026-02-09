
-- =============================================
-- Author		:	Shailesh
--Created ON.	:	25-08-2016
--Description :	Get All Verizon Client
--				
--Parameter	:	exec [GetAllVerizonClient]
--				
-- =============================================
CREATE PROCEDURE [Beta_usp_GetAllSkillSetForRequirement]

	--@RequirementID INT = 0
	@SkillSetString varchar(1000) = NULL
AS 
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		If @SkillSetString is not null or @SkillSetString <> ''
			BEGIN
				SELECT RM.RequirementID,SS.SkillSetName, SST.RelatedSkill 
				FROM  RequirementMaster RM  WITH (NOLOCK)
				INNER JOIN RequirementSkillSet RSS WITH (NOLOCK) ON RM.RequirementID = RSS.RequirementID 
				INNER JOIN SkillSet SS WITH (NOLOCK) ON RSS.SkillSetID = SS.SkillSetID 
				INNER JOIN SkillSetTxn SST WITH (NOLOCK) ON SS.SkillSetID = SST.SkillSetID Where 
				CONTAINS(SS.SkillSetName, @SkillSetString);
			END	
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

