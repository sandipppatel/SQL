
CREATE PROCEDURE [dbo].[Beta_usp_AccountManager_FollowUp_OffBoard]           
-- Author  : Sweta Rana             
-- Updated On : 06/11/2019            
-- Description : Retrive the Acount Manager OffBoard checklist details             
-- Parameteres : Exec [Beta_usp_AccountManager_FollowUp_OffBoard] 1,50,0,235,'07/01/2019','09/30/2019','ActualAssignmentEndDate',1,1            
            
--Updated Date : 28-1-2020            
-- Added Condition Filterby=3 for SDM or ASDM or SSDM            
--Desc : Change done for Workspace acess to SDM or ASDM or SSDM            
            
-- Dev :  11 - SDM 12-Sr SDM   27-Ass SDM              
-- Production : 11 - SDM 12-Sr SDM   28-Ass SDM            
          
--Updated Date : 22-01-2025           
--Updated By : Haresh Kyada          
-- Added RequirementID in select statement          
 /*---------------------------------------------------------------------      
 | Date   | Author  | Description      |      
 |---------------|---------------|-----------------------------------|      
 | 10/10/2025 | Haresh Kyada | RangamWorks Group policy   |      
  | 10/14/2025 | Aravindhan  | Workspace filter changes   |    
 ---------------------------------------------------------------------          
 */      
@PageNo INT = 1            
,@PageSize INT = 10            
,@ClientIDs VARCHAR(Max)          
,@UserIDs VARCHAR(Max)             
,@StartDate DATETIME = NULL            
,@EndDate DATETIME = NULL            
,@OrderBy VARCHAR(50) = 'ActualAssignmentEndDate'            
,@SortBy BIT = 1 --Asc=0 ,desc=1            
,@CompanyID TINYINT=NULL            
,@LogInUserID INT=0       
,@VMManagerIDs VARCHAR(Max)     
AS            
BEGIN            
 BEGIN TRY            
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED            
  SET NOCOUNT ON            
 -- DECLARE @FilterBy INT=1,@RoleID INT=0,@SDMRoleID INT =0            
  DECLARE @Inhouse INT =0            
  DECLARE @InHouseClientID INT=110            
  DECLARE @PermissionID INT;      
  DECLARE @CheckPermissionID INT = 0;      
      
  -- Get RangamWorks Group Policy Permission ID      
  SELECT @CheckPermissionID = KeyValue      
  FROM AppConfig WITH (NOLOCK)      
  WHERE KeyText = 'RangamWorks-Groups';      
      
  -- Check if the user has the RangamWorks Group Policy Permission      
  SELECT @PermissionID = PermissionID      
  FROM UserPermission WITH (NOLOCK)      
  WHERE UserID = @LogInUserID      
   AND PermissionID = @CheckPermissionID;      
      
  SET @PermissionID = ISNULL(@PermissionID, 0);      
        
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)             
   inner join UserPermission UM WITH(NOLOCK)            
    ON UM.PermissionID=P.PermissionID             
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID            
   /*         
            
  SELECT @RoleID=RoleID FROM UserRoles WITH(NOLOCK)             
   WHERE UserID=@UserID AND CompanyID=@CompanyID AND RoleID=2             
            
    SELECT @SDMRoleID=RoleID FROM UserRoles WITH(NOLOCK)             
   WHERE UserID=@UserID AND CompanyID=@CompanyID             
   AND RoleID IN (11,12,28) --SDM OR Sr.SDM or Assoc.SDM            
            
  IF @RoleID=2             
   BEGIN            
    SET @FilterBy=2            
   END            
            
    ELSE IF @RoleID = 1             
    BEGIN            
    SET @FilterBy = 0            
    END            
            
     IF @SDMRoleID IN (11,12,28) AND @RoleID != 2 --SDM OR Sr.SDM or Assoc.SDM            
   BEGIN            
    SET @FilterBy=3            
   END            
            
  IF @ClientID IS NULL            
   SET @ClientID = 0            
    */        
 ----------------------------------------   /* Changes for multiple userID begins*/ ----------------------------------------        
 DECLARE @RoleIDs TABLE (RoleID INT);        
DECLARE @SDMRoleIDs TABLE (RoleID INT);        
        
INSERT INTO @RoleIDs (RoleID)        
SELECT RoleID        
FROM UserRoles WITH(NOLOCK)        
WHERE UserID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ','))        
  AND CompanyID = @CompanyID        
  AND RoleID = 2 -- AM Role        
        
INSERT INTO @SDMRoleIDs (RoleID)        
SELECT RoleID        
FROM UserRoles WITH(NOLOCK)        
WHERE UserID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ','))        
  AND CompanyID = @CompanyID        
  AND RoleID IN (11, 12, 28) -- SDM Roles        
        
  DECLARE @FilterBy INT = 1;        
        
        
        
IF EXISTS (SELECT 1 FROM @RoleIDs)        
  SET @FilterBy = 2;        
ELSE IF EXISTS (SELECT 1 FROM @SDMRoleIDs)        
  SET @FilterBy = 3;        
        
        
----------------------------------------   /* Changes for multiple userID ends*/ ----------------------------------------        
        
  IF @PageSize IS NULL            
   SET @PageSize = 10            
            
  IF (@StartDate IS NULL)            
   BEGIN            
    SET @StartDate = DATEADD(MONTH, - 6, GETDATE())            
   END            
            
  IF (@EndDate IS NULL)            
   BEGIN            
    SET @EndDate = GETDATE()            
   END            
            
  DECLARE @firstRecord INT            
            
  SET @firstRecord = (@pageNo - 1) * @pageSize;            
 SELECT obTxn.OffBoardingChecklistTxnID,             
  CR.ContractorTerminationRequestID,             
  CR.OriginalAssignmentEndDate,            
  CR.ActualAssignmentEndDate,            
  ReasonforTermination as TerminationComments,            
     (CM.FirstName+' '+Cm.LastName) as CandidateName,            
  CR.WorkOrder,            
  CM.CandidateID,            
  CR.IsItemsReturned,            
  CR.IsCandidateNotified,             
  CM.CandidateID,CR.Notes as Notes,            
  CR.EmploymentOATXNID,            
  CR.NotifyDate,            
  TotalCount=COUNT(0) OVER(),            
  obTxn.IsChecklistApproved ,            
  EPSD.EmploymentProjectStatusMasterID,            
  S.SelectionID,            
  RTM.ReasonForTerminationText as ReasonforTerminationText            
  ,S.RequirementID       
  ,AccountManagerName = U.DisplayUserName    
   ,CCT.ClientContactName VMManager     
 ,HiringManagerName = (SELECT TOP 1  ClientHiringManagerName     
         FROM ClientHiringManagerMaster CHM      
                               LEFT JOIN RequirementHiringManagerTxn RHTxn  WITH (NOLOCK) ON RHTxn.ClientHiringManagerID =  CHM.ClientHiringManagerID                   
                              WHERE RequirementID = RM.RequirementID)           
  FROM OffBoardingChecklistTxn obTxn            
  LEFT JOIN ContractorTerminationRequest CR WITH(NOLOCK)  ON obTxn.ContractorTerminationRequestID=CR.ContractorTerminationRequestID            
  LEFT JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON CR.EmploymentOATXNID=EOATxn.EmploymentOATXNID            
  LEFT JOIN OfferAcceptedTXN  OATxn WITH(NOLOCK) ON EOATxn.OfferAcceptedTXNID=OATxn.OfferAcceptedTXNID            
  LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=OATxn.MultipleSelectionID            
  LEFT JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID            
  LEFT JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID             
  LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID            
  LEFT JOIN RequirementUserTxn RTxn WITH(NOLOCK) ON RM.RequirementID=RTxn.RequirementID            
  LEFT JOIN UserMaster U WITH(NOLOCK) ON RTxn.AccountManager=U.UserID            
  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=EOATxn.EmploymentOATXNID            
  LEFT JOIN ReasonForTerminationMaster RTM WITH(NOLOCK) ON RTM.ReasonForTerminationID=CR.ReasonforTerminationID      
   LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientID = RM.ClientID AND CCT.IsPrimary = 1     
   LEFT JOIN (    
    SELECT DISTINCT     
        UM.UserID,    
        DisplayUserName = UM.DisplayUserName + ' - ' + RM.RoleName,    
        RM.RoleName,    
        Rno = CASE     
            WHEN RM.RoleID IN (8,35,36) THEN 1    
            WHEN RM.RoleID IN (14,13) THEN 2    
            WHEN RM.RoleID IN (2,33,34) THEN 3    
            WHEN RM.RoleID IN (10,31,37) THEN 4    
            WHEN RM.RoleID = 6 THEN 5    
            WHEN RM.RoleID = 16 THEN 6    
            WHEN RM.RoleID = 28 THEN 7    
        END    
    FROM UserMaster UM WITH (NOLOCK)    
    INNER JOIN UserCompanyTxn UCT WITH (NOLOCK)    
        ON UM.UserID = UCT.UserID    
    INNER JOIN RoleMaster RM WITH (NOLOCK)    
        ON RM.RoleID = UM.RoleID    
    WHERE     
        UCT.CompanyID = @CompanyID    
        AND UM.IsActive = 1    
        AND UCT.IsActive = 1    
        AND UM.RoleID IN (2,33,34,6,8,35,36,10,31,37,14,13,16,28)    
) AS UR    
    ON UR.UserID = RTxn.AccountManager   
  WHERE CR.CompanyID=@CompanyID             
  AND isnull(CAST(CR.ActualAssignmentEndDate AS DATE), @StartDate) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)            
     
   AND (        
    @ClientIDs IS NULL         
    OR LTRIM(RTRIM(@ClientIDs)) = ''         
    OR RM.ClientID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ClientIDs, ','))        
)        
    
 AND (        
    @VMManagerIDs IS NULL         
    OR LTRIM(RTRIM(@VMManagerIDs)) = ''         
    OR CCT.ClientContactTxnID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@VMManagerIDs, ','))        
)        
   --------------------------/*Changes for multiple UserIDs*/-------------------        
 AND (        
    @UserIDs IS NULL         
    OR LTRIM(RTRIM(@UserIDs)) = ''         
  OR ((@FilterBy = 2 AND         
      ((RTxn.AccountManager IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))         
       OR (RTxn.SDMID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))))        
     OR (@FilterBy = 3 AND RTxn.SDMID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))        
     OR (@FilterBy = 1 AND ms.UserID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))    
  OR (@FilterBy = 1 AND RTxn.RecruitingManager IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))   
    OR (@FilterBy = 1 AND RTxn.RecruitingLead IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))   
     OR (@FilterBy NOT IN (1, 2, 3) AND 1=1))        
  )        
        
        
        
        
   AND ((@Inhouse>0 AND 1=1)            
        OR( @Inhouse=0 AND             
        (RM.ClientID<>@InHouseClientID            
        OR (RM.RequirementID IN (            
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)            
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID            
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)            
        ))))        
 AND (        
        (@PermissionID = 0 AND NOT EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = CM.CandidateID        
              AND cr.CompanyID = CM.CompanyID        
        ))        
        OR        
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = CM.CandidateID        
              AND cr.CompanyID = CM.CompanyID        
        ))        
  )         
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
    ,CASE  WHEN @OrderBy = 'VMManager'  AND @SortBy = 0 THEN CCT.ClientContactName  END ASC     
   ,CASE  WHEN @OrderBy = 'VMManager'  AND @SortBy = 1 THEN CCT.ClientContactName  END DESC     
  ,CASE WHEN @OrderBy = 'HiringManager' AND @SortBy = 0      
   THEN (SELECT TOP 1 CHM.ClientHiringManagerName      
      FROM ClientHiringManagerMaster CHM      
      LEFT JOIN RequirementHiringManagerTxn RHTxn WITH (NOLOCK)      
       ON RHTxn.ClientHiringManagerID = CHM.ClientHiringManagerID      
      WHERE RHTxn.RequirementID = RM.RequirementID)      
  END ASC,      
  CASE      
   WHEN @OrderBy = 'HiringManager' AND @SortBy = 1      
    THEN (SELECT TOP 1 CHM.ClientHiringManagerName      
       FROM ClientHiringManagerMaster CHM      
       LEFT JOIN RequirementHiringManagerTxn RHTxn WITH (NOLOCK)      
        ON RHTxn.ClientHiringManagerID = CHM.ClientHiringManagerID      
       WHERE RHTxn.RequirementID = RM.RequirementID)      
  END DESC    
     ,CASE  WHEN @OrderBy = 'User'  AND @SortBy = 0 THEN u.DisplayUserName  END ASC     
    ,CASE  WHEN @OrderBy = 'User'  AND @SortBy = 1 THEN u.DisplayUserName  END DESC              
              
  Offset @firstRecord rows            
            
  FETCH NEXT @pageSize rows ONLY            
  OPTION (RECOMPILE);            
            
  SET NOCOUNT OFF            
 END TRY            
            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

