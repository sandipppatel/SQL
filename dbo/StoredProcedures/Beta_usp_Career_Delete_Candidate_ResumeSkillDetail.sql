CREATE PROCEDURE [Beta_usp_Career_Delete_Candidate_ResumeSkillDetail]  
  
-- =============================================  
 -- Author :Shailesh Desai																																																																																																																																																																																																																																													
 -- Create date : 28/6/2019  
 -- Description : delete SkillDetail   
-- =============================================  
--Change History  
--Sr,No         Name               Date																																																																																																																																																																																																																																																																																               CAB ID/Reason                                                        Changes   
--1)       Sunil Jadhav         24 Aug 2023      New Table [SkillDetailPriorityLevel] for AI Module       Delete  SkillDetailID from SkillDetailPriorityLevel befor SkillDetail  
--2)	   Sandip PAtel		   18-Sep-2024			Add delete statement for [SkillDetailWaySkillUsed]
--=============================================  
@SkillDetailID INT=0    
AS  
BEGIN  
 BEGIN TRY  
  
  DELETE  FROM [dbo].[SkillDetailWaySkillUsed] WHERE SkillDetailID=@SkillDetailID  
  DELETE  FROM [dbo].[SkillDetailPriorityLevel] WHERE SkillDetailID=@SkillDetailID  
  DELETE  FROM [dbo].SkillDetail WHERE SkillDetailID=@SkillDetailID  
    
 END TRY         
  BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

