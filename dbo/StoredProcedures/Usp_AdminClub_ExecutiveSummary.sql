CREATE PROCEDURE [Usp_AdminClub_ExecutiveSummary]
/*
Author		: Nehal.
Created On	: 01/05/2022
Description	: Get detail of Club Admin Header Ratio...
Parameters	:	Exec Usp_AdminClub_ExecutiveSummary 1,3,'01/01/2022','01/06/2022',0, 0, 0, '""','""',0,0 */
@CompanyID INT = 0
,@Type INT = 0    -------- 1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range
,@StartDate DATETIME = NULL--'2020-12-01'
,@EndDate DATETIME = NULL-- '2020-12-31'
,@ClientAccountTypeID INT = 0
,@LogInUserID INT = 0
--Admin/Club parameter
,@ClubID INT=0
,@ClientIDs VARCHAR(2000) = NULL
,@UserIDs VARCHAR(2000) = NULL
,@RoleID INT = 0
,@MSPMasterID INT=0
AS
BEGIN
BEGIN TRY
DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET @EndDate=DATEADD(ms, 86399997,@EndDate)

		SET NOCOUNT ON
		  IF Object_id('tempdb..#CurrClientSummary') IS NOT NULL
				    BEGIN
					   DROP TABLE #CurrClientSummary
				    END
		  IF Object_id('tempdb..#ClientAccountRequirment') IS NOT NULL
				    BEGIN
					   DROP TABLE #ClientAccountRequirment
				    END
		  --IF Object_id('tempdb..#ClientList') IS NOT NULL
				--    BEGIN
				--	   DROP TABLE #ClientList
				--    END
		CREATE TABLE #CurrClientSummary(ID INT IDENTITY(1,1), ClientID INT , TotalJobs INT , TotalSubmission INT , TotalInterview INT , TotalHired INT , StartDate datetime , EndDate dateTime,TotalClosedJobs INT)  

		  IF Object_id('tempdb..#PrvClientSummary') IS NOT NULL
				    BEGIN
					   DROP TABLE #PrvClientSummary
				    END
		CREATE TABLE #PrvClientSummary(ID INT IDENTITY(1,1), ClientID INT , TotalJobs INT , TotalSubmission INT , TotalInterview INT , TotalHired INT , StartDate datetime , EndDate dateTime,TotalClosedJobs INT)  

		--1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range
		IF @Type in(1,2)
			BEGIN
				SET @Type=1
			END
		ELSE IF @Type in(3,4)
			BEGIN
				SET @Type=2
			END 
		ELSE IF @Type in(5,6)
			BEGIN
				SET @Type=3
			END 
		ELSE IF @Type in(7,8)
			BEGIN
				SET @Type=4
			END                                              
        ELSE IF @Type in(9,10)
			BEGIN
				SET @Type=5
			END            
		ELSe 
			BEGIN
				SET @Type=0
			END      
                            
		IF @StartDate is null
			BEGIN
				SET @StartDate=GETDATE()
				SET @EndDate=GETDATE()
			END
		IF @ClientAccountTypeID = 0
			BEGIN
				SET @ClientAccountTypeID = null;
			END
 		IF @UserIDs = ''
			BEGIN
				SET @UserIDs = null;
			END

		DECLARE @UserTemp TABLE (UserID INT );

		IF @UserIDs IS NOT NULL AND @UserIDs <> '' AND @UserIDs <> '""'
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT Data FROM DBO.Split(@UserIDs, ',')							  
            END;
		ELSE IF @RoleID>0
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT DISTINCT UM.UserID
				FROM UserMaster UM WITH (NOLOCK) 
					INNER JOIN RoleMaster RM WITH (NOLOCK) 
						ON RM.RoleID=UM.RoleID
				WHERE UM.CompanyID= @CompanyID
					AND (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND UM.RoleID IN (11,12,28,30))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead
					OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead
					OR ((@RoleID=8)	AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter
					)
					AND um.IsActive=1					
			END
		ELSE 
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE IsActive=1	
			END

		IF @MSPMasterID IS NULL 
			BEGIN
				SET @MSPMasterID = 0
			END

		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END

		
		-- get requirement ats by client account
		CREATE Table #ClientAccountRequirment(RequirementID int)
		CREATE Table #UserByLocation(UserID int)
		CREATE Table #ClientList(ClientID int)

		INSERT INTO #UserByLocation
		SELECT UserID FROM UserMaster WITH(NOLOCK)
		
		INSERT INTO #ClientAccountRequirment
				SELECT distinct rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
						--For Filters--
					LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
					LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID
					LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
					AND  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
									(select RequirementID FROM RequirementAssignTxn a 
										INNER JOIN @UserTemp amuser ON amuser.UserID= a.UserID
										WHERE a.RequirementID = RM.RequirementID  AND a.IsRequirementAssignedActive=1 and a.UserID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.TeamLead
												WHERE a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.AccountManager
												WHERE a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.SDMID
												WHERE a.RequirementID = RM.RequirementID and a.SDMID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.DSDID
												WHERE a.RequirementID = RM.RequirementID and a.DSDID = @LogInUserID
										)
									)
								))))
							--For Filters--
				AND ((@ClubID > 0 and CM.ClubID = @ClubID) OR (@ClubID = 0 and 1 = 1)) --AND CM.ClubID=ISNULL(@ClubID, CM.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)
				AND ((@MSPMasterID > 0 and CLIENT.MSPMasterID = @MSPMasterID) OR (@MSPMasterID = 0 and 1 = 1)) --AND CLIENT.MSPMasterID=ISNULL(@MSPMasterID,CLIENT.MSPMasterID)
				AND (((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND RAT.UserID IN(SELECT UserID FROM @UserTemp) )
					)
					

		CREATE NONCLUSTERED INDEX [IX_ClientAccountRequirment_ReqID]
				ON #ClientAccountRequirment ([RequirementID])				
				
		Insert into #ClientList(ClientID)		
		 	SELECT  RM.ClientID 
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=RM.RequirementID
				WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
			UNION  	 
			SELECT RM.ClientID 
				FROM MultipleSelection AS MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
					ON SS.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
					ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
					ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				WHERE Ms.CompanyID=@CompanyID 
					AND MS.ActionTaken = 3
					AND SM.SubmissionStatus = 2
					AND SS.ActionID >= 3
					AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
			UNION
			SELECT RM.ClientID 
				FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
					INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
					INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
					INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID		
					--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID		
					--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken>= 5
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
			UNION
			SELECT RM.ClientID 
				FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID		
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
			
		DECLARE  
			@Submission INT
			,@Interview INT
			,@Hired INT
			,@RequirementCount INT
			
		Insert into #CurrClientSummary (
		ClientID, 
		TotalJobs, 
		TotalSubmission, 
		TotalInterview, 
		TotalHired, 
		StartDate, 
		EndDate,
		TotalClosedJobs)  
		SELECT 
			CL.CLIENTID, 
			CurrReq.TotalJobs, 
			CurrSub.TotalSubmission, 
			CurrInt.TotalInterview, 
			CurrHire.TotalHired, 
			@startDate as StartDate, 
			@EndDate as EndDate,
			CurrClosedJobs.TotalClosedJobs
		FROM #ClientList CL 
		LEFT JOIN (
			SELECT  
				RM.ClientID, 
				'TotalJobs' = COUNT(RM.RequirementID)
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=RM.RequirementID
			WHERE RM.CompanyID=@CompanyID AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
			GROUP BY RM.ClientId) AS CurrReq ON CurrReq.ClientID = CL.ClientID 
		LEFT JOIN (--Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )  
			SELECT 
				RM.ClientID, 
				'TotalSubmission'=COUNT(RM.RequirementID)
			FROM MultipleSelection AS MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
					ON SS.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
					ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
					ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID		
			WHERE Ms.CompanyID=@CompanyID 
				AND MS.ActionTaken = 3
				AND SM.SubmissionStatus = 2
				AND SS.ActionID >= 3
				AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
			GROUP BY RM.ClientId) CurrSub ON CL.ClientID = CurrSub.ClientID
		LEFT JOIN (--Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )  
			SELECT 
				RM.ClientID, 
				'TotalInterview' = COUNT(RM.RequirementID)
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
				INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID						
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE Ms.CompanyID=@CompanyID
				AND MS.ActionTaken>= 5
				AND (MS.ActionTaken NOT IN (8,9,10))
				AND MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
			GROUP BY RM.ClientId)CurrInt ON CL.ClientID = CurrInt.ClientID
		LEFT JOIN (--Insert into #ClientStatestics (ClientID , [Status] , TotalCount, StartDate )  
			SELECT 
				RM.ClientID, 
				'TotalHired' = COUNT(RM.RequirementID)
			FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
			GROUP BY RM.ClientId)CurrHire ON CL.ClientID = CurrHire.ClientID
		LEFT JOIN (
			SELECT  
				RM.ClientID, 
				'TotalClosedJobs' = COUNT(RM.RequirementID)
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=RM.RequirementID
				LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID=RST.RequirementID
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RST.StatusID IN(3,4)				
			GROUP BY RM.ClientId) AS CurrClosedJobs ON CurrClosedJobs.ClientID = CL.ClientID

		--SELECT @RequirementCount as RequirementCount
		--	 ,@Submission AS 'Submission'
		--	 ,@Interview AS 'Interview'
		--	 ,@Hired AS 'Hired'

		--	DECLARE @PivotColums Varchar(4000) = '', @StrVal NVarchar(max) =''
		--	Select @PivotColums = Stuff((Select Distinct ',['+CM.ClientName + ']' from #ClientStatestics T WITH(NOLOCK) INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = T.ClientId Where Cm.IsActive = 1 order by 1 asc for xml path('')),1,1,'')
			 
		--	 --Select @PivotColums
		
		--SET @StrVal = N'Select [Status], '+@PivotColums+' from (Select CM.ClientName,[Status],TotalCount from #ClientStatestics T WITH(NOLOCK) INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = T.ClientId Where Cm.IsActive = 1 )AS SS
		--	Pivot (min(TotalCount) for ClientName in ('+@PivotColums+') )AS SM '

		   
		--  EXECUTE sp_executesql @strval 
		
   --SET @MonthNum = @MonthNum + 1
   -- END

 
  --DECLARE @Diff int = 0, @PrvEndDate DATETIME = null;
  --SET @PrvEndDate = @Startdate-1;

  --IF @Type = 1
  --  BEGIN
	 --  SET @DIFF = DATEDIFF(YEAR,@Startdate, @EndDate+1)
	 --  SET @Startdate = DATEADD(YEAR,-@DIFF,@Startdate );
  --  END 
  --ELSE IF @Type = 2
  --  BEGIN
	 --  SET @DIFF = DATEDIFF(quarter,@Startdate, @EndDate+1)
	 --  SET @Startdate = DATEADD(QUARTER,-@DIFF,@Startdate );
  --  END 
     
  --ELSE IF @Type = 3
  --  BEGIN
	 --  SET @DIFF = DATEDIFF(Month,@Startdate, @EndDate+1)
	 --  SET @Startdate = DATEADD(MONTH,-@DIFF,@Startdate );
  --  END 
     
  --ELSE IF @Type = 4
  --  BEGIN
	 --  SET @DIFF = DATEDIFF(week,@Startdate, @EndDate+1)
	 --  SET @Startdate = DATEADD(WEEK,-@DIFF,@Startdate );
  --  END 
 
  --ELSE IF @Type = 5
  --  BEGIN
	 --  SET @DIFF = DATEDIFF(day,@Startdate, @EndDate)
	 --  SET @Startdate = DATEADD(DAY,-@DIFF,@Startdate );
  --  END 

  -- ELSE IF @Type = 0
  --  BEGIN
	 --  SET @DIFF = DATEDIFF(DAY, @Startdate, @EndDate)
	 --  SET @Startdate = DATEADD(DAY,-@DIFF,@Startdate );
  --  END
	DECLARE @PYearStartDate datetime,@PYearEndDate datetime;
		IF @Type=1 
			BEGIN				
				SET @PYearStartDate=DATEADD (DAY, -1, @StartDate)
				SET @PYearEndDate=DATEADD (DAY, -1, @EndDate)				
			END		
		ELSE IF @Type=2 --WEEKS
			BEGIN
				--SET @year = DATEPART(year,@StartDate)-1;		
				--SET @week = DATEPART( wk, @StartDate);
				
				--SET @PYearStartDate=dateadd (week, @week, dateadd (year, @year-1900, 0)) - 4 -
				--	 datepart(dw, dateadd (week, @week, dateadd (year, @year-1900, 0)) - 4) + 1
				--SET @PYearEndDate=dateadd(day,6,@PYearStartDate )		

				SET @PYearStartDate=DATEADD(day, -7 ,DATEADD(wk, DATEDIFF(wk,0,@StartDate), -1))
				SET @PYearEndDate=DATEADD(WK, DATEDIFF(WK,0,@StartDate),-2)
			END
			--quater and yea2
		ELSE IF @Type=3
			BEGIN
				SET @PYearStartDate= DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate)-1, 0) --First day of previous month
				SET @PYearEndDate= DATEADD(MONTH, DATEDIFF(MONTH, -1, @StartDate)-1, -1) --Last Day of previous month
			END
		ELSE IF @Type=4
			BEGIN
				SET @PYearStartDate=DATEADD(QQ, DATEDIFF(QQ,0, Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), 0))),0)
				SET @PYearEndDate= Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), -1))				
			END
		ELSE IF @Type=5 
			BEGIN
				SET @PYearStartDate=DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0)
				SET @PYearEndDate=DATEADD(s,-1,DATEADD(YY, DATEDIFF(YY,0,DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0))+1,-1))									
			END
		ELSE 
			BEGIN
				declare @dayDiff int=datediff(day,@enddate,@startdate)	
				SET @PYearEndDate=DATEADD(day,-1,@StartDate)									
				SET @PYearStartDate=DATEADD(day,@dayDiff,@PYearEndDate)				
			END
--Select @StartDate AS PreviousStartDate,@PrvEndDate AS PreviousEndDate
SET @EndDate = @PYearEndDate
SET @StartDate=@PYearStartDate
SET @EndDate=DATEADD(ms, 86399997,@EndDate)

--Select @StartDate AS PreviousStartDate,@EndDate AS PreviousEndDate

   		TRUNCATE TABLE #ClientList

		INSERT INTO #ClientList(ClientID)		
			SELECT  RM.ClientID 
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=RM.RequirementID
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
		UNION
			SELECT RM.ClientID 
			FROM MultipleSelection AS MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
					ON SS.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
					ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
					ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
			WHERE Ms.CompanyID=@CompanyID 
				AND MS.ActionTaken = 3
				AND SM.SubmissionStatus = 2
				AND SS.ActionID >= 3
				AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate	
				AND RM.ClientID <> 110
		UNION
			SELECT RM.ClientID 
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
				INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID	
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID			
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE Ms.CompanyID=@CompanyID
				AND MS.ActionTaken>= 5
				AND (MS.ActionTaken NOT IN (8,9,10))
				AND MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
		UNION 
			SELECT RM.ClientID 
			FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND ISNULL(E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
				
		TRUNCATE TABLE #UserByLocation
		TRUNCATE TABLE #ClientAccountRequirment
		
		INSERT INTO #UserByLocation
			SELECT UserID FROM UserMaster WITH(NOLOCK)
		
		INSERT INTO #ClientAccountRequirment
			SELECT DISTINCT rm.RequirementID
			FROM RequirementMaster RM WITH(NOLOCK) 
				INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
				LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
				LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID
				LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID
			WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
				AND  ((@Inhouse>0 AND 1=1)
						OR( @Inhouse=0 AND 
							(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
									(select RequirementID FROM RequirementAssignTxn a 
										INNER JOIN @UserTemp amuser ON amuser.UserID= a.UserID
										WHERE a.RequirementID = RM.RequirementID  AND a.IsRequirementAssignedActive=1 and a.UserID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.TeamLead
												WHERE a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.AccountManager
												WHERE a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.SDMID
												WHERE a.RequirementID = RM.RequirementID and a.SDMID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.DSDID
												WHERE a.RequirementID = RM.RequirementID and a.DSDID = @LogInUserID
										)
									)
								))))
							--For Filters--
				AND ((@ClubID > 0 and CM.ClubID = @ClubID) OR (@ClubID = 0 and 1 = 1))
				AND ((@IsClient=0 AND 1 = 1) OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ','))))
				AND ((@MSPMasterID > 0 and CLIENT.MSPMasterID = @MSPMasterID) OR (@MSPMasterID = 0 and 1 = 1))
				AND (((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND RAT.UserID IN(SELECT UserID FROM @UserTemp)))
					

		INSERT INTO #PrvClientSummary (
			ClientID, 
			TotalJobs, 
			TotalSubmission, 
			TotalInterview, 
			TotalHired, 
			StartDate, 
			EndDate,
			TotalClosedJobs)  
		SELECT 
			CL.CLIENTID, 
			PrvReq.TotalJobs, 
			PrvSub.TotalSubmission, 
			PrvInt.TotalInterview, 
			PrvHire.TotalHired, 
			@startDate as StartDate, 
			@EndDate as EndDate,
			PvrclosedJobs.TotalClosedJobs
		FROM #ClientList CL 
		LEFT JOIN (
			SELECT  
				RM.ClientID, 
				'Totaljobs' = COUNT(RM.RequirementID)
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=RM.RequirementID
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
			GROUP BY RM.ClientId) PrvReq ON CL.ClientID = PrvReq.ClientID
		LEFT JOIN (--Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )  
			SELECT 
				RM.ClientID, 
				'TotalSubmission' = COUNT(RM.RequirementID)
			FROM MultipleSelection AS MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
					ON SS.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
					ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
					ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
			WHERE Ms.CompanyID=@CompanyID 
				AND MS.ActionTaken = 3
				AND SM.SubmissionStatus = 2
				AND SS.ActionID >= 3
				AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
			GROUP BY RM.ClientId) PrvSub ON CL.ClientID = PrvSub.ClientID
		LEFT JOIN (--Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )  
			SELECT 
				RM.ClientID, 
				'TotalInterview' = COUNT(RM.RequirementID)
			FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
				INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID				
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE Ms.CompanyID=@CompanyID
				AND MS.ActionTaken>= 5
				AND (MS.ActionTaken NOT IN (8,9,10))
				AND MS.ActionTakenDate	BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
			GROUP BY RM.ClientId)PrvInt ON CL.ClientID = PrvInt.ClientID
		LEFT JOIN (--Insert into #ClientStatestics (ClientID , [Status] , TotalCount, StartDate )  
			SELECT 
				RM.ClientID, 
				'TotalHired'= COUNT(RM.RequirementID)
			FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				--INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
 				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE SS.CompanyID=@CompanyID
					AND SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND ISNULL(E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110
			GROUP BY RM.ClientId)PrvHire ON CL.ClientID = PrvHire.ClientID
		LEFT JOIN (
			SELECT  
				RM.ClientID, 
				'TotalClosedJobs' = COUNT(RM.RequirementID)
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=RM.RequirementID
				LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID=RST.RequirementID
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RST.StatusID IN(3,4)				
			GROUP BY RM.ClientID) AS PvrclosedJobs ON PvrclosedJobs.ClientID = CL.ClientID

		--SELECT @RequirementCount as RequirementCount
		--	 ,@Submission AS 'Submission'
		--	 ,@Interview AS 'Interview'
		--	 ,@Hired AS 'Hired'

		--	DECLARE @PivotColums Varchar(4000) = '', @StrVal NVarchar(max) =''
		--	Select @PivotColums = Stuff((Select Distinct ',['+CM.ClientName + ']' from #ClientStatestics T WITH(NOLOCK) INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = T.ClientId Where Cm.IsActive = 1 order by 1 asc for xml path('')),1,1,'')
			 
		--	 --Select @PivotColums
		
		--SET @StrVal = N'Select [Status], '+@PivotColums+' from (Select CM.ClientName,[Status],TotalCount from #ClientStatestics T WITH(NOLOCK) INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = T.ClientId Where Cm.IsActive = 1 )AS SS
		--	Pivot (min(TotalCount) for ClientName in ('+@PivotColums+') )AS SM '

		   
		--  EXECUTE sp_executesql @strval 
		
		--Select * from #PrvClientSummary
		--Select * from #CurrClientSummary

		 
		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment

		;WITH CL AS (
				SELECT 
					T.ClientID, 
					CM.ClientName 
				FROM #ClientList T 
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON T.ClientID = CM.ClientID
			UNION 
				SELECT 
					0 ClientID, 
					'-Over all:' ClientName)
					,PrvClientSummary AS (
									SELECT 
										P.ClientID, 
										CAST(P.TotalJobs  as DECIMAL(9,2)) TotalJobs, 
										CAST(P.TotalSubmission  as DECIMAL(9,2)) TotalSubmission, 
										CAST(P.TotalInterview  as DECIMAL(9,2)) TotalInterview,  
										CAST(P.TotalHired  as DECIMAL(9,2)) TotalHired,
										CAST(P.TotalClosedJobs as DECIMAL(9,2)) TotalClosedJobs 
									FROM #PrvClientSummary P
								UNION ALL
									SELECT 
										000 as ClientID, 
										Sum(CAST(P.TotalJobs  as DECIMAL(9,2))) AS TotalJobs, 
										SUM(CAST(P.TotalSubmission  as DECIMAL(9,2))) as TotalSubmission, 
										SUM(CAST(P.TotalInterview  as DECIMAL(9,2))) as TotalInterview,  
										SUM(CAST(P.TotalHired  as DECIMAL(9,2))) as TotalHired,
										SUM(CAST(P.TotalClosedJobs as DECIMAL(9,2))) TotalClosedJobs 
									FROM #PrvClientSummary P) 
					,CurrClientSummary AS(
									SELECT 
										C.ClientID, 
										CAST(C.TotalJobs  as DECIMAL(9,2)) AS TotalJobs, 
										CAST(C.TotalSubmission  as DECIMAL(9,2)) as TotalSubmission, 
										CAST(C.TotalInterview  as DECIMAL(9,2)) as TotalInterview,  
										CAST(C.TotalHired  as DECIMAL(9,2)) as TotalHired,
										CAST(C.TotalClosedJobs as DECIMAL(9,2)) TotalClosedJobs 
									FROM #CurrClientSummary C
								UNION ALL
									SELECT 
										000 as ClientID, 
										Sum(CAST(C.TotalJobs  as DECIMAL(9,2))) AS TotalJobs, 
										SUM(CAST(C.TotalSubmission  as DECIMAL(9,2))) as TotalSubmission, 
										SUM(CAST(C.TotalInterview  as DECIMAL(9,2))) as TotalInterview,  
										SUM(CAST(C.TotalHired  as DECIMAL(9,2))) as TotalHired,
										SUM(CAST(C.TotalClosedJobs as DECIMAL(9,2))) TotalClosedJobs 
									FROM #CurrClientSummary C
		)
		,RImp AS (
				SELECT 
					CL.ClientID, 
					CL.ClientName, 
					CAST(P.TotalJobs AS INT) as PrvTotalJobs,
					CAST(P.TotalSubmission AS INT) as PrvTotalSubmission, 
					CAST(P.TotalInterview AS INT) as PrvTotalInterview, 
					CAST(P.TotalHired AS INT) as PrvTotalHired, --P.StartDate, P.EndDate,--C.ClientID , 
					CAST(P.TotalClosedJobs AS INT) PvrTotalClosedJobs,
					CAST(C.TotalJobs AS INT) TotalJobs, 
					CAST(C.TotalSubmission AS INT) TotalSubmission, 
					CAST(C.TotalInterview AS INT) TotalInterview, 
					CAST(C.TotalHired AS INT) TotalHired, --, C.StartDate, C.EndDate 
					CAST(C.TotalClosedJobs AS INT) TotalClosedJobs
					,[SubPerJobsPrv] = CAST(CASE WHEN P.TotalSubmission > 0 THEN  (P.TotalSubmission / P.TotalJobs) ELSE 0 END AS DECIMAL(9,2))		 
					,[SubToHirePrv] = CAST(CASE WHEN P.TotalSubmission > 0 and P.TotalHired > 0 THEN  (P.TotalSubmission / P.TotalHired) ELSE 0 END AS DECIMAL(9,2))			 
					,[SubToInterviewPrv] = CAST(CASE WHEN P.TotalSubmission > 0 and P.TotalInterview > 0 THEN  (P.TotalSubmission / P.TotalInterview) ELSE 0 END AS DECIMAL(9,2))			 
					,[InterviewToHirePrv] = CAST(CASE WHEN P.TotalHired > 0 and P.TotalInterview > 0 THEN  ( P.TotalInterview / P.TotalHired) ELSE 0 END AS DECIMAL(9,2))			 
					,[CloseRatePrv] = CAST(CASE WHEN P.TotalHired > 0 and P.TotalJobs > 0 THEN  (P.TotalHired/P.TotalJobs) ELSE 0 END		AS DECIMAL(9,2))	*100 
					,[CloseRatioPrv] = CAST(CASE WHEN P.TotalHired > 0 and P.TotalClosedJobs > 0 THEN  (P.TotalHired/P.TotalClosedJobs) ELSE 0 END		AS DECIMAL(9,2))	*100 
		
					,[SubPerJobsCurr] = CAST(CASE WHEN C.TotalSubmission > 0 THEN  (C.TotalSubmission / C.TotalJobs) ELSE 0 END	AS DECIMAL(9,2))	 
					,[SubToHireCurr] = CAST(CASE WHEN C.TotalSubmission > 0 and C.TotalHired > 0 THEN  (C.TotalSubmission / C.TotalHired) ELSE 0 END	AS DECIMAL(9,2))	 
					,[SubToInterviewCurr] = CAST(CASE WHEN C.TotalSubmission > 0 and C.TotalInterview > 0 THEN  (C.TotalSubmission / C.TotalInterview) ELSE 0 END	AS DECIMAL(9,2))	 
					,[InterviewToHireCurr] = CAST(CASE WHEN C.TotalHired > 0 and C.TotalInterview > 0 THEN  ( C.TotalInterview / C.TotalHired) ELSE 0 END		AS DECIMAL(9,2)) 
					,[CloseRateCurr] = CAST(CASE WHEN C.TotalHired > 0 and C.TotalJobs > 0 THEN  (C.TotalHired/C.TotalJobs) ELSE 0 END	AS DECIMAL(9,2))*100
					,[CloseRatioCurr] = CAST(CASE WHEN C.TotalHired > 0 and C.TotalClosedJobs > 0 THEN  (C.TotalHired/C.TotalClosedJobs) ELSE 0 END		AS DECIMAL(9,2))	*100 
					,ClientCategory=ISNULL(CM.Category,'') 
					,PriorityCategoryName=ISNULL(PCM.PriorityCategoryName,'')
					,MSPName=ISNULL(MSP.MSPName,'')
					,MSP.MSPMasterID
				FROM CL
					LEFT JOIN PrvClientSummary P ON CL.ClientID = P.ClientID
					LEFT JOIN CurrClientSummary C on CL.ClientID = C.ClientID
					LEFT JOIN ClientMaster CM ON CL.ClientID=CM.ClientID
					LEFT JOIN PriorityCategoryMaster PCM  WITH(NOLOCK) ON PCM.PriorityCategoryID=CM.PriorityCategoryID
					LEFT JOIN MSPMaster MSP  WITH(NOLOCK) ON MSP.MSPMasterID=CM.MSPMasterID
			)

	SELECT
		  ClientID,
		  CASE WHEN ClientName = '-Over all:' THEN 'Over All' ELSE ClientName END ClientName,
		  PrvTotalJobs,
		  PrvTotalSubmission,
		  PrvTotalInterview,
		  PrvTotalHired,
		  PvrTotalClosedJobs, 
		  TotalJobs,
		  TotalSubmission, 
		  TotalInterview, 
		  TotalHired, 
		  TotalClosedJobs
		  
		  ,[SubPerJobsPrv]
		  ,[SubToHirePrv]
		  ,[SubToInterviewPrv]
		  ,[InterviewToHirePrv]
		  ,[CloseRatePrv]
		  ,[CloseRatioPrv]

		  ,[SubPerJobsCurr]
		  ,[SubToHireCurr]
		  ,[SubToInterviewCurr]
		  ,[InterviewToHireCurr]
		  ,[CloseRateCurr]
		  ,[CloseRatioCurr]
		 
		  ,[SubPerJobsRI] = CAST(CASE WHEN [SubPerJobsPrv] <> 0 THEN  ([SubPerJobsCurr] / [SubPerJobsPrv])-1 ELSE 0 END	AS DECIMAL(9,2))	 
		  ,[SubToHireRI] = CAST(CASE WHEN [SubToHirecurr]  <> 0 THEN  ([SubToHirePrv] / [SubToHireCurr])-1 ELSE 0 END	AS DECIMAL(9,2))	 
		  ,[SubToInterviewRI] = CAST(CASE WHEN [SubToInterviewCurr] <> 0 THEN  ([SubToInterviewPrv] / [SubToInterviewCurr]) -1 ELSE 0 END	AS DECIMAL(9,2))	 
		  ,[InterviewToHireRI] = CAST(CASE WHEN [InterviewToHireCurr] <> 0 THEN  ([InterviewToHirePrv] / [InterviewToHireCurr]) -1 ELSE 0 END	AS DECIMAL(9,2))	 
		  ,[CloseRateRI] = CAST(CASE WHEN [CloseRatePrv] <> 0 THEN  ([CloseRateCurr] / [CloseRatePrv]) -1 ELSE 0 END	AS DECIMAL(9,2))
		  ,[CloseRatioRI] = CAST(CASE WHEN [CloseRatioPrv] <> 0 THEN  ([CloseRatioCurr] / [CloseRatioPrv]) -1 ELSE 0 END	AS DECIMAL(9,2))
		  --,ClientCategory
		  --,PriorityCategoryName
		  --,MSPName
		  --,MSPMasterID
	FROM RImp t
	WHERE ClientID = 0 --We need it 'Over All' here
	ORDER BY t.ClientName ASC;

		  DROP TABLE #PrvClientSummary;
		  DROP TABLE #CurrClientSummary;
		  DROP TABLE #ClientList;
	SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END;

GO

