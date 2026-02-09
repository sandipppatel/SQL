CREATE PROCEDURE [dbo].[Beta_usp_CandidateMatches_Assessment_ByAssesedRAG]            
/*          
-- =============================================          
-- Author     : Sunil JAdhav          
-- Create date: 16 Sept 2025          
-- Description:  CandidateMatches Assessment details from  ResumeMatchRAGLog        
-- EXEC [dbo].[Beta_usp_CandidateMatches_Assessment_ByAssesedRAG] 1,50,1,121269,null,NULL,1,0        
-- =============================================         
1 | Haresh Kyada| 30-SEPT-2025  | RangamWorks Group policy apply for role   
2 | Sandip PAtel | 26-Dec-2025  | Add jobFitScore column in output para.
------------------------------------------------        
DECLARE          
--*/            
@PageNo INT = 1                              
,@PageSize INT = 10                              
,@ActionID INT  = 1                              
,@RequirementID INT = 0                                
,@Search VARCHAR(2000)='""'                              
,@FilterBy BIT =NULL                              
,@CompanyID TINYINT=0                              
,@IsSearchByArtieUser BIT=0              
,@OrderBy     VARCHAR(50)  = 'ActionTakenDate'                                        
,@SortBy     VARCHAR(5)  = 'DESC'       
,@UserID INT=0      
AS          
     BEGIN          
         BEGIN TRY          
             SET NOCOUNT ON;        
              
           DECLARE @PermissionID INT;            
   SELECT @PermissionID = PermissionID            
 FROM UserPermission WITH (NOLOCK)            
 WHERE UserID = @UserID            
   AND PermissionID = (            
   SELECT KeyValue            
   FROM AppConfig WITH (NOLOCK)            
   WHERE KeyText = 'RangamWorks-Groups'            
   );            
  SET @PermissionID = ISNULL(@PermissionID, 0);       
  IF (@SEARCH = '' OR @SEARCH IS NULL)                              
  BEGIN                               
   SET @SEARCH = '""';                              
  END                              
                                
  IF @FilterBy=0                              
  BEGIN                              
   SET @FilterBy=NULL                              
  END                              
                              
  DECLARE @firstRecord INT                              
  SET @firstRecord = (@pageNo - 1) * @pageSize                              
          
SELECT CM.CandidateID,  
(CM.FirstName + ' ' + CM.LastName) AS CandidateName,  
CM.Email, CM.Mobile  AS Mobile,   
CR.ResumeContent, RMG.Score AS RagScore  
      ,RM.RequirementID        
      ,RM.RequirementCode,Rm.PositionsOpened,        
      JTM.JobTitleText ,  
      'ARTIE' AS SubmittedBy  
      ,[OverallScore] AS [JobFitScore]                
FROM CandidateMaster CM WITH (NOLOCK)        
    INNER JOIN CandidateResume CR WITH (NOLOCK) ON CM.CandidateID=Cr.CandidateID        
    INNER JOIN ResumeMatchRAGLog RMG WITH (NOLOCK) ON CM.CandidateID=RMG.CandidateID         
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=RMG.RequirementID        
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID=JTM.JobTitleID 
    LEFT JOIN AIDataLake.dbo.JobFitAnalysis JT WITH (NOLOCK) ON JT.CandidateID = CM.CandidateID and JT.RequirementID=RM.RequirementID
WHERE RM.RequirementID=@RequirementID        
  AND RMG.Score>= 0.7     
  AND RM.CompanyID=@CompanyID        
  AND (            
        (@PermissionID = 0 AND NOT EXISTS (            
            SELECT 1             
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)            
            WHERE cr.CandidateID = CM.CandidateID            
              AND cr.CompanyID = CM.CompanyID            
        ))            
        OR            
        (@PermissionID > 0 AND EXISTS (            
            SELECT 1             
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)            
            WHERE cr.CandidateID = CM.CandidateID            
              AND cr.CompanyID = CM.CompanyID            
        ))            
  )             
  ORDER BY RMG.Score DESC        
  Offset @firstRecord ROWS                                 
  FETCH NEXT @pageSize rows ONLY         
        
             SET NOCOUNT OFF;          
         END TRY          
         BEGIN CATCH          
             EXEC dbo.uspErrorHandling;          
             SELECT 0;          
         END CATCH;          
     END;

GO

