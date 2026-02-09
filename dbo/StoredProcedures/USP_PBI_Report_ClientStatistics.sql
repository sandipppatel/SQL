CREATE PROCEDURE [USP_PBI_Report_ClientStatistics]
/*
--	Author	 : Sandip Patel
--	Created On : 19 aug 2019
--	Decription : Power BI Report of Monthly Requirement Statistics...
--	Parameters : Exec USP_PBI_Report_ClientStatistics
 */
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;



IF OBJECT_ID('tempdb..#MonthlyStatistics') IS NOT NULL
BEGIN
	DROP TABLE #MonthlyStatistics
END
		
    CREATE TABLE #MonthlyStatistics
	( MonthlyStatisticsSummaryID INT IDENTITY(1,1) NOT NULL,
	   RequirementID INT ,	Assessment INT, 	Prospective INT,	ReadyToSubmit INT,	Submission INT,	Shortlisted INT,	Interview INT,	OfferReceived INT,
	   OfferAccepted INT,	Hired INT,	NotSubmitted INT,	Rejected INT,	Withdraw INT,	Concluded INT,	ActiveHeadCount INT,	RequirementCode varchar(250),	
	   CityName varchar(250),	StateName varchar(250),	RegionName varchar(250),	ClientName varchar(2050),	JobTitleText varchar(250),	CategoryName varchar(250),	
	   StatusName varchar(250),	PositionsOpened int,	Slots int,	TotalPS int,	CreatedDate Date,	AccountManager Varchar(250),	TeamLead Varchar(250), 	
	   InBox INT,	OutBox INT, 	CallCount	INT, TotalCount INT, 	BillRateFromClient DECIMAL(8,2),	PayRateToCandidate DECIMAL(8,2),	PayRateType Varchar(250),  	
	   ClientCategory  Varchar(2050), 	MSPName Varchar(250), 	Longitude DECIMAL(9,6),	Latitude DECIMAL(9,6),	CountryName Varchar(250),	StartDate DATE, 	EndDate DATE,
	   CONSTRAINT [PK_MonthlyStatis] PRIMARY KEY CLUSTERED 
	   (
		   MonthlyStatisticsSummaryID DESC
	   )WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
	   ) ON [PRIMARY]


 



--DECLARE @MonthNum INT =  MONTH(GETDATE())-1;  ----- 0 
--WHILE @MonthNum  <  MONTH(GETDATE())   ------- 12 
--BEGIN

Declare	
@PageNo          INT      = 1,
@PageSize        INT      = 20000000,
@YearNum		  VARCHAR(5)= CAST(YEAR(GETDATE()) AS VARCHAR(4)),
@ClientAccountID INT      = 0,  
@StartDate       DATETIME =  CAST(GETDATE() AS DATE),
@EndDate         DATETIME =  CAST(GETDATE() AS DATE)

--Select @StartDate =  DATEADD(month,@MonthNum, DATEADD(MONTH, DATEDIFF(MONTH, 1, '1/1/' + @YearNum), 0))  
--Select @EndDate =  DATEADD(month,@MonthNum + 1, DATEADD(MONTH, DATEDIFF(MONTH, 1, '1/1/' + @YearNum), -1))  

	   --select  @StartDate , @EndDate 


             DECLARE @firstRecord INT;
			 DECLARE @Inhouse INT =0
			 DECLARE @InHouseClientID INT=110
		
			 SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
					inner join UserPermission UM WITH(NOLOCK)
						ON UM.PermissionID=P.PermissionID 
				WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=55


             IF @ClientAccountID IS NULL
                 BEGIN
                     SET @ClientAccountID = 0;
                 END;
             IF @PageSize IS NULL
                 SET @PageSize = 20;
             SET @firstRecord = (@pageNo - 1) * @pageSize;
              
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
										--AND (Ss.ActionID NOT IN(8, 9, 10))
                                   THEN 1
                                   ELSE 0
                               END) AS Shortlisted,
                           SUM(CASE
                                   WHEN SS.ActionID >= 5
                                        AND MS.ActionTaken = 5
                                        AND SS.ActionID NOT IN(8, 9, 10)
										--AND IM.InterviewResultID = 1
										--AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate
										AND CAST( MS.ActionTakenDate AS DATE) 
											BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
												AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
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
						 INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
						 --LEFT OUTER JOIN (			
							--	SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							--		ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							--		FROM EmploymentEnd  WITH(NOLOCK)
							--) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
     --               WHERE((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate)
     --                     OR (SS.ActionID = 7
     --                         AND Ms.actionTaken = 7
     --                         AND OAM.HiringStatusID = 1
     --                         AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)
     --                     OR (SS.ActionID >= 5
     --                         AND MS.ActionTaken = 5
     --                         AND SS.ActionID NOT IN(8, 9, 10)
					--	AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate)
     --                    OR (SS.ActionID = 7
     --                        AND Ms.actionTaken = 7
     --                        AND OAM.HiringStatusID = 2
     --                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate)
					--OR (EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					--	  AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate))
					 WHERE((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate)
                          OR (SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 1
                              AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)
                          OR (SS.ActionID >= 5
                              AND MS.ActionTaken = 5
                              AND SS.ActionID NOT IN(8, 9, 10)
							--AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate
								AND CAST( MS.ActionTakenDate AS DATE) 
									BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
										AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
							  AND Ms.CompanyID = 1
							  )
                         OR (SS.ActionID = 7
                             AND Ms.actionTaken = 7
                             AND OAM.HiringStatusID = 2
                             AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate))
					AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = 55 AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= 55
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= 55)
								))))
                    GROUP BY S.RequirementID;

		INSERT INTO #MonthlyStatistics
			  (
			  RequirementID  ,	Assessment , 	Prospective ,	ReadyToSubmit ,	Submission ,	Shortlisted ,	Interview ,	OfferReceived ,	OfferAccepted ,	Hired ,	NotSubmitted ,	Rejected ,	Withdraw ,	Concluded ,	ActiveHeadCount ,	RequirementCode ,	CityName ,	StateName ,	RegionName ,	ClientName ,	JobTitleText ,	CategoryName ,	StatusName ,	PositionsOpened ,	Slots ,	TotalPS ,	CreatedDate ,	AccountManager ,	TeamLead , 	InBox ,	OutBox , 	CallCount	, TotalCount , 	BillRateFromClient ,	PayRateToCandidate ,	PayRateType ,  	ClientCategory  , 	MSPName , 	Longitude ,	Latitude ,	CountryName ,	StartDate , 	EndDate 
				)
             SELECT distinct RM.RequirementID,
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
				ActiveHeadCount = (SELECT COUNT(1)
					FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)					on S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)					on CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)					on S.RequirementID=RM.RequirementID
					inner join ClientMaster CL WITH(NOLOCK)							on RM.ClientID=CL.ClientID
					inner join MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
					left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					inner join HiringStatusMaster HSM WITH(NOLOCK)					on HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)					ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)					on CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					LEFT OUTER JOIN Employment E WITH(NOLOCK)					on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
					where SS.ActionID=7	and MS.ActionTaken=7  
						and   CL.ClientID <> 110 
						and   ClientAccountTypeID = 1
						AND  (HSM.HiringStatusID = 2  
							 and EmploymentProjectStatusMasterID in (1,10,11) )	 
						   ),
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
					--VMSManager=CCT.ClientContactName,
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
			0 AS TotalCount,
			RR.BillRateFromClient,
			RR.PayRateToCandidate,
			PRM.PayRateTypeText AS PayRateType,
			RCD.RequirementClientCategory AS ClientCategory,
			MSP.MSPName,
			ram.Longitude,
			ram.Latitude, 
			Ram.CountryName,
			@StartDate AS StartDate,
			@EndDate AS EndDate 
             FROM #TResult TM
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
                  INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                  INNER JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID
                  LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
                  LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
                  LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  LEFT OUTER JOIN CategoryMaster CCM WITH (NOLOCK) ON CCM.CategoryID = RM.CategoryID
                  LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
                  LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
			   LEFT OUTER JOIN MSPMaster MSP WITH (NOLOCK) ON MSP.MSPMasterID = CM.MSPMasterID
                  LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID
                  LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID
                  LEFT JOIN [Beta_vw_AddressDetail] ram WITH (NOLOCK) ON ram.AddressID = rl.AddressID
			   LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
			   left join RequirementVMSManager RVM  WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
			   left join ClientContactTxn CCT  WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
             WHERE ((@ClientAccountID <> 0
                        AND CM.ClientAccountTypeID = @ClientAccountID)
                       OR (@ClientAccountID = 0
                           AND 1 = 1)) --and Rm.RequirementID= 32756
						 
             ORDER BY RM.RequirementID DESC
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY; --Option(Recompile);
             SET NOCOUNT OFF;


    --SET @MonthNum = @MonthNum + 1
    --END


    ------Select Count(1) from #MonthlyStatistics

    MERGE INTO
		MonthlyStatisticsSummary
	   USING
		#MonthlyStatistics
	   ON
		MonthlyStatisticsSummary.RequirementID = #MonthlyStatistics.RequirementID and CAST(MonthlyStatisticsSummary.StartDate as date) = CAST(#MonthlyStatistics.StartDate as date)
	   WHEN MATCHED THEN
		UPDATE SET
		  MonthlyStatisticsSummary.Assessment = #MonthlyStatistics.Assessment,
		  MonthlyStatisticsSummary.Prospective = #MonthlyStatistics.Prospective,
		  MonthlyStatisticsSummary.ReadyToSubmit = #MonthlyStatistics.ReadyToSubmit,
		  MonthlyStatisticsSummary.Submission = #MonthlyStatistics.Submission,
		  MonthlyStatisticsSummary.Shortlisted = #MonthlyStatistics.Shortlisted,
		  MonthlyStatisticsSummary.Interview = #MonthlyStatistics.Interview,
		  MonthlyStatisticsSummary.OfferReceived = #MonthlyStatistics.OfferReceived,
		  MonthlyStatisticsSummary.OfferAccepted = #MonthlyStatistics.OfferAccepted,
		  MonthlyStatisticsSummary.Hired = #MonthlyStatistics.Hired,
		  MonthlyStatisticsSummary.NotSubmitted = #MonthlyStatistics.NotSubmitted,
		  MonthlyStatisticsSummary.Rejected = #MonthlyStatistics.Rejected,
		  MonthlyStatisticsSummary.Withdraw = #MonthlyStatistics.Withdraw,
		  MonthlyStatisticsSummary.Concluded = #MonthlyStatistics.Concluded,
		  MonthlyStatisticsSummary.ActiveHeadCount = #MonthlyStatistics.ActiveHeadCount,
		  
		  MonthlyStatisticsSummary.InBox = #MonthlyStatistics.InBox,
		  MonthlyStatisticsSummary.OutBox = #MonthlyStatistics.OutBox,
		  MonthlyStatisticsSummary.CallCount = #MonthlyStatistics.CallCount 

	   WHEN NOT MATCHED BY TARGET 
		THEN INSERT
		   (  RequirementID  ,Assessment , Prospective ,	ReadyToSubmit ,Submission ,Shortlisted ,Interview ,OfferReceived ,OfferAccepted ,Hired ,	
			 NotSubmitted ,Rejected ,Withdraw ,Concluded ,ActiveHeadCount ,	RequirementCode ,CityName , StateName ,	RegionName ,ClientName ,	JobTitleText ,	
			 CategoryName ,StatusName ,PositionsOpened ,Slots ,TotalPS ,CreatedDate ,AccountManager ,TeamLead , InBox ,OutBox , CallCount,TotalCount , 	
			 BillRateFromClient ,PayRateToCandidate ,	PayRateType ,ClientCategory  , MSPName , Longitude ,Latitude ,CountryName ,StartDate ,EndDate 
		   )
		VALUES
		   ( #MonthlyStatistics.RequirementID  ,	#MonthlyStatistics.Assessment , 	#MonthlyStatistics.Prospective ,	#MonthlyStatistics.ReadyToSubmit ,	#MonthlyStatistics.Submission , #MonthlyStatistics.Shortlisted ,	#MonthlyStatistics.Interview ,	#MonthlyStatistics.OfferReceived ,	#MonthlyStatistics.OfferAccepted ,	#MonthlyStatistics.Hired ,	#MonthlyStatistics.NotSubmitted ,	#MonthlyStatistics.Rejected ,	#MonthlyStatistics.Withdraw ,	#MonthlyStatistics.Concluded ,	#MonthlyStatistics.ActiveHeadCount ,	#MonthlyStatistics.RequirementCode ,	#MonthlyStatistics.CityName ,	#MonthlyStatistics.StateName ,	#MonthlyStatistics.RegionName ,	#MonthlyStatistics.ClientName ,	#MonthlyStatistics.JobTitleText ,	#MonthlyStatistics.CategoryName ,	#MonthlyStatistics.StatusName ,	#MonthlyStatistics.PositionsOpened ,	#MonthlyStatistics.Slots ,	#MonthlyStatistics.TotalPS ,	#MonthlyStatistics.CreatedDate ,	#MonthlyStatistics.AccountManager ,	#MonthlyStatistics.TeamLead , 	#MonthlyStatistics.InBox ,	#MonthlyStatistics.OutBox , 	#MonthlyStatistics.CallCount	, #MonthlyStatistics.TotalCount , 	#MonthlyStatistics.BillRateFromClient ,	#MonthlyStatistics.PayRateToCandidate ,	#MonthlyStatistics.PayRateType ,  	#MonthlyStatistics.ClientCategory  , 	#MonthlyStatistics.MSPName , 	#MonthlyStatistics.Longitude ,	#MonthlyStatistics.Latitude ,	#MonthlyStatistics.CountryName ,	
			 #MonthlyStatistics.StartDate , 	#MonthlyStatistics.EndDate 
		   );

		   
	  DECLARE @TotalActiveHeadCount INT  = 0

       SELECT top 1 @TotalActiveHeadCount = ActiveHeadCount from MonthlyStatisticsSummary  WITH(NOLOCK) where CAST(@StartDate as date) = StartDate

       UPDATE MonthlyStatisticsSummary WITH(UPDLOCK) SET ActiveHeadCount = @TotalActiveHeadCount

	  DROP TABLE #MonthlyStatistics
	  DROP TABLE #TResult

END TRY
    BEGIN CATCH
                EXEC uspErrorHandling;
    END CATCH;
END;

GO

