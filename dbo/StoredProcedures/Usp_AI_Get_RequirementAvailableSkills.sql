CREATE PROCEDURE [Usp_AI_Get_RequirementAvailableSkills]
/*==============================================================
Author		:	Sunil Jadhav
Created date:	13-07-2023
Description	:	Requirement Added Skills value and text				
Parameters	:	EXEC [dbo].[Usp_AI_Get_RequirementAvailableSkills]
				@RequirementID=111481 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================
*/
--DECLARE
@RequirementID INT  = 0 --100350
AS
BEGIN
	BEGIN TRY
			-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;


		SELECT SkillSourceID as SkillIds, ProcessedSkill as SkillName 
			FROM [SkillSource] WITH (NOLOCK) 
			WHERE SKILLSOURCEID IN (SELECT SKILLSOURCEID FROM SkillParsedTxn WITH (NOLOCK) WHERE REQUIREMENTID = @RequirementID)
				Order by [Count] desc 
		


		--Select SS.SkillSourceID as SkillIds, SS.ProcessedSkill as SkillName  
		--from [dbo].[SkillAddedTxn] SA WITH(NOLOCK) 
		--	INNER JOIN [SkillSource] SS WITH(NOLOCK) ON SS.SkillSourceID = SA.SkillSourceID
		--	WHERE SA.RequirementID = @RequirementID


		SET NOCOUNT OFF;
	  
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

