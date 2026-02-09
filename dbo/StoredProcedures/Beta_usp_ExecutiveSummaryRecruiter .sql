CREATE PROCEDURE [Beta_usp_ExecutiveSummaryRecruiter ]
/*
	Author		:	Nehal Thakkar
	Update date	:	12/29/2021
	Description	:	Executive summary for Admin Header - Ratio Improvement Admin/Club Dashboard.
 	Parameters	:	
	
	Exec [Beta_usp_Club_ExecutiveSummaryRecruiter] 1,3,'12/01/2021','12/31/2021',1,0,0,0,NULL,0

DECLARE
*/
@CompanyID INT  = 0
,@Type INT = 0 -------- 1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@ClientAccountTypeID INT=0
,@LogInUserID INT=0
,@ClubID INT=0
,@ClientIDs VARCHAR(2000)=NULL--Nehal
,@UserIDs VARCHAR(2000)=NULL
,@RoleID INT=0
,@MspMasterID INT=0
AS
BEGIN
BEGIN TRY
		SET NOCOUNT ON	
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTEDThere is already an object named '#ClientAccountRequirment' in the database.
		
		IF Object_id('tempdb..#CurrClientSummary') IS NOT NULL
			BEGIN
				DROP TABLE #CurrClientSummary
			END
		IF OBJECT_ID('tempdb..#TmpFinal') IS NOT NULL
			BEGIN
				DROP TABLE #TmpFinal
			END

			IF @StartDate is null
			BEGIN
				SET @StartDate=GETDATE()
				SET @EndDate=GETDATE()
			END
		IF @ClubID=0
			BEGIN
				SET @ClubID=NULL
			END
		--Start Nehal
		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		IF @MspMasterID=0
			BEGIN
				SET @MspMasterID=NULL
			END
		--End
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END

		
		SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)						
		SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))

		--SET Previous year Date
			DECLARE @year int;
		DECLARE @week int;
		DECLARE @PYearStartDate datetime,@PYearEndDate datetime;
			

		IF @Type=1 
			BEGIN				
				SET @PYearStartDate=DATEADD (DAY, -1, @StartDate)
				SET @PYearEndDate=DATEADD (DAY, -1, @EndDate)				
			END		
		ELSE IF @Type=2 --WEEKS
			BEGIN
				SET @year = DATEPART(year,@StartDate)-1;		
				SET @week = DATEPART( wk, @StartDate);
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

		SET @PYearEndDate=DATEADD(ms, 86399997,convert(varchar(12), @PYearEndDate ,101))
		
		
		--End of Previous year Date

		--GET THE USER BY ROLE 
		DECLARE @UserTemp TABLE (UserID INT );

		IF @UserIDs = ''
			BEGIN
				SET @UserIDs = null;
			END

		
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
		
		--END OF Filter User
		SELECT RequirementID,UserID,ActionTaken,SubmissionStatus,IsCurrent 
			INTO #TmpFinal FROM ( 
				-- Assign Req Current 
			SELECT RAT.RequirementID,RAT.UserID,17 as ActionTaken, SubmissionStatus=0,1 AS IsCurrent
				FROM RequirementAssignTxn RAT WITH (NOLOCK)
					WHERE RAT.CompanyID = @CompanyID
					AND rat.IsRequirementAssignedActive = 1
					AND RAT.RequirementAssignDate BETWEEN @StartDate AND @EndDate
			UNION ALL--submisison Current
			SELECT SS.RequirementID,MS.UserID,MSAction.ActionTaken,SubmissionStatus,1 as IsCurrent
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID 
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3	AND MSAction.SelectionID = Ms.SelectionID
				WHERE Ms.CompanyID = @CompanyID 
					AND MS.ActionTaken=3 		
					AND MSAction.ActionTakenDate BETWEEN @StartDate AND @EndDate
			
			UNION ALL --Interview Current
				SELECT SS.RequirementID,MSAction.UserID,MS.ActionTaken,SubmissionStatus=0,1 as IsCurrent
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
					INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN ( SELECT ID.InterviewDetailID,
						 ID.InterviewID,
						 ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,
						 InterviewDateTime
					FROM InterviewDetail ID WITH (NOLOCK)
					) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
				WHERE Ms.CompanyID = @CompanyID
					AND IDtl.InterviewDateTime BETWEEN @StartDate AND @EndDate
					AND Ms.ActionTaken = 5							
			
			UNION ALL --Hired Current
				SELECT S.RequirementID,MSAction.UserID,MS.ActionTaken, SubmissionStatus=0,1 as IsCurrent
				FROM Selection S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
					LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
				WHERE Ms.CompanyID = @CompanyID
					AND SS.ActionID = 7
					AND Ms.ActionTaken = 7
					AND OAM.HiringStatusID = 2
					AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
			
			--previous count for compare 
			UNION ALL-- Assign Req Previous
				SELECT RAT.RequirementID,RAT.UserID,17 as ActionTaken, SubmissionStatus=0,0 AS IsCurrent
				FROM RequirementAssignTxn RAT WITH (NOLOCK)
					WHERE RAT.CompanyID = @CompanyID
					AND rat.IsRequirementAssignedActive = 1
					AND RAT.RequirementAssignDate BETWEEN @PYearStartDate AND @PYearEndDate
			
			UNION ALL --Submission Previous 
				SELECT SS.RequirementID,MS.UserID,MSAction.ActionTaken,SubmissionStatus,0 as IsCurrent
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID 
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3	AND MSAction.SelectionID = Ms.SelectionID
				WHERE Ms.CompanyID = @CompanyID 
					AND MS.ActionTaken=3 		
					AND MSAction.ActionTakenDate BETWEEN @PYearStartDate AND @PYearEndDate
			
			UNION ALL --Interview Previous
				SELECT SS.RequirementID,MSAction.UserID,MS.ActionTaken,SubmissionStatus=0,0 as IsCurrent
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
					INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN ( SELECT ID.InterviewDetailID,
						 ID.InterviewID,
						 ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,
						 InterviewDateTime
					FROM InterviewDetail ID WITH (NOLOCK)
					) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
				WHERE Ms.CompanyID = @CompanyID
					AND IDtl.InterviewDateTime BETWEEN @PYearStartDate AND @PYearEndDate
					AND Ms.ActionTaken = 5							
			
			UNION ALL --hired Previous
				SELECT S.RequirementID,MSAction.UserID,MS.ActionTaken, SubmissionStatus=0,0 as IsCurrent
				FROM Selection S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
					LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
				WHERE Ms.CompanyID = @CompanyID
					AND SS.ActionID = 7
					AND Ms.ActionTaken = 7
					AND OAM.HiringStatusID = 2
					AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)
						BETWEEN @PYearStartDate AND @PYearEndDate
			)S


			SELECT StartDate,EndDate,CurrentJobCount,CurrentSubmission,CurrentInterview,CurrentHires,PreviousJobCount,PreviousSubmission,PreviousInterview,PreviousHires
			INTO #CurrClientSummary
			FROM (			
				SELECT
					StartDate=@StartDate
					,EndDate=@EndDate 					
					,CurrentJobCount= sum(CASE WHEN ActionTaken=17 AND IsCurrent=1 THEN 1 ELSE 0 END)
					,CurrentSubmission=sum(CASE WHEN ActionTaken=3 AND SubmissionStatus=2 AND IsCurrent=1 THEN 1 ELSE 0 END)
					,CurrentInterview=sum(CASE WHEN ActionTaken=5 AND IsCurrent=1 THEN 1 ELSE 0 END)
					,CurrentHires=sum(CASE WHEN ActionTaken=7 AND IsCurrent=1 THEN 1 ELSE 0 END)
				
					,PreviousJobCount = sum(CASE WHEN ActionTaken=17 AND IsCurrent=0 THEN 1 ELSE 0 END)
					,PreviousSubmission=sum(CASE WHEN ActionTaken=3 AND SubmissionStatus=2 AND IsCurrent=0 THEN 1 ELSE 0 END)
					,PreviousInterview=sum(CASE WHEN ActionTaken=5 AND IsCurrent=0 THEN 1 ELSE 0 END)
					,PreviousHires=sum(CASE WHEN ActionTaken=7 AND IsCurrent=0 THEN 1 ELSE 0 END)
				FROM  #TmpFinal CC WITH(NOLOCK)
				INNER JOIN RequirementMaster RM with(nolock) ON RM.RequirementID=CC.RequirementID
				INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
				LEFT JOIN UserMaster UM  WITH(NOLOCK) ON cc.UserID=UM.UserID
				LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=CC.RequirementID
				LEFT JOIN UserMaster AccountManager WITH(NOLOCK) ON AccountManager.UserID=RT.AccountManager
				LEFT JOIN UserMaster SDM WITH(NOLOCK) ON SDM.UserID=RT.SDMID
				LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON TeamLead.UserID=RT.TeamLead
				LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
				WHERE ((@RoleID = 0) AND (1=1)) OR
					(((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND  UM.UserID IN(SELECT UserID FROM @UserTemp) )
					)	
				AND CM.ClubID=ISNULL(@ClubID,CM.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)--Nehal
				AND CLIENT.MSPMasterID=ISNULL(@MSPMasterID,CLIENT.MSPMasterID)
				 )S
		
		;with RationImprove as (
			Select 
				CurrentJobCount
				,CurrentSubmission
				,CurrentInterview
				,CurrentHires
				
				,PreviousJobCount 
				,PreviousSubmission
				,PreviousInterview
				,PreviousHires

				,SubPerJobsCurr = CAST(CASE WHEN C.CurrentSubmission > 0 THEN  (C.CurrentSubmission / convert(decimal(9,2),C.CurrentJobCount,0)) ELSE 0 END	AS DECIMAL(9,2))	 
				,SubToHireCurr = CAST(CASE WHEN C.CurrentSubmission > 0 and C.CurrentHires > 0 THEN  (C.CurrentSubmission / convert(decimal(9,2),C.CurrentHires)) ELSE 0 END	AS DECIMAL(9,2))	 
				,SubToInterviewCurr = CAST(CASE WHEN C.CurrentSubmission > 0 and C.CurrentInterview > 0 THEN  (C.CurrentSubmission / convert(decimal(9,2),C.CurrentInterview)) ELSE 0 END	AS DECIMAL(9,2))	 
				,InterviewToHireCurr = CAST(CASE WHEN C.CurrentHires > 0 and C.CurrentInterview > 0 THEN  ( C.CurrentInterview / convert(decimal(9,2),C.CurrentHires)) ELSE 0 END		AS DECIMAL(9,2)) 
				,CloseRateCurr = CAST(CASE WHEN C.CurrentHires > 0 and C.CurrentJobCount > 0 THEN  (C.CurrentHires/convert(decimal(9,2),C.CurrentJobCount)) ELSE 0 END	AS DECIMAL(9,2))*100
				
				,SubPerJobsPrv = CAST(CASE WHEN C.PreviousSubmission > 0 THEN  (C.PreviousSubmission / convert(decimal(9,2),convert(decimal(9,2),C.PreviousJobCount))) ELSE 0 END AS DECIMAL(9,2))		 
				,SubToHirePrv = CAST(CASE WHEN C.PreviousSubmission > 0 and C.PreviousHires > 0 THEN  (C.PreviousSubmission / convert(decimal(9,2),C.PreviousHires)) ELSE 0 END AS DECIMAL(9,2))			 
				,SubToInterviewPrv = CAST(CASE WHEN C.PreviousSubmission > 0 and C.PreviousInterview > 0 THEN  (C.PreviousSubmission / convert(decimal(9,2),C.PreviousInterview)) ELSE 0 END AS DECIMAL(9,2))			 
				,InterviewToHirePrv = CAST(CASE WHEN C.PreviousHires > 0 and C.PreviousInterview > 0 THEN  ( C.PreviousInterview / convert(decimal(9,2),C.PreviousHires)) ELSE 0 END AS DECIMAL(9,2))			 
				,CloseRatePrv = CAST(CASE WHEN C.PreviousHires > 0 and C.PreviousJobCount > 0 THEN  (C.PreviousHires/convert(decimal(9,2),C.PreviousJobCount)) ELSE 0 END AS DECIMAL(9,2))*100	 
			FROM #CurrClientSummary C
		)
  
		--select * from RationImprove

		 Select   
		 'Over All' as UserName
		 ,PrvTotalJobs=PreviousJobCount
		 ,PrvTotalSubmission=PreviousSubmission
		 ,PrvTotalInterview=PreviousInterview
		 ,PrvTotalHired=PreviousHires
		 ,TotalJobs=CurrentJobCount
		 ,TotalSubmission=CurrentSubmission
		 ,TotalInterview=CurrentInterview
		 ,TotalHired=CurrentHires
		 ,SubPerJobsPrv
		 ,SubToHirePrv
		 ,SubToInterviewPrv
		 ,InterviewToHirePrv
		 ,CloseRatePrv
		 ,SubPerJobsCurr
		 ,SubToHireCurr
		 ,SubToInterviewCurr
		 ,InterviewToHireCurr
		 ,CloseRateCurr
		 ,SubPerJobsRI = CAST(CASE WHEN [SubPerJobsPrv] <> 0 THEN  ([SubPerJobsCurr] / [SubPerJobsPrv])-1 ELSE 0 END	AS DECIMAL(9,2))	 
		 ,SubToHireRI = CAST(CASE WHEN [SubToHirecurr]  <> 0 THEN  ([SubToHirePrv] / [SubToHireCurr])-1 ELSE 0 END	AS DECIMAL(9,2))	 
		 ,SubToInterviewRI = CAST(CASE WHEN [SubToInterviewCurr] <> 0 THEN  ([SubToInterviewPrv] / [SubToInterviewCurr]) -1 ELSE 0 END	AS DECIMAL(9,2))	 
		 ,InterviewToHireRI = CAST(CASE WHEN [InterviewToHireCurr] <> 0 THEN  ([InterviewToHirePrv] / [InterviewToHireCurr]) -1 ELSE 0 END	AS DECIMAL(9,2))	 
		 ,CloseRateRI = CAST(CASE WHEN [CloseRatePrv] <> 0 THEN  ([CloseRateCurr] / [CloseRatePrv]) -1 ELSE 0 END	AS DECIMAL(9,2))
		 FROM RationImprove T 
		 
		 DROP TABLE #CurrClientSummary;
		 

	SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

