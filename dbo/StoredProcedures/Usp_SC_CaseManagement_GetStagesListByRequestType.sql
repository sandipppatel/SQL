CREATE PROCEDURE [Usp_SC_CaseManagement_GetStagesListByRequestType]      
-- ================================================================================================              
-- Author  : Hrishikesh Nangare              
-- Created on : 31/05/2024             
-- Description : Get Stages List By Request Type             
-- Parameters : EXEC [Usp_SC_CaseManagement_GetStagesListByRequestType] @CompanyID=14, @RequestTypeID=1121, @CategoryID=4        
            
-- Update History :-            
 -- Updated By:            
 -- Updated On:             
 -- Description:         
-- =================================================================================================     
 @CompanyID TINYINT = 0
,@RequestTypeID INT    
,@CategoryID INT    
AS    
BEGIN    
  BEGIN TRY    
   SET NOCOUNT ON;     
   DECLARE @MasterListIDTable TABLE (MasterListID INT);    
    
   IF(@RequestTypeID > 0)    
   BEGIN    
    INSERT INTO @MasterListIDTable (MasterListID)    
    SELECT MasterListID 
	FROM CaseManagementMasterListRequestTypeTxn WITH (NOLOCK)    
    WHERE RequestTypeID = @RequestTypeID  
	--AND CompanyID = @CompanyID
        
    SELECT CAST(ML.MasterListID AS VARCHAR(10)) AS value, 
	ML.VALUE AS text,ML.SortOrder 
	FROM CaseManagementMasterList ML    
     JOIN @MasterListIDTable MLT     
     ON ML.MasterListID = MLT.MasterListID    
     WHERE ML.CaseManagementTicketCategoryMasterID = @CategoryID  
	 --AND ML.CompanyID = @CompanyID
  ORDER BY SortOrder  
   END    
  END TRY    
  BEGIN CATCH    
   EXEC uspErrorHandling     
  END CATCH    
END

GO

