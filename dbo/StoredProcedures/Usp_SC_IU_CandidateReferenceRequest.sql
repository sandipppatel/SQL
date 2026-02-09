
  
CREATE PROCEDURE [Usp_SC_IU_CandidateReferenceRequest]    
-- =============================================    
-- Author  : Aravindhan     
-- Create date : 22-Jun-2022    
-- Replica  : Usp_SC_IU_CandidateReferenceRequest    
-- Description : Insert or update Candidate Reference Request    
-- =============================================    
-- Author  : Aravindhan     
-- Create date : 26-Aug-2022    
-- Sp_Name  : Usp_SC_IU_CandidateReferenceRequest     
-- Changes      : Ref request condition added on update    
-- =============================================     
 @CandidateReferenceRequestID int = 0    
,@CandidateID int = 0    
,@RequirementID int = 0    
,@RequestedBy int = 0    
,@RequestedDate datetime = NULL    
,@ApprovedBy int = 0    
,@ApprovedDate datetime = null    
,@CompanyID int = 0    
,@RequestStatus  int = 0    
,@Comment varchar(500) =  NULL    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  DECLARE @ID INT;     
  BEGIN    
   --select user ID based on SA user    
  DECLARE @SPUserID INT=@RequestedBy       
  --SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserID=@RequestedBy)    
    
   IF(@RequestStatus > 1)        
    BEGIN    
    UPDATE [dbo].[CandidateReferenceRequest]    
       SET                                
        [ApprovedBy] = @SPUserID,    
        [ApprovedDate] = Getdate(),            
        [RequestStatus] = @RequestStatus             
       WHERE      
           CandidateID = @CandidateID AND @RequestStatus = 2 AND CandidateReferenceRequestID = @CandidateReferenceRequestID    
         SET @ID = @CandidateReferenceRequestID;    
         
       UPDATE [dbo].[CandidateReferenceRequest]    
        SET                                               
         [RequestStatus] = @RequestStatus,    
         [Comment] = @Comment    
     WHERE      
           CandidateID = @CandidateID   AND @RequestStatus = 3 AND CandidateReferenceRequestID = @CandidateReferenceRequestID    
        SET @ID = @CandidateReferenceRequestID;    
   END     
          
   ELSE    
       
   BEGIN      
     INSERT INTO [dbo].[CandidateReferenceRequest]    
         ([CandidateID]    
         ,[RequirementID]    
         ,[RequestedBy]    
         ,[RequestedDate]          
         ,[CompanyID]    
         ,[RequestStatus]             
        )    
       VALUES    
         (@CandidateID     
        ,@RequirementID     
         ,@SPUserID     
         ,GETDATE()             
         ,@CompanyID     
         ,@RequestStatus            
       )    
       SET @ID = IDENT_CURRENT('CandidateReferenceRequest');     
   END           
       
   END    
       
   Select @ID;    
 END TRY     
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

