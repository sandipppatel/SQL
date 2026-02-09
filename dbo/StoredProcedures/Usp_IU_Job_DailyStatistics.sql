CREATE PROCEDURE [Usp_IU_Job_DailyStatistics]
/*  
--=============================================
--	Author		: Sandip Patel
--	Created On	: 27/08/2021
--	Description	: Previous day statistics records saved to physical table 'DailyStatistics'
     Parameters	: EXEC  [dbo].[Usp_IU_Job_DailyStatistics]
=============================================
*/
AS
     BEGIN
         BEGIN TRY

             SET NOCOUNT ON;

		
			Declare	
			@PageNo          INT      = 1,
			@PageSize        INT      = 20000000,
			@YearNum		  VARCHAR(5)= '2021',--CAST(Year(GETDATE()) AS VARCHAR(4)),
			@ClientAccountID INT      = 0,  
			@StartDate       DATETIME =  NULL, ----'2021-08-27', 
			@EndDate         DATETIME =  NULL, ----'2021-08-27',
			@Day int  = 0 


Select @StartDate =  CAST(DATEADD(day,-1,Getdate()) as date)   
Select @EndDate = @StartDate + '23:59:59.000'   

SET @Day  = datediff(d, @StartDate , @EndDate)

DECLARE @MonthNum INT =    0 
WHILE @MonthNum  <   (@Day + 1)
BEGIN
 


----Select @StartDate =   DATEADD(month,@MonthNum, DATEADD(MONTH, DATEDIFF(MONTH, 1, '1/1/' + @YearNum), 0))  
----Select @EndDate =  DATEADD(month,@MonthNum + 1, DATEADD(MONTH, DATEDIFF(MONTH, 1, '1/1/' + @YearNum), -1))  

 --SET @StartDate  = @StartDate
 --SET @EndDate  = @StartDate 

	   --select  @StartDate , @EndDate 

		   IF OBJECT_ID('tempdb..#DailyStatistcs') IS NOT NULL
			BEGIN
				DROP TABLE #DailyStatistcs
			END
		
				CREATE TABLE #DailyStatistcs
				( DailyStatistcsSummaryID INT IDENTITY(1,1) NOT NULL,
				   RequirementID INT ,	Assessment INT, 	Prospective INT,	ReadyToSubmit INT,	Submission INT,	Shortlisted INT,	Interview INT,	OfferReceived INT,
				   OfferAccepted INT,	Hired INT,	NotSubmitted INT,	Rejected INT,	Withdraw INT,	Concluded INT,	ActiveHeadCount INT,	RequirementCode varchar(250),	
				   CityName varchar(250),	StateName varchar(250),	RegionName varchar(250),	ClientName varchar(2050),	JobTitleText varchar(250),	CategoryName varchar(250),	
				   StatusName varchar(250),	PositionsOpened int,	Slots int,	TotalPS int,	CreatedDate Date,	AccountManager Varchar(250),	TeamLead Varchar(250), 	
				   InBox INT,	OutBox INT, 	CallCount	INT, TotalCount INT, 	BillRateFromClient DECIMAL(8,2),	PayRateToCandidate DECIMAL(8,2),	PayRateType Varchar(250),  	
				   ClientCategory  Varchar(2050), 	MSPName Varchar(250), 	Longitude DECIMAL(9,6),	Latitude DECIMAL(9,6),	CountryName Varchar(250),	StartDate DATE, 	EndDate DATE,
				   InterviewPending int,InterviewScheduled int, InterviewCompleted int,SDM varchar(150)

				   CONSTRAINT [PK_MonthlyStatis] PRIMARY KEY CLUSTERED 
				   (
					   DailyStatistcsSummaryID DESC
				   )WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
				   ) ON [PRIMARY]


             DECLARE @firstRecord INT;
 
             IF @ClientAccountID IS NULL
                 BEGIN
                     SET @ClientAccountID = 0;
                 END;
             IF @PageSize IS NULL
                 SET @PageSize = 20;
             SET @firstRecord = (@pageNo - 1) * @pageSize;

			 -- get requirement ats by client account
			 IF OBJECT_ID('tempdb..#ClientAccountRequirment') IS NOT NULL
				DROP TABLE #ClientAccountRequirment
			 IF OBJECT_ID('tempdb..#UserByLocation') IS NOT NULL
				DROP TABLE #UserByLocation

			 CREATE Table #ClientAccountRequirment(RequirementID int)
			  

			INSERT INTO #ClientAccountRequirment
				SELECT rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
					WHERE CLIENT.ClientAccountTypeID = 1 and RM.CompanyID=1
					AND CLIENT.ClientID <> 110
				 


			CREATE NONCLUSTERED INDEX [IX_ClientAccountRequirment_ReqID]
				ON #ClientAccountRequirment ([RequirementID])
              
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
			  InterviewPending INT,
			  InterviewScheduled INT,
			  InterviewCompleted INT,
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
			  InterviewPending,
			  InterviewScheduled,
			  InterviewCompleted,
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
                                   WHEN MSub.ActionTaken = 3
                                        AND SS.ActionID >= 3
                                        AND SM.SubmissionStatus = 2
										--AND ms.ActionTakenDate  BETWEEN @StartDate AND @EndDate
                                   THEN 1
                                   ELSE 0
                               END) AS Submission,
--SUM( CASE WHEN   MSub.ActionTaken = 3 AND SM.SubmissionStatus = 2 AND SS.ActionID >= 3 THEN 1 ELSE 0 END )
                           SUM(CASE
                                   WHEN MShort.ActionTaken = 4
                                        AND SS.ActionID >= 4
								AND (Ss.ActionID NOT IN(8, 9, 10))
                                   THEN 1
                                   ELSE 0
                               END) AS Shortlisted,
--SUM( CASE WHEN   MShort.ActionTaken = 4 AND SS.ActionID >= 4 AND (SS.ActionID NOT IN (8,9,10) AND MShort.ActionTaken NOT IN (8,9,10)) THEN 1 ELSE 0 END )				

                           SUM(CASE
                                   WHEN Minterview.CompanyID=1
										AND Minterview.ActionTaken >= 5
										AND IM.interviewID IS NOT NULL
										AND (Minterview.ActionTaken NOT IN (8,9,10))
                                   THEN 1
                                   ELSE 0
                               END) AS Interview,
 		
			
			InterviewPending=SUM(CASE WHEN IM.InterviewResultID = 1 				
				AND Minterview.ActionTaken>= 5 
				AND Minterview.ActionTaken NOT IN (8,9,10)  THEN 1 ELSE 0 END ),
			
			InterviewScheduled=SUM(CASE WHEN IM.InterviewResultID = 1 and IM.InterviewAppeal=1 				
				AND Minterview.ActionTaken >= 5 
				AND Minterview.ActionTaken NOT IN (8,9,10)  THEN 1 ELSE 0 END ),

			InterviewCompleted=SUM(CASE WHEN  Minterview.ActionTaken>= 5 
				AND IM.InterviewResultID =3   
				AND (ms.ActionTaken NOT IN (8,9,10))
					THEN 1 ELSE 0 END),


                            

							OfferReceived= SUM(CASE WHEN 
								SS.ActionID = 6
								AND Ms.actionTaken = 6
							THEN 1 ELSE 0 END),
                           SUM(CASE
                                   WHEN SS.ActionID = 7
                                        AND Ms.actionTaken = 7
                                        AND OAM.HiringStatusID = 1
										AND RM.ClientId <> 110
                                        AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate
                                   THEN 1
                                   ELSE 0
                               END) AS [OfferAccepted],
                           SUM(CASE
                                   WHEN SS.CompanyID= 1 and SS.ActionID = 7
                                        AND Ms.actionTaken = 7
                                        AND OAM.HiringStatusID = 2
                                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate
										AND RM.ClientID <> 110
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
                                   WHEN 
								--SS.ActionID = 7
        --                                AND Ms.actionTaken = 7
        --                                AND 
								EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
                                        --AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate
								AND CAST( ISNULL(enddate.EEDate,E.ModifiedDate) AS DATE) 
										 BETWEEN  CAST(@StartDate AS DATE)
											 AND CAST(@EndDate AS DATE)	


                                   THEN 1
                                   ELSE 0
                               END) AS [Concluded]
                    FROM dbo.Selection AS S WITH (NOLOCK)
                         INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                         INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
						 INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
						 INNER JOIN #ClientAccountRequirment cat WITH(NOLOCK) ON cat.RequirementID = RM.RequirementID

						-- Submission
						LEFT JOIN  MultipleSelection MSub WITH (NOLOCK) ON MSub.SelectionID=S.SelectionID AND ms.ActionTaken= 3
						LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MSub.MultipleSelectionID
						LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID

						--shoretlisted
						LEFT JOIN  MultipleSelection MShort WITH (NOLOCK) ON MShort.SelectionID=S.SelectionID AND MS.ActionTaken= 4
						LEFT JOIN dbo.ShortlistedMaster AS short WITH (NOLOCK) ON short.MultipleSelectionID = MShort.MultipleSelectionID

						--interview
						LEFT JOIN MultipleSelection Minterview WITH (NOLOCK) ON Minterview.SelectionID=S.SelectionID AND ms.ActionTaken=5
						LEFT JOIN InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = Minterview.MultipleSelectionID
						LEFT JOIN InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
				
						--offer received
						LEFT JOIN MultipleSelection MReceived WITH(NOLOCK) ON MReceived.SelectionID= s.SelectionID AND ms.ActionTaken=6
						LEFT JOIN OfferReceivedtxn ORM WITH(NOLOCK) ON ORM.MultipleSelectionID=MReceived.MultipleSelectionID								
				
						--offeer
						LEFT JOIN MultipleSelection MOffer WITH(NOLOCK) ON MOffer.SelectionID=s.SelectionID AND ms.ActionTaken=7
						LEFT JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.MultipleSelectionID=MOffer.MultipleSelectionID								
						LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
						LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = oTxn.OfferAcceptedTXNID		
						LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=EOATXN.EmploymentOATXNID
						LEFT JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
							) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND enddate.destrank = 1					
						LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=EOATXN.EmploymentOATXNID
						LEFT JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				 

/*
     --                    LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
     --                    LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
     --                    LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
     --                    LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
     --                    LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
     --                    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
     --                    LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					--LEFT OUTER JOIN (			
					--			SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
					--				ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
					--				FROM EmploymentEnd  WITH(NOLOCK)
					--		) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
					*/
                    WHERE ( (CAST(MS.ActionTakenDate as date)  BETWEEN @StartDate AND @EndDate)
						 -- OR 
						 -- (ms.CompanyID=1 
							--AND ms.ActionTaken = 3
							--AND SM.SubmissionStatus = 2
							--AND SS.ActionID >= 3   
							--AND ms.ActionTakenDate BETWEEN  @StartDate AND @EndDate)
       --                   OR 
						 -- (ms.CompanyID=1 
							--AND ms.ActionTaken = 4
							--AND SS.ActionID >= 3
							--AND ms.ActionTakenDate BETWEEN  @StartDate AND @EndDate)

						  --OR (Minterview.CompanyID=1
								--AND Minterview.ActionTaken = 5
								--AND (Minterview.ActionTaken NOT IN (8,9,10))
								--AND Minterview.ActionTakenDate BETWEEN  @StartDate AND @EndDate)

                          OR 
						  (SS.ActionID = 7
                              AND MOffer.actionTaken = 7
                              AND OAM.HiringStatusID = 1
                              AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)
                               
                         OR (SS.ActionID = 7
                             AND MOffer.actionTaken = 7
                             AND OAM.HiringStatusID = 2
                             AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate
							 AND RM.ClientID <> 110)
						OR (EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
							  AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate)
						  )
				
                    GROUP BY S.RequirementID;

		----------Select * from #TResult

		INSERT INTO #DailyStatistcs
			  (
			  RequirementID  ,	Assessment , 	Prospective ,	ReadyToSubmit ,	Submission ,	Shortlisted ,	
			  Interview ,	InterviewPending, InterviewScheduled,
			  InterviewCompleted, OfferReceived ,	OfferAccepted ,	Hired ,	NotSubmitted ,	Rejected ,	Withdraw ,	Concluded ,	ActiveHeadCount ,	RequirementCode ,	CityName ,	StateName ,	RegionName ,	ClientName ,	JobTitleText ,	CategoryName ,	StatusName ,	PositionsOpened ,	Slots ,	TotalPS ,	CreatedDate ,	AccountManager ,	TeamLead , 	InBox ,	OutBox , 	CallCount	, TotalCount , 	BillRateFromClient ,	PayRateToCandidate ,	PayRateType ,  	ClientCategory  , 	MSPName , 	Longitude ,	Latitude ,	CountryName ,	StartDate , 	EndDate , SDM
			)


              SELECT RM.RequirementID,
                    Assessment,
                    Prospective,
                    ReadyToSubmit,
                    Submission,
                    Shortlisted,
                    Interview,
					InterviewPending,
					InterviewScheduled,
					InterviewCompleted,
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
             (	SELECT  Count(1)
				FROM dbo.EmailReceiveFromSvcRequirement ERR WITH(NOLOCK)
					INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH(NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					WHERE CAST(ERM.EmailReceiveDate as DATE) BETWEEN @StartDate AND @EndDate
						AND ERR.RequirementID = RM.RequirementID
             ) AS InBox,
             (	Select Count(1) from EmailToCandidate EC WITH(NOLOCK)
						WHERE CAST(ec.EmailSentDate as DATE) BETWEEN @StartDate AND @EndDate
						AND RequirementID = RM.RequirementID
             ) AS OutBox,
             (	Select Count(1) from CandidateCallConversationTxn EC WITH(NOLOCK)
					WHERE CAST(ec.CandidateCallConversationDate as DATE) BETWEEN @StartDate AND @EndDate
					 AND RequirementID = RM.RequirementID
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
			@EndDate AS EndDate , 
			SDM = USDM.DisplayUserName
            FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN #TResult TM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
                  INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                  INNER JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID
                  LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
                  LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
                  LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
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
					 
 
   union 

  
     SELECT RM.RequirementID,
                    Assessment,
                    Prospective,
                    ReadyToSubmit,
                    Submission,
                    Shortlisted,
                    Interview,
					InterviewPending,
					InterviewScheduled,
					InterviewCompleted,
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
             (	SELECT  Count(1)
				FROM dbo.EmailReceiveFromSvcRequirement ERR WITH(NOLOCK)
					INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH(NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					WHERE CAST(ERM.EmailReceiveDate as DATE) BETWEEN @StartDate AND @EndDate
						AND ERR.RequirementID = RM.RequirementID
             ) AS InBox,
             (	Select Count(1) from EmailToCandidate EC WITH(NOLOCK)
						WHERE CAST(ec.EmailSentDate as DATE) BETWEEN @StartDate AND @EndDate
						AND RequirementID = RM.RequirementID
             ) AS OutBox,
             (	Select Count(1) from CandidateCallConversationTxn EC WITH(NOLOCK)
					WHERE CAST(ec.CandidateCallConversationDate as DATE) BETWEEN @StartDate AND @EndDate
					 AND RequirementID = RM.RequirementID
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
			@EndDate AS EndDate,
			SDM = USDM.DisplayUserName
			 
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
                  INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                  INNER JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID
                  LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
                  LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
                  LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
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
				   LEFT JOIN #TResult TM WITH (NOLOCK) on tm.RequirementID = RM.RequirementID 
             WHERE ((@ClientAccountID <> 0
                        AND CM.ClientAccountTypeID = @ClientAccountID)
                       OR (@ClientAccountID = 0
                           AND 1 = 1)) --and Rm.RequirementID= 32756
					AND CAST(RD.Createddate AS DATE) BETWEEN @StartDate AND @EndDate
					 AND  tm.Assessment is null
					 

   

	

    ------Select Count(1) from #DailyStatistcs
	------Select Count(1) from #DailyStatistcs

	 MERGE INTO
		DailyStatistcs
	   USING
		#DailyStatistcs
	   ON
		DailyStatistcs.RequirementID = #DailyStatistcs.RequirementID and CAST(DailyStatistcs.StartDate as date) = CAST(#DailyStatistcs.StartDate as date)
	   WHEN MATCHED THEN
		UPDATE SET
		  DailyStatistcs.Assessment = #DailyStatistcs.Assessment,
		  DailyStatistcs.Prospective = #DailyStatistcs.Prospective,
		  DailyStatistcs.ReadyToSubmit = #DailyStatistcs.ReadyToSubmit,
		  DailyStatistcs.Submission = #DailyStatistcs.Submission,
		  DailyStatistcs.Shortlisted = #DailyStatistcs.Shortlisted,
		  DailyStatistcs.Interview = #DailyStatistcs.Interview,
		  DailyStatistcs.InterviewPending = #DailyStatistcs.InterviewPending,
		  DailyStatistcs.InterviewScheduled = #DailyStatistcs.InterviewScheduled,
		  DailyStatistcs.InterviewCompleted = #DailyStatistcs.InterviewCompleted,
		  DailyStatistcs.OfferReceived = #DailyStatistcs.OfferReceived,
		  DailyStatistcs.OfferAccepted = #DailyStatistcs.OfferAccepted,
		  DailyStatistcs.Hired = #DailyStatistcs.Hired,
		  DailyStatistcs.NotSubmitted = #DailyStatistcs.NotSubmitted,
		  DailyStatistcs.Rejected = #DailyStatistcs.Rejected,
		  DailyStatistcs.Withdraw = #DailyStatistcs.Withdraw,
		  DailyStatistcs.Concluded = #DailyStatistcs.Concluded,
		  DailyStatistcs.ActiveHeadCount = #DailyStatistcs.ActiveHeadCount,
		  DailyStatistcs.InBox = #DailyStatistcs.InBox,
		  DailyStatistcs.OutBox = #DailyStatistcs.OutBox,
		  DailyStatistcs.CallCount = #DailyStatistcs.CallCount 

	   WHEN NOT MATCHED BY TARGET 
		THEN INSERT
		   (  RequirementID  ,Assessment , Prospective ,	ReadyToSubmit ,Submission ,Shortlisted ,Interview ,OfferReceived ,OfferAccepted ,Hired ,	
			 NotSubmitted ,Rejected ,Withdraw ,Concluded ,ActiveHeadCount ,	RequirementCode ,CityName , StateName ,	RegionName ,ClientName ,	JobTitleText ,	
			 CategoryName ,StatusName ,PositionsOpened ,Slots ,TotalPS ,CreatedDate ,AccountManager ,TeamLead , InBox ,OutBox , CallCount,TotalCount , 	
			 BillRateFromClient ,PayRateToCandidate ,	PayRateType ,ClientCategory  , MSPName , Longitude ,Latitude ,CountryName ,StartDate ,EndDate, 
			   InterviewPending ,InterviewScheduled , InterviewCompleted ,SDM 
		   )
		VALUES
		   ( #DailyStatistcs.RequirementID  ,	#DailyStatistcs.Assessment , 	#DailyStatistcs.Prospective ,	#DailyStatistcs.ReadyToSubmit ,	#DailyStatistcs.Submission , #DailyStatistcs.Shortlisted ,	#DailyStatistcs.Interview ,	#DailyStatistcs.OfferReceived ,	#DailyStatistcs.OfferAccepted ,	#DailyStatistcs.Hired ,	#DailyStatistcs.NotSubmitted ,	#DailyStatistcs.Rejected ,	#DailyStatistcs.Withdraw ,	#DailyStatistcs.Concluded ,	#DailyStatistcs.ActiveHeadCount ,	#DailyStatistcs.RequirementCode ,	#DailyStatistcs.CityName ,	#DailyStatistcs.StateName ,	#DailyStatistcs.RegionName ,	#DailyStatistcs.ClientName ,	#DailyStatistcs.JobTitleText ,	#DailyStatistcs.CategoryName ,	#DailyStatistcs.StatusName ,	#DailyStatistcs.PositionsOpened ,	#DailyStatistcs.Slots ,	#DailyStatistcs.TotalPS ,	#DailyStatistcs.CreatedDate ,	#DailyStatistcs.AccountManager ,	#DailyStatistcs.TeamLead , 	#DailyStatistcs.InBox ,	#DailyStatistcs.OutBox , 	#DailyStatistcs.CallCount	, #DailyStatistcs.TotalCount , 	#DailyStatistcs.BillRateFromClient ,	#DailyStatistcs.PayRateToCandidate ,	#DailyStatistcs.PayRateType ,  	#DailyStatistcs.ClientCategory  , 	#DailyStatistcs.MSPName , 	#DailyStatistcs.Longitude ,	#DailyStatistcs.Latitude ,	#DailyStatistcs.CountryName ,	
			 #DailyStatistcs.StartDate , 	#DailyStatistcs.EndDate , #DailyStatistcs.InterviewPending ,#DailyStatistcs.InterviewScheduled , #DailyStatistcs.InterviewCompleted ,#DailyStatistcs.SDM 
		   );


   
		DROP TABLE #TResult
		DROP TABLE #DailyStatistcs


       set  @StartDate = DATEADD(dd,1,@StartDate) 
    SET @MonthNum = @MonthNum + 1
    END


	


		  --DECLARE @TotalActiveHeadCount INT  = 0

   --    SELECT top 1 @TotalActiveHeadCount = ActiveHeadCount from DailyStatistcsSummary  WITH(NOLOCK) where CAST(@StartDate as date) = StartDate

   --    UPDATE DailyStatistcsSummary WITH(UPDLOCK) SET ActiveHeadCount = @TotalActiveHeadCount

   --Select 'Done.'


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

