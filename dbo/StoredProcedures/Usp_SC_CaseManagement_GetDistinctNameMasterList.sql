  
   
      
CREATE PROCEDURE[dbo].[Usp_SC_CaseManagement_GetDistinctNameMasterList]     
-- ================================================================================================                        
-- Author  : Haresh Kyada                        
-- Created on :                         
-- Description : Save Master List                   
-- Parameters :   
/*  
	EXEC [Usp_SC_CaseManagement_GetDistinctNameMasterList]   
		@CompanyID=14,  
		@ClientID=0,   
		@PageNo=1,  
		@PageSize=50,  
		@IsRangamUser=1   

-- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 26/11/2024                       
 -- Description: Added parameter @CompanyID - For company wise ticketing system   

 -- Updated By: Hrishikesh Nangare                                        
 -- Updated On: 20 Mar 2025                                        
 -- Description: Added CaseManagementTicketCategoryMaster table in the join. 
 
 */ 
-- =================================================================================================     
@CompanyID TINYINT=0  
,@ClientID INT      
,@PageNo INT = 1      
,@PageSize INT = 0      
,@SearchString VARCHAR(100) = NULL      
,@OrderBy VARCHAR(50) = 'Name'      
,@SortBy BIT = 0 --Asc=0 ,desc=1      
,@IsRangamUser BIT   
AS      
BEGIN          
	BEGIN TRY           
		-- SET NOCOUNT ON added to prevent extra result sets from      
		-- interfering with SELECT statements.    
    
		SET NOCOUNT ON;      
  
		IF (@PageSize = 0)      
		BEGIN      
			SELECT @PageSize = COUNT(DISTINCT Name)       
			FROM CaseManagementMasterList WITH (NOLOCK)   
			WHERE [Name] NOT IN ('Company','Entity')   
			AND ((@IsRangamUser=1 AND  @ClientID=0 AND 1=1)
				OR (@IsRangamUser=1 AND  @ClientID>0 AND ClientID = @ClientID)
				OR(@IsRangamUser=0 AND ClientID = @ClientID)) 
			--AND (CompanyID = @CompanyID)  
		END      
      
		DECLARE @firstRecord INT      
      
		SET @firstRecord = (@pageNo - 1) * @pageSize;      
  
		WITH tmp AS (      
		SELECT DISTINCT 
			[Name],
			ClientID,
			CaseManagementTicketCategoryMasterID
			--,CompanyID       
		FROM CaseManagementMasterList CM WITH(NOLOCK)   
		WHERE [Name] NOT IN ('Company','Entity')     
		AND ((@IsRangamUser=1 AND  @ClientID=0 AND 1=1) 
			OR (@IsRangamUser=1 AND @ClientID>0 AND ClientID = @ClientID) 
			OR (@IsRangamUser=0 AND ClientID = @ClientID))
			)
		--AND CompanyID=@CompanyID

		SELECT 
			t.[Name],
			CC.Name as ClientName,
			t.ClientID, 
			t.CaseManagementTicketCategoryMasterID, 
			CM.CategoryName AS CaseManagementTicketCategoryName, 
			COUNT(0) OVER() AS TotalCount 
		FROM tmp t    
		INNER JOIN CaseManagementClient CC WITH(NOLOCK) 
		ON CC.ClientID=t.clientID
		INNER JOIN CaseManagementTicketCategoryMaster CM WITH(NOLOCK) 
		ON CM.CaseManagementTicketCategoryMasterID=t.CaseManagementTicketCategoryMasterID
		WHERE (((@SearchString <> '' AND @SearchString IS NOT NULL) AND t.[Name]  LIKE '%' + @SearchString + '%')       
			OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1))) 
		--AND CompanyID=@CompanyID
		ORDER BY CC.Name ASC       
		
		Offset @firstRecord rows      
      
		FETCH NEXT @pageSize rows ONLY      
		OPTION (RECOMPILE);       
      
	END TRY      
	BEGIN CATCH      
		EXEC uspErrorHandling      
	END CATCH      
END

GO

