    
CREATE PROCEDURE[dbo].[Usp_SC_CaseManagement_GetMasterListByName]          
-- ================================================================================================                                            
-- Author  :                                            
-- Created on :                                          
-- Description : Get Master List By Name                                        
-- Parameters : 

/*
	EXEC [Usp_SC_CaseManagement_GetMasterListByName] 
	@CompanyID=1,
	@ClientID=4,
	@CategoryID=5,
	@For= 'Status',
	@IsRangamUser=1,
	@PageSize=100,
	@PageNo=1,
	@OrderBy='Name',
	@SortBy = 0
	          
-- Update History :       
	-- Updated By: Hrishikesh Nangare                                        
	-- Updated On: 22 August 2024                                        
	-- Description: added pagination parameters and apply filter condition     
    
	-- Updated By: Hrishikesh Nangare                                        
	-- Updated On: 27 Nov 2024                                        
	-- Description: Added parameter @CompanyID - For company wise ticketing system  
 
	-- Updated By: Hrishikesh Nangare                                        
	-- Updated On: 20 Mar 2025                                        
	-- Description:1. Added parameter @CategoryID. 
				2. Added CaseManagementTicketCategoryMaster table in the join. 
				3. Update where condition.

	-- Updated By: Hrishikesh Nangare                                        
	-- Updated On: 16 Jul 2025                                        
	-- Description: Added ml_parent in the join and StageText in the select statement. 

*/
-- =================================================================================================              
 @CompanyID TINYINT=0    
 ,@ClientID INT   
 ,@CategoryID INT = 0
 ,@For VARCHAR(50) = ''      
 ,@IsRangamUser BIT       
 ,@PageSize INT = 0       
 ,@PageNo INT = 1       
 ,@OrderBy VARCHAR(50) = 'Name'      
 ,@SortBy BIT = 0
AS              
BEGIN          
	BEGIN TRY          
		-- SET NOCOUNT ON added to prevent extra result sets from              
		-- interfering with SELECT statements.              
		SET NOCOUNT ON;       
      
		IF(@PageSize=0)      
		BEGIN       
			SELECT @PageSize=count(0)      
			FROM CaseManagementMasterList WITH(NOLOCK)              
			INNER JOIN [CaseManagementMasterListEntryType] 
			ON CaseManagementMasterList.EntryTypeID = [CaseManagementMasterListEntryType].[MasterListEntryTypeID]              
			INNER JOIN CaseManagementClient CC WITH(NOLOCK) 
			ON CC.ClientID = CaseManagementMasterList.ClientID          
			WHERE       
				((LEN(@For) > 0 AND CaseManagementMasterList.[Name] = @For)              
				OR (LEN(@For) = 0 AND 1 = 1))              
				AND (   (@IsRangamUser = 1 AND @ClientID=0 AND 1 = 1)  
			OR(@IsRangamUser = 1 AND @ClientID>0 AND CaseManagementMasterList.ClientID = @ClientID)  
				OR (@IsRangamUser = 0 AND CaseManagementMasterList.ClientID = @ClientID 
				AND (CaseManagementMasterList.CaseManagementTicketCategoryMasterID = @CategoryID)))
		END      
      
		-- Calculate the number of rows to skip      
		DECLARE @Offset INT;      
		SET @Offset = (@PageNo - 1) * @PageSize;      
              
		SELECT
			ml_parent.Value AS StageText, 
			CaseManagementMasterList.*,               
			[CaseManagementMasterListEntryType].Name AS EntryTypeName,           
			CC.Name as ClientName,    
			TCM.CategoryName AS CaseManagementTicketCategoryName,
			TotalCount = COUNT(1) OVER()        
		FROM CaseManagementMasterList WITH(NOLOCK)
		LEFT JOIN CaseManagementMasterList ml_parent WITH(NOLOCK)
		ON ml_parent.MasterListID = [CaseManagementMasterList].[ParentMasterListID]
		INNER JOIN [CaseManagementMasterListEntryType] 
		ON CaseManagementMasterList.EntryTypeID = [CaseManagementMasterListEntryType].[MasterListEntryTypeID]              
		INNER JOIN CaseManagementClient CC WITH(NOLOCK) 
		ON CC.ClientID = CaseManagementMasterList.ClientID
		INNER JOIN CaseManagementTicketCategoryMaster TCM
		ON TCM.CaseManagementTicketCategoryMasterID=CaseManagementMasterList.CaseManagementTicketCategoryMasterID
		WHERE       
		((LEN(@For) > 0 AND CaseManagementMasterList.[Name] = @For)              
			OR (LEN(@For) = 0 AND 1 = 1))              
		AND (   (@IsRangamUser = 1 AND @ClientID=0 AND 1 = 1)  
		OR(@IsRangamUser = 1 AND @ClientID>0 AND CaseManagementMasterList.ClientID = @ClientID AND CaseManagementMasterList.CaseManagementTicketCategoryMasterID = @CategoryID)  
			OR (@IsRangamUser = 0 AND CaseManagementMasterList.ClientID = @ClientID 
			AND (CaseManagementMasterList.CaseManagementTicketCategoryMasterID = @CategoryID)))      
		ORDER BY       
		CASE WHEN @OrderBy = 'Name' AND @SortBy = 0 THEN CaseManagementMasterList.[Name] END ASC,      
		CASE WHEN @OrderBy = 'Name' AND @SortBy = 1 THEN CaseManagementMasterList.[Name] END DESC,      
		CASE WHEN @OrderBy = 'MasterListID' AND @SortBy = 0 THEN CaseManagementMasterList.MasterListID END ASC,      
		CASE WHEN @OrderBy = 'MasterListID' AND @SortBy = 1 THEN CaseManagementMasterList.MasterListID END DESC      
		OFFSET @Offset ROWS      
		FETCH NEXT @PageSize ROWS ONLY;      
              
	END TRY              
	BEGIN CATCH              
		EXEC uspErrorHandling              
	END CATCH              
END

GO

