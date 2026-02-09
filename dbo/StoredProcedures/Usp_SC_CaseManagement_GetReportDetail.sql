


  
CREATE PROCEDURE [Usp_SC_CaseManagement_GetReportDetail]  
(  
 @RequestTypeID INT,   
 @FilterName varchar(50),  
 @UserID INT,  
 @PageStart INT = 0,  
 @PageSize INT = 10,  
 @SortColumn INT = 1,  
 @SortOrder NVARCHAR(10) = 'ASC',  
 @ClientID INT=0  
)  
AS  
BEGIN  
 --DECLARE @ClientID INT  
 SELECT @ClientID = ClientID From [CaseManagementRequestType] WITH(NOLOCK) WHERE RequestTypeID = @RequestTypeID  
  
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
     CreatedByName VARCHAR(25) NULL,  
     UpdatedByName VARCHAR(25) NULL,  
     OwnerShipName NVARCHAR(100) NULL,  
     CandidateName VARCHAR(100) NULL,  
     AssignedToName VARCHAR(MAX) NULL  
   )  
  
 DECLARE @QUERY NVARCHAR(MAX) = 'SELECT   
          R.RequestID, R.RequestTypeID, R.EntityID, R.PriorityID, R.StatusID, R.CreatedBy, R.CreatedOn, R.UpdatedBy, R.UpdatedOn, R.OwnerShipID, R.CC, R.DueDate, R.CandidateID,  
          DBO.GetMasterValue(R.EntityID),  
          [CaseManagementRequestType].[Name],  
          DBO.GetMasterValue(R.PriorityID),  
          DBO.GetMasterValue(R.StatusID),  
          DBO.GetUserName(R.CreatedBy),  
          DBO.GetUserName(R.UpdatedBy),  
          DBO.GetUserName(OwnershipID),  
          (SELECT [Name] FROM [CandidateMaster] WITH(NOLOCK) WHERE [CandidateMaster].[CandidateID] = R.CandidateID),  
          DBO.GetAssignedToName(R.AssignedTo)  
         FROM [CaseManagementRequest] AS R WITH(NOLOCK)  
         INNER JOIN [CaseManagementRequestType] WITH(NOLOCK) ON CaseManagementRequestType.RequestTypeID = R.RequestTypeID  
         WHERE CaseManagementRequestType.RequestTypeID = @RequestTypeID  
          AND [CaseManagementRequestType].ClientID = @ClientID'  
   
 IF (@FilterName = 'TotalOpenCases')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND R.StatusID = (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = ''STATUS'' AND VALUE = ''OPEN'' AND ClientID = @ClientID) '  
  END  
 ELSE IF (@FilterName = 'TotalCloseCases')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND R.StatusID = (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = ''STATUS'' AND VALUE = ''CLOSE'' AND ClientID = @ClientID) '  
  END  
 ELSE IF (@FilterName = 'TotalCases')  
  BEGIN  
   SET @QUERY = @QUERY --DO NOTHING HERE, ALL CASES WILL RETURN  
  END  
 ELSE IF (@FilterName = 'TotalPastDueCases')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = ''STATUS'' AND VALUE <> ''CLOSE'' AND ClientID = @ClientID)  
         AND R.DueDate IS NOT NULL AND R.DueDate> GETDATE() '  
  END  
 ELSE IF (@FilterName = 'TotalAssignedToMe')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND @UserID IN (SELECT ID FROM DBO.fnStringToIntArray(R.AssignedTo)) '  
  END  
 ELSE IF (@FilterName = 'TotalPastDueCasesAssignedToMe')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND @UserID IN (SELECT ID FROM DBO.fnStringToIntArray(R.AssignedTo))  
       AND R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = ''STATUS'' AND VALUE <> ''CLOSE'' AND ClientID = @ClientID)  
       AND R.DueDate IS NOT NULL AND R.DueDate> GETDATE() '  
  END  
 ELSE IF (@FilterName = 'TotalCreatedByMe')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND R.CreatedBy = @UserID  
       AND R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = ''STATUS'' AND VALUE <> ''CLOSE'' AND ClientID = @ClientID) '  
  END  
 ELSE IF (@FilterName = 'TotalMyOwnership')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND ISNULL(R.OwnerShipID, 0) = @UserID  
       AND R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = ''STATUS'' AND VALUE <> ''CLOSE'' AND ClientID = @ClientID) '  
  END  
 ELSE IF (@FilterName = 'TotalClosedByMe')  
  BEGIN  
   SET @QUERY = @QUERY + ' AND R.StatusID = (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = ''STATUS'' AND VALUE = ''CLOSE'' AND ClientID = @ClientID)  
       AND R.UpdatedBy = @UserID '  
  END  
  
 INSERT INTO @DATA  
  EXEC SP_EXECUTESQL    
    @QUERY,    
    N'@ClientID INT, @RequestTypeID INT, @UserID INT',   
    @ClientID, @RequestTypeID, @UserID   
  
 SELECT * FROM   
 (   
  SELECT  
   ROW_NUMBER() over (ORDER BY   
     CASE WHEN @SortColumn = 0 AND @SortOrder ='ASC' THEN R.RequestID END ASC,  
     CASE WHEN @SortColumn = 0 AND @SortOrder ='DESC' THEN R.RequestID END DESC,  
     CASE WHEN @SortColumn = 1 AND @SortOrder ='ASC' THEN CreatedOn END ASC,  
     CASE WHEN @SortColumn = 1 AND @SortOrder ='DESC' THEN CreatedOn END DESC,  
     CASE WHEN @SortColumn = 2 AND @SortOrder ='ASC' THEN EntityName END ASC,  
     CASE WHEN @SortColumn = 2 AND @SortOrder ='DESC' THEN EntityName END DESC,  
     CASE WHEN @SortColumn = 3 AND @SortOrder ='ASC' THEN RequestTypeName END ASC,  
     CASE WHEN @SortColumn = 3 AND @SortOrder ='DESC' THEN RequestTypeName END DESC,  
     CASE WHEN @SortColumn = 4 AND @SortOrder ='ASC' THEN PriorityName END ASC,  
     CASE WHEN @SortColumn = 4 AND @SortOrder ='DESC' THEN PriorityName END DESC,  
     CASE WHEN @SortColumn = 5 AND @SortOrder ='ASC' THEN StatusName END ASC,  
     CASE WHEN @SortColumn = 5 AND @SortOrder ='DESC' THEN StatusName END DESC,  
     CASE WHEN @SortColumn = 10 AND @SortOrder ='ASC' THEN Duedate END ASC,  
     CASE WHEN @SortColumn = 10 AND @SortOrder ='DESC' THEN Duedate END DESC  
    ) AS RowNum,  
   Count(*) over () AS TotalCount,  
   R.RequestID,  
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
   CreatedByName,  
   UpdatedByName,  
   OwnerShipName,  
   ISNULL(CandidateName, '') AS CandidateName,  
   AssignedToName  
  FROM @DATA R  
  LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
 ) AS T   
 WHERE (((@PageSize = -1) And 1=1) OR (T.RowNum > @PageStart AND T.RowNum < (@PageStart + (@PageSize+1))))  
END

GO

