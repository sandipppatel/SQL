CREATE PROCEDURE [Beta_usp_Report_TRKPISummary]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 03/19/2020
-- Description	: Get All Recruiter KPI
--Parameters	: Exec [Beta_usp_Report_TRKPISummary] 0,1,0,0,2019,1
-- =============================================
	@UserID INT = 0
	,@Kpitype INT = 0
	,@DatePreset INT=1
	,@QuarterOrMonth INT=1
	,@Year INT=0
	,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@UserID=0)
			BEGIN
				SET @UserID=NULL
			END
		DECLARE @StartDate DATETIME = NULL
			,@EndDate DATETIME = NULL
			,@PStartDate DATETIME= NULL
			,@PEndDate DATETIME= NULL
			,@CalVal INT= 0
			,@CurPosition INT=0
			,@CurReq INT= 0
			,@PYHires INT= 0
			,@PYHeadCnt INT= 0
			,@PYearStr VARCHAR(20)
			,@CYearStr VARCHAR(20)
		DECLARE @pyear int
			,@PreviousAchievedRevenue DECIMAl(18,2)
			,@AchievedRevenue DECIMAl(18,2)
			,@MonthOrQuarterName VARCHAR(25)
			,@PMonthOrQuarterName VARCHAR(25)

			,@HiredPerMonth INT = 0,
		  @PYHiredPerMonth INT = 0,
		  @SubmitPerDay INT = 0 , 
		  @PYSubmitPerDay INT = 0
	
		SET @pyear=@year-1

		IF(@DatePreset=0)
			BEGIN
				SET @CalVal = 12;
				SET @StartDate=DATEADD(yy,@year-1900,0)
				SET @EndDate=DATEADD(yy,@year-1899,-1)

				SET @PStartDate=DATEADD(yy,@pyear-1900,0)
				SET @PEndDate=DATEADD(yy,@pyear-1899,-1)
				
				SET @PYearStr=LTRIM(RTRIM(STR(DATEPART(YEAR,@pStartDate))))
				SET @CYearStr=LTRIM(RTRIM(STR(DATEPART(YEAR,@StartDate))))
			END

		ELSE IF(@DatePreset=1)
			BEGIN
				SET @CalVal = 1;
				SET @StartDate=DATEADD(MONTH, @QuarterOrMonth - 1, DATEADD(YEAR, @year - 1900, 0)) 
				SET @EndDate=DATEADD(MONTH, @QuarterOrMonth,DATEADD(YEAR, @year - 1900, -1)) 
				SET @MonthOrQuarterName= DateName(MONTH,DATEADD(MONTH,@QuarterOrMonth,0)-1)

				IF(@Kpitype=2)
					BEGIN
						SET @PStartDate=DATEADD(month,-1,@StartDate)
						SET @PEndDate=DATEADD(month,-1,@EndDate)
					END
				ELSE
					BEGIN
						SET @PStartDate=DATEADD(MONTH, @QuarterOrMonth - 1, DATEADD(YEAR, @pyear - 1900, 0)) 
						SET @PEndDate=DATEADD(MONTH, @QuarterOrMonth,DATEADD(YEAR, @pyear - 1900, -1)) 		
					END 		

				SET @PYearStr= CONCAT(DateName(MONTH,@PStartDate),'-', LTRIM(RTRIM(STR(DATEPART(YEAR,@pStartDate)))))
				SET @CYearStr=CONCAT(DateName(MONTH,@StartDate),'-', LTRIM(RTRIM(STR(DATEPART(YEAR,@StartDate)))))
			END 
		ELSE IF(@DatePreset=2)
			BEGIN
				SET @CalVal = 3;
				SET @StartDate=DATEFROMPARTS(@year,(@QuarterOrMonth * 3)-2,1) 
				SET @EndDate=EOMONTH(DATEFROMPARTS(@year,@QuarterOrMonth * 3,1)) 
		
				SET @PStartDate=DATEFROMPARTS(@pyear,(@QuarterOrMonth * 3)-2,1) 
				SET @PEndDate=EOMONTH(DATEFROMPARTS(@pyear,@QuarterOrMonth * 3,1)) 

				SET @PYearStr=FORMAT(datepart(quarter,@PStartDate),'Q#-')+FORMAT(@PStartDate,'yyyy')
				SET @CYearStr=FORMAT(datepart(quarter,@StartDate),'Q#-')+FORMAT(@StartDate,'yyyy')
			END            


		SELECT @HiredPerMonth = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 9  AND AccountManager = @UserID AND Year(@StartDate) = [Year]
		SELECT @PYHiredPerMonth = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 9  AND AccountManager = @UserID AND Year(@PStartDate) = [Year]
		SELECT @SubmitPerDay = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 7  AND AccountManager = @UserID AND Year(@StartDate) = [Year]
		SELECT @PYSubmitPerDay = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 7  AND AccountManager = @UserID AND Year(@PStartDate) = [Year]

		SET  @PYHiredPerMonth  = (CASE WHEN @PYHiredPerMonth = 0 THEN @HiredPerMonth ELSE @PYHiredPerMonth END) 
  
		SET @PYSubmitPerDay = (CASE WHEN @PYSubmitPerDay = 0 THEN @SubmitPerDay ELSE @PYSubmitPerDay END)

		 IF OBJECT_ID('tempdb..#TempCount') IS NOT NULL
			BEGIN
				DROP TABLE #TempCount
			END

		IF OBJECT_ID('tempdb..#TempRequirement') IS NOT NULL
			BEGIN
				DROP TABLE #TempRequirement
			END
		

		 SELECT RAT.UserID
				,CurrentPosition=SUM(RM.PositionsOpened)
				,CurrentReq=COUNT(1)
		 INTO #TempRequirement
		 FROM RequirementMaster RM
			  INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID
		 WHERE RM.CompanyID=@CompanyID AND CAST(RM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND RAT.UserID = ISNULL(@UserID,RAT.UserID)
		 GROUP BY RAT.UserID


			Create TABLE #tempCount (UserID int,
										Years int,
										CurrentName VARCHAR(20),
										DT DATE,
										OfferAcceptanceRatio Numeric(8,2),
										OfferAcceptance INT ,
										SubmissionsRatio Numeric(8,2),
										Submission  INT,
										SurveyRatio Numeric(8,2),
										SurveyResults INT,
										HiredRatio Numeric(8,2),
										Hires int 
									)

		INSERT INTO #tempCount(UserID,Years,CurrentName,DT,OfferAcceptanceRatio, OfferAcceptance, SubmissionsRatio, Submission, SurveyRatio, SurveyResults, HiredRatio, Hires )

	    	    SELECT UM.UserID,
						Year(@PEndDate) AS  Years,
						CurrentName='Currents',
						@PStartDate,					   
					    [dbo].[UDF_GetTROfferAcceptanceRation](@PStartDate, @PEndDate, UM.UserID) AS OfferAcceptanceRatio ,
					    [Offer Acceptance] = (
					   SELECT  Count(1)
						  FROM dbo.Selection S1 WITH (NOLOCK)
						  Inner JOIN dbo.SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = S1.SelectionID
						  INNER JOIN dbo.MultipleSelection MS1 WITH (NOLOCK) ON s1.SelectionID = MS1.SelectionID
						  left JOIN dbo.OfferAcceptedTXN OAT1 WITH (NOLOCK) ON OAT1.MultipleSelectionID = MS1.MultipleSelectionID
						  left JOIN dbo.OfferAcceptedMaster OAM1 WITH (NOLOCK) ON OAM1.OfferAcceptedID = OAT1.OfferAcceptedID
						  left join dbo.UserMaster UM1 WITH(NOLOCK) ON UM1.UserID = Ms1.UserID
						  WHERE MS1.ActionTaken  IN (7) 
							 AND EXISTS(Select 1 from dbo.MultipleSelection MS11 WITH (NOLOCK) 
							 Where Ms11.ActionTaken = 3 and MS11.SelectionID = Ms1.SelectionID
								and ms11.UserID= @UserID 
								    and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@PStartDate, MS11.ActionTakenDate) AS DATE)
											 AND CAST(ISNULL(@PEndDate, MS11.ActionTakenDate) AS DATE)
								)
					   ),
					   (
					   (
					    (
						   SELECT COUNT(1)
						   FROM vw_SubmissionByUser SBU WITH (NOLOCK)
						   WHERE SBU.UserID = UM.UserID
							  AND CAST(SBU.ActionTakenDate AS DATE) BETWEEN CAST(@PStartDate AS DATE)  AND  CAST(@PEndDate AS DATE) 
						  ) * 100
						) 
						  /  @PYSubmitPerDay
					    )
					     SubmissionsRatio ,
						[Submissions] = (
						   SELECT COUNT(1)
						   FROM vw_SubmissionByUser SBU WITH (NOLOCK)
						   WHERE SBU.UserID = UM.UserID
							  AND CAST(SBU.ActionTakenDate AS DATE) BETWEEN CAST(@PStartDate AS DATE)  AND  CAST(@PEndDate AS DATE) 
						  ),
			 [dbo].[UDF_GetUserRequirementSurveyAnsPer](UM.UserID, @PStartDate, @PEndDate) SurveyRatio,
			[PositiveCandidateSurveyResults] =  (
			 SELECT   Count(Distinct CONCAT(CM.CandidateID, RM.RequirementID))
				    FROM  dbo.CandidateRepliedWith AS  CRW WITH(NOLOCK) INNER JOIN
									    dbo.UserMaster AS um WITH(NOLOCK) ON CRW.UserID = UM.UserID INNER JOIN
									    dbo.SurveyQuestion AS SQ WITH(NOLOCK)ON CRW.SurveyQuestionID = SQ.SurveyQuestionID INNER JOIN
									    dbo.SurveyOfferedAnswer AS SOA WITH(NOLOCK) ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID AND 
									    SQ.SurveyQuestionID = SOA.SurveyQuestionID
									    INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
									    INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK) ON AM.ActionID = SQA.ActionID 
									    INNER JOIN Selection AS S WITH(NOLOCK) ON S.CandidateID = CRW.CandidateID
									    INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
									    INNER JOIN RequirementMaster AS RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
									    INNER JOIN CandidateMaster AS CM WITH(NOLOCK) ON CM.CandidateID = CRW.CandidateID
								WHERE CRW.UserID = @UserID
								AND SQA.ActionID = 3 
								AND MS.ActionTaken = 3 
								AND CAST(CRW.RepliedDate as DATE) = CAST(MS.ActionTakenDate as DATE)
								AND CAST( CRW.RepliedDate AS DATE) 
											  BETWEEN  CAST(ISNULL(@PStartDate, CRW.RepliedDate) AS DATE)
													  AND CAST(ISNULL(@PEndDate, CRW.RepliedDate) AS DATE)	
					   ),
			 [dbo].[UDF_GetTRHiredPerMonthRation](@PStartDate, @PEndDate, UM.UserID, @PYHiredPerMonth) AS HiredRatio,
			[HiredPerMonth]  = (SELECT  Count(1)
											 FROM dbo.Selection S1 WITH (NOLOCK)
											 Inner JOIN dbo.SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = S1.SelectionID
											 INNER JOIN dbo.MultipleSelection MS1 WITH (NOLOCK) ON s1.SelectionID = MS1.SelectionID
											 left JOIN dbo.OfferAcceptedTXN OAT1 WITH (NOLOCK) ON OAT1.MultipleSelectionID = MS1.MultipleSelectionID
											 left JOIN dbo.OfferAcceptedMaster OAM1 WITH (NOLOCK) ON OAM1.OfferAcceptedID = OAT1.OfferAcceptedID
											 left join dbo.UserMaster UM1 WITH(NOLOCK) ON UM1.UserID = Ms1.UserID
											 WHERE MS1.ActionTaken  IN (7) 
												AND OAM1.HiringStatusID = 2
											     AND EXISTS(Select 1 from dbo.MultipleSelection MS11 WITH (NOLOCK) 
												Where Ms11.ActionTaken = 3 and MS11.SelectionID = Ms1.SelectionID
												    and ms11.UserID= @UserID 
												     and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@PStartDate, MS11.ActionTakenDate) AS DATE)
																AND CAST(ISNULL(@PEndDate, MS11.ActionTakenDate) AS DATE)
												    ))
	    FROM UserMaster UM WITH (NOLOCK)
	    WHERE UM.UserID = @UserID
		GROUP BY UM.UserID

	    UNION ALL

	    SELECT UM.UserID,
				Year(@EndDate) AS  Years,
				CurrentName='Previous',
				@StartDate,			 
				[dbo].[UDF_GetTROfferAcceptanceRation](@StartDate, @EndDate, UM.UserID) AS OfferAcceptanceRatio,
					   [Offer Acceptance]  = (
					   SELECT  Count(1)
						  FROM dbo.Selection S1 WITH (NOLOCK)
						  Inner JOIN dbo.SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = S1.SelectionID
						  INNER JOIN dbo.MultipleSelection MS1 WITH (NOLOCK) ON s1.SelectionID = MS1.SelectionID
						  left JOIN dbo.OfferAcceptedTXN OAT1 WITH (NOLOCK) ON OAT1.MultipleSelectionID = MS1.MultipleSelectionID
						  left JOIN dbo.OfferAcceptedMaster OAM1 WITH (NOLOCK) ON OAM1.OfferAcceptedID = OAT1.OfferAcceptedID
						  left join dbo.UserMaster UM1 WITH(NOLOCK) ON UM1.UserID = Ms1.UserID
						  WHERE MS1.ActionTaken  IN (7) 
							 AND EXISTS(Select 1 from dbo.MultipleSelection MS11 WITH (NOLOCK) 
							 Where Ms11.ActionTaken = 3 and MS11.SelectionID = Ms1.SelectionID
								and ms11.UserID= @UserID 
								    and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@StartDate, MS11.ActionTakenDate) AS DATE)
											 AND CAST(ISNULL(@EndDate, MS11.ActionTakenDate) AS DATE)
								)
					   ),
			 ((
			  (
				 SELECT COUNT(1)
				 FROM vw_SubmissionByUser SBU WITH (NOLOCK)
				 WHERE SBU.UserID = UM.UserID
				     AND CAST(SBU.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE)  AND  CAST(@EndDate AS DATE) 
			  ) * 100) 
				    / @SubmitPerDay
				    ) 
				    'SubmissionsRatio',
				  Submissions =  (
				 SELECT COUNT(1)
				 FROM vw_SubmissionByUser SBU WITH (NOLOCK)
				 WHERE SBU.UserID = UM.UserID
				     AND CAST(SBU.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE)  AND  CAST(@EndDate AS DATE) 
			  ),
			 [dbo].[UDF_GetUserRequirementSurveyAnsPer](UM.UserID, @StartDate, @EndDate) SurveyRatio,
			[PositiveCandidateSurveyResults]  =  (
			 SELECT   Count(Distinct CONCAT(CM.CandidateID, RM.RequirementID))
				    FROM  dbo.CandidateRepliedWith AS  CRW WITH(NOLOCK) INNER JOIN
									    dbo.UserMaster AS um WITH(NOLOCK) ON CRW.UserID = UM.UserID INNER JOIN
									    dbo.SurveyQuestion AS SQ WITH(NOLOCK)ON CRW.SurveyQuestionID = SQ.SurveyQuestionID INNER JOIN
									    dbo.SurveyOfferedAnswer AS SOA WITH(NOLOCK) ON CRW.SurveyOfferedAnswerID = SOA.SurveyOfferedAnswerID AND 
									    SQ.SurveyQuestionID = SOA.SurveyQuestionID
									    INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID
									    INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK) ON AM.ActionID = SQA.ActionID 
									    INNER JOIN Selection AS S WITH(NOLOCK) ON S.CandidateID = CRW.CandidateID
									    INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
									    INNER JOIN RequirementMaster AS RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
									    INNER JOIN CandidateMaster AS CM WITH(NOLOCK) ON CM.CandidateID = CRW.CandidateID
								WHERE CRW.UserID = @UserID
								AND SQA.ActionID = 3 
								AND MS.ActionTaken = 3 
								AND CAST(CRW.RepliedDate as DATE) = CAST(MS.ActionTakenDate as DATE)
								AND CAST( CRW.RepliedDate AS DATE) 
											  BETWEEN  CAST(ISNULL(@StartDate, CRW.RepliedDate) AS DATE)
													  AND CAST(ISNULL(@EndDate, CRW.RepliedDate) AS DATE)	
					   ),
			 [dbo].[UDF_GetTRHiredPerMonthRation](@StartDate, @EndDate, UM.UserID, @HiredPerMonth) AS HiredRatio ,
			 [HiredPerMonth]= (SELECT  Count(1)
											 FROM dbo.Selection S1 WITH (NOLOCK)
											 Inner JOIN dbo.SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = S1.SelectionID
											 INNER JOIN dbo.MultipleSelection MS1 WITH (NOLOCK) ON s1.SelectionID = MS1.SelectionID
											 left JOIN dbo.OfferAcceptedTXN OAT1 WITH (NOLOCK) ON OAT1.MultipleSelectionID = MS1.MultipleSelectionID
											 left JOIN dbo.OfferAcceptedMaster OAM1 WITH (NOLOCK) ON OAM1.OfferAcceptedID = OAT1.OfferAcceptedID
											 left join dbo.UserMaster UM1 WITH(NOLOCK) ON UM1.UserID = Ms1.UserID
											 WHERE MS1.ActionTaken  IN (7) 
												AND OAM1.HiringStatusID = 2
											     AND EXISTS(Select 1 from dbo.MultipleSelection MS11 WITH (NOLOCK) 
												Where Ms11.ActionTaken = 3 and MS11.SelectionID = Ms1.SelectionID
												    and ms11.UserID= @UserID 
												     and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@StartDate, MS11.ActionTakenDate) AS DATE)
																AND CAST(ISNULL(@EndDate, MS11.ActionTakenDate) AS DATE)
												    ))			  
	    FROM UserMaster UM WITH (NOLOCK)
	    WHERE UM.UserID = @UserID
		GROUP BY UM.UserID

		IF OBJECT_ID('tempdb..#TempFinal') IS NOT NULL
			BEGIN
				DROP TABLE #TempFinal
			END
		
			CREATE TABLE #TempFinal(UserID INT,
				KpiLableID INT,
				Currents DECIMAL(18,2),
				Previous DECIMAL(18,2)		
			)
				
			--INSERT INTO #TempFinal(UserID,KpiLableID,Currents,Previous)		
			--Select UserID, CASE WHEN lable = 'Offer Acceptance' then 6
			--WHEN lable = 'Submissions' then 7
			--WHEN lable = 'Survey Results' then 8
			--WHEN lable = 'Hires' then 9 			
			--WHEN lable = 'CurrentPosition' then -1 
			--WHEN lable = 'CurrentReq' then -2 END KpiLableID,Currents,Previous 
			--FROM 
			--(
			--SELECT TC.UserID,CurrentName,OfferAcceptanceRatio, [Offer Acceptance], SubmissionsRatio, Submissions,SurveyRatio, [Survey Results], HiredRatio, [Hires],CurrentPosition=CASE WHEN CurrentPosition=0 THEN 1 ELSE CurrentPosition END,CurrentReq
	  -- 			FROM #TempCount TC
			--	 LEFT JOIN #TempRequirement TR ON TR.UserID = TC.UserID
			--  --where TC.UserID=3  
			--)t UNPIVOT
			--(
			--  val FOR lable IN ([Offer Acceptance],Submissions,[Survey Results],Hires,CurrentPosition,CurrentReq) 
			--  ) AS sub 
			--  Pivot 
			--  (
			--	 MAX(val) FOR CurrentName IN (Currents, Previous)
			--  ) AS INT
			--  ORDER BY UserID DESC


		INSERT INTO #TempFinal(UserID,KpiLableID,Currents,Previous)							
			Select UserID, CASE WHEN lable = 'Revenue' then 1
			WHEN lable = 'Submission' then 7			
			WHEN lable = 'Hires' then 9
			WHEN lable = 'OfferAcceptance' then 6
			WHEN lable = 'SurveyResults' then 8
			WHEN lable = 'CurrentPosition' then -1 
			WHEN lable = 'CurrentReq' then -2 END KpiLableID,Currents,Previous 
			FROM 
			(
			SELECT TC.UserID,CurrentName,Submission,Hires,OfferAcceptance,SurveyResults,CurrentPosition=CASE WHEN CurrentPosition=0 THEN 1 ELSE CurrentPosition END,CurrentReq
	   			FROM #TempCount TC
				 LEFT JOIN #TempRequirement TR ON TR.UserID=TC.UserID
			  --where TC.UserID=3  
			)t UNPIVOT
			(
			  val FOR lable IN (Submission	,Hires,OfferAcceptance,SurveyResults,CurrentPosition,CurrentReq) 
			  ) AS sub 
			  Pivot 
			  (
				 MAX(val) FOR CurrentName IN (Currents, Previous)
			  ) AS INT
			  ORDER BY UserID DESC



			  SELECT 		
				UM.UserID
				,um.DisplayUserName
				,KpiType=@Kpitype
				,KCM.KpiLableID
				,klm.KpiLableText
				,PreviousYear=@PYearStr
				,Previous=Tf.Previous 
				,CurrentYear=@CYearStr
				,Currents=Tf.Currents
				,ResultInPer = CONVERT(DECIMAL(18,2),
									   CASE WHEN KCM.KpiLableID = 6
												THEN 
												    ((100 * TF.Currents ) / (CASE
															 WHEN KCM.MonthlyValue = 0
															 THEN 1
															 ELSE KCM.MonthlyValue
															 END))
											 WHEN KCM.KpiLableID = 8
												THEN 
												     TF.Currents  
												  ELSE
												     	((100 * TF.Currents ) / (CASE
															 WHEN KCM.MonthlyValue = 0
															 THEN 1
															 ELSE KCM.MonthlyValue * @CalVal
													   		 END))
													 END
									   )
				,PlannedResult = CONVERT(DECIMAL(12,0),
											 CASE WHEN KCM.KpiLableID in (7,9) THEN 
														  KCM.MonthlyValue * @CalVal
														  ELSE KCM.MonthlyValue  END
														  )
				,ActualResult = CONVERT(DECIMAL(12,0),tf.Currents - tf.Previous)
				,ActualResultInPer = CONVERT(DECIMAL(12,2),
												    CASE WHEN tf.Previous = 0  and (tf.Currents - tf.Previous) > 0
																 THEN 100
																 WHEN tf.Previous = 0  and (tf.Currents - tf.Previous) = 0 THEN 0
																 ELSE (100 * tf.Currents) / (tf.Previous)
																 END
																 )
				FROM KpiConfigMaster KCM WITH (NOLOCK)
				INNER JOIN KpiLableMaster KLM WITH (NOLOCK) ON klm.KpiLableID = kcm.KpiLableID
				INNER JOIN PeriodTypeMaster PTM WITH (NOLOCK) ON ptm.PeriodTypeID = kcm.PeriodTypeID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = kcm.AccountManager
				LEFT JOIN #TempFinal TF ON TF.UserID=UM.UserID AND TF.KpiLableID=KCM.KpiLableID
				--LEFT JOIN 
				--	(SELECT AccountManager,MonthlyValue * @CalVal as AchiveRevenue from KpiConfigMaster 
				--		WHERE KpiLableID=10 and year=DATEPART(YEAR,@StartDate)
				--	)AS CurrentYearTarget ON CurrentYearTarget.AccountManager=KCM.AccountManager
				--LEFT JOIN 
				--	(SELECT AccountManager,MonthlyValue * @CalVal as AchiveRevenue from KpiConfigMaster 
				--		WHERE KpiLableID=10 and year=DATEPART(YEAR,@PStartDate)
				--	)as PreviousYearTarget ON PreviousYearTarget.AccountManager=KCM.AccountManager			
				LEFT JOIN 
					(SELECT Currents,Previous,KpiLableID,UserID from #TempFinal WHERE KpiLableID =-1
					)AS CurrentPos ON CurrentPos.UserID=KCM.AccountManager
				LEFT JOIN #TempFinal TFP ON TFP.UserID=UM.UserID AND TFP.KpiLableID=KCM.KpiLableID - 1
				WHERE KCM.CompanyID=@CompanyID 
					AND KPIReportType = 2
					AND KCM.[YEAR] = @Year
					AND KCM.AccountManager=ISNULL(@UserID,UM.UserID) 
					AND UM.RoleID in (8,35,36)
		 
				
		
				DROP TABLE #TempFinal
				DROP TABLE #TempCount
				DROP TABLE #TempRequirement

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

