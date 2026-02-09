CREATE PROCEDURE [Beta_usp_GetAllRequirementSkills]
	-- =============================================
-- Author :Kruti Tur
-- Create date	: 14/06/2022

-- Beta_usp_IU_InsertRequirementSkill 1,1
-- =============================================
-- Add the parameters for the stored procedure here		
	@RequirementID INT =0,
	@SkillID int = 0 	
AS
BEGIN
			select RequirementID,rk.SkillID as SkillID,SkillName from  ReqSkills  rk with(nolock) 
			inner join SkillMaster sm on sm.SkillID  = rk.SkillID
			where RequirementID = @RequirementID
END

GO

