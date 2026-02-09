
CREATE PROCEDURE [dbo].[Beta_usp_AccountManager_FollowUp_Hired_Export]      
-- Author  : Haresh Kyada      
-- Updated On : 07/11/2019      
-- Description : Retrive the Acount Manager Work details.      
-- Parameteres : Exec [Beta_usp_AccountManager_FollowUp_Hired_Export] 1,50,0,235,'01/01/2019','31/12/2019','StartDate',1,1      
-- Dev :  11 - SDM 12-Sr SDM   27-Ass SDM        
-- Production : 11 - SDM 12-Sr SDM   28-Ass SDM      
-- SAndip Patel. --- Retrive the Acount Manager Work details.      
/*  
Update History :      
 ---------------------------------------------------------------------      
 | Date   | Author  | Description      |      
 |---------------|---------------|-----------------------------------|        
 | 10/14/2025 | Aravindhan  | Workspace filter changes   |     
     
 ---------------------------------------------------------------------   
  */    
      
@PageNo INT = 1      
,@PageSize INT = 10      
,@ClientIDs VARCHAR(MAX)     
,@UserIDs VARCHAR(MAX)    
,@StartDate DATETIME = NULL      
,@EndDate DATETIME = NULL      
,@OrderBy VARCHAR(50) = 'StartDate'      
,@SortBy BIT = 1 --Asc=0 ,desc=1      
,@CompanyID TINYINT=NULL      
,@LogInUserID INT=0    
,@VMManagerIDs VARCHAR(Max)    
AS      
BEGIN      
 BEGIN TRY      
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON      
      
  DECLARE @Inhouse INT =0      
  DECLARE @InHouseClientID INT=110      
        
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
   inner join UserPermission UM WITH(NOLOCK)      
    ON UM.PermissionID=P.PermissionID       
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID      
      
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
   ,CM.Email      
   ,CM.Home      
   ,CM.Mobile      
   ,CM.Work      
   ,ConsultantAddress=CADD.BaseAddress         
   ,RequirementCode      
   ,WorkLocation=RADD.BaseAddress      
   ,ClientName      
   ,cctx.ClientContactName      
   ,JTM.JobTitleText      
   ,AccountManagerName=userAM.DisplayUserName      
   ,OAM.PayRateToCandidate      
   ,OAM.BillRateFromClient      
   ,PT.PayRateTypeText       
   ,HSM.HiringStatusText      
   ,EmploymentStartDate=FORMAT(ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate), 'MM/dd/yyyy')      
   ,TotalCount=COUNT(0) OVER()      
   ,FollowUpStageID=2--Hired      
   ,followup.[InterviewSchedule]      
   ,followup.[PreInterview]      
   ,followup.[PostInterview]      
   ,followup.[CandidateFollowup]      
   ,followup.[ClientFollowup]      
   ,followup.[FirstdayofJob]      
   ,followup.[FirstweekFriday]      
   ,followup.[MeetingwithConsultants]      
   ,RM.JobTypeID as JobTypeID      
   ,CCT.ClientContactName VMManager     
 ,HiringManagerName = (SELECT TOP 1  ClientHiringManagerName     
         FROM ClientHiringManagerMaster CHM      
                               LEFT JOIN RequirementHiringManagerTxn RHTxn  WITH (NOLOCK) ON RHTxn.ClientHiringManagerID =  CHM.ClientHiringManagerID                   
                              WHERE RequirementID = RM.RequirementID)   
  FROM dbo.Selection S WITH (NOLOCK)      
  INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK)       
   ON SS.SelectionID = S.SelectionID      
  INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK)       
   ON S.SelectionID = MS.SelectionID      
  INNER JOIN CandidateMaster CM WITH (NOLOCK)       
   ON S.CandidateID= CM.CandidateID      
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
  LEFT JOIN RequirementVMSManager rvm WITH(NOLOCK)      
   ON rm.RequirementID=rvm.RequirementID      
  LEFT JOIN ClientContactTxn cctx WITH(NOLOCK)      
   ON cctx.ClientContactTxnID=rvm.ClientContactTxnID      
      
   INNER JOIN dbo.OfferAcceptedTxn OAT WITH (NOLOCK)       
   ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
  INNER JOIN dbo.OfferAcceptedMaster OAM WITH (NOLOCK)       
   ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
  INNER JOIN PayRateTypeMaster PT WITH (NOLOCK)       
   ON PT.PayRateTypeID= OAM.PayRateTypeID      
  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)       
   ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)       
   ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
  LEFT JOIN Employment E  WITH (NOLOCK)       
   ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
  INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)      
   ON HSM.HiringStatusID=OAM.HiringStatusID      
  LEFT JOIN      
    (      
    SELECT  t3.SelectionID,      
   ISNULL([Interview Schedule],null) [InterviewSchedule],      
   ISNULL([Pre Interview],null) [PreInterview],      
   ISNULL([Post Interview],null) [PostInterview],      
   ISNULL([Candidate Follow-up],null) [CandidateFollowup],      
   ISNULL([Client Follow-up],null) [ClientFollowup],      
   ISNULL([First day of Job],null) [FirstdayofJob],      
   ISNULL([First week Friday],null) [FirstweekFriday],      
   ISNULL([Meeting with Consultants],null) [MeetingwithConsultants]      
                    FROM      
          (      
               SELECT Distinct cd1.SelectionID,  Stuff(  (Select ', ' + CONCAT(CAST(       
            CASE  WHEN  CAST(IsFollowUp as varchar(5)) = '0'       
           then 'No' WHEN CAST(IsFollowUp as varchar(5)) = '1' then 'Yes'      
                ELSE       
           ISNULL(CAST(IsFollowUp as varchar(5)) ,'') END       
        AS varchar(5)),' : ', ISNULL(Comment ,''))        
             from CandidateFollowUp cd       
           inner join FollowUpTypeMaster dd on dd.FollowUpTypeID=cd.FollowUpTypeID      
           and dd.FollowUpStageID=2      
           AND dd.FollowUpTypeText = dd1.FollowUpTypeText         
           AND cd.SelectionID = cd1.SelectionID  FOR XML PATH('')),1,1,'') Comment      
           , dd1.FollowUpTypeText  from CandidateFollowUp cd1       
           inner join FollowUpTypeMaster dd1 on dd1.FollowUpTypeID=cd1.FollowUpTypeID      
           and dd1.FollowUpStageID=2      
          ) AS t1 PIVOT(MIN(Comment) FOR FollowUpTypeText IN([Interview Schedule],      
        [Pre Interview],      
        [Post Interview],      
        [Candidate Follow-up],      
        [Client Follow-up],      
        [First day of Job],      
        [First week Friday],      
        [Meeting with Consultants]))t3      
          
    )followup ON followup.SelectionID = ss.SelectionID     
 LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientID = CLM.ClientID  AND CCT.IsPrimary = 1  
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
   AND SS.ActionID = 7      
   AND Ms.ActionTaken = 7      
   AND OAM.HiringStatusID = 2      
   AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate      
   --------------------------/*Changes for multiple UserIDs begins*/-------------------      
   AND (      
    @ClientIDs IS NULL       
    OR LTRIM(RTRIM(@ClientIDs)) = ''       
    OR RM.ClientID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ClientIDs, ','))      
 )    
 AND (      
    @UserIDs IS NULL       
    OR LTRIM(RTRIM(@UserIDs)) = ''       
  OR ((@FilterBy = 2 AND       
      ((RUT.AccountManager IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))       
       OR (RUT.SDMID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))))      
     OR (@FilterBy = 3 AND RUT.SDMID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))      
     OR (@FilterBy = 1 AND ms.UserID IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))     
   OR (@FilterBy = 1 AND RUT.RecruitingManager IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))   
    OR (@FilterBy = 1 AND RUT.RecruitingLead IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@UserIDs, ',')))     
     OR (@FilterBy NOT IN (1, 2, 3) AND 1=1))      
  )      
      --------------------------/*Changes for multiple UserIDs  ends */-------------------      
    AND ((@Inhouse>0 AND 1=1)      
        OR( @Inhouse=0 AND       
        (RM.ClientID<>@InHouseClientID      
        OR (RM.RequirementID IN (      
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID      
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)      
        ))))       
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
    WHEN @OrderBy = 'StartDate'      
     AND @SortBy = 0      
     THEN ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)      
    END ASC      
   ,CASE       
    WHEN @OrderBy = 'StartDate'      
     AND @SortBy = 1      
     THEN ISNULL(e.EmploymentStartDate,oam.OfferAcceptedStartDate)      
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
     ,CASE  WHEN @OrderBy = 'User'  AND @SortBy = 0 THEN userAM.DisplayUserName  END ASC     
    ,CASE  WHEN @OrderBy = 'User'  AND @SortBy = 1 THEN userAM.DisplayUserName  END DESC             
   OFFSET @firstRecord Rows      
      
  FETCH NEXT @pageSize ROWS ONLY;      
      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

