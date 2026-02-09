
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_CandidateConnect]    
-- =============================================    
-- Author  : Shilpa Kulkarni  
-- Create date : 12-08-2024   
-- Description : Insert or Update Candidate Support Provider Mapping    
-- =============================================    
@SupportProviderID int = 0,    
@CandidateID int = 0,    
@StatusID int = 0,    
@IsActive bit = 1,    
@IsProviderEditMyProfile bit = 0,    
@Users TT_SC_GenericTypeTxn READONLY    
  
AS    
BEGIN    
 BEGIN TRY    
 SET NOCOUNT ON;    
     
 BEGIN    
  Declare @SupportProviderCandidateConnectionID INT = 0;    
  SELECT @SupportProviderCandidateConnectionID = SupportProviderCandidateConnectionID     
  FROM SupportProviderCandidateConnection  WITH (NOLOCK)     
  WHERE SupportProviderID = @SupportProviderID AND CandidateID = @CandidateID;    
  IF (@SupportProviderCandidateConnectionID = 0)    
   BEGIN    
   INSERT INTO [dbo].SupportProviderCandidateConnection    
          ([CandidateID]    
          ,[SupportProviderID]    
          ,[IsActive]    
          ,[StatusID]    
          ,[IsProviderEditMyProfile]    
          ,[CreatedDate]    
          ,[ModifiedDate])    
      VALUES    
         (@CandidateID    
         ,@SupportProviderID  
         ,@IsActive    
         ,@StatusID    
         ,0    
         ,GETDATE()    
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
   WHERE [SupportProviderCandidateConnectionID] = @SupportProviderCandidateConnectionID;    
 
    DELETE FROM SupportProviderCandidateAssignTxn    
             WHERE CandidateID = @CandidateID AND SupportProviderID = @SupportProviderID;    
    
    IF (@IsActive = 1)    
    BEGIN    
     INSERT INTO SupportProviderCandidateAssignTxn      
     (CandidateID,    
     UserID,    
     CandidateAssignDate,    
     IsCandidateAssignActive,    
     CreatedBy,    
     CreatedDate,    
     ModifiedBy,    
     ModifiedDate,    
     SupportProviderID    
     )    
    SELECT     
     @CandidateID,    
     ID as UserID,    
     GETDATE(),    
     1,    
     1,    
     GETDATE(),    
     1,    
     GETDATE(),    
     @SupportProviderID   
    FROM @Users    
   END    
   
   select @SupportProviderCandidateConnectionID;    
  END    
 END          
END TRY           
  BEGIN CATCH    
   EXEC dbo.uspErrorHandling     
END CATCH;    
END

GO

