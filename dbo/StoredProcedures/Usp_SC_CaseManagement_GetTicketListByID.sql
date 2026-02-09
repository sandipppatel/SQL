CREATE PROCEDURE [Usp_SC_CaseManagement_GetTicketListByID] 
-- ================================================================================================              
/* Author  : Hrishikesh Nangare          
 Created on : 26 Sep 2024           
 Description : Get Ticket List By ID          
 Parameters : EXEC [Usp_SC_CaseManagement_GetTicketListByID]   
 @DataID=1313814, @ClientID=20, @ID=0, @CategoryID=2, @EntityIDs='2',  
 @RequestTypeIDs='3', @PriorityIDs='208', @StatusIDs='183', @StagesIDs='179',  
 @PageStart=1, @PageSize=10, @SortColumn='RequestID', @SortOrder='ASC',@UserID=1341, @IsRangamUser=1 */    
            
-- Update History :-            
 -- Updated By: Hrishikesh Nangare         
 -- Updated On: 6/12/2024            
 -- Description: Added parameter @CompanyID - For company wise ticketing system   
-- =================================================================================================    
@CompanyID TINYINT = 0,
@DataID INT = 0,  
@ClientID INT = 0,                  
@ID INT = NULL,                 
@CategoryID INT = NULL,                 
@EntityIDs VARCHAR(MAX)=null,                   
@RequestTypeIDs VARCHAR(MAX)=null,                   
@PriorityIDs VARCHAR(MAX)=null,                   
@StatusIDs VARCHAR(MAX)=null,                  
@StagesIDs VARCHAR(MAX)=null,                  
@PageStart INT = 1,                  
@PageSize INT = 25,                  
@SortColumn VARCHAR(250) = 'RequestID',                  
@SortOrder NVARCHAR(10) = 'ASC',                  
@UserID INT=0,                
@IsRangamUser AS BIT = 0   
AS  
BEGIN  
  BEGIN TRY  
  SET NOCOUNT ON;                  
   DECLARE @FirstRecord int;    
  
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
   SELECT @StatusIDs=STRING_AGG(masterlistID, ',')FROM CaseManagementMasterList     
   WHERE ParentMasterListID=@StagesIDs       
   END    
  
   DECLARE @DATA TABLE ( 
	CandidateID INT NULL, 
    RequestID INT NOT NULL,                  
    RequestTypeID INT NOT NULL,                  
    EntityID INT NOT NULL,                  
    PriorityID INT NOT NULL,  
    StatusID INT NOT NULL,                  
    CreatedBy INT NOT NULL,                  
    CreatedOn DATETIME NOT NULL,                  
    UpdatedBy INT NULL,                  
    UpdatedOn DATETIME NULL,                  
    OwnerShipID INT NULL,                  
    CC NVARCHAR(100) NULL,                  
    DueDate DATETIME NULL,   
    RequestTypeName NVARCHAR(100) NULL,
	EntityName NVARCHAR(100) NULL,
    PriorityName NVARCHAR(100) NULL,                  
    StatusName NVARCHAR(100) NULL,  	  
    StagesName NVARCHAR(100) NULL,                
    CreatedByName VARCHAR(25) NULL,    
    UpdatedByName VARCHAR(25) NULL,                  
    OwnerShipName NVARCHAR(100) NULL,                  
    CandidateName VARCHAR(100) NULL,                  
    AssignedToName VARCHAR(MAX) NULL,                  
    RequestFrom VARCHAR(100) NULL,                
    CategoryID INT NULL,                
    StagesID INT NULL,          
    --MaterListID INT NULL,          
    ClientID INT NULL,            
    ClientName VARCHAR(100) NULL            
   )  
  
   INSERT INTO @DATA  
   SELECT DISTINCT  
    --RCT.CandidateRequestTxnID,  
    --RCT.UserTypeID,   
	CMR.CandidateID, 
    CMR.RequestID,  
    CMR.RequestTypeID,  
    CMR.EntityID,  
    CMR.PriorityID, 
    CMR.StatusID,  
    CMR.CreatedBy,  
    CMR.CreatedOn,  
    CMR.UpdatedBy,  
    CMR.UpdatedOn,  
    CMR.OwnerShipID,  
    CMR.CC,  
    CMR.DueDate,   
    RT.Name AS RequestTypeName,      
	DBO.UDF_SC_CaseManagement_GetMasterValue(ML.MasterListID) AS EntityName, 
    DBO.UDF_SC_CaseManagement_GetMasterValue(CMR.PriorityID) AS PriorityName,   
    DBO.UDF_SC_CaseManagement_GetMasterValue(CMR.StatusID) AS StatusName,   
    DBO.UDF_SC_CaseManagement_GetMasterValue(@StagesIDs) AS StagesName,      
    CMR.CreatedByName,  
    CMR.UpdateByName,  
    CMR.OwnerShipName,  
    CMR.CandidateName,  
    CMR.AssignedToName,  
    CMR.RequestFrom,  
    TCM.CaseManagementTicketCategoryMasterID AS CategoryID,  
    ML.ParentMasterListID,  
    CMC.ClientID,   
    CM.ClientName    
   FROM CaseManagementRequestCandidateTxn RCT WITH(NOLOCK)  
   INNER JOIN CaseManagementRequest CMR WITH(NOLOCK)  
   ON CMR.CandidateID = RCT.DataID  
   INNER JOIN CaseManagementMasterList ML WITH(NOLOCK)  
   ON ML.MasterListID = CMR.EntityID  
   INNER JOIN CaseManagementRequestType RT WITH(NOLOCK)  
   ON RT.RequestTypeID = CMR.RequestTypeID  
   INNER JOIN CaseManagementTicketCategoryMaster TCM WITH(NOLOCK)  
   ON TCM.CaseManagementTicketCategoryMasterID=ML.CaseManagementTicketCategoryMasterID  
   INNER JOIN CaseManagementClient CMC WITH (NOLOCK)             
   ON CMC.ClientID = ML.ClientID   
   INNER JOIN ClientMaster CM WITH (NOLOCK)             
   ON CM.ClientID = CMC.ParentClientID    
   WHERE RCT.DataID = @DataID AND  
   ((@IsRangamUser=1 OR @ClientID=0 AND 1 = 1)                
   OR (@IsRangamUser=1 AND @ClientID>0 AND ML.ClientID=@ClientID)      
   OR (@IsRangamUser=0 AND @ClientID>0 AND ML.ClientID=@ClientID)      
   )                    
   AND (@ID IS NULL OR @ID = 0 OR CMR.RequestID = @ID)                  
   AND ((@CategoryID =0 AND 1=1)       
   OR (@CategoryID >0 AND ML.CaseManagementTicketCategoryMasterID=@CategoryID))        
   AND ((@EntityIDs IS NULL AND 1=1)       
   OR (@EntityIDs IS NOT NULL AND CMR.EntityID IN (SELECT ID FROM DBO.fnStringToIntArray(@EntityIDs))))                  
         
   AND ((@RequestTypeIDs IS NULL AND 1=1)       
   OR (@RequestTypeIDs IS NOT NULL AND CMR.RequestTypeID IN (SELECT ID FROM DBO.fnStringToIntArray(@RequestTypeIDs))))                  
         
   AND ((@PriorityIDs IS NULL AND 1=1)      
   OR (@PriorityIDs IS NOT NULL AND  CMR.PriorityID IN (SELECT ID FROM DBO.fnStringToIntArray(@PriorityIDs))))                  
         
   --AND ((@StatusIDs IS NULL AND 1=1)      
   -- OR (@StatusIDs IS NOT NULL  AND R.StatusID IN (SELECT ID FROM DBO.fnStringToIntArray(@StatusIDs))))                  
         
   AND ((@StatusIDs IS NULL AND 1=1)       
   OR (@StatusIDs IS NOT NULL AND CMR.StatusID IN (SELECT ID FROM DBO.fnStringToIntArray(@StatusIDs))))  
   AND RCT.CompanyID = @CompanyID;
     
   SELECT * FROM                   
   (                   
     SELECT                  
      ROW_NUMBER() over (ORDER BY                   
      RequestID  ASC               
      ) AS RowNum,                  
      Count(*) over () AS TotalCount,  
	  CandidateID, 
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
      RequestTypeName, 
	  EntityName,
      PriorityName,
	  StagesName,           
       
      StatusName,    
      ISNULL(CreatedByName, '') AS CreatedByName,                  
      ISNULL(UpdatedByName, '') AS UpdatedByName,                  
      ISNULL(OwnerShipName, '') AS OwnerShipName,                  
      ISNULL(CandidateName, '') AS CandidateName,                  
      ISNULL(AssignedToName, '') AS AssignedToName,                  
      ISNULL(RequestFrom, '') AS RequestFrom,                
      CategoryID,                
      --StagesID AS MasterListID,            
      ClientID,            
      ClientName            
      FROM @DATA   
      ) AS T                   
      ORDER BY      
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
  END TRY  
  BEGIN CATCH  
   EXEC uspErrorHandling;    
  END CATCH  
END

GO

