CREATE PROCEDURE [Beta_Usp_Report_GoalVsAchievement_QuaterWise] 
--===========================================================
--Author		: Sweta Rana
--Updated On	: 10 Aug 2022
--Description	: Get detail of Goal Vs Achievement...
--Paramters  EXEC Beta_Usp_Report_GoalVsAchievement '2021-01-01','2021-12-31',1,2021,0,1
--===========================================================
--DECLARE  
@StartDate DATETIME = NULL,
@EndDate DATETIME = NULL,
@Type INT=0,
@Year INT=0,
@UserID INT =0,
@CompanyID TINYINT = 1
AS
BEGIN
    BEGIN TRY
		SET NOCOUNT ON;

	DECLARE
	@LoginUserID INT = 0,
	@Inhouse INT=0,
	@InHouseClientID INT =110


	DECLARE @CurrentMonth INT=0,@CurrentDate INT=0,@CurrentYear INT=0
	SET @CurrentMonth=MONTH(GETDATE())
	SET @CurrentYear=YEAR(GETDATE())
	SET @CurrentDate=DATEPART(DD, GETDATE())
	--Date Calculation Start

	SET @StartDate=CAST(CAST(@Year as varchar)+'-'+'01-01' as Date)
	SET @EndDate=CAST(CAST(@Year as varchar)+'-'+'12-31' as Date)

	--Quater Calculation
	declare @start_date DATE = '20220101' 
	declare @end_date DATE = '20221201'

	IF OBJECT_ID('tempdb..#tmpQuater') IS NOT NULL
			BEGIN
				DROP TABLE #tmpQuater
			END

	;WITH CTE AS (
		SELECT
			YEAR(@start_date) AS [year],
			DATEPART(QUARTER, @start_date) AS [quarter]
		UNION ALL
		SELECT
			CASE 
				WHEN [quarter] = 4 THEN [year] + 1
				ELSE [year]
			END AS [year],
			CASE
				WHEN [quarter] = 4 THEN 1
				ELSE [quarter] + 1 
			END AS [quarter]
		FROM
			CTE
		WHERE
			[year] <= YEAR(@end_date)
			AND [quarter] < DATEPART(QUARTER, @end_date))

	SELECT [quarter]  as CreatedQuater INTO #tmpQuater FROm CTE;

	-- END
	IF(@Type=1 OR @Type=2)
		BEGIN
	
		IF(@Year < @CurrentYear)
			BEGIN
				SET @StartDate=@StartDate
				SET @EndDate=@EndDate
			END
		ELSE
			BEGIN
				SET @StartDate=CAST(CAST(@Year as varchar)+'-'+'01-01' as Date)
				SET @EndDate= CAST(CAST(@CurrentYear as varchar) + '-'+CAST(@CurrentMonth as varchar)+'-'+CAST(@CurrentDate as varchar) as date)
			END
	END

	IF(@Type=3)
		 BEGIN
		 SET @EndDate =DATEADD(DAY,1,CAST(@EndDate as date))
			IF(@Year < @CurrentYear)
				BEGIN
					SET @StartDate=DATEADD(YEAR, -3,  CAST(@EndDate as date))
				END
			ELSE
				BEGIN
					SET @StartDate=DATEADD(YEAR, -3,  CAST(@EndDate as date))
					SET @EndDate= CAST(CAST(@CurrentYear as varchar) + '-'+CAST(@CurrentMonth as varchar)+'-'+CAST(@CurrentDate as varchar) as date)
				END
			
			
		 END

DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)

			DECLARE @datediff INT=DATEDIFF(DAY,@startDate,@EndDate)
			DECLARE @Month INT=0
			IF(@datediff>=28)
				BEGIN
					SELECT @Month=DateDiff(Month, @startDate, dateadd(day,1,EOMONTH(@EndDate)))
				END

 ;WITH ctedaterange AS
						 (SELECT @StartDate as dates
						 ,DATEpart(dw,CAST(@StartDate as  DATE)) as DayofWkNum
						 ,DATENAME(dw,@StartDate) as theDayName
						  UNION ALL
						  SELECT  DATEADD(day, 1, dates)
						  ,DATEpart(dw,CAST(DATEADD(day, 1, dates) as  DATE)) as DayofWkNum
						  ,DATENAME(dw,DATEADD(day, 1, dates)) as theDayName
						FROM ctedaterange
						   WHERE DATEADD(day, 1, dates) <= @EndDate
						 )
					 INSERT INTO @Weeks(Dates,theDayName,DayofWkNum)
					SELECT [dates],theDayName,DayofWkNum              
					FROM   ctedaterange where DayofWkNum not in (1,7)
					OPTION (maxrecursion 0)
--Date Calculation End

--RequirementIDs
		IF OBJECT_ID('tempdb..#TRequirementIDs') IS NOT NULL
			BEGIN
				DROP TABLE #TRequirementIDs
			END


	Create Table #TRequirementIDs(
				RequirementID INT )

	INSERT INTO #TRequirementIDs(RequirementID)
			Select distinct S.RequirementID FROM  RequirementMaster S WITH(NOLOCK) 
			INNER JOIN RequirementDates RDS WITH(NOLOCK) ON S.RequirementID=RDS.RequirementID
				WHERE   CAST(ISNULL( RDS.CreatedDate,S.CreatedDate) as DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
					AND S.CompanyID = @CompanyID	
			UNION 
			Select distinct S.RequirementID FROM  Selection S WITH(NOLOCK) 
				INNER JOIN MultipleSelection MS WITH (NOLOCK) on s.SelectionID = ms.SelectionID
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				WHERE   CAST( MS.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
					AND MS.CompanyID = @CompanyID	
			 
			UNION 		
			Select distinct S.RequirementID FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID	
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				WHERE SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND ((CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
										BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
							)																			
						OR
							(CAST( OAM.CreatedDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)))
					AND MS.CompanyID = @CompanyID
					
			UNION 		
			Select distinct S.RequirementID FROM InterviewMaster IM WITH (NOLOCK)
				INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
				WHERE 
				 SS.ActionID >=  5 and MS.ActionTaken = 5
							and SS.ActionID not IN (8,9,10)
				and CAST( IM.InterviewDateTime AS DATE) 
								BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
				AND MS.CompanyID = @CompanyID
				
	IF OBJECT_ID('tempdb..#TempRequirementPerformance') IS NOT NULL
			BEGIN
				DROP TABLE #TempRequirementPerformance
			END		

CREATE TABLE #TempRequirementPerformance (RequirementID INT,ClientID INT,ClientName varchar(255),RequirementCode varchar(255),StatusName varchar(250),PositionsOpened INT,CreatedDate varchar(10),CreatedTime varchar(20),ModifiedDate varchar(10),ModifiedTime varchar(20),
AccountManagerID INT,AccountManager varchar(250),PriorityCategoryName varchar(50),OfferAccepted INT,Hired INT)

	Insert into #TempRequirementPerformance(RequirementID,RequirementCode,ClientID,ClientName,StatusName,PositionsOpened,CreatedDate,CreatedTime,ModifiedDate,ModifiedTime,
	AccountManagerID,AccountManager,PriorityCategoryName,OfferAccepted,Hired)
	SELECT RM.RequirementID,
	RM.RequirementCode,
	CM.ClientID,
	CM.ClientName,
	SM.StatusName,
	RM.PositionsOpened,
	CreatedDate=Convert(varchar,RM.CreatedDate,101),
	CreatedTime=Convert(varchar,RM.CreatedDate,108) ,
	[ModifiedDate] = Convert(varchar,RM.ModifiedDate,101),
	[ModifiedTime] = Convert(varchar,RM.ModifiedDate,108) ,
	AccountManagerID=UAM.UserID,
	AccountManager=UAM.DisplayUserName,
	PCM.PriorityCategoryName		,			
	[OfferAccepted] = 
	( Select Count(1) from (Select vof.SelectionID as a 
						FROM VW_OfferReceived vof WITH (NOLOCK)
						WHERE CAST( vof.ActionTakenDate AS DATE) 
										 BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
										 AND  vof.RequirementID = RM.RequirementID ) as xx)

	--( Select Count(1) from 
	--						(Select voa.SelectionID as a 
	--						FROM VW_OfferAccepted voa WITH (NOLOCK)
	--						INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = voa.OfferAcceptedTXNID
	--								LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
	--								LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						
	--								WHERE 
	--									 CAST( ISNULL(E.EmploymentStartDate, voa.OfferAcceptedStartDate) AS DATE) 
	--									 BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	--									AND voa.HiringStatusID IN (1,2)
	--									AND  voa.RequirementID = RM.RequirementID ) as xx)
		,[Hired] = (SELECT count(1) FROM
									VW_Hired vh WITH (NOLOCK)
									WHERE 
										 CAST(vh.EmploymentStartDate AS DATE) 
											BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
										AND vh.RequirementID = RM.RequirementID -- change done -- 21 july
									
												)

						FROM #TRequirementIDs TM
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID
						LEFT JOIN RequirementUserTxn rmTxn WITH(NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
						LEFT OUTER JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = rmTxn.AccountManager
						LEFT OUTER JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID= rmTxn.TeamLead
						LEFT OUTER JOIN UserMaster sdmUser WITH(NOLOCK) ON sdmUser.UserID= rmTxn.SDMID
						LEFT OUTER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
						LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID
						LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
						LEFT OUTER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID = RST.StatusID
						LEFT OUTER JOIN RequirementRate RR WITH(NOLOCK) ON Rm.RequirementID = RR.RequirementID
						LEFT OUTER JOIN PayRateTypeMaster RTM WITH(NOLOCK) ON RTm.PayRateTypeID = RR.PayRateTypeID
						LEFT OUTER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
						left join RequirementLocation rl on rl.RequirementID=RM.RequirementID
						left join AddressMaster ram on ram.AddressID=rl.AddressID				 
						LEFT OUTER JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID= CCM.ClubID
					
						LEFT OUTER JOIN PriorityCategoryMaster PCM WITH(NOLOCK) ON PCM.PriorityCategoryID= CM.PriorityCategoryID
						LEFT OUTER JOIN RequirementBusinessDevelopmentManagerUserTxn BDM WITH(NOLOCK) ON BDM.RequirementID = RM.RequirementID
						LEFT OUTER JOIN UserMaster bdmUser WITH(NOLOCK) ON bdmUser.UserID= BDM.BDMUserID

						LEFT JOIN ClientPortalMaster CientPortal  WITH(NOLOCK) ON CientPortal.ClientPortalID=CM.ClientPortalID				  
						LEFT JOIN RequirementVMSManager RVM  WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
						LEFT JOIN ClientContactTxn CCT  WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
						LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
						LEFT JOIN MSPMaster MSP WITH(NOLOCK) ON MSP.MSPMasterID = CM.MSPMasterID
						--WHERE RM.ClientID <> @InHouseClientID 
						--and --UTL.UserID is not null				
					ORDER BY  TM.RequirementID  DESC;


					--SELECT * from #TempRequirementPerformance

				;WITH A AS (	SELECT AccountManagerID,
	CASE WHEN AM.UserID=55 THEN 'No Assign' ELSE AM.DisplayUserName END as AccountManager,
	ClientID=ClientID,
	Client=ClientName,
	Count(RequirementID) as Requirement,
	Positions=SUM(ISNULL(PositionsOpened,0)),	
	OfferAccepted=SUM(ISNULL(OfferAccepted,0)),
	Hires=SUM(ISNULL(Hired,0)),
	CreatedQuater=DATEPART(QQ,CreatedDate)	
	FROM UserMaster AM  WITH(NOLOCK)
	LEFT JOIN #TempRequirementPerformance TRP WITH(NOLOCK) ON AM.UserID=TRP.AccountManagerID 
	AND CAST(CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
					  AND StatusName NOT IN ('Cancelled','Template','Declined','Pipelined','Cancellation due to COVID-19','On Hold - Spotlight Call') 
	WHERE (AM.RoleID IN(2,33,34,21,29) OR AM.UserID=55)--Account Manager,Sr. Account Manager,Associate Account Manager
	AND AM.ISActive=1
	AND ((@UserID > 0 AND AM.UserID=@UserID) OR (@UserID=0 AND 1=1))
	GROUP BY AM.UserID,AM.DisplayUserName,AccountManagerID,ClientID,ClientName,DATEPART(QQ,CreatedDate)),

	 S AS (SELECT AccountManagerID,AccountManager,ClientID,Client,
	 OfferToStart= CAST( (SUM(CAST(Hires as decimal(7,2))))/ (CASE WHEN SUM(CAST(OfferAccepted as decimal(7,2)))=0 THEN 1 ELSE SUM(CAST(OfferAccepted as decimal(7,2))) END) as decimal(7,2))* 100.00,
	HitRate= CAST( (SUM(CAST(Hires as decimal(7,2))))/ (CASE WHEN SUM(CAST(Requirement as decimal(7,2)))=0 THEN 1 ELSE SUM(CAST(Requirement as decimal)) END) as decimal(7,2))* 100.00,
	CreatedQuater
	FROM A 
	GROUP BY AccountManagerID,AccountManager,ClientID,Client,CreatedQuater
	),
	Results AS ( SELECT DISTINCT A.*,
	S.OfferToStart,
	S.HitRate,
	Targets= CEILING (ISNULL(CAST( CASE WHEN HitRate < 6 THEN (6 * A.Hires)/ (CASE WHEN HitRate=0 THEN 1 else HitRate END)
				  WHEN (HitRate >=6 AND HitRate< 8) THEN (8 * A.Hires)/(CASE WHEN HitRate=0 THEN 1 else HitRate END) 
				  WHEN (HitRate >=8 AND HitRate< 10) THEN (10 * A.Hires)/(CASE WHEN HitRate=0 THEN 1 else HitRate END)
				  WHEN (HitRate >= 10 AND HitRate< 13) THEN (13 * A.Hires)/(CASE WHEN HitRate=0 THEN 1 else HitRate END)
				  WHEN HitRate >= 13 THEN (15 * A.Hires)/(CASE WHEN HitRate=0 THEN 1 else HitRate END)
				END as DECIMAL),0))
	 from A
	LEFT JOIN S ON A.AccountManager=S.AccountManager 
	AND A.AccountManagerID=S.AccountManagerID
	AND A.ClientID=S.ClientID 
	AND A.CreatedQuater=S.CreatedQuater),
	
	FinalResults AS (
	SELECT R.*,
	Goalachivement=  R.Hires/ (CASE WHEN R.Targets=0 THEN 1 ELSE Targets END) * 100
	FROM Results R)

	SELECT CreatedQuaterName='Quater-'+CAST(T.CreatedQuater as varchar),
	ISNULL(D.AccountManager,'No Assign') as UserName,
	ISNULL(D.AccountManagerID,0) as UserID,
	ISNULL(D.ClientID,0) as ClientID,
	ISNULL(D.Client,'Blank') as ClientName ,
	ISNULL(D.Requirement,0) as Requirement ,
	ISNULL(D.Positions,0) as Positions ,
	ISNULL(D.OfferAccepted,0) as Offer, 
	ISNULL(D.Hires,0) as Hire,
	CAST(ISNULL(D.OfferToStart ,0) as decimal(5,2)) as OfferToStart ,
	CAST(ISNULL(D.HitRate,0) as decimal(5,2))as HitRate,
	ISNULL(D.Targets,0.00) as Targets ,
	CAST(ISNULL(D.Goalachivement,0.00) as decimal(5,2)) as Goalachivement ,
	T.CreatedQuater
	From #tmpQuater T
	LEFT OUTER JOIN  FinalResults D ON T.CreatedQuater=D.CreatedQuater
	

SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

