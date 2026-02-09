CREATE PROCEDURE[dbo].[Usp_SC_CaseManagement_GetTicketTemplates]
-- ================================================================================================                                      
-- Author  : Hrishikesh Nangare                                     
-- Created on : 23/08/2024                                   
-- Description : Get Ticket Templates                                  
-- Parameters : EXEC [Usp_SC_CaseManagement_GetTicketTemplates] 1, 0, 0, null, null, null,null,1,10,'TenantTemplateTxnID','DESC',0    

-- Update History :-              
 -- Updated By:              
 -- Updated On:              
 -- Description:   
-- ================================================================================================= 
@CompanyID TINYINT = 0
,@ClientID INT = 0
,@ID INT = 0
,@CategoryID INT = 0
,@EntityIDs VARCHAR(MAX)=NULL
,@RequestTypeIDs VARCHAR(MAX)=NULL 
,@StagesIDs VARCHAR(MAX)=NULL
,@StatusIDs VARCHAR(MAX)=NULL     
,@PageStart INT = 1    
,@PageSize INT = 0 
,@SortColumn varchar(250) = 'TenantTemplateTxnID'
,@SortOrder VARCHAR(50) = 'ASC'   
,@IsRangamUser BIT  

AS
BEGIN
		BEGIN TRY
		SET NOCOUNT ON; 	
			DECLARE @FirstRecord INT;
			
			SET @FirstRecord = CASE WHEN @PageStart <= 1 THEN 0               
				ELSE (@PageStart - 1) * @PageSize               
			END; 

			IF(@EntityIDs = '' OR @EntityIDs = '0')    
			BEGIN    
				SET @EntityIDs=NULL    
			END    
    
			IF(@StagesIDs = '' OR @StagesIDs = '0')    
			BEGIN    
				SET @StagesIDs=NULL    
			END 
		
			IF(@StatusIDs = '' OR @StatusIDs = '0')    
			BEGIN    
				SET @StatusIDs=NULL    
			END
		
			IF(@RequestTypeIDs = '' OR @RequestTypeIDs = '0')    
			BEGIN    
				SET @RequestTypeIDs=NULL    
			END
		
			IF(@StatusIDs IS NULL AND @StagesIDs IS NOT NULL )    
			BEGIN    
				SELECT @StatusIDs=STRING_AGG(masterlistID, ',')FROM CaseManagementMasterList   
				WHERE ParentMasterListID=@StagesIDs    
			END 

			DECLARE @DATA TABLE (                
				MasterListEmailTemplateTxnID INT NOT NULL, 
				TenantTemplateTxnID INT NOT NULL, 
				EntityName NVARCHAR(100) NULL,
				StagesName NVARCHAR(100) NULL, 
				StatusName NVARCHAR(100) NULL, 
				CategoryName NVARCHAR(100) NULL,
				RequestTypeName NVARCHAR(100) NULL, 
				TemplateSubject NVARCHAR(100) NULL 
			) 

			INSERT INTO @DATA 
			SELECT 
					ET.MasterListEmailTemplateTxnID,
					TT.TenantTemplateTxnId AS TenantTemplateTxnID,
					(SELECT Value FROM CaseManagementMasterList ML2
						WHERE ML2.MasterListID = ET.EntityID) AS EntityName,
					StageList.Value AS StagesName,
					ML.Value AS StatusName,
					CM.CategoryName,
					RT.Name AS RequestTypeName,
					TT.Subject AS TemplateSubject
				FROM CaseManagementMasterListEmailTemplateTxn ET 
				INNER JOIN CaseManagementMasterList StageList
				ON StageList.MasterListID = ET.StagesID
				INNER JOIN CaseManagementMasterList ML
				ON ML.MasterListID = ET.StatusMasterListID 
				INNER JOIN TenantTemplateTxn TT
				ON TT.TenantTemplateTxnId = ET.TenantTemplateTxnID
				INNER JOIN CaseManagementTicketCategoryMaster CM
				ON CM.CaseManagementTicketCategoryMasterID = ML.CaseManagementTicketCategoryMasterID
				INNER JOIN CaseManagementRequestType RT
				ON RT.RequestTypeID = ET.RequestTypeID
				WHERE ((@IsRangamUser=1 AND @ClientID=0 AND 1 = 1)              
					OR (@IsRangamUser=1 AND @ClientID>0 AND ML.ClientID=@ClientID)    
					OR (@IsRangamUser=0 AND @ClientID>0 AND ML.ClientID=@ClientID)    
				)
				AND (@ID IS NULL OR @ID = 0 OR ET.TenantTemplateTxnID = @ID) 
				AND ((@CategoryID =0 AND 1=1)     
				OR (@CategoryID >0 AND ML.CaseManagementTicketCategoryMasterID=@CategoryID))      
				AND ((@EntityIDs IS NULL AND 1=1)     
				OR (@EntityIDs IS NOT NULL AND ET.EntityID IN (SELECT ID FROM DBO.fnStringToIntArray(@EntityIDs))))  
				AND ((@RequestTypeIDs IS NULL AND 1=1)     
				OR (@RequestTypeIDs IS NOT NULL AND ET.RequestTypeID IN (SELECT ID FROM DBO.fnStringToIntArray(@RequestTypeIDs))))  
				AND ((@StagesIDs IS NULL AND 1=1)     
				OR (@StagesIDs IS NOT NULL AND 
					ET.StagesID IN (SELECT ID FROM DBO.fnStringToIntArray(@StagesIDs))))
				AND ((@StatusIDs IS NULL AND 1=1)     
				OR (@StatusIDs IS NOT NULL AND 
					ET.StatusMasterListID IN (SELECT ID FROM DBO.fnStringToIntArray(@StatusIDs)))) 
				AND ET.CompanyID=@CompanyID;

				SELECT * FROM                 
					(                 
					SELECT                
						ROW_NUMBER() over (ORDER BY                 
						TenantTemplateTxnID  ASC             
					) AS RowNum,                
					Count(*) over () AS TotalCount,                
					MasterListEmailTemplateTxnID, 
					TenantTemplateTxnID,               
					EntityName, 
					StagesName,
					StatusName,
					CategoryName,
					RequestTypeName,
					TemplateSubject        
					FROM @DATA                
					) AS T                 
					ORDER BY   --MasterListEmailTemplateTxnID DESC    
						CASE WHEN @SortColumn = 'TenantTemplateTxnID' AND @SortOrder ='ASC' THEN TenantTemplateTxnID END ASC,                
						CASE WHEN @SortColumn = 'TenantTemplateTxnID'  AND @SortOrder ='DESC' THEN TenantTemplateTxnID END DESC,                
						CASE WHEN @SortColumn = 'EntityName' AND @SortOrder ='ASC' THEN EntityName END ASC,                
						CASE WHEN @SortColumn = 'EntityName' AND @SortOrder ='DESC' THEN EntityName END DESC,                
						CASE WHEN @SortColumn = 'RequestTypeName' AND @SortOrder ='ASC' THEN RequestTypeName END ASC,                
						CASE WHEN @SortColumn = 'RequestTypeName' AND @SortOrder ='DESC' THEN RequestTypeName END DESC, 
						CASE WHEN @SortColumn = 'StagesName' AND @SortOrder ='ASC' THEN StagesName END ASC,                
						CASE WHEN @SortColumn = 'StagesName' AND @SortOrder ='DESC' THEN StagesName END DESC, 
						CASE WHEN @SortColumn = 'StatusName' AND @SortOrder ='ASC' THEN StatusName END ASC,                
						CASE WHEN @SortColumn = 'StatusName' AND @SortOrder ='DESC' THEN StatusName END DESC 
					
					Offset @FirstRecord ROWS              
					FETCH NEXT @PageSize ROWS ONLY              
					OPTION(RECOMPILE);
		END TRY
		BEGIN CATCH
			EXEC uspErrorHandling   
		END CATCH
END

GO

