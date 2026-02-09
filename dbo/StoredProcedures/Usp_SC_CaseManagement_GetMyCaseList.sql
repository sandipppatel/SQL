    
CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetMyCaseList]                       
(                       
/*--------------------------------------------------------------                      
Author  : Haresh Kyada                      
Created On : 06 SEP 2023                      
Description : List of Case                       
Parameters : exec [Usp_SC_CaseManagement_GetMyCaseList] 20,0,0,null,null,null,null,null,1,100,'RequestID','DESC',0,1,1                 
              
/*     
 exec [Usp_SC_CaseManagement_GetMyCaseList]     
 @ClientID=4,    
 @ID=0,    
 @CategoryID=1,    
 @EntityIDs='0',    
 @RequestTypeIDs='0',    
 @PriorityIDs='0',    
 @StatusIDs='0',    
 @StagesIDs='0',    
 @PageStart=1,    
 @PageSize=1000,    
 @SortColumn='',    
 @SortOrder='DESC',    
 @UserID=1586,     
 @IsRangamUser=1,    
 @CompanyID=1,
 @CaseNameIDs=null
*/     
-- Update History :-                                    
 -- Updated By: Hrishikesh Nangare                                    
 -- Updated On: 18/06/2024                                     
 -- Description: added join query for ClientName. Added @IsRangamUser parameter    
     
 -- Updated By: Hrishikesh Nangare                                    
 -- Updated On: 22/11/2024                                     
 -- Description: Added parameter @CompanyID - For company wise ticketing system. Update where condition.  
 -- Updated By: Hrishikesh Nangare                                    
 -- Updated On: 10/06/2025                                     
 -- Description: Added parameter @CaseNameIDs. Update where condition for User wise display list and filter list.  
 -- Updated By: Hrishikesh Nangare                                    
 -- Updated On: 23/12/2025                                     
 -- Description: Increased clolumn length 25 to 100 for CreatedByName, UpdatedByName.  
-----------------------------------------------------------------------------------------------------*/                      
                      
@ClientID INT,                      
@ID int = NULL,                     
@CategoryID int = NULL,                     
@EntityIDs varchar(max)=null,                       
@RequestTypeIDs varchar(max)=null,                       
@PriorityIDs varchar(max)=null,                       
@StatusIDs varchar(max)=null,                      
@StagesIDs varchar(max)=null,                      
@PageStart INT = 1,                      
@PageSize INT = 25,                      
@SortColumn varchar(250) = 'RequestID',                      
@SortOrder NVARCHAR(10) = 'ASC',                      
@UserID INT=0,                    
@IsRangamUser AS BIT = 0,    
@CompanyID INT,
@CaseName varchar(MAX) = ''
 --@CaseNameIDs varchar(MAX) = null 
)                      
AS                      
BEGIN         
	BEGIN TRY
		SET NOCOUNT ON;                      
		DECLARE @FirstRecord INT,  
		@RoleID INT=0,
		@AdminRoleID INT=0;
         
		SET @FirstRecord = CASE WHEN @PageStart <= 1 THEN 0                     
			ELSE (@PageStart - 1) * @PageSize                     
		END;   
	
		SELECT @RoleID = RoleID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID;
		SELECT @AdminRoleID = KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='Role.Admin';
             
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

		IF(@PriorityIDs = '' OR @PriorityIDs = '0')          
		BEGIN          
			SET @PriorityIDs=NULL          
		END     
	
		IF(@RequestTypeIDs = '' OR @RequestTypeIDs = '0')          
		BEGIN          
			SET @RequestTypeIDs=NULL          
		END          

		IF(@StatusIDs IS NULL AND @StagesIDs IS NOT NULL )          
		BEGIN          
			select @StatusIDs=STRING_AGG(masterlistID, ',')from CaseManagementMasterList         
			where parentmasterlistID=@StagesIDs           
		END  

		IF(@CaseName = '')          
		BEGIN          
			SET @CaseName=NULL          
		END 

		--IF(@CaseNameIDs = '')          
		--BEGIN          
		--	SET @CaseNameIDs=NULL          
		--END 

		DECLARE @DATA TABLE (                      
			RequestID int NOT NULL,                      
			RequestTypeID int NOT NULL,                      
			EntityID int NOT NULL,                      
			PriorityID int NOT NULL,                      
			StatusID int NOT NULL,                      
			CreatedBy int NOT NULL,                      
			CreatedOn datetime NOT NULL,                      
			UpdatedBy int NULL,                      
			UpdatedOn datetime NULL,                      
			OwnerShipID int NULL,                      
			CC nvarchar(100) NULL,                      
			DueDate datetime NULL,                      
			CandidateID int NULL,                      
			EntityName NVARCHAR(100) NULL,                      
			RequestTypeName NVARCHAR(100) NULL,                      
			PriorityName NVARCHAR(100) NULL,                      
			StatusName NVARCHAR(100) NULL,                      
			StagesName NVARCHAR(100) NULL,                    
			CreatedByName VARCHAR(100) NULL,                      
			UpdatedByName VARCHAR(100) NULL,                      
			OwnerShipName NVARCHAR(100) NULL,                      
			CandidateName VARCHAR(100) NULL,  
			AssignedToIDs VARCHAR(MAX) NULL,
			AssignedToName VARCHAR(MAX) NULL,                      
			RequestFrom VARCHAR(100) NULL,                    
			CategoryID INT NULL,                    
			StagesID INT NULL,              
			--MaterListID INT NULL,              
			ClientID INT NULL,                
			ClientName VARCHAR(100) NULL                
		)               
      
		INSERT INTO @DATA                      
		SELECT  DISTINCT                     
			R.RequestID, R.RequestTypeID, R.EntityID, R.PriorityID, R.StatusID,                       
			R.CreatedBy, R.CreatedOn, R.UpdatedBy, R.UpdatedOn, R.OwnerShipID, R.CC, R.DueDate, R.CandidateID,                      
			DBO.UDF_SC_CaseManagement_GetMasterValue(R.EntityID),                      
			RT.[Name],                      
			DBO.UDF_SC_CaseManagement_GetMasterValue(R.PriorityID),                      
			DBO.UDF_SC_CaseManagement_GetMasterValue(R.StatusID),                    
			DBO.UDF_SC_CaseManagement_GetMasterValue(CMM.MasterListID),                    
			CreatedByName,                      
			UpdateByName,                      
			OwnerShipName,                      
			CandidateName, 
			R.AssignedTo AS AssignedToIDs,
			AssignedToName,                      
			R.RequestFrom                    
			,CTC.CaseManagementTicketCategoryMasterID AS CategoryID,                    
			CMM.ParentMasterListID,            
			--,CMM.MasterListID,            
			CMC.ClientID                
			,CMC.Name as ClientName                
		FROM [CaseManagementRequest] AS R WITH(NOLOCK)         
		INNER JOIN CaseManagementMasterList CMM WITH(NOLOCK)         
		ON R.EntityID=CMM.MasterListID        
		INNER JOIN [CaseManagementRequestType] AS RT WITH(NOLOCK)                     
		ON RT.RequestTypeID = R.RequestTypeID                      
		INNER JOIN CaseManagementClient CMC WITH (NOLOCK)                 
		ON CMC.ClientID = CMM.ClientID           
		INNER JOIN ClientMaster CM WITH (NOLOCK)                 
		ON CM.ClientID = CMC.ParentClientID           
		LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)                      
		ON URT.RequestID=R.RequestID                
		LEFT JOIN CaseManagementTicketCategoryMaster CTC WITH(NOLOCK)                     
		ON CTC.CaseManagementTicketCategoryMasterID=CMM.CaseManagementTicketCategoryMasterID                 
		WHERE ((@IsRangamUser=1 AND @ClientID=0 AND 1 = 1)                    
		OR (@IsRangamUser=1 AND @ClientID>0 AND CMM.ClientID=@ClientID)          
		OR (@IsRangamUser=0 AND @ClientID>0 AND CMM.ClientID=@ClientID)          
		)                        
		AND (@ID IS NULL OR @ID = 0 OR R.RequestID = @ID)                      
		AND ((@CategoryID =0 AND 1=1)           
		OR (@CategoryID >0 AND CMM.CaseManagementTicketCategoryMasterID=@CategoryID))            
		AND ((@EntityIDs IS NULL AND 1=1)           
		OR (@EntityIDs IS NOT NULL AND R.EntityID IN (SELECT ID FROM DBO.fnStringToIntArray(@EntityIDs)))) 
		AND ((@RequestTypeIDs IS NULL AND 1=1)           
		OR (@RequestTypeIDs IS NOT NULL AND R.RequestTypeID IN (SELECT ID FROM DBO.fnStringToIntArray(@RequestTypeIDs))))
		AND ((@PriorityIDs IS NULL AND 1=1)          
		OR (@PriorityIDs IS NOT NULL AND  R.PriorityID IN (SELECT ID FROM DBO.fnStringToIntArray(@PriorityIDs)))) 
		--AND ((@StatusIDs IS NULL AND 1=1)          
		-- OR (@StatusIDs IS NOT NULL  AND R.StatusID IN (SELECT ID FROM DBO.fnStringToIntArray(@StatusIDs))))  
		AND ((@StatusIDs IS NULL AND 1=1)           
		OR (@StatusIDs IS NOT NULL AND R.StatusID IN (SELECT ID FROM DBO.fnStringToIntArray(@StatusIDs))))          
		--AND ((@CompanyID IS NULL AND 1=1)     
		--OR (@CompanyID IS NOT NULL AND R.CompanyID = @CompanyID))

		AND ((@RoleID = @AdminRoleID AND 1=1)
			OR (@RoleID <> @AdminRoleID
				AND @UserID IS NOT NULL
				AND (
					(',' + REPLACE(R.AssignedTo, ' ', '') + ',' LIKE '%,' + CAST(@UserID AS VARCHAR) + ',%')
					AND (
						R.AcceptedBy IS NULL
						OR R.AcceptedBy = @UserID
					)
				)
			)
		)
		AND (
			(@CaseName IS NULL AND 1=1)
			OR R.CreatedByName = @CaseName
		)
		--AND ((@CaseNameIDs IS NULL AND 1=1)
		--	OR (@CaseNameIDs IS NOT NULL AND EXISTS (
		--		SELECT 1 
		--		FROM dbo.String_Split(@CaseNameIDs, ',') AS s1
		--		WHERE EXISTS (
		--			SELECT 1
		--			FROM dbo.String_Split(R.AssignedTo, ',') AS s2
		--			WHERE s1.Value = s2.Value
		--		)
		--	)
		--))
              
		SELECT * FROM (                       
			SELECT                      
			ROW_NUMBER() over (ORDER BY                       
			RequestID  ASC                   
			) AS RowNum,                      
			Count(*) over () AS TotalCount,                      
			RequestID,                      
			RequestTypeID,                      
			EntityID,                      
			PriorityID,                      
			StatusID,                      
			CreatedBy,                      
			CreatedOn,                      
			UpdatedBy,                      
			UpdatedOn,                      
			OwnerShipID,                      
			CC,                      
			DueDate,                      
			CandidateID,                      
			EntityName,                      
			RequestTypeName,                      
			PriorityName,                      
			StatusName,                      
			StagesName,                    
			ISNULL(CreatedByName, '') AS CreatedByName,                      
			ISNULL(UpdatedByName, '') AS UpdatedByName,                      
			ISNULL(OwnerShipName, '') AS OwnerShipName,                      
			ISNULL(CandidateName, '') AS CandidateName, 
			AssignedToIDs,
			ISNULL(AssignedToName, '') AS AssignedToName,                      
			ISNULL(RequestFrom, '') AS RequestFrom,                    
			CategoryID,                    
			--StagesID AS MasterListID,                
			ClientID,                
			ClientName                
		FROM @DATA                      
		) AS T                       
		ORDER BY   --RequestID DESC          
		CASE WHEN @SortColumn = 'RequestID' AND @SortOrder ='ASC' THEN RequestID END ASC,                      
		CASE WHEN @SortColumn = 'RequestID'  AND @SortOrder ='DESC' THEN RequestID END DESC,                      
		CASE WHEN @SortColumn = 'EntityName' AND @SortOrder ='ASC' THEN EntityName END ASC,                      
		CASE WHEN @SortColumn = 'EntityName' AND @SortOrder ='DESC' THEN EntityName END DESC,                      
		CASE WHEN @SortColumn = 'RequestTypeName' AND @SortOrder ='ASC' THEN RequestTypeName END ASC,                      
		CASE WHEN @SortColumn = 'RequestTypeName' AND @SortOrder ='DESC' THEN RequestTypeName END DESC,                      
		CASE WHEN @SortColumn = 'PriorityName' AND @SortOrder ='ASC' THEN PriorityName END ASC,                      
		CASE WHEN @SortColumn = 'PriorityName' AND @SortOrder ='DESC' THEN PriorityName END DESC,                      
		CASE WHEN @SortColumn = 'StatusName' AND @SortOrder ='ASC' THEN StatusName END ASC,                      
		CASE WHEN @SortColumn = 'StatusName' AND @SortOrder ='DESC' THEN StatusName END DESC,                    
		CASE WHEN @SortColumn = 'CreatedByName' AND @SortOrder ='ASC' THEN CreatedByName END ASC,                      
		CASE WHEN @SortColumn = 'CreatedByName' AND @SortOrder ='DESC' THEN CreatedByName END DESC,                   
		CASE WHEN @SortColumn = 'CreatedOn' AND @SortOrder ='ASC' THEN CreatedOn END ASC,                      
		CASE WHEN @SortColumn = 'CreatedOn' AND @SortOrder ='DESC' THEN CreatedOn END DESC,                   
		CASE WHEN @SortColumn = 'OwnerShipName' AND @SortOrder ='ASC' THEN OwnerShipName END ASC,                      
		CASE WHEN @SortColumn = 'OwnerShipName' AND @SortOrder ='DESC' THEN OwnerShipName END DESC,                   
                  
		CASE WHEN @SortColumn = 'DueDate' AND @SortOrder ='ASC' THEN Duedate END ASC,                      
		CASE WHEN @SortColumn = 'DueDate' AND @SortOrder ='DESC' THEN Duedate END DESC                    
		Offset @FirstRecord ROWS                    
		FETCH NEXT @PageSize ROWS ONLY                    
		OPTION(RECOMPILE);       

		SET NOCOUNT OFF;  
	END TRY
	BEGIN CATCH   
		EXEC uspErrorHandling;   
    END CATCH; 
END

GO

