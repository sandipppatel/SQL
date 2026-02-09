                          
                          
CREATE PROCEDURE [Beta_usp_GetAll_CustomerComplainRegister]                          
 -- =============================================                          
 --Author  : HARESH KYADA                          
 --Created On : 09/22/2017                          
 -- Description : Get All Record of dbo.CustomerComplainRegister                          
 --Parameters : Exec [Usp_GetAll_CustomerComplainRegister]                           
                          
 -- Update BY : sweta rana                          
 -- Date : 17/12/2019                          
 -- Added ProbabilityType,ImpactType,ValueType,RiskStatusID in select        
    
  -- Update BY : chaitali shinde                          
 -- Date : 17/12/2025                         
 -- Added select query to get high, medium, low satus    
 -- =============================================            
           
  @CompanyID TINYINT=0                        
 ,@PageNo INT = 1                          
 ,@PageSize INT = 1000                          
 ,@SearchString VARCHAR(100) = '""'                          
 ,@StartDate DATETIME = NULL --N'2017-05-15'                          
 ,@EndDate DATETIME = NULL  --N'2017-05-31'                          
 ,@OrderBy VARCHAR(50) = 'ComplainDate'                          
 ,@SortBy BIT = 1 ,--Asc=0 ,desc=1                          
  @RiskStatusID INT = NULL,                  
  @RiskValue INT = NULL                        
AS                          
BEGIN                          
 BEGIN TRY                          
  SET NOCOUNT ON;                          
                          
  IF (@PageSize = 0)                          
   BEGIN                          
    SELECT @PageSize = Count(0)                          
    FROM CustomerComplainRegister WITH (NOLOCK)                          
    where CompanyID=@CompanyID                          
   END                          
                          
  DECLARE @firstRecord INT                          
  --SET @firstRecord = (@pageNo - 1) * @pageSize                          
                          
  IF (@SearchString = '' or @SearchString IS NULL)                          
   BEGIN                          
    SET @SearchString = '""'                          
   END                          
   IF @StartDate IS NULL OR @StartDate = ''                          
    BEGIN                          
    SET @StartDate = CAST('1900-01-01 00:00:00' AS DATETIME)                          
    SET @EndDate = CAST('2100-12-31 23:59:59' AS DATETIME)                          
    END                          
                          
  -----------                          
  SELECT  CCR.CustomerComplainRegisterID,                          
      CM.ClientName,                           
      CCR.Complain,                           
      CCR.ComplainDate,                           
                        CCAD.RootCauseAnalysis,                           
      CCAD.CorrectiveAction,                           
                        CCAD.DateOfCorrectiveAction,                           
      CCAD.PreventativeAction,                           
                        CCAD.DateOfPreventativeAction,                          
      CCAD.CustomerComplainActionDetailID,                                
      UM.DisplayUserName,                          
      CCR.CreatedDate,                          
      CCSM.CustomerComplainStatusText                          
      ,COUNT(CCR.CustomerComplainRegisterID) over() AS TotalCount                          
      ,PM.Probability as ProbabilityText                          
      ,IM.Impact as ImpactText                          
      ,CAST(CCR.ValueType as varchar) as ValueType                          
              ,RRSM.RiskRegisterStatusName as RiskStatusName                          
      ,RM.RoleName as DepartmentName                          
      --,CGD.ClientGeneralDocumentID           
   ,CAST(      
    CASE       
    WHEN EXISTS (      
            SELECT 1      
            FROM ClientGeneralDocument CGD WITH (NOLOCK)      
            WHERE CGD.CustomerComplainRegisterID = CCR.CustomerComplainRegisterID      
        )      
        THEN 1 ELSE 0      
    END AS BIT      
) AS HasDocument      
        
   FROM dbo.ClientMaster CM WITH(NOLOCK)                          
    INNER JOIN dbo.CustomerComplainRegister CCR WITH(NOLOCK)                           
     ON CM.ClientID = CCR.ClientID                         
    INNER JOIN dbo.CustomerComplainActionDetail CCAD WITH(NOLOCK)                           
     ON CCR.CustomerComplainRegisterID = CCAD.CustomerComplainRegisterID                           
    INNER JOIN dbo.CustomerComplainStatusMaster CCSM WITH(NOLOCK)                           
     ON CCAD.CustomerComplainStatusID = CCSM.CustomerComplainStatusID                                
    LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=CCR.CreatedBy                          
    LEFT JOIN ProbabilityMaster PM WITH(NOLOCK) ON PM.ProbabilityID=CCR.ProbabilityType            
    LEFT JOIN ImpactMaster IM WITH(NOLOCK) ON IM.ImpactID=CCR.ImpactType                          
    LEFT JOIN RiskRegisterStatusMaster RRSM WITH(NOLOCK) ON RRSM.RiskRegisterStatusID=CCR.RiskStatusID                          
    LEFT JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID=CCR.DepartmentID            
   Where CCR.CompanyID=@CompanyID AND  CCR.IsActive = 1                     
   AND (                
        @RiskStatusID IS NULL                
     OR @RiskStatusID = 0                
     OR CCR.RiskStatusID = @RiskStatusID                
)                
AND (                
        @RiskValue IS NULL                
     OR @RiskValue = 0                
     OR CCR.ValueType = @RiskValue                
)                
                 
                     
    AND (                          
      (                          
       @SearchString <>  '""' AND                           
       CONTAINS(CM.ClientName,@SearchString)                          
       OR                           
       Contains(CCR.Complain, @SearchString)                          
       OR                          
       Contains((CCAD.RootCauseAnalysis,CCAD.CorrectiveAction,CCAD.PreventativeAction),@SearchString)                          
      )                          
       OR                           
      ((@SearchString = '""' or @SearchString IS NULL)  and 1 = 1)                          
     )                              
    AND CAST(CCR.ComplainDate AS DATE) between  CAST(@StartDate as DATE)                          
         and   CAST(@EndDate AS DATE)                   
                     
                               
  ORDER BY CASE                           
    WHEN @OrderBy = 'ComplainDate'                          
     AND @SortBy = 0                          
    THEN CCR.ComplainDate                          
    END ASC                          
   ,CASE                           
    WHEN @OrderBy = 'ComplainDate'                          
     AND @SortBy = 1                          
     THEN CCR.ComplainDate                          
    END DESC                          
   ,CASE                           
    WHEN @OrderBy = 'Complain'                          
     AND @SortBy = 0                          
     THEN CCR.Complain                          
    END ASC                          
   ,CASE                           
    WHEN @OrderBy = 'Complain'                          
     AND @SortBy = 1                          
     THEN CCR.Complain                          
    END DESC                          
                          
   ,CASE                           
    WHEN @OrderBy = 'RootCauseAnalysis'                          
     AND @SortBy = 0                          
     THEN CCAD.RootCauseAnalysis                          
    END ASC                          
   ,CASE                           
    WHEN @OrderBy = 'RootCauseAnalysis'                          
    AND @SortBy = 1                          
     THEN CCAD.RootCauseAnalysis                          
    END DESC                          
   ,CASE                           
    WHEN @OrderBy = 'ClientName'                          
     AND @SortBy = 0                          
     THEN CM.ClientName          
    END ASC                          
   ,CASE                           
    WHEN @OrderBy = 'ClientName'                          
     AND @SortBy = 1                          
     THEN CM.ClientName                          
    END DESC                           
   ,CASE                           
    WHEN @OrderBy = 'CustomerComplainStatusText'                          
     AND @SortBy = 0                          
     THEN CCSM.CustomerComplainStatusText                          END ASC                          
   ,CASE                           
    WHEN @OrderBy = 'CustomerComplainStatusText'                          
     AND @SortBy = 1                          
     THEN CCSM.CustomerComplainStatusText                          
    END DESC                            
                             
  -- Offset @firstRecord rows               
                          
  --FETCH NEXT @pageSize rows ONLY                          
  OPTION (RECOMPILE);               
                
;WITH FilteredData AS
(
    SELECT
        CCR.RiskStatusID,
        CCR.ValueType
    FROM CustomerComplainRegister CCR
    LEFT JOIN ClientMaster CM ON CM.ClientID = CCR.ClientID
    LEFT JOIN CustomerComplainActionDetail CCAD ON CCAD.CustomerComplainRegisterID = CCR.CustomerComplainRegisterID
    WHERE
        CCR.CompanyID = @CompanyID
        AND CCR.IsActive = 1
        AND CAST(CCR.ComplainDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
        AND (@RiskValue IS NULL OR @RiskValue = 0 OR CCR.ValueType = @RiskValue)
        AND (@RiskStatusID IS NULL OR @RiskStatusID = 0 OR CCR.RiskStatusID = @RiskStatusID)
        AND (
            @SearchString = '""'
            OR @SearchString IS NULL
            OR CONTAINS(CM.ClientName, @SearchString)
            OR CONTAINS(CCR.Complain, @SearchString)
            OR CONTAINS((CCAD.RootCauseAnalysis, CCAD.CorrectiveAction, CCAD.PreventativeAction), @SearchString)
        )
),
RiskData AS
(
    SELECT
        RRSM.RiskRegisterStatusName AS RiskStatus,
        ISNULL(SUM(CASE WHEN FD.ValueType = 1 THEN 1 ELSE 0 END), 0) AS High,
        ISNULL(SUM(CASE WHEN FD.ValueType = 2 THEN 1 ELSE 0 END), 0) AS Medium,
        ISNULL(SUM(CASE WHEN FD.ValueType = 3 THEN 1 ELSE 0 END), 0) AS Low
    --FROM RiskRegisterStatusMaster RRSM
    --LEFT JOIN FilteredData FD ON RRSM.RiskRegisterStatusID = FD.RiskStatusID
    --WHERE RRSM.RiskRegisterStatusName IS NOT NULL
    --GROUP BY RRSM.RiskRegisterStatusName
	FROM RiskRegisterStatusMaster RRSM
LEFT JOIN FilteredData FD ON RRSM.RiskRegisterStatusID = FD.RiskStatusID
WHERE RRSM.RiskRegisterStatusName IS NOT NULL
AND (@RiskStatusID IS NULL OR @RiskStatusID = 0 OR RRSM.RiskRegisterStatusID = @RiskStatusID)
GROUP BY RRSM.RiskRegisterStatusName

)

            
SELECT            
    RiskStatus,            
    ISNULL(High, 0)   AS High,            
    ISNULL(Medium, 0) AS Medium,            
    ISNULL(Low, 0)    AS Low,            
    ISNULL(High,0) + ISNULL(Medium,0) + ISNULL(Low,0) AS Total,            
    1 AS SortOrder            
FROM RiskData            
            
UNION ALL            
            
SELECT            
    'Total' AS RiskStatus,            
    SUM(ISNULL(High,0)),            
    SUM(ISNULL(Medium,0)),            
    SUM(ISNULL(Low,0)),            
    SUM(ISNULL(High,0) + ISNULL(Medium,0) + ISNULL(Low,0)),            
    2 AS SortOrder            
FROM RiskData            
            
ORDER BY SortOrder, RiskStatus;            
 END TRY                          
                          
 BEGIN CATCH                          
  EXEC dbo.Usperrorhandling                          
 END CATCH;                          
END

GO

