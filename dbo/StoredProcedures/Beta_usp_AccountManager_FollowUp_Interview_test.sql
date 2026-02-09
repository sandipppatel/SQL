      
CREATE PROCEDURE [dbo].[Beta_usp_AccountManager_FollowUp_Interview_test]        
       
-- Parameteres : Exec [Beta_usp_AccountManager_FollowUp_Interview] 1,10,'',0,'01/01/2024','12/31/2024','StartDate',1,4526       
 /*       
--Updated Date : 28-1-2020        
-- Added Condition Filterby=3 for SDM or ASDM or SSDM        
-- Desc : Change done for Workspace acess to SDM or ASDM or SSDM        
-- Dev :  11 - SDM 12-Sr SDM   27-Ass SDM          
-- Production : 11 - SDM 12-Sr SDM   28-Ass SDM        
--  1  26-march-2025      chaitali shinde        left join of CurrencyMaster,Added CurrencySymbol in Select      
Update History :  
 ---------------------------------------------------------------------  
 | Date   | Author  | Description      |  
 |---------------|---------------|-----------------------------------|  
 | 10/10/2025 | Haresh Kyada | RangamWorks Group policy   | 
 | 10/14/2025 | Aravindhan  | Workspace filter changes   | 
 select top 5 * from RequirementUserTxn
 ---------------------------------------------------------------------    
  
   
select top 5 * from userroles    
Beta_usp_AccountManager_FollowUp_Interview    
@PageNo  = 1        
,@PageSize  = 3000       
,@ClientIDs  = '' 
,@VendorManagerIDs = ''      
,@UserIDs = ''    
,@StartDate  = '01/01/2024'        
,@EndDate  = '12/31/2024'        
,@OrderBy  = 'VendorManager'        
,@SortBy  = 0 --Asc=0 ,desc=1        
,@CompanyID =1        
,@LogInUserID =4526    
Changes for client multi selection     
    
AND (    
    @ClientIDs IS NULL     
    OR LTRIM(RTRIM(@ClientIDs)) = ''     
    OR RM.ClientID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ClientIDs, ','))    
)    
*/    
        
@PageNo INT = 1        
,@PageSize INT = 10        
--,@ClientID INT=0       
--,@UserID INT = 0     
,@ClientIDs  VARCHAR(Max)    
,@UserIDs VARCHAR(Max)    
,@StartDate DATETIME = NULL        
,@EndDate DATETIME = NULL        
,@OrderBy VARCHAR(50) = 'StartDate'        
,@SortBy BIT = 1 --Asc=0 ,desc=1        
,@CompanyID TINYINT=NULL        
,@LogInUserID INT=0 
,@VendorManagerIDs VARCHAR(Max) 
AS        
BEGIN        
 BEGIN TRY        
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED        
  SET NOCOUNT ON        
        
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
      
 /* The logic with singleUserID from search */    
--  DECLARE @FilterBy INT=1    
--  ,@RoleID INT=0,@SDMRoleID INT=0        
           
--  SELECT @RoleID=RoleID FROM UserRoles WITH(NOLOCK)         
--   WHERE UserID=@UserID AND CompanyID=@CompanyID         
--   AND RoleID=2 --AM Role        
        
--  SELECT @SDMRoleID=RoleID FROM UserRoles WITH(NOLOCK)         
--   WHERE UserID=@UserID AND CompanyID=@CompanyID         
--   AND RoleID IN (11,12,28) --SDM OR Sr.SDM or Assoc.SDM        
    
--  IF @RoleID=2         
--   BEGIN        
--    SET @FilterBy=2        
--   END        
       
--   IF @SDMRoleID IN (11,12,28) AND @RoleID != 2  --SDM OR Sr.SDM or Assoc.SDM        
--   BEGIN        
--    SET @FilterBy=3        
--   END        
      
--BEGIN    
--    SET @FilterBy = 3    
--END    
     
--  IF @ClientID=0        
 --  SET @ClientID=NULL       
      
    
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
        
   SELECT S.CompanyID        
   ,s.SelectionID        
   ,CM.CandidateID        
   ,RM.RequirementID        
   ,CandidateName=CONCAT(FirstName,' ',LastName)         
   ,ConsultantAddress=CADD.BaseAddress        
   ,CM.Email        
   ,CM.Home        
   ,CM.Mobile        
   ,CM.Work        
   ,RequirementCode        
   ,WorkLocation=RADD.BaseAddress        
   ,ClientName        
   ,RequisitionDate=CONVERT(VARCHAR(12),RD.CreatedDate,101)        
   ,cctx.ClientContactName        
   ,JTM.JobTitleText        
   ,AccountManagerName=userAM.DisplayUserName        
   ,Sub.PayRateToCandidate        
   ,Sub.BillRateFromClient        
   ,Sub.PayRateTypeText         
   ,irm.InterviewResultText         
   ,InterviewDateTime=FORMAT(im.InterviewDateTime, 'MM/dd/yyyy hh:mm tt')        
   ,im.InterviewAppeal         
   ,im.InterviewResultID        
   ,InterviewRefCount = (SELECT COUNT(CF.CandidateID)        
    FROM CandidateReference CF WITH (NOLOCK)        
     WHERE CF.CandidateID = CM.CandidateID)        
   ,TotalCount=COUNT(0) OVER()        
   ,FollowUpStageID=1--interview        
   ,RM.JobTypeID        
    ,ISNULL(Cur.CurrencySymbol,'$') AS CurrencySymbol  
	,CPM.ClientPortalName VendorManager	
	,HiringManagerName = (SELECT TOP 1  ClientHiringManagerName 
							  FROM ClientHiringManagerMaster CHM  
                               LEFT JOIN RequirementHiringManagerTxn RHTxn  WITH (NOLOCK) ON RHTxn.ClientHiringManagerID =  CHM.ClientHiringManagerID               
                              WHERE RequirementID = RM.RequirementID)
  ,UserNameWithRole = UR.DisplayUserName
  FROM MultipleSelection MS WITH (NOLOCK)        
  INNER JOIN Selection S WITH (NOLOCK)         
   ON S.SelectionID = MS.SelectionID        
  INNER JOIN CandidateMaster CM WITH (NOLOCK)         
   ON S.CandidateID = CM.CandidateID         
  LEFT JOIN CandidateContactTxn CCTxn WITH (NOLOCK)         
   ON CCTxn.CandidateID=CM.CandidateID        
  LEFT JOIN vw_AddressDetail CADD WITH (NOLOCK)         
   ON CADD.AddressID=CCTxn.AddressID        
        
  INNER JOIN RequirementMaster RM WITH (NOLOCK)         
   ON S.RequirementID = RM.RequirementID         
  INNER JOIN JobTitleMaster JTM WITH (NOLOCK)         
   ON RM.JobTitleID = JTM.JobTitleID     
  INNER JOIN ClientMaster ClM WITH (NOLOCK)         
   ON RM.ClientID = ClM.ClientID        
  LEFT JOIN RequirementLocation RL WITH (NOLOCK)         
   ON Rl.RequirementID=RM.RequirementID        
  LEFT JOIN vw_AddressDetail RADD WITH (NOLOCK)         
   ON RADD.AddressID=RL.AddressID        
  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK)         
   ON RUT.RequirementID=RM.RequirementID        
  LEFT JOIN UserMaster userAM WITH(NOLOCK)        
   ON userAM.UserID=RUT.AccountManager        
  INNER JOIN RequirementDates RD WITH (NOLOCK)         
   ON RM.RequirementID = RD.RequirementID        
          
  LEFT JOIN RequirementVMSManager rvm WITH(NOLOCK)        
   ON rm.RequirementID=rvm.RequirementID        
  LEFT JOIN ClientContactTxn cctx WITH(NOLOCK)        
   ON cctx.ClientContactTxnID=rvm.ClientContactTxnID        
        
  LEFT JOIN InterviewTXN itxn WITH(NOLOCK)        
   ON itxn.MultipleSelectionID=ms.MultipleSelectionID        
  LEFT JOIN InterviewMaster im WITH(NOLOCK)        
   ON itxn.InterviewID=im.InterviewID        
  LEFT JOIN InterviewResultMaster irm WITH(NOLOCK)        
   ON irm.InterviewResultID=im.InterviewResultID        
          
  LEFT JOIN         
   (SELECT PayRateToCandidate=sm.PayRateToCandidate        
    ,BillRateFromClient=sm.BillRateFromClient        
    ,PT.PayRateTypeText         
    ,MSsub.SelectionID         
    FROM SubmissionMaster SM WITH (NOLOCK)          
    INNER JOIN SubmissionTXN sTxn WITH (NOLOCK)         
     ON sTxn.SubmissionID= SM.SubmissionID        
    INNER JOIN MultipleSelection MSsub WITH (NOLOCK)         
     ON MSsub .MultipleSelectionID= stxn.MultipleSelectionID        
    INNER JOIN PayRateTypeMaster PT WITH (NOLOCK)         
     ON PT.PayRateTypeID= SM.PayRateTypeID        
   WHERE MSsub .ActionTaken=3         
   ) Sub ON sub.SelectionID=S.SelectionID         
   LEFT JOIN CurrencyMaster Cur WITH(NOLOCK) ON RM.CountryID = Cur.CountryID  AND Cur.IsActive = 1  
   LEFT JOIN ClientVmsTxn CVT WITH(NOLOCK) ON CVT.ClientID = ClM.ClientID
   LEFT JOIN ClientPortalMaster CPM WITH(NOLOCK) ON CPM.ClientPortalID = CVT.ClientPortalID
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
    ON UR.UserID = RUT.AccountManager
  WHERE MS.CompanyID=@CompanyID         
   AND MS.ActionTaken =5        
   AND CONVERT(VARCHAR(6), MS.ActionTakenDate, 12) >= CONVERT(VARCHAR(6), convert(DATE, @StartDate), 12)        
   AND CONVERT(VARCHAR(6), MS.ActionTakenDate, 12) <= CONVERT(VARCHAR(6), convert(DATE, @EndDate), 12)        
   --AND RM.ClientID=ISNULL(@ClientID,RM.ClientID)        
   AND (    
    @VendorManagerIDs IS NULL     
    OR LTRIM(RTRIM(@VendorManagerIDs)) = ''     
    OR CPM.ClientPortalID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@VendorManagerIDs, ','))    
)    
 AND (    
    @ClientIDs IS NULL     
    OR LTRIM(RTRIM(@ClientIDs)) = ''     
    OR RM.ClientID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ClientIDs, ','))    
)   
 /* The logic with singleUserID from search  */    
   --AND  ((@FilterBy = 2 and         
   -- ((RUT.AccountManager =  case when (@UserID is null OR @UserID = 0) then RUT.AccountManager  else @UserID end )        
   -- OR(RUT.SDMID =  case when (@UserID is null OR @UserID = 0) then RUT.SDMID  else @UserID end ))        
   -- )                    
   -- OR         
   -- (@FilterBy = 3 and RUT.SDMID =  case when (@UserID is null OR @UserID = 0) then RUT.SDMID  else @UserID end )        
   -- OR (@FilterBy=1 and ms.UserID = case when  (@UserID is null OR @UserID = 0)  then ms.UserID else @UserID end )        
   -- OR        
   --  (@FilterBy not in(1,2,3) and 1=1))      
      
      
    
  --------------------------/*Changes for multiple UserIDs*/-------------------    
 AND (    
    @UserIDs IS NULL     
    OR LTRIM(RTRIM(@UserIDs)) = ''     
  OR ((@FilterBy = 2 AND     
      ((RUT.AccountManager IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))     
       OR (RUT.SDMID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))))    
     OR (@FilterBy = 3 AND RUT.SDMID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))   
	 
     OR (@FilterBy = 1 AND RUT.TeamLead IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))    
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
    WHEN @OrderBy = 'RequirementCode'        
     AND @SortBy = 0        
     THEN RM.RequirementCode        
    END ASC        
   ,CASE         
    WHEN @OrderBy = 'RequirementCode'        
     AND @SortBy = 1        
     THEN RM.RequirementCode        
    END DESC        
   ,CASE         
    WHEN @OrderBy = 'CandidateName'        
     AND @SortBy = 0        
     THEN CM.FirstName        
    END ASC        
   ,CASE         
    WHEN @OrderBy = 'CandidateName'        
     AND @SortBy = 1        
     THEN CM.FirstName        
    END DESC         
   ,CASE         
    WHEN @OrderBy = 'client'        
     AND @SortBy = 0        
     THEN ClM.ClientName        
    END ASC        
   ,CASE         
    WHEN @OrderBy = 'client'        
     AND @SortBy = 1        
     THEN ClM.ClientName        
    END DESC          
   ,CASE         
    WHEN @OrderBy = 'CreatedDate'        
     AND @SortBy = 0        
     THEN RD.CreatedDate        
    END ASC        
   ,CASE         
    WHEN @OrderBy = 'CreatedDate'        
     AND @SortBy = 1        
     THEN RD.CreatedDate        
    END DESC        
           
   ,CASE         
    WHEN @OrderBy = 'StartDate'        
     AND @SortBy = 0        
     THEN im.InterviewDateTime        
    END ASC        
   ,CASE         
    WHEN @OrderBy = 'StartDate'        
     AND @SortBy = 1        
     THEN im.InterviewDateTime        
    END DESC        
     ,CASE  WHEN @OrderBy = 'VendorManager'  AND @SortBy = 0 THEN CPM.ClientPortalName  END ASC 
	 ,CASE  WHEN @OrderBy = 'VendorManager'  AND @SortBy = 1 THEN CPM.ClientPortalName  END DESC 
 
	  ,CASE  WHEN @OrderBy = 'User'  AND @SortBy = 0 THEN userAM.DisplayUserName  END ASC 
	 ,CASE  WHEN @OrderBy = 'User'  AND @SortBy = 1 THEN userAM.DisplayUserName  END DESC
	 
	 ,CASE  
    WHEN @OrderBy = 'HiringManager' AND @SortBy = 0  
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
	  
          
            
           
            
            
   OFFSET @firstRecord Rows        
        
  FETCH NEXT @pageSize ROWS ONLY;        
        
  SET NOCOUNT OFF        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

