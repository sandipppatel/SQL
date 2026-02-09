CREATE PROCEDURE [dbo].[Beta_usp_GetAll_OffBoarding_Consultants]      
 /*      
Author  : Sweta Rana      
Created On : 18-7-2019      
Description : Get All OffBoarding Consultant      
Parameters :      
---------------------------------------------------------------------------------------------------  
-- Modified By : Aravindhan            
-- Modified Date :31-Jul-2025           
-- Description :Search functionality fix         
   EXEC  [dbo].[Beta_usp_GetAll_OffBoarding_Consultants] 14,1,10, Null,'ActualAssignmentEndDate',0,0,0,Null,Null  
  EXEC  [dbo].[Beta_usp_GetAll_OffBoarding_Consultants] 14,1,10, 'SA-SE-11260305','ActualAssignmentEndDate',0,0,0,Null,Null     
------------------------------------------------------------------------------------------------------------------------------     
     @CompanyID TINYINT=14      
 ,@PageNo INT = 1      
 ,@PageSize INT = 100     
 ,@SearchString VARCHAR(100) = '""'  --SA-SCH-9806713    
 ,@OrderBy VARCHAR(50) = 'ActualAssignmentEndDate'      
 ,@SortBy BIT = 0 --Asc=0 ,desc=1      
 ,@ClientID INT=0      
 ,@UserID INT = 0      
 ,@StartDate DATETIME = NULL      
 ,@EndDate DATETIME = NULL   
      
*/      
  @CompanyID TINYINT=1      
 ,@PageNo INT = 1      
 ,@PageSize INT = 10      
 ,@SearchString VARCHAR(100) = '""'      
 ,@OrderBy VARCHAR(50) = 'ActualAssignmentEndDate'      
 ,@SortBy BIT = 0 --Asc=0 ,desc=1      
 ,@ClientID INT=0      
 ,@UserID INT = 0      
 ,@StartDate DATETIME = NULL      
 ,@EndDate DATETIME = NULL      
 --,@AdvanceOpen BIT=0      
       
       
AS      
BEGIN      
 BEGIN TRY      
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON      
  DECLARE @FilterBy INT=1,@RoleID INT=0      
      
  --SELECT @RoleID=RoleID FROM UserRoles WITH(NOLOCK)       
  -- WHERE UserID=@UserID AND CompanyID=@CompanyID AND RoleID=2       
      
  --IF @RoleID=2       
  -- BEGIN      
  --  SET @FilterBy=2      
  -- END      
  --  ELSE IF @RoleID = 1       
  --  BEGIN      
  --  SET @FilterBy = 0      
  --  END      
      
  IF @ClientID IS NULL      
   SET @ClientID = 0      
          
      IF @SearchString is null OR @SearchString = ''''      
    BEGIN      
    SET @SearchString = '""'      
    END      
      
  IF @PageSize IS NULL      
   SET @PageSize = 10      
       
      
  IF (@PageSize = 0)      
  BEGIN      
   SELECT @PageSize = Count(0)      
   FROM ContractorTerminationRequest      
  END      
      
  DECLARE @firstRecord INT      
      
  SET @firstRecord = (@pageNo - 1) * @PageSize      
      
      
  SELECT obTxn.OffBoardingChecklistTxnID,       
  CR.ContractorTerminationRequestID,       
  CR.OriginalAssignmentEndDate,      
  CR.ActualAssignmentEndDate,      
  ReasonforTermination as TerminationComments,      
  (CM.FirstName+' '+Cm.LastName) as CandidateName,      
  CR.ReasonforTerminationID as ReasonforTermination,      
  CR.WorkOrder,      
  CM.CandidateID,      
  CR.IsItemsReturned,      
  CR.IsCandidateNotified,       
  CR.Notes as Notes,      
  CR.EmploymentOATXNID,      
  CR.NotifyDate,      
  COUNT(0) over() AS TotalCount,      
  obTxn.IsChecklistApproved,      
  obTxn.CreatedBy as UserID,      
  RTM.ReasonForTerminationText  as ReasonforTerminationText,      
  CR.CreatedBy as CreatedOrModifiedBy      
        
  FROM OffBoardingChecklistTxn obTxn      
  RIGHT JOIN ContractorTerminationRequest CR WITH(NOLOCK)  ON obTxn.ContractorTerminationRequestID=CR.ContractorTerminationRequestID      
  LEFT JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON CR.EmploymentOATXNID=EOATxn.EmploymentOATXNID      
  LEFT JOIN OfferAcceptedTXN  OATxn WITH(NOLOCK) ON EOATxn.OfferAcceptedTXNID=OATxn.OfferAcceptedTXNID      
  LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=OATxn.MultipleSelectionID      
  LEFT JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID      
  LEFT JOIN vw_CandidateBasicSearch CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID       
  LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID      
  LEFT JOIN ReasonForTerminationMaster RTM WITH(NOLOCK) ON CR.ReasonforTerminationID=RTM.ReasonforTerminationID      
        
  WHERE CR.CompanyID=@CompanyID       
  AND  ((@ClientID > 0 AND RM.ClientID=@ClientID) OR (@ClientID=0 and 1=1))      
  AND  ((@StartDate is null and 1=1) OR (@StartDate is not null and (CAST(CR.ActualAssignmentEndDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))))      
   
    AND ((      
     @SearchString <> '""'        
     )      
    AND (      
         LOWER(CM.CandidateName) LIKE '%' + LOWER(@SearchString) + '%'  
    OR LOWER(CM.FirstName) LIKE '%' + LOWER(@SearchString) + '%'  
    OR LOWER(CM.LastName) LIKE '%' + LOWER(@SearchString) + '%'  
    OR LOWER(CR.ReasonforTermination) LIKE '%' + LOWER(@SearchString) + '%'  
    OR LOWER(CR.WorkOrder) LIKE '%' + LOWER(@SearchString) + '%'  
    )      
          
    OR (      
    (  @SearchString = '""'      
     )      
    AND (1 = 1)      
    ))    
  
  
  
          
  ORDER BY CASE       
    WHEN @OrderBy = 'OriginalAssignmentEndDate'      
     AND @SortBy = 0      
     THEN OriginalAssignmentEndDate      
    END ASC      
   ,CASE       
    WHEN @OrderBy = 'OriginalAssignmentEndDate'      
     AND @SortBy = 1      
     THEN OriginalAssignmentEndDate      
    END DESC      
   ,CASE       
    WHEN @OrderBy = 'ActualAssignmentEndDate'      
     AND @SortBy = 0      
     THEN ActualAssignmentEndDate      
    END ASC      
   ,CASE       
    WHEN @OrderBy = 'ActualAssignmentEndDate'      
     AND @SortBy = 1      
     THEN ActualAssignmentEndDate      
    END DESC      
   ,CASE       
    WHEN @OrderBy = 'WorkOrder'      
     AND @SortBy = 0      
     THEN WorkOrder      
    END ASC      
   ,CASE       
    WHEN @OrderBy = 'WorkOrder'      
     AND @SortBy = 1      
     THEN WorkOrder      
    END DESC      
   ,CASE       
    WHEN @OrderBy = 'CandidateName'      
     AND @SortBy = 0      
     THEN (CM.FirstName)      
    END ASC      
   ,CASE       
    WHEN @OrderBy = 'CandidateName'      
     AND @SortBy = 1      
     THEN (CM.FirstName)      
    END DESC      
    ,CASE       
    WHEN @OrderBy = 'CreatedDate'      
     AND @SortBy = 0      
     THEN CR.CreatedDate      
    END ASC      
   ,CASE       
    WHEN @OrderBy = 'CreatedDate'      
     AND @SortBy = 1      
     THEN CR.CreatedDate      
    END DESC Offset @firstRecord rows      
      
  FETCH NEXT @pageSize rows ONLY      
  OPTION (RECOMPILE);      
      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END;

GO

