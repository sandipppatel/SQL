
CREATE PROCEDURE [Beta_Usp_Career_Get_Resume_SkillDetail] 
/*
Author		:	Apeksha Patel
Created ON.	:	22-March-2019
Description :	Resume skill for individual candidate
Parameter	:	exec [Beta_Usp_Career_Get_Resume_SkillDetail] @ResumeID= 844162
				exec [Beta_Usp_Career_Get_Resume_SkillDetail] @SkillDetailID= 2122760
   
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
						,SKW.WaySkillUsed
				FROM ResumeSkills rs WITH (NOLOCK) 
				INNER JOIN SkillDetail sd WITH (NOLOCK) ON sd.SkillsID=rs.SkillsID
				LEFT JOIN 	SkillLevelMaster slm WITH (NOLOCK) ON slm.SkillLevelID=sd.SkillLevelID	
				LEFT JOIN 	SkillMaster sm WITH (NOLOCK) ON sm.SkillID=sd.SkillID	
				LEFT JOIN SkillDetailWaySkillUsed SKW WITH (NOLOCK) ON SKW.SkillDetailID = SD.SkillDetailID --added by kruti

				 WHERE rs.ResumeID=@ResumeID			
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
						,SKW.WaySkillUsed
				FROM  SkillDetail sd WITH (NOLOCK)  
				LEFT JOIN 	ResumeSkills rs WITH (NOLOCK) ON rs.SkillsID=sd.SkillsID	
				LEFT JOIN 	SkillLevelMaster slm WITH (NOLOCK) ON slm.SkillLevelID=sd.SkillLevelID	
				LEFT JOIN 	SkillMaster sm WITH (NOLOCK) ON sm.SkillID=sd.SkillID	
				LEFT JOIN SkillDetailWaySkillUsed SKW WITH (NOLOCK) ON SKW.SkillDetailID = SD.SkillDetailID --added by kruti
				 WHERE sd.SkillDetailID=@SkillDetailID
			END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

