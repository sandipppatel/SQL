CREATE PROCEDURE [USP_AI_IU_CandidateFileProcessing]   
-- =============================================  
--  Author : Shilpa Kulkarni
-- Create date : 23-08-2024  
-- Description : Insert/update Candidate File Processing for AI team   
-- exec  [USP_AI_IU_CandidateFileProcessing] '18be5b2899c75642c1f774e280024e5d'  
@BucketFileID VARCHAR (50)=NULL  
  
AS  
BEGIN  
 BEGIN TRY    
  SET NOCOUNT ON;  
  
  IF @BucketFileID IS NOT NULL  
 BEGIN  
   DECLARE @UserID INT = 0,@CompanyID INT = 0,@CandidateID INT = 0, @FileID INT = 0  
   SET @UserID = (SELECT TOP 1 CreatedBy FROM SupportProviderCandidateUpload WITH (NOLOCK) WHERE BucketFileID = @BucketFileID ORDER BY 1 DESC)  
   SET @CompanyID = (SELECT TOP 1 CompanyID FROM SupportProviderCandidateUpload WITH (NOLOCK) WHERE BucketFileID = @BucketFileID ORDER BY 1 DESC)        
   SET @CandidateID = (SELECT TOP 1 CandidateID FROM BulkImportFileProcessing WITH (NOLOCK) WHERE BucketFileID = @BucketFileID ORDER BY 1 DESC)  
 END    
   
 DECLARE @MaxProcessingFileID INT = 0;  
 SELECT @MaxProcessingFileID = MAX(ProcessingFileID)  FROM BulkImportFileProcessing WITH (NOLOCK) WHERE BucketFileID= @BucketFileID   
   
  
IF Exists (SELECT  1 FROM BulkImportFileProcessing WITH (NOLOCK) WHERE BucketFileID= @BucketFileID AND ProcessingFileID = @MaxProcessingFileID AND UploadStatus = 'Successful')  
BEGIN    
  
    EXEC Usp_SC_supportProvider_I_Notification @UserID,69,0,0 -- Notification(success)   
  
      IF EXISTS(SELECT 1 FROM SupportProviderCandidateUpload WITH(NOLOCK) WHERE IsRestrictedToOrganization = 0 AND BucketFileID= @BucketFileID) --Email to Candidate(Not restricted BY org)  
      BEGIN  
       EXEC Usp_SC_SupportProvider_SendCandidateCreatedEmail @UserID ,@CompanyID ,@CandidateID  
       END  
  
  
       IF Exists (SELECT 1 FROM SupportProviderCandidateUpload WITH (NOLOCK) WHERE BucketFileID= @BucketFileID )  
           BEGIN  
                 IF NOT EXISTS (  
                     SELECT 1  
                     FROM SupportProviderCandidateAssignTxn CAT  
                     WHERE CAT.CandidateID In  (  
                         SELECT BIFP.CandidateID  
                         FROM SupportProviderCandidateUpload SPCU WITH(NOLOCK)  
                         INNER JOIN BulkImportFileProcessing BIFP WITH(NOLOCK) ON SPCU.BucketFileID = BIFP.BucketFileID  
                         INNER JOIN SupportProviderUserFileTxn SPUFT WITH(NOLOCK) ON SPCU.FileID = SPUFT.FileID  
                         WHERE SPCU.BucketFileID = @BucketFileID  
                     )  
                     AND CAT.UserID IN (  
                         SELECT SPUFT.AssignedUserID  
                         FROM SupportProviderCandidateUpload SPCU WITH(NOLOCK)  
                         INNER JOIN BulkImportFileProcessing BIFP WITH(NOLOCK) ON SPCU.BucketFileID = BIFP.BucketFileID  
                         INNER JOIN SupportProviderUserFileTxn SPUFT WITH(NOLOCK) ON SPCU.FileID = SPUFT.FileID  
                         WHERE SPCU.BucketFileID = @BucketFileID  
                     ) )  
             
                 BEGIN  
                     INSERT INTO SupportProviderCandidateAssignTxn (CandidateID, UserID, CandidateAssignDate, IsCandidateAssignActive, CreatedBy, CreatedDate, ModifiedBy, ModifiedDate, SupportProviderID)  
                     SELECT BIFP.CandidateID, SPUFT.AssignedUserID, GETDATE(), 1, SPCU.CreatedBy, SPCU.CreatedDate, SPCU.CreatedBy, SPCU.CreatedDate, SPCU.SupportProviderID  
                     FROM SupportProviderCandidateUpload SPCU WITH(NOLOCK)  
                     INNER JOIN BulkImportFileProcessing BIFP WITH(NOLOCK) ON SPCU.BucketFileID = BIFP.BucketFileID  
                     INNER JOIN SupportProviderUserFileTxn SPUFT WITH(NOLOCK) ON SPCU.FileID = SPUFT.FileID  
                     WHERE SPCU.BucketFileID = @BucketFileID  
                 END   
               
               IF NOT EXISTS (  
                      SELECT 1  
                      FROM SupportProviderCandidateConnection CCM WITH (NOLOCK)  
                      WHERE CandidateID IN ( SELECT BIFP.CandidateID  
                    FROM SupportProviderCandidateUpload SPCU WITH (NOLOCK)  
                          INNER JOIN BulkImportFileProcessing BIFP WITH (NOLOCK) ON SPCU.BucketFileID = BIFP.BucketFileID  
                          WHERE SPCU.BucketFileID = @BucketFileID )  
                        AND SupportProviderID IN ( SELECT SPCU.SupportProviderID  
                          FROM SupportProviderCandidateUpload SPCU WITH (NOLOCK)  
                          INNER JOIN BulkImportFileProcessing BIFP WITH (NOLOCK) ON SPCU.BucketFileID = BIFP.BucketFileID  
                          WHERE SPCU.BucketFileID = @BucketFileID))   
                   BEGIN      
                        INSERT INTO  SupportProviderCandidateConnection (CandidateID,SupportProviderID,IsActive,StatusID,IsProviderEditMyProfile,CreatedDate,ModifiedDate,IsRestrictedToOrganization)  
                    
                      SELECT BIFP.CandidateID , SPCU.SupportProviderID,1,2,1,SPCU.CreatedDate,SPCU.CreatedDate,SPCU.IsRestrictedToOrganization  
                    FROM SupportProviderCandidateUpload SPCU WITH (NOLOCK)  
                    INNER  JOIN BulkImportFileProcessing BIFP WITH (NOLOCK) ON SPCU.BucketFileID=BIFP.BucketFileID  
                    WHERE SPCU.BucketFileID= @BucketFileID  
                     END   
                    
             Update CandidateMaster   
             SET IsRangamDirectContact = (SELECT top 1 IsRangamDirectContact From SupportProviderCandidateUpload With (NOLOCK) WHERE BucketFileID=@BucketFileID order by FileID desc)  
             WHERE CandidateID=(SELECT top 1 BIFP.CandidateID   
                                 FROM  SupportProviderCandidateUpload SPCU WITH (NOLOCK)   
                                 INNER  JOIN BulkImportFileProcessing BIFP WITH (NOLOCK) ON SPCU.BucketFileID=BIFP.BucketFileID  
                                 WHERE SPCU.BucketFileID= @BucketFileID   
                  order by ProcessingFileID desc )  
           END  
                       
END    
     IF Exists (SELECT  1 FROM BulkImportFileProcessing WITH (NOLOCK) WHERE BucketFileID= @BucketFileID AND ProcessingFileID = @MaxProcessingFileID AND UploadStatus = 'Failed')  
     BEGIN  
     EXEC Usp_SC_supportProvider_I_Notification @UserID,70  
      END  
  SET NOCOUNT OFF;  
  
 END TRY  
  
   BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
   END CATCH;  
END

GO

