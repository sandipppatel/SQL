CREATE PROCEDURE[Usp_SC_SupportProvider_GetAllCandidateUploadReport]  
-- =============================================    
-- Author:  Aravindhan. R    
-- Create date: 25-Aug-2023    
-- Description: To get all status report uploaded candidate By Support Provider    
-- EXEC Usp_SC_SupportProvider_GetAllCandidateUploadReport 1,10,32    
----------------------------------------------------------------------------------------------------    
/*    
Update History :-    
----------------------------------------------------------------------------------------------------    
SrNo.  UpdatedDate     UpdatedBy                     Description    
1.        24-Dec-2024     Shilpa			            Added SupportProviderId to get the result
						 
*/    
    
-- =============================================    
@PageNo AS INT = 1,    
@PageSize AS INT = 10,      
@SupportProviderID INT = 0    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
               
             DECLARE @firstRecord INT = (@PageNo - 1) * @PageSize;    
             SELECT     
      BIFP.ProcessingFileID    
     ,BIFP.FilePath AS FileName    
     ,BIFP.UploadStatus AS FileStatus                     
     ,BIFP.DateTime    
     ,BIFP.BucketFileID    
     ,BIFP.CandidateID    
     ,BIFP.Message    
     ,COUNT(1) OVER () TotalCount    
    FROM [dbo].[BulkImportFileProcessing] BIFP   
 Inner Join SupportProviderCandidateUpload spcu  
 on  BIFP.BucketFileID = spcu.BucketFileID   
    WHERE spcu.SupportProviderID = @SupportProviderID    
    ORDER BY BIFP.DateTime DESC    
    OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY    
        
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

