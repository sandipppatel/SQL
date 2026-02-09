CREATE PROCEDURE[Usp_SC_GetAll_ScannedJobs]  
-- =============================================  
-- Author:  Sunil Patel  
-- Create date: 15th FEB 2022  
-- Description: To get Disability jobs.  
-- EXEC [Usp_SC_GetAll_ScannedJobs] @PageNo=1,@PageSize=20,@ClientID=2,@Keywords='"sadsad sdsd"',@Source='Direct Employer',@OrderBy='JobTitle',@SortBy=1   
  
-- Revised History:  
--  Name : Sunil Patel  
-- Date : 05/03/2022  
-- DESC : Correction in getting TalentArbor requirement Id  
  
-- =============================================  
-- Add the parameters for the stored procedure here  
  
@PageNo   INT          = 1,  
@PageSize INT          = 20,  
@ClientID INT          = 0,  
@Keywords VARCHAR(500) = '',  
@SourceType   VARCHAR(100) = '', ---'Direct Employer',  
@Source   VARCHAR(100) = '', ---'ALL',  
@ViewType INT          = 0,  
@OrderBy  VARCHAR(50)  = 'ScoreDate',  
@SortBy   BIT          = 1 --Asc=0 ,desc=1  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
     
    IF @Keywords IS NULL   
     BEGIN  
     SET @Keywords = '';  
     END  
    IF(@Source='All')  
    BEGIN  
     SET @Source=NULL  
    END  
   --IF(@SourceType='Direct Employer')  
   -- BEGIN  
   --  SET @SourceType='Direct'  
   -- END  
    IF(@PageNo = 0)  
                 BEGIN  
                     SET @PageNo = 1;  
                 END;  
               
             IF(@PageSize = 0)  
                 BEGIN  
                     SET @PageSize = 20;  
                END;  
  
            DECLARE @firstRecord INT= 1, @Count INT= 0;  
   DECLARE @SearchSource VARCHAR(500) = '';  
  
            SET @firstRecord = (@PageNo - 1) * @PageSize;  
  
     IF OBJECT_ID('tempdb..#Jobs') IS NOT NULL  
      BEGIN  
        DROP TABLE #Jobs;  
      END;  
     CREATE TABLE #Jobs (JobCollectionID INT,Id INT IDENTITY(1, 1),Cnt int);  
        
     DECLARE @JCol TABLE (JobCollectionID INT );  
       
     DECLARE @JobScrapingCompanyID INT=0, @AllCount int  = 0, @FirstCount int  = 0;  
       
     SELECT @JobScrapingCompanyID = JSC.JobScrapingCompanyID FROM JobScrapingCompany JSC WITH (NOLOCK)   
     INNER JOIN ClientMaptoScrapingCompany CMC WITH(NOLOCK)  
      ON CMC.JobScrapingCompanyID=JSC.JobScrapingCompanyID  
     WHERE CMC.ClientID=@ClientID;      
       
     INSERT INTO #Jobs (JobCollectionID)  
     SELECT  JC.JobCollectionID FROM JobCollection JC WITH (NOLOCK)   
     LEFT JOIN JobCollectionExtension JCE WITH (NOLOCK)   
      ON JC.JobCollectionID = JCE.JobCollectionID  
     WHERE  JobScrapingCompanyID=@JobScrapingCompanyID   
        AND JC.IsActive = 1   
        AND (( LEN(@SourceType)>0 AND ISNULL(JCE.JobType,'Direct') = @SourceType )  
         OR(ISNULL(LEN(@SourceType),0)=0 AND 1=1))  
        AND (( LEN(@Source)>0 AND JC.Source=@Source )  
         OR(ISNULL(LEN(@Source),0)=0 AND 1=1))  
        AND (( LEN(@Keywords)>0 AND JC.JobTitle LIKE '%'+@Keywords+'%' )  
         OR(ISNULL(LEN(@Keywords),0)=0 AND 1=1))       
       
        
     SELECT   
      JC.JobCollectionID AS JobID,  
      JC.Client,  
      JC.JobTitle,        
      --CASE WHEN @Source='All'   
      --    THEN CASE WHEN ISNULL(@SourceType,'')='' THEN   
      --       CASE WHEN isnull(JobCollectionExtension.JobUploadCount,0)=0 THEN (CASE WHEN JC.[Source] = 'Direct Employer' OR JC.Source = 'Direct Hire' THEN 'Direct' ELSE 'Contingent' END)  
      --       ELSE  (CASE WHEN ISNULL(JobCollectionExtension.JobType,'')<>'Contingent' THEN 'Direct'  ELSE 'Contingent' END) END  
      --   ELSE (CASE WHEN @SourceType = 'Direct Employer' OR JC.Source = 'Direct Hire' THEN 'Direct' ELSE 'Contingent' END)  
      --   END  
      --ELSE        
      --  (CASE WHEN @SourceType = 'Direct Employer' OR JC.Source = 'Direct Hire' THEN 'Direct' ELSE 'Contingent' END)          
      --END AS JobType,  
      JobType=ISNULL(JCE.JobType,'Direct'),  
      JC.[Source],  
      JC.JobDescription,  
      JC.Location,        
      JC.ZipCode,        
      CAST(ROUND(ISNULL(JCS.PAI, 0), 0) AS   INT) AS JAIScore,  
      ISNULL(CAST(ROUND(JCS.LAI, 0) AS INT), 0) AS LAIScore,                                
      COUNT(0) OVER() AS TotalCount,   
      ScoreDate = JCS.ScoreDate  
      ,CandidateMatch.MatchedCandidateCount  
      ,isnull(ScanViewMatch.ScannedViewCount,0) ScannedViewCount  
      ,CreatedDate  
      ,isnull(JobUploadCount,0) JobUploadCount  
      ,isnull(JobPostTxn.RequirementID,0) RequirementID  
      ,isnull(RequirementProcessTxn.RequirementID,0) SPRequirementID  
      ,isnull(ScanEdit.ScannedEditCount,0) ScannedEditCount  
      ,isnull(ScanCredit.ScannedCreditCount,0) ScannedCreditCount  
     FROM #Jobs WITH(NOLOCK)   
     INNER JOIN JobCollection JC WITH (NOLOCK) ON JC.JobCollectionID = #Jobs.JobCollectionID  
     LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JC.JobCollectionID = JCS.JobCollectionID  
     LEFT JOIN JobCollectionExtension JCE WITH (NOLOCK) ON JC.JobCollectionID = JCE.JobCollectionID  
     LEFT JOIN (  
      SELECT RequirementID,COUNT(0)MatchedCandidateCount FROM resumematch d WITH(NOLOCK)        
      GROUP BY RequirementID  
     )CandidateMatch on CandidateMatch.RequirementID=JC.JobCollectionID  
     LEFT JOIN (  
      SELECT JobCollectionID,COUNT(0)ScannedViewCount FROM ScannedViewJob SVJ WITH(NOLOCK)  
      GROUP BY JobCollectionID  
     )ScanViewMatch on ScanViewMatch.JobCollectionID=JC.JobCollectionID  
     LEFT JOIN (  
      SELECT JobCollectionID,min(UploadType)JobUploadCount,JobType FROM JobCollectionExtension JCE WITH(NOLOCK)  
      GROUP BY JobCollectionID,JobType  
     )JobCollectionExtension on JobCollectionExtension.JobCollectionID=JC.JobCollectionID  
     LEFT JOIN (  
      SELECT JobCollectionID,RequirementID FROM JobPostTxn JPT WITH(NOLOCK) WHERE TalentChannelID=2         
     )JobPostTxn on JobPostTxn.JobCollectionID=JC.JobCollectionID  
     LEFT JOIN   
     (              
      SELECT RPT.JobCollectionID,RPT.RequirementID FROM TalentArbor.dbo.RequirementProcessTxn RPT  WITH(NOLOCK)  
      INNER JOIN  TalentArbor.dbo.RequirementMaster RM WITH(NOLOCK) on RPT.RequirementId =RM.RequirementId  
      INNER JOIN  TalentArbor.dbo.ClientAtsTxn CT WITH(NOLOCK) on CT.ClientId =RM.ClientId and CT.MappingClientID =@ClientID  
      UNION   
      SELECT JobCollectionID,JPT.RequirementID FROM JobPostTxn JPT WITH(NOLOCK)   
      INNER JOIN  TalentArbor.dbo.RequirementMaster RM WITH(NOLOCK) ON JPT.RequirementId =RM.RequirementId  
      INNER JOIN  TalentArbor.dbo.ClientAtsTxn CT WITH(NOLOCK) ON CT.ClientId =RM.ClientId AND CT.MappingClientID =@ClientID  
        WHERE TalentChannelID=3   
     )RequirementProcessTxn on RequirementProcessTxn.JobCollectionID=JC.JobCollectionID  
     LEFT JOIN (  
      SELECT JobCollectionID,COUNT(1) ScannedEditCount FROM ScannedViewJob SVJ WITH(NOLOCK)  
      WHERE ModifyClick = 1  
      GROUP BY JobCollectionID  
     )ScanEdit on ScanEdit.JobCollectionID=JC.JobCollectionID  
     LEFT JOIN (  
      SELECT JobCollectionID,COUNT(1) ScannedCreditCount FROM ScannedViewJob SVJ WITH(NOLOCK)  
      WHERE ModifyClick = 0  
      GROUP BY JobCollectionID  
     )ScanCredit on ScanCredit.JobCollectionID=JC.JobCollectionID  
     WHERE   
      ((@ViewType=0 AND  1=1)  
      OR (@ViewType=1 AND  ScanViewMatch.ScannedViewCount>0)  
      OR (@ViewType=2 AND  ISNULL(ScanViewMatch.ScannedViewCount,0)=0))  
      --isnull(ScanViewMatch.ScannedViewCount,0) >   
      --case when @ViewType=1   
      --  then 0 else isnull(ScanViewMatch.ScannedViewCount,0)-1 end  
      --AND   
      --isnull(ScanViewMatch.ScannedViewCount,0) = case when @ViewType=2   
      -- then 0 else isnull(ScanViewMatch.ScannedViewCount,0) end  
  
     ORDER BY   
     CASE  
      WHEN @OrderBy = 'TitleLocation'  
           AND @SortBy = 0  
      THEN CONCAT(JC.JobTitle,JC.Location)  
     END ASC,  
                    CASE  
                        WHEN @OrderBy = 'TitleLocation'  
                             AND @SortBy = 1  
                        THEN CONCAT(JC.JobTitle,JC.Location)  
                    END DESC,  
       
     CASE  
      WHEN @OrderBy = 'Source'  
           AND @SortBy = 0  
      THEN JC.Source  
     END ASC,  
                    CASE  
                        WHEN @OrderBy = 'Source'  
           AND @SortBy = 1  
      THEN JC.Source  
                    END DESC,  
        
     CASE  
      WHEN @OrderBy = 'Client'  
           AND @SortBy = 0  
      THEN JC.Client  
     END ASC,  
                    CASE  
                        WHEN @OrderBy = 'Client'  
                             AND @SortBy = 1  
                        THEN JC.Client  
                    END DESC,  
                    CASE  
                        WHEN @OrderBy = 'LAIScore'  
                             AND @SortBy = 0  
                        THEN  JCS.LAI  
                    END ASC,  
                    CASE  
                        WHEN @OrderBy = 'LAIScore'  
                             AND @SortBy = 1  
                        THEN JCS.LAI  
                    END DESC,  
                    CASE  
                        WHEN @OrderBy = 'JAIScore'  
                             AND @SortBy = 0  
                        THEN JCS.PAI  
                    END ASC,  
                    CASE  
                        WHEN @OrderBy = 'JAIScore'  
                             AND @SortBy = 1  
                        THEN JCS.PAI  
                    END DESC,   
  
     CASE  
                        WHEN @OrderBy = 'MatchedCandidateCount'  
                             AND @SortBy = 0  
                        THEN CandidateMatch.MatchedCandidateCount  
                    END ASC,  
                    CASE  
                        WHEN @OrderBy = 'MatchedCandidateCount'  
                             AND @SortBy = 1  
                        THEN CandidateMatch.MatchedCandidateCount  
                    END DESC,  
  
     CASE  
                        WHEN @OrderBy = 'ScoreDate'     
       AND @SortBy = 0                          
                        THEN JCS.ScoreDate  
                    END ASC,  
  
     CASE  
                        WHEN @OrderBy = 'ScoreDate'     
       AND @SortBy = 1                           
                        THEN JCS.ScoreDate  
                    END DESC       
                                      
     OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY   
       
  
    DROP TABLE  #Jobs     
                                     
   SET NOCOUNT OFF;  
      END TRY  
      BEGIN CATCH  
           EXEC uspErrorHandling;  
      END CATCH;  
END;

GO

