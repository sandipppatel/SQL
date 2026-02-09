


  
CREATE PROCEDURE [Usp_SC_CaseManagement_GetReportByRequestType](@ClientID INT, @UserID INT)  
AS  
BEGIN  
 SELECT   
  ML.Value as EntityName,RequestTypeID, RT.Name, RT.ClientID,  
  (SELECT COUNT(*) FROM CaseManagementRequest R WITH(NOLOCK)  
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND R.StatusID = (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = 'STATUS' AND VALUE = 'OPEN' AND ClientID = @ClientID)  
   ) As TotalOpenCases,  
  (SELECT COUNT(*) FROM CaseManagementRequest R WITH(NOLOCK) 
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND R.StatusID = (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = 'STATUS' AND VALUE = 'CLOSE' AND ClientID = @ClientID)  
   ) As TotalCloseCases,  
  (SELECT COUNT(*) FROM CaseManagementRequest R WITH(NOLOCK) 
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    --AND [CaseManagementRequest].StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WHERE NAME = 'STATUS' AND (VALUE = 'OPEN' or VALUE = 'CLOSE') AND ClientID = @ClientID)  
   ) As TotalCases,  
  (SELECT COUNT(*) FROM CaseManagementRequest R WITH(NOLOCK)  
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where  R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND  R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WHERE NAME = 'STATUS' AND VALUE <> 'CLOSE' AND ClientID = @ClientID)  
    AND  R.DueDate IS NOT NULL AND R.DueDate> GETDATE()  
   ) As TotalPastDueCases,  
  (SELECT COUNT(*) FROM CaseManagementRequest R WITH(NOLOCK) 
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID   
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND @UserID IN (SELECT ID FROM DBO.fnStringToIntArray(R.AssignedTo))  
   ) As TotalAssignedToMe,  
  (SELECT COUNT(*) FROM CaseManagementRequest R WITH(NOLOCK)  
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND @UserID IN (SELECT ID FROM DBO.fnStringToIntArray(R.AssignedTo))  
    AND R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WHERE NAME = 'STATUS' AND VALUE <> 'CLOSE' AND ClientID = @ClientID)  
    AND R.DueDate IS NOT NULL AND R.DueDate> GETDATE()  
   ) As TotalPastDueCasesAssignedToMe,  
  (SELECT COUNT(*) FROM CaseManagementRequest R  
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND R.CreatedBy = @UserID  
    AND R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WHERE NAME = 'STATUS' AND VALUE <> 'CLOSE' AND ClientID = @ClientID)  
   ) As TotalCreatedByMe,  
  (SELECT COUNT(*) FROM CaseManagementRequest R  
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND ISNULL(R.OwnerShipID, 0) = @UserID  
    AND R.StatusID IN (SELECT MasterListID FROM CaseManagementMasterList WHERE NAME = 'STATUS' AND VALUE <> 'CLOSE' AND ClientID = @ClientID)  
   ) As TotalMyOwnership,  
  (SELECT COUNT(*) FROM CaseManagementRequest R WITH(NOLOCK)  
    LEFT JOIN CaseManagementUserRequestTxn URT WITH(NOLOCK)  
     ON URT.RequestID=R.RequestID  
    Where R.RequestTypeID = RT.RequestTypeID  
    AND ((@ClientID>0 AND URT.ClientID=@ClientID) OR (@ClientID=0 AND 1=1))  
    AND R.StatusID = (SELECT MasterListID FROM CaseManagementMasterList WITH(NOLOCK) WHERE NAME = 'STATUS' AND VALUE = 'CLOSE' AND ClientID = @ClientID)  
    AND R.UpdatedBy = @UserID  
   ) As TotalClosedByMe  
 FROM [CaseManagementRequestType] RT WITH(NOLOCK)  
 inner join [CaseManagementMasterList] ML WITH(NOLOCK)  
  on ML.MasterListID=RT.EntityID  
 WHERE RT.ClientID= @ClientID AND RT.IsActive=1  
 ORDER BY ML.Value  
END

GO

