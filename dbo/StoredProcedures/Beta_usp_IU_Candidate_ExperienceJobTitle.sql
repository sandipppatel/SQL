CREATE PROCEDURE [Beta_usp_IU_Candidate_ExperienceJobTitle]
-- =============================================    
 -- Author: HARESH KYADA    
 -- Create date : 21/10/2017    
 -- Description : Insert/update ExperienceJobTitle    
 -- Parameters : Exec [usp_IU_Candidate_ExperienceJobTitle] 1,1,360596    
-- =============================================    
-- Add the parameters for the stored procedure here      
@JobTitleText  VARCHAR(200)=NULL    
,@ExperienceJobTitleID int=0    
,@ExperienceDetailID int=0    
,@CompanyID TINYINT=NULL    
AS    
BEGIN    
 BEGIN TRY    
     
 SET NOCOUNT ON;    
 DECLARE @ID INT=0, 
 @JobTitleID int=0    
     
   IF @JobTitleText IS NOT NULL AND LTRIM(RTRIM(@JobTitleText)) <> ''  BEGIN  
   IF NOT EXISTS(SELECT 1 FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText=@JobTitleText )   
    BEGIN    
  Insert into JobTitleMaster (JobTitleText,companyId) values (@JobTitleText,@CompanyID)  
   SET @JobTitleID = IDENT_CURRENT('JobTitleMaster')   
    End  
   ELSE  
    BEGIN  
   SELECT @JobTitleID=JobTitleID FROM JobTitleMaster WITH(NOLOCK) WHERE JobTitleText=@JobTitleText       
    END  
 END  
 Else  
  BEGIN  
   SET @JobTitleID = 0  
  END  
    
    
 IF(@ExperienceDetailID!=0)    
  BEGIN    
   IF(@JobTitleID!=0)      
    BEGIN    
     IF NOT EXISTS(select 1 from ExperienceJobTitle where ExperienceDetailID=@ExperienceDetailID)    
      BEGIN    
       INSERT INTO [dbo].[ExperienceJobTitle]    
        (JobTitleID    
        ,ExperienceDetailID    
        ,CompanyID         
        )      
       VALUES     
        (@JobTitleID    
        ,@ExperienceDetailID    
        ,@CompanyID    
        )     
       SET @ID = IDENT_CURRENT('ExperienceJobTitle')    
      END    
     ELSE    
      BEGIN          
        UPDATE  [dbo].[ExperienceJobTitle]     
        SET JobTitleID=@JobTitleID    
         ,ExperienceDetailID=@ExperienceDetailID       
         ,CompanyID=@CompanyID            
        WHERE ExperienceDetailID=@ExperienceDetailID       
       SET  @ID=@ExperienceDetailID   
      END    
     END    
   ELSE    
    BEGIN    
     DELETE [dbo].[ExperienceJobTitle]     
        WHERE ExperienceDetailID=@ExperienceDetailID     
    END    
  END     
 SELECT  @ID     
         
 END TRY           
 BEGIN CATCH    
   EXEC dbo.uspErrorHandling     
 END CATCH;    
END

GO

