CREATE PROCEDURE [usp_Resume_SkillDetail] 
/*
Author		:	Nikita
Created ON.	:	07/10/2015
Description :	Resume skill for individual candidate
Parameter	:	exec [usp_Resume_SkillDetail] @ResumeID= 844162
				exec [usp_Resume_SkillDetail] @SkillDetailID= 2122760
   
*/
 @ResumeID INT = 0
 ,@SkillDetailID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		IF(@ResumeID<>0)
			BEGIN			
				Select  sd.SkillDetailID
						,sd.SkillsID
						,sd.SkillID
						,sd.SkillLevelID
						,sd.LastUsed
						,sd.YearsUsed
						,slm.SkillLevelName
						,sm.SkillName 
				from ResumeSkills rs with (nolock) 
				INNER JOIN SkillDetail sd with (nolock) ON sd.SkillsID=rs.SkillsID
				LEFT JOIN 	SkillLevelMaster slm with (nolock) ON slm.SkillLevelID=sd.SkillLevelID	
				LEFT JOIN 	SkillMaster sm with (nolock) ON sm.SkillID=sd.SkillID	
				 where rs.ResumeID=@ResumeID			
			END
		IF(@SkillDetailID<>0)
			BEGIN
				Select  sd.SkillDetailID
						,sd.SkillsID
						,sd.SkillID
						,sd.SkillLevelID
						,sd.LastUsed
						,sd.YearsUsed
						,SLM.SkillLevelName
						,sm.SkillName 
						,rs.ResumeID
				from  SkillDetail sd with (nolock)  
				LEFT JOIN 	ResumeSkills rs with (nolock) ON rs.SkillsID=sd.SkillsID	
				LEFT JOIN 	SkillLevelMaster slm with (nolock) ON slm.SkillLevelID=sd.SkillLevelID	
				LEFT JOIN 	SkillMaster sm with (nolock) ON sm.SkillID=sd.SkillID	
				 where sd.SkillDetailID=@SkillDetailID
			END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

