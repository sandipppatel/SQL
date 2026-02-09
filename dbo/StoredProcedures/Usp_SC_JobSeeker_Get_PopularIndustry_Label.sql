
  
CREATE PROCEDURE [Usp_SC_JobSeeker_Get_PopularIndustry_Label]  
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 07-11-2022    
-- Description: Get popular industry    
-- EXEC Usp_SC_JobSeeker_Get_PopularIndustry_Label 12  
-- =============================================    
@RecordCount AS INT = NULL  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  
  SELECT  
   COUNT(RM.RequirementID) AS JobCount  
     ,CTM.CategoryName AS Label  
     ,CTM.Icon  
  FROM RequirementMaster RM WITH (NOLOCK)  
  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)  
   ON RST.RequirementID = RM.RequirementID  
  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK)  
   ON RM.JobTitleID = JT.JobTitleID  
  LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK)  
   ON CTM.CategoryID = RM.CategoryID  
  WHERE StatusID IN (1, 7) -- Open Status/Pipeline    
  GROUP BY CTM.CategoryName, CTM.Icon  
  ORDER BY JobCount DESC  
  OFFSET 0 ROWS FETCH NEXT @RecordCount ROWS ONLY  
  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO

