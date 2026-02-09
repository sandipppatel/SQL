  
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_CandidateConnectFromSAATS]      
-- =============================================      
-- Author  : Shilpa Kulkarni    
-- Create date : 05-Sept-2024      
-- Description : Insert or Update Candidate Support Provider MApping    
-- =============================================      
@SupportProviderID     INT = 0,      
@CandidateID    INT = 0,      
@StatusID     INT = 0,      
@IsActive     BIT = 1,      
@IsProviderEditMyProfile BIT = 0,      
@UserID      INT = 0      
AS      
BEGIN      
 BEGIN TRY      
 SET NOCOUNT ON;      
       
 BEGIN      
  Declare @SupportProviderCandidateConnectionId INT = 0;      
  IF (@UserID IS NULL)     
  BEGIN      
   SET @UserID = 0;      
  END   
    
   --All Suppliers associated with Candidate be set to Inactive      
   UPDATE SupportProviderCandidateConnection       
   SET IsActive = 0      
   WHERE CandidateID = @CandidateID     
      
  SELECT  
 @SupportProviderCandidateConnectionId = SupportProviderCandidateConnectionId       
  FROM SupportProviderCandidateConnection  WITH (NOLOCK)      
  WHERE SupportProviderID = @SupportProviderID AND CandidateID = @CandidateID;      
      
  IF (@SupportProviderCandidateConnectionId = 0 AND @SupportProviderID>0)      
   BEGIN      
      
   INSERT INTO [dbo].SupportProviderCandidateConnection      
           ([CandidateID]      
          ,[SupportProviderID]      
          ,[IsActive]      
          ,[StatusID]      
          ,[IsProviderEditMyProfile]      
          ,[CreatedDate])      
      VALUES      
         (@CandidateID      
         ,@SupportProviderID      
         ,@IsActive      
         ,@StatusID      
         ,0      
         ,GETDATE()      
         )      
   select scope_Identity()             
  END      
  ELSE      
  BEGIN      
   UPDATE [dbo].SupportProviderCandidateConnection      
   SET      
    [StatusID] = @StatusID      
    ,[IsActive] = @IsActive      
    ,[IsProviderEditMyProfile] = @IsProviderEditMyProfile      
    ,[ModifiedDate] = GETDATE()      
   WHERE [SupportProviderCandidateConnectionID] = @SupportProviderCandidateConnectionId;      
        
  END      
      
  IF (@IsActive = 1 and @UserID > 0 AND @SupportProviderID>0)      
    BEGIN      
     INSERT INTO SupportProviderCandidateAssignTxn      
     (CandidateID,      
     UserID,      
     CandidateAssignDate,      
     IsCandidateAssignActive,      
     CreatedBy,      
     CreatedDate,      
     SupportProviderID      
     )      
    VALUES(       
     @CandidateID,      
     @UserID,      
     GETDATE(),      
     1,      
     @UserID,      
     GETDATE(),      
     @SupportProviderID      
    )      
   END      
 END            
END TRY             
  BEGIN CATCH      
   EXEC dbo.uspErrorHandling       
END CATCH;      
END

GO

