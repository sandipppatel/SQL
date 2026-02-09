CREATE PROCEDURE  [Usp_Report_RequirementStatistics] 
 
/*
--	Author	 : Sandip Patel
--	Created On : 30-09-2015
--	Decription : Report summsry of Requirement Statistics...
--	Parameters : Exec Usp_Report_RequirementStatistics 1, 100, 147, '2010-07-01 00:00:00', '2015-09-01 00:00:00'
		Exec Usp_Report_RequirementStatistics 1, 2000, 0, '2016-05-01 00:00:00', '2016-05-31 00:00:00'
 */

--Declare	
@PageNo          INT      = 1,
@PageSize        INT      = 20,
@ClientID        INT      = 0,
@ClientAccountID INT      = 0, -- Added by Nehal 
@StartDate       DATETIME = NULL, --'2017-05-04 00:00:00.000'
@EndDate         DATETIME = NULL -- '2017-05-05 00:00:00.000'
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @firstRecord INT;
             IF @ClientID IS NULL
                 BEGIN
                     SET @ClientID = 0;
                 END;
             IF @ClientAccountID IS NULL
                 BEGIN
                     SET @ClientAccountID = 0;
                 END;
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
              [Concluded]     INT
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
              [Concluded]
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
                                        AND (Ss.ActionID NOT IN(8, 9, 10))
                                   THEN 1
                                   ELSE 0
                               END) AS Shortlisted,
                           SUM(CASE
                                   WHEN SS.ActionID >= 5
                                        AND MS.ActionTaken = 5
                                        AND SS.ActionID NOT IN(8, 9, 10)
                    AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate
                                   THEN 1
                                   ELSE 0
                               END) AS Interview,
                           SUM(CASE
                                   WHEN MS.ActionTaken = 6
                                        AND (Ss.ActionID NOT IN(8, 9, 10))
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
                               END) AS [Concluded]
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
                    GROUP BY S.RequirementID;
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
                    RM.RequirementCode,
                    isnull(ram.CityName, '') AS CityName,
                    isnull(ram.StateName, '') AS StateName,
                    isnull(ram.RegionName, '') AS RegionName,
                    CM.ClientName,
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
                    TeamLead = UTL.DisplayUserName,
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
					MSP.MSPName
					,ServiceDeliveryManager= USDM.DisplayUserName
					,BDM = BDMUM.DisplayUserName
					,ISNULL(CM.IndustryLevel,'') as IndustryLevel
					,ISNULL(PCM.PriorityCategoryName,'') as PriorityCategoryName
					,ISNULL(CientPortal.ClientPortalName,'') as ClientPortalName
					,isnull(club.ClubName,'')as ClubName
					,CreatedTime=Convert(varchar,RM.CreatedDate,108)
             FROM #TResult TM
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
                  INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                  INNER JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID
                  LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
                  LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
				  LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
				  LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID
				  LEFT JOIN UserMaster BDMUM WITH(NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID
                  LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  LEFT OUTER JOIN CategoryMaster CCM WITH (NOLOCK) ON CCM.CategoryID = RM.CategoryID
                  LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
                  LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
				  LEFT OUTER JOIN MSPMaster MSP WITH (NOLOCK) ON MSP.MSPMasterID = CM.MSPMasterID
                  LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID
                  LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID
                  LEFT JOIN [vw_AddressDetail] ram WITH (NOLOCK) ON ram.AddressID = rl.AddressID
				  LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
				  LEFT JOIN RequirementVMSManager RVM  WITH(NOLOCK)			on RVM.RequirementID=RM.RequirementID
				  LEFT JOIN ClientContactTxn CCT  WITH(NOLOCK)				on CCT.ClientContactTxnID=RVM.ClientContactTxnID
				  LEFT JOIN ClientPortalMaster CientPortal  WITH(NOLOCK) ON CientPortal.ClientPortalID=CM.ClientPortalID
				  LEFT JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID= CCM.ClubID
				  LEFT JOIN PriorityCategoryMaster PCM WITH(NOLOCK) ON PCM.PriorityCategoryID= CM.PriorityCategoryID
             WHERE RM.ClientID<>110
			 AND ((@ClientID = 0 AND RM.ClientID <> 110)
                   OR (@ClientID <> 0
                       AND RM.ClientID = @ClientID))
                  AND ((@ClientAccountID <> 0
                        AND CM.ClientAccountTypeID = @ClientAccountID)
                       OR (@ClientAccountID = 0
                           AND 1 = 1)) --and Rm.RequirementID= 32756
						 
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

