CREATE PROCEDURE[Usp_SC_SupportProvider_I_CandidateResumeUpload]    
-- =============================================    
-- Author  : Shilpa Kulkarni   
-- Create date : 12-Aug-2024    
-- Description : Upload candidate - fileID and other details    
     
-- EXEC command : Exec Usp_SC_SupportProvider_I_CandidateResumeUpload     
 
-- =============================================     
    
@UserID INT = 0,    
@BucketFileID varchar(50) = NULL,    
@IsRestrictedToOrganisation [BIT] = NULL,    
@IsRangamDirectContact [BIT] = NULL,    
@SupportProviderID INT = 0,    
@FileName varchar(100) = NULL,    
@AssignedUserTxn TT_SC_GenericTypeTxn READONLY   ,             
 @CompanyID INT = 0
AS    
BEGIN    
 BEGIN TRY    
 SET NOCOUNT ON;                   
  --BEGIN TRANSACTION;           
     BEGIN    
  DECLARE @FileID INT = 0;    
  --IF NOT EXISTS(SELECT 1 FROM SupportProviderCandidateUpload WHERE BucketFileID = @BucketFileID)    
  --BEGIN    
 INSERT INTO [dbo].[SupportProviderCandidateUpload]    
           ([BucketFileID]    
           ,[IsRestrictedToOrganization]    
           ,[IsRangamDirectContact]    
     ,[SupportProviderID]    
     ,[StatusID]    
     ,[FileName]    
     ,[CreatedBy]    
     ,[CreatedDate]
	 ,[CompanyID])    
     VALUES    
           (@BucketFileID    
           ,@IsRestrictedToOrganisation    
           ,@IsRangamDirectContact    
     ,@SupportProviderID    
     ,2    
     ,@FileName    
     ,@UserID    
     ,GetDate()
	 ,@CompanyID)     
    
     SET @FileID = IDENT_CURRENT('SupportProviderCandidateUpload');    
    
        
     IF @FileID > 0    
     BEGIN    
    INSERT INTO [dbo].[SupportProviderUserFileTxn]    
       ([FileID]    
       ,[AssignedUserID])    
      SELECT    
       @FileID,    
       ID FROM @AssignedUserTxn    
            
   END     
  END     
   SELECT @FileID;    
 SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC dbo.uspErrorHandling;    
 END CATCH;    
END;

GO

