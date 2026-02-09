
CREATE PROCEDURE[Usp_SC_JobSeeker_Get_TrendingJobs_Label]  
-- =============================================  
-- Author:  Toseef Khilji  
-- Create date: 16-10-2023  
-- Description: Get trending jobs (copied from sourceabled)  
-- EXEC Usp_SC_Get_TrendingJobs_Label 4  
-- =============================================  
 @RecordCount AS INT = NULL  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
  
  SELECT   
   COUNT(RM.RequirementID) AS JobCount  
   ,JT.JobTitleText AS Label  
  FROM RequirementMaster RM WITH (NOLOCK)  
  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID  
  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID  
  WHERE StatusID IN (1, 7) -- Open Status/Pipeline  
  GROUP BY JT.JobTitleText  
  ORDER BY JobCount DESC  
  OFFSET 0 ROWS FETCH NEXT @RecordCount ROWS ONLY  
    
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

