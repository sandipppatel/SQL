  
  
  
CREATE PROCEDURE [Usp_SC_JobSeeker_Delete_Skill]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 19 SEPT 2022  
-- Description : Delete candidate Skill  
-- =============================================  
--Change History  
--Sr,No         Name               Date                 CAB ID/Reason                                                        Changes   
--1)       Sunil Jadhav         28 Aug 2023      New Table [SkillDetailPriorityLevel] for AI Module       Delete  SkillDetailID from SkillDetailPriorityLevel befor SkillDetail  
--=============================================  
@SkillDetailID INT  
AS  
BEGIN  
 SET NOCOUNT ON;      
    BEGIN TRY  
		DELETE FROM SkillDetailWaySkillUsed WHERE SkillDetailID=@SkillDetailID  
		DELETE FROM [SkillDetailPriorityLevel] WHERE SkillDetailID=@SkillDetailID  
		DELETE FROM SkillDetail WHERE SkillDetailID=@SkillDetailID  
		
		select 1;  
    END TRY  
    BEGIN CATCH  
   select 0;  
        EXEC uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

