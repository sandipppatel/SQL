
CREATE PROCEDURE [Beta_Usp_Report_RequirementStatistics]     
/*    
-- Author  : Shailesh Desai    
-- Created On : 25-DEC-2019    
-- Decription : Report summary of Requirement Statistics...    
-- Parameters : Exec Beta_Usp_Report_RequirementStatistics 1, 100, 147, '2010-07-01 00:00:00', '2015-09-01 00:00:00'    
  Exec Beta_Usp_Report_RequirementStatistics 1, 2000, 0, '2016-05-01 00:00:00', '2016-05-31 00:00:00'    
    
    
--Updated By Sweta Rana    
--Date : 10-02-2021    
--Added Industry Level to Select from ClientMaster    
 */    
----------------------------------------------------------------------------------------------------    
--Update History :-    
------------------------------------------------------------------------------------------------------    
--SrNo. UpdatedDate           UpdatedBy            Description    
--1.    22-Aug-2023     Kruti tur            Added ClientID, job type & contract type in sp, cab - 9792    
--2. 25-SEPT-2023    Shailesh Desai    Added InterviewReceived,InterviewScheduled,InterviewCompleted - CAB ID 9814    
--3. 12-FEB-2024        Shailesh Desai    Added RecruitingManager,RecruitingLead - CAB ID 9201    
--4. 04-APR-2024        Shailesh Desai    Added DirectorServiceDelivery - CAB ID 10382    
--5. 12-Dec-2024        Sunil Jadhav      Added RequirementDuration in final result   
--6. 18-Dec-2024        Shailesh Desai    Bug Fixing CAB ID : 10901   
--7. 25-March-2025      Shailesh Desai    Adding Company ID Filter for Requirement
    
----------------------------------------------------------------------------------------------------    
--Declare     
@PageNo          INT      = 1,    
@PageSize        INT      = 20,    
@ClientIDs VARCHAR(2000)=NULL,    
@ClientAccountID INT      = 0,     
@StartDate       DATETIME = NULL, --'2017-05-04 00:00:00.000'    
@EndDate         DATETIME = NULL, -- '2017-05-05 00:00:00.000'    
@UserID INT = 0,    
@CompanyID TINYINT=0,    
@LogInUserID INT=0    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             DECLARE @firstRecord INT;    
    DECLARE @Inhouse INT =0    
    DECLARE @InHouseClientID INT=110    
      
    SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)     
     inner join UserPermission UM WITH(NOLOCK)    
      ON UM.PermissionID=P.PermissionID     
    WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID    
    
    DECLARE @IsClient INT=0    
             IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')    
    BEGIN    
     SET @IsClient = 1;    
    END    
             IF @ClientAccountID IS NULL    
                 BEGIN    
                     SET @ClientAccountID = 0;    
                 END;    
    
   IF @UserID IS NULL    
    BEGIN    
     SET @UserID = 0    
    END    
             IF @PageSize IS NULL    
                 SET @PageSize = 20;    
             SET @firstRecord = (@pageNo - 1) * @pageSize;    
             IF @StartDate IS NULL    
                 BEGIN    
                     SET @StartDate = DATEADD(month, -6, GETDATE());    
                 END;    
             IF @EndDate IS NULL    
                 BEGIN    
                     SET @EndDate = GETDATE();    
                 END;    
             IF OBJECT_ID('tempdb..#TResult') IS NOT NULL    
                 BEGIN    
                     DROP TABLE #TResult;    
                 END;    
             CREATE TABLE #TResult    
             (RequirementID   INT,    
              Assessment      INT,    
              Prospective     INT,    
              ReadyToSubmit   INT,    
              Submission      INT,    
              Shortlisted     INT,    
              Interview       INT,    
              [OfferReceived] INT,    
              [OfferAccepted] INT,    
              Hired           INT,    
              NotSubmitted    INT,    
              Rejected        INT,    
              Withdraw        INT,    
              [Concluded]     INT,    
     InterviewReceived INT,    
     InterviewScheduled INT,    
     InterviewCompleted INT    
             );    
  INSERT INTO #TResult    
             (RequirementID,    
              Assessment,    
              Prospective,    
              ReadyToSubmit,    
              Submission,    
              Shortlisted,    
              Interview,    
              [OfferReceived],    
              [OfferAccepted],    
              Hired,    
              NotSubmitted,    
              Rejected,    
              Withdraw,    
              [Concluded],    
     InterviewReceived,    
     InterviewScheduled,    
     InterviewCompleted    
             )    
                    SELECT S.RequirementID,    
                           SUM(CASE    
                                   WHEN Ms.ActionTaken = 1    
                                   THEN 1    
                                   ELSE 0    
                          END) AS Assessment,    
                           SUM(CASE    
                                   WHEN Ms.ActionTaken = 2    
                                   THEN 1    
                                   ELSE 0    
                               END) AS Prospective,    
                           SUM(CASE    
                                   WHEN SS.ActionID = 3    
                                        AND SM.SubmissionStatus = 1    
                                   THEN 1    
                                   ELSE 0    
                               END) AS ReadyToSubmit,    
                           SUM(CASE    
                                   WHEN Ms.ActionTaken = 3    
                                        AND SS.ActionID >= 3    
                                        AND SM.SubmissionStatus = 2    
                                   THEN 1    
                                   ELSE 0    
                               END) AS Submission,    
                           SUM(CASE    
                                   WHEN MS.ActionTaken = 4    
                                        AND SS.ActionID >= 4    
                                        --AND (Ss.ActionID NOT IN(8, 9, 10))    
                                   THEN 1    
                                   ELSE 0    
                               END) AS Shortlisted,    
                           SUM(CASE    
                                   WHEN SS.ActionID >= 5    
                                        AND MS.ActionTaken = 5    
                                        --AND SS.ActionID NOT IN(8, 9, 10)    
                    AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate    
                                   THEN 1    
                                   ELSE 0    
                               END) AS Interview,    
                           SUM(CASE    
                                   WHEN MS.ActionTaken = 6    
                                        --AND (Ss.ActionID NOT IN(8, 9, 10))    
                                   THEN 1    
                                   ELSE 0    
                               END) AS [OfferReceived],    
                           SUM(CASE    
                                   WHEN SS.ActionID = 7    
                                        AND Ms.actionTaken = 7    
                                        AND OAM.HiringStatusID = 1    
                                        AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate    
                                   THEN 1    
                                   ELSE 0    
                               END) AS [OfferAccepted],    
                           SUM(CASE    
                                   WHEN SS.ActionID = 7    
                                        AND Ms.actionTaken = 7    
                                        AND OAM.HiringStatusID = 2    
                                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate    
                                   THEN 1    
                                   ELSE 0    
                               END) AS [Hired],    
                 SUM(CASE    
                                   WHEN SS.ActionID >= 8    
                                        AND MS.ActionTaken = 8    
                                   THEN 1    
                                   ELSE 0    
                               END) AS NotSubmitted,    
                           SUM(CASE    
                                   WHEN SS.ActionID >= 9    
            AND MS.ActionTaken = 9    
                                   THEN 1    
                                   ELSE 0    
                               END) AS Rejected,    
                           SUM(CASE    
                                   WHEN SS.ActionID >= 10    
                               AND MS.ActionTaken = 10    
                                   THEN 1    
                                   ELSE 0    
                               END) AS Withdraw,    
       SUM(CASE    
                                   WHEN SS.ActionID = 7    
                                        AND Ms.actionTaken = 7    
                                        AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)    
                                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate    
                                   THEN 1    
                                   ELSE 0    
                               END) AS [Concluded],    
          SUM(CASE    
                                   WHEN SS.ActionID >= 5 AND MS.ActionTaken = 5    
                    AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate    
                                   THEN 1    
                                   ELSE 0    
                               END) AS InterviewReceived,    
          SUM(CASE    
                                   WHEN SS.ActionID >= 5 AND MS.ActionTaken = 5 AND IM.InterviewResultID  = 1    
                    AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate    
                                   THEN 1    
                                   ELSE 0    
                               END) AS InterviewScheduled,    
          SUM(CASE    
                                   WHEN SS.ActionID >= 5 AND MS.ActionTaken = 5 AND IM.InterviewResultID  = 3    
                    AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate    
                                   THEN 1    
                                   ELSE 0    
                               END) AS InterviewCompleted    
                    FROM dbo.Selection AS S WITH (NOLOCK)    
                         INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
                         INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID    
                         LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID    
                         LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID    
                         LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
                         LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                         LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID    
                         LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID    
                         LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
                         LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
                         LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
       INNER JOIN RequirementMaster RM WITH(NOLOCK)  on RM.RequirementID=S.RequirementID    
                    WHERE((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate)    
                          OR (SS.ActionID = 7    
                              AND Ms.actionTaken = 7    
                              AND OAM.HiringStatusID = 1    
                              AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)    
                          OR (SS.ActionID >= 5    
                              AND MS.ActionTaken = 5    
                              AND SS.ActionID NOT IN(8, 9, 10)    
                    AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate)    
                         OR (SS.ActionID = 7    
                             AND Ms.actionTaken = 7    
                    AND OAM.HiringStatusID = 2    
                             AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate))    
     AND ((@Inhouse>0 AND 1=1)    
        OR( @Inhouse=0 AND     
        (RM.ClientID<>@InHouseClientID    
        OR (RM.RequirementID IN (    
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LoginUserID AND a.IsRequirementAssignedActive=1)    
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LoginUserID    
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LoginUserID)    
        ))))
		AND RM.CompanyID=@CompanyID
                    GROUP BY S.RequirementID;    
    
  Insert into #TResult(RequirementID,    
              Assessment,    
              Prospective,    
              ReadyToSubmit,    
              Submission,    
              Shortlisted,    
              Interview,    
              [OfferReceived],    
              [OfferAccepted],    
              Hired,    
              NotSubmitted,    
              Rejected,    
              Withdraw,    
              [Concluded],    
     InterviewReceived,    
     InterviewScheduled,    
     InterviewCompleted    
             )    
   SELECT RM.requirementID,      
      0 as Assessment,    
      0 as Prospective,    
      0 as ReadyToSubmit,    
      0 as Submission,    
      0 as Shortlisted,    
      0 as Interview,    
      0 as OfferReceived,    
      0 as OfferAccepted,    
      0 as Hired,    
      0 as NotSubmitted,    
      0 as Rejected,    
      0 as Withdraw,    
      0 as Concluded,    
      0 as InterviewReceived,    
      0 as InterviewScheduled,    
      0 as InterviewCompleted    
    FROM RequirementMaster RM WITH(NOLOCK)    
    WHERE  CAST(RM.CreatedDate AS DATE)     
    BETWEEN @StartDate AND @EndDate      
    AND RM.CompanyID=@CompanyID     
    AND NOT EXISTS (select requirementID FROM #TResult WHERE RequirementID=RM.requirementID)    
      
    
             SELECT RM.RequirementID,    
                    Assessment,    
                    Prospective,    
                    ReadyToSubmit,    
                    Submission,    
                    Shortlisted,    
                    Interview,    
                    [OfferReceived],    
                    [OfferAccepted],    
                    Hired,    
                    NotSubmitted,    
                    Rejected,    
                    Withdraw,    
                    [Concluded],    
     InterviewReceived,    
     InterviewScheduled,    
     InterviewCompleted,    
                    RM.RequirementCode,    
     RM.RequirementDuration,    
                    isnull(ram.CityName, '') AS CityName,    
                    isnull(ram.StateName, '') AS StateName,    
                    isnull(ram.RegionName, '') AS RegionName,    
                    CM.ClientName,    
     CM.ClientID,    
                    --,Replace(Replace(JTM.JobTitleText,char(13),space(1)),char(9),'') JobTitleText ---     
                    JTM.JobTitleText,    
                    CCM.CategoryName,    
                    SM.StatusName,    
                    RM.PositionsOpened,    
                    RM.Slots,    
                    CASE    
                        WHEN PositionsOpened = 0    
                        THEN CASE    
                                 WHEN Slots = 0    
                                 THEN 0    
                                 ELSE Slots    
                             END    
                        ELSE CASE    
                                 WHEN Slots = 0    
                                 THEN PositionsOpened    
                                 ELSE(PositionsOpened * Slots)    
                             END    
                    END AS TotalPS,    
      ISNULL(RD.CreatedDate, RM.CreatedDate) AS CreatedDate,    
                    AccountManager = UAM.DisplayUserName,    
     ServiceDeliveryManager= USDM.DisplayUserName,    
     BDM = BDMUM.DisplayUserName,    
                    TeamLead = UTL.DisplayUserName,    
     RecruitingManager = URM.DisplayUserName,    
     RecruitingLead = URL.DisplayUserName,    
     DirectorServiceDelivery = UDSD.DisplayUserName,    
     VMSManager=CCT.ClientContactName,    
      (    
       SELECT COUNT(0)    
       FROM [vw_EmailReceiveFromSvcRequirement] WITH (NOLOCK)    
       WHERE RequirementID = RM.RequirementID    
      ) AS InBox,    
      (    
       SELECT COUNT(0)    
       FROM [vw_EmailToCandidate] WITH (NOLOCK)    
       WHERE RequirementID = RM.RequirementID    
      ) AS OutBox,    
      (    
       SELECT COUNT(0)    
       FROM CandidateCallConversationTxn WITH (NOLOCK)    
       WHERE RequirementID = RM.RequirementID    
      ) AS CallCount,    
                    COUNT(1) OVER() AS TotalCount,    
                    RR.BillRateFromClient,    
                    RR.PayRateToCandidate,    
                    PRM.PayRateTypeText AS PayRateType,    
     RCD.RequirementClientCategory AS ClientCategory,    
     MSP.MSPName,    
     Comments = (SELECT STUFF((Select '-->' + Comment from RequirementStatusCommentTxn RSCT WITH(NOLOCK)    
        Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = RSCT.RequirementID    
        WHERE RSCT.RequirementID = TM.RequirementID    
        ORDER BY RSCT.RequirementID DESC    
        FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0)))    
     --,ISNULL(CM.IndustryLevel,'') as IndustryLevel    
  ,ISNULL(ITM.IndustryTypeName,'')as IndustryLevel--CAB: 10901  
     ,ISNULL(PCM.PriorityCategoryName,'') as PriorityCategoryName    
     ,ISNULL(CientPortal.ClientPortalName,'') as ClientPortalName    
     ,isnull(club.ClubName,'')as ClubName    
     ,CreatedTime=Convert(varchar,RM.CreatedDate,108)     
     ,ModifiedDate=Convert(varchar,RM.ModifiedDate,108)     
     ,ModifiedTime=Convert(varchar,RM.ModifiedDate,108)     
     ,JobTypeName = jm.JobTypeText     
     ,ContractTypeNames =  (     
          SELECT STUFF(     
                                     (     
                                         SELECT ', '+ContractTypeText     
                                          FROM ContractTypeMaster ctm WITH(NOLOCK)     
            INNER JOIN RequirementContractTypeTxn rctt WITH(NOLOCK) on rctt.ContractTypeID = ctm.ContractTypeID     
            WHERE rctt.RequirementID = RM.RequirementID      
                                         FOR XML PATH('')     
                                     ), 1, 1, '')     
          )    
     ,PrimaryRecruiter = (SELECT TOP(1) UM.DisplayUserName from RequirementAssignTxn RAT WITH (NOLOCK)  
           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAT.UserID   
           WHERE RAT.RequirementID = RM.RequirementID AND RAT.IsPrimary = 1 AND IsRequirementAssignedActive=1) --CAB: 10901  
     ,SecondaryRecruiter = (SELECT TOP(1) UM.DisplayUserName from RequirementAssignTxn RAT WITH (NOLOCK)  
           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAT.UserID   
           WHERE RAT.RequirementID = RM.RequirementID AND RAT.IsPrimary = 0 AND IsRequirementAssignedActive = 1  
           ORDER BY RequirementAssignID ASC)--CAB: 10901    
                ,RM.RequirementDuration    
             FROM #TResult TM    
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID    
      INNER JOIN JobTypeMaster jm WITH(NOLOCK) on jm.JobTypeID = RM.JobTypeID    
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID    
                  LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID    
                  INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID    
                  INNER JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID    
                  LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager    
                  LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead    
      LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID    
      LEFT OUTER JOIN UserMaster URM WITH (NOLOCK) ON URM.UserID = rmTxn.RecruitingManager    
      LEFT OUTER JOIN UserMaster URL WITH (NOLOCK) ON URL.UserID = rmTxn.RecruitingLead    
      LEFT OUTER JOIN UserMaster UDSD WITH (NOLOCK) ON UDSD.UserID = rmTxn.DSDID          
      LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID    
      LEFT JOIN UserMaster BDMUM WITH(NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID    
                  LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
                  LEFT OUTER JOIN CategoryMaster CCM WITH (NOLOCK) ON CCM.CategoryID = RM.CategoryID    
                  LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID    
                  LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID    
                  LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID    
      LEFT OUTER JOIN IndustryTypeMaster ITM WITH (NOLOCK) ON ITM.IndustryTypeID = CM.IndustryTypeID -- CAB: 10901  
      LEFT OUTER JOIN MSPMaster MSP WITH (NOLOCK) ON MSP.MSPMasterID = CM.MSPMasterID    
                  LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID    
                  LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID    
                  LEFT JOIN [vw_AddressDetail] ram WITH (NOLOCK) ON ram.AddressID = rl.AddressID    
      LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID    
      LEFT JOIN RequirementVMSManager RVM  WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID    
      LEFT JOIN ClientContactTxn CCT  WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID    
      LEFT JOIN PriorityCategoryMaster PCM  WITH(NOLOCK) ON PCM.PriorityCategoryID=CM.PriorityCategoryID    
      LEFT JOIN ClientPortalMaster CientPortal  WITH(NOLOCK) ON CientPortal.ClientPortalID=CM.ClientPortalID          
      left join ClubMaster club with(nolock)  on club.ClubID=CCM.ClubID    
             WHERE     
    ((@IsClient=0 AND 1 = 1)     
      OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))    
    AND ((@ClientAccountID <> 0    
                        AND CM.ClientAccountTypeID = @ClientAccountID)    
                       OR (@ClientAccountID = 0    
                           AND 1 = 1))    
     AND ((@UserID <> 0  AND ((UAM.UserID = @UserID OR USDM.UserID = @UserID OR BDMUM.UserID = @UserID))) OR (@UserID = 0 AND 1 = 1))    
           
             ORDER BY RM.RequirementID DESC    
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY; --Option(Recompile);    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             IF(@@ERROR <> 0)    
                 BEGIN    
                     EXEC uspErrorHandling;    
                 END;    
         END CATCH;    
     END;

GO

