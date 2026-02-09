
CREATE PROCEDURE  [Usp_SC_JobSeeker_Get_AllSkill]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 19 SEPT 2022  
-- Description : Get  candidate Skill  
-- EXEC Usp_SC_JobSeeker_Get_AllSkill 1310771  
-- =============================================  
/*  
Change History ----------------------------------------------------------------------------  
SrNo.   Changed by    Changed Date    Desc.  
  1.            Sunil Jadhav            18-oct-2023                 Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team   
  2.             Toseef        29 Jan 2024                    Add SkillLevelName output param  
*/  
  
@CandidateID INT=0  
AS  
BEGIN  
 SET NOCOUNT ON;      
    BEGIN TRY    
      
  
  SELECT  SD.SkillDetailID  
   ,SD.SkillID  
   ,SD.SkillLevelID  
   ,SD.LastUsed  
   ,SD.YearsUsed  
   ,SD.SkillsID  
   ,SM.SkillName  
   ,SD.CompanyID  
   ,CR.CandidateID  
   ,SLM.SkillLevelName  
  FROM SkillDetail SD WITH(NOLOCK)  
  LEFT jOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SDPL.SkillDetailID=SD.SkillDetailID  
  INNER JOIN ResumeSkills RS WITH(NOLOCK)  
   ON SD.SkillsID=RS.SkillsID  
  INNER JOIN SkillMaster SM WITH(NOLOCK)  
   ON SM.SkillID = SD.SkillID  
  INNER JOIN SkillLevelMaster SLM WITH (NOLOCK)   
            ON SLM.SkillLevelID = SD.SkillLevelID             
  INNER JOIN CandidateResume CR WITH(NOLOCK)  
   ON CR.ResumeID=RS.ResumeID  
  WHERE CR.CandidateID=@CandidateID  
     ORDER BY SDPL.PriorityLevel DESC  
  
  --SELECT SD.SkillDetailID  
  -- ,SD.SkillID  
  -- ,SD.SkillLevelID  
  -- ,SD.LastUsed  
  -- ,SD.YearsUsed  
  -- ,SD.SkillsID  
  -- ,SD.CompanyID  
  --FROM SkillDetail SD WITH(NOLOCK)  
  --INNER JOIN ResumeSkills RS WITH(NOLOCK)  
  -- ON SD.SkillsID=RS.SkillsID  
  --INNER JOIN CandidateResume CR WITH(NOLOCK)  
  -- ON CR.ResumeID=CR.ResumeID  
  --WHERE CR.CandidateID=@CandidateID  
     
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

