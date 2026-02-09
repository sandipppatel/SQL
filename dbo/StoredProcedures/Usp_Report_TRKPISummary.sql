
CREATE PROCEDURE [Usp_Report_TRKPISummary] 

/*
Author		: Sandip Patel
Updated On	: 21/11/2018
Description	: Generate TR KPI Summary for report.
Parameters	: 
Exec [dbo].[Usp_Report_TRKPISummary]  
			 @AMID   = 350
			  ,@Kpitype   = 1 
			  ,@StartDate   = '2017-01-01 00:00:00.000'
			  ,@EndDate   = '2017-01-31 00:00:00.000'
*/

--
 --DECLARE
@AMID      INT      =  0, --350,
@Kpitype   INT      = 1,
@StartDate DATETIME =  NULL, --'2017-03-01 00:00:00.000', --'2018-01-01'	   
@EndDate   DATETIME =  NULL --'2017-03-31 00:00:00.000'--'2018-01-31'
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

DECLARE  @UserID INT = @AMID, @PYearStartDate DATETIME= NULL, 
		  @PYearEndDate DATETIME= NULL,
		  @HiredPerMonth INT = 0,
		  @PYHiredPerMonth INT = 0,
		  @SubmitPerDay INT = 0 , 
		  @PYSubmitPerDay INT = 0, @CalVal INT  = 0  ; 
		  

     
	IF @Kpitype = 2
		BEGIN
			IF DATEDIFF(day, @StartDate, @EndDate) <= 31
				BEGIN
					SET @PYearStartDate = DATEADD(Month, -1, @StartDate);
                    SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                END
            ELSE IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
				BEGIN
					SET @PYearStartDate = DATEADD(QUARTER, -1, @StartDate);
                    SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                END
            ELSE
                BEGIN
					SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
                    SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
				END
		END;
	ELSE
		BEGIN
			SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
            SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
		END;


 		  IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                 BEGIN
                     SET @CalVal = 1;
                 END;
             ELSE
             IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                 BEGIN
                     SET @CalVal = 3;
                 END;
             ELSE
                 BEGIN
                     SET @CalVal = 12;
                 END;;

	   --SELECT @StartDate, @EndDate, @PYearStartDate, @PYearEndDate
              
SELECT @HiredPerMonth = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 9  AND AccountManager = @UserID AND Year(@StartDate) = [Year]
SELECT @PYHiredPerMonth = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 9  AND AccountManager = @UserID AND Year(@PYearStartDate) = [Year]
SELECT @SubmitPerDay = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 7  AND AccountManager = @UserID AND Year(@StartDate) = [Year]
SELECT @PYSubmitPerDay = MonthlyValue FROM KpiConfigMaster WHERE KPIReportType =2 AND KpiLableID = 7  AND AccountManager = @UserID AND Year(@PYearStartDate) = [Year]

SET  @PYHiredPerMonth  = (CASE WHEN @PYHiredPerMonth = 0 THEN @HiredPerMonth ELSE @PYHiredPerMonth END) 
  
SET @PYSubmitPerDay = (CASE WHEN @PYSubmitPerDay = 0 THEN @SubmitPerDay ELSE @PYSubmitPerDay END)

--SELECT @HiredPerMonth , @PYHiredPerMonth,
--@SubmitPerDay ,@PYSubmitPerDay

		        
		IF OBJECT_ID('tempdb..#tempCount') IS NOT NULL
		BEGIN
			DROP TABLE #tempCount
		END

		Create TABLE #tempCount (UserID int, Years int, DT DATE,
					OfferAcceptanceRatio Numeric(8,2),
					[Offer Acceptance] INT ,
					SubmissionsRatio Numeric(8,2),
					[Submissions]  INT,
					SurveyRatio Numeric(8,2),
					[Survey Results] INT,
					HiredRatio Numeric(8,2),
					[Hires] int 
					)

		INSERT INTO #tempCount(UserID,Years,DT,OfferAcceptanceRatio, [Offer Acceptance], SubmissionsRatio, [Submissions], SurveyRatio, [Survey Results], HiredRatio, [Hires] )

	    	    SELECT UM.UserID,Year(@PYearEndDate) AS  Years, @PYearStartDate,
					   --UserEmail,
					   --DisplayUserName,
					   [dbo].[UDF_GetTROfferAcceptanceRation](@PYearStartDate, @PYearEndDate, UM.UserID) AS OfferAcceptanceRatio ,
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
								    and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@PYearStartDate, MS11.ActionTakenDate) AS DATE)
											 AND CAST(ISNULL(@PYearEndDate, MS11.ActionTakenDate) AS DATE)
								)
					   ),
					   (
					   (
					    (
						   SELECT COUNT(1)
						   FROM vw_SubmissionByUser SBU WITH (NOLOCK)
						   WHERE SBU.UserID = UM.UserID
							  AND CAST(SBU.ActionTakenDate AS DATE) BETWEEN CAST(@PYearStartDate AS DATE)  AND  CAST(@PYearEndDate AS DATE) 
						  ) * 100
						) 
						  /  @PYSubmitPerDay --([dbo].[UDF_GetWorkDaysRemoveWeekend](@PYearStartDate, @PYearEndDate) * @SubmitPerDay)
					    )
					     SubmissionsRatio ,
						[Submissions] = (
						   SELECT COUNT(1)
						   FROM vw_SubmissionByUser SBU WITH (NOLOCK)
						   WHERE SBU.UserID = UM.UserID
							  AND CAST(SBU.ActionTakenDate AS DATE) BETWEEN CAST(@PYearStartDate AS DATE)  AND  CAST(@PYearEndDate AS DATE) 
						  ),
			 [dbo].[UDF_GetUserRequirementSurveyAnsPer](UM.UserID, @PYearStartDate, @PYearEndDate) SurveyRatio,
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
											  BETWEEN  CAST(ISNULL(@PYearStartDate, CRW.RepliedDate) AS DATE)
													  AND CAST(ISNULL(@PYearEndDate, CRW.RepliedDate) AS DATE)	
					   ),
			 [dbo].[UDF_GetTRHiredPerMonthRation](@PYearStartDate, @PYearEndDate, UM.UserID, @PYHiredPerMonth) AS HiredRatio,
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
												     and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@PYearStartDate, MS11.ActionTakenDate) AS DATE)
																AND CAST(ISNULL(@PYearEndDate, MS11.ActionTakenDate) AS DATE)
												    ))
	    FROM UserMaster UM WITH (NOLOCK)
	    WHERE UM.UserID = @UserID

	    UNION ALL
	    SELECT UM.UserID,Year(@EndDate) AS  Years,@StartDate,
			 --UserEmail,
			 --DisplayUserName,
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
				    / @SubmitPerDay --([dbo].[UDF_GetWorkDaysRemoveWeekend](@StartDate, @EndDate) * @SubmitPerDay)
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
 		  
 

 
			 --SELECT UserID,
				--   Years, DT,
				--     ActionText  ,
				--   Ration 
			 --FROM
			 --(
				--SELECT *
				--FROM #tempCount 
				----Where DT = @PYearStartDate
			 --) p UNPIVOT(Ration FOR ActionText IN( [Offer Acceptance],
				--							   [Submissions],
				--							   [Survey Results],
				--							   [Hires] ) ) as xx
 

	IF OBJECT_ID('tempdb..#tempResult') IS NOT NULL
		BEGIN
			DROP TABLE #tempResult
		END

		Create TABLE #tempResult (UserID int,
					TR varchar(50),
					KpiLableID	int, 
					ActionText varchar(50),
					
					PreviousYear int DEFAULT (0),
					PreviousYearValue Numeric(8,2) DEFAULT (0) ,
					PreviousYearRatio Numeric(8,2) DEFAULT (0) ,
					CurrentYear	int DEFAULT (0),
					CurrentYearValue Numeric(8,2) DEFAULT (0),
					CurrentYearRatio Numeric(8,2) DEFAULT (0),
					
					CurrentPosition	int DEFAULT (0) ,
					CurrentRequirement int DEFAULT (0),
					PreviousYearHeadCount int DEFAULT (0),
					MonthlyValue decimal(8,2),
					CalculateType int DEFAULT (0)
					)

		insert into #tempResult(UserID ,
					TR,
					KpiLableID, 
					ActionText,
					PreviousYear,
					PreviousYearValue,
					PreviousYearRatio,
					CurrentYear,
					CurrentYearValue,
					CurrentYearRatio,

					CurrentPosition,
					CurrentRequirement,
					PreviousYearHeadCount,
					MonthlyValue,
					CalculateType
					)
		

     SELECT kcm.UserID,
                    kcm.TR,
					KCM.KpiLableID,
                    kcm.KpiLableText AS ActionText,
                    PreviousYear.Years AS PreviousYear,
                    ISNULL(PreviousYear.Counts, 0) AS PreviousYearValue,
                    ISNULL(PreviousYearRatio.Ratio, 0) AS PreviousYearRatio,
                    CurrentYears.Years AS CurrentYear,
                    ISNULL(CurrentYears.Counts, 0) AS CurrentYearValue,
                    ISNULL(CurrentYearsRatio.Ratio, 0) AS CurrentYearRatio
                    ,CurrentPosition= 0 
					,CurrentRequirement=0
					,PreviousYearHeadCount = 0
					, CASE WHEN KCM.KpiLableID = 7 THEN
										  CASE WHEN CYSubmissionCount.CNT IS NULL OR CYSubmissionCount.CNT = 0 THEN   KCM.MonthlyValue 
												    WHEN CYSubmissionCount.CNT > 0  THEN (CYSubmissionCount.CNT * 2)/@CalVal END
									   WHEN KCM.KpiLableID <> 7  THEN KCM.MonthlyValue 
									   END as MonthlyValue1
					--,KCM.MonthlyValue 
					,KCM.CalculateType
			FROM(
                 SELECT UM.UserID,
                        um.DisplayUserName TR,
                        klm.KpiLableText,
				    Year as Years,
                        CalculateType,
                        CalculationVal,
                        MonthlyValue,
                        klm.KpiLableID
                 FROM KpiConfigMaster KCM WITH (NOLOCK)
                      INNER JOIN KpiLableMaster KLM WITH (NOLOCK) ON klm.KpiLableID = kcm.KpiLableID
                      INNER JOIN PeriodTypeMaster PTM WITH (NOLOCK) ON ptm.PeriodTypeID = kcm.PeriodTypeID
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = kcm.AccountManager
					WHERE UM.UserID = @UserID
						AND [YEAR] = YEAR(@StartDate)
						AND KPIReportType = 2 
					)KCM
				LEFT JOIN (
				    Select count(1) AS CNT, 7 AS KpiLableid from RequirementMaster RQM WITH(NOLOCK) 
								    INNER JOIN RequirementAssignTxn RAT WITH(NOLOCK)
									   ON RQM.RequirementID = RAT.RequirementID
							 Where RAT.RequirementAssignDate BETWEEN @StartDate AND @EndDate
								AND RAT.UserID = @UserID
				)CYSubmissionCount  on  CYSubmissionCount.KpiLableid = KCM.KpiLableID
				LEFT JOIN (
								 SELECT UserID,
										 Years, DT,
										 ActionText,
										 Counts
								    FROM
								    (
									   SELECT *
									   FROM #tempCount 
									   Where DT = @PYearStartDate
								    ) p UNPIVOT(Counts FOR ActionText IN([Offer Acceptance],
																  [Submissions],
																  [Survey Results],
																  [Hires] )) AS unpvt
				)PreviousYear 
					on PreviousYear.ActionText = KCM.KpiLableText
				LEFT JOIN (
								 SELECT UserID,
										 Years, DT,
										 ActionText,
										 Ratio
								    FROM
								    (
									   SELECT 
									   UserID,	Years	,DT	,OfferAcceptanceRatio as [Offer Acceptance],	SubmissionsRatio as [Submissions],
									   SurveyRatio as [Survey Results], 	HiredRatio as [Hires]
									   FROM #tempCount 
									   Where DT = @PYearStartDate
								    ) p UNPIVOT(Ratio FOR ActionText IN([Offer Acceptance],
																  [Submissions],
																  [Survey Results],
																  [Hires] )) AS unpvt
				)PreviousYearRatio 
					on PreviousYearRatio.ActionText = KCM.KpiLableText
				LEFT JOIN (	
								 SELECT UserID,
										 Years, DT,
										 ActionText,
										 Counts
								    FROM
								    (
									   SELECT *
									   FROM #tempCount 
									   Where DT = @StartDate
								    ) p UNPIVOT(Counts FOR ActionText IN([Offer Acceptance],
																  [Submissions],
																  [Survey Results],
																  [Hires]  )
																	 ) AS unpvt
					)CurrentYears  on  CurrentYears.ActionText = KCM.KpiLableText
						LEFT JOIN (	
								 SELECT UserID,
										 Years, DT,
										 ActionText,
										 Ratio
								    FROM
								    (
									    SELECT 
									   UserID,	Years	,DT	,OfferAcceptanceRatio as [Offer Acceptance],	SubmissionsRatio as [Submissions],
									   SurveyRatio as [Survey Results], 	HiredRatio as [Hires]
									   FROM #tempCount  
									   Where DT = @StartDate
								    ) p UNPIVOT(Ratio FOR ActionText IN([Offer Acceptance],
																  [Submissions],
																  [Survey Results],
																  [Hires]  )
																	 ) AS unpvt
					)CurrentYearsRatio  on  CurrentYearsRatio.ActionText = KCM.KpiLableText
				where CurrentYears.DT = @StartDate
				    AND PreviousYear.DT = @PYearStartDate
				    AND CurrentYearsRatio.DT = @StartDate
				    AND PreviousYearRatio.DT = @PYearStartDate

 --Select * from #tempResult

	SELECT  
				t.UserID
				,t.TR AccountManager
				,t.ActionText
				,t.PreviousYear
				,CONVERT(DECIMAL(12,0),t.PreviousYearValue) PreviousYearCount
				,t.CurrentYear
				,CONVERT(DECIMAL(12,0),t.CurrentYearValue) CurrentYearCount
				,ResultInPer = CONVERT(DECIMAL(12,2),
									   CASE WHEN t.KpiLableID = 6
												THEN 
												    ((100 * T.CurrentYearRatio ) / (CASE
															 WHEN t.MonthlyValue = 0
															 THEN 1
															 ELSE t.MonthlyValue
															 END))
											 WHEN t.KpiLableID = 8
												THEN 
												     T.CurrentYearRatio  
												  ELSE
												     	((100 * T.CurrentYearValue ) / (CASE
															 WHEN t.MonthlyValue = 0
															 THEN 1
															 ELSE t.MonthlyValue * @CalVal
													   		 END))
													 END
									   )
				,PlannedResult = CONVERT(DECIMAL(12,0),
											 CASE WHEN t.KpiLableID in (7,9) THEN 
														  t.MonthlyValue * @CalVal
														  ELSE t.MonthlyValue  END
														  )
				,ActualResult = CONVERT(DECIMAL(12,0),t.CurrentYearValue - t.PreviousYearValue)
				,ActualResultInPer = CONVERT(DECIMAL(12,2),
												    CASE WHEN t.PreviousYearValue = 0  and (t.CurrentYearValue - t.PreviousYearValue) > 0
																 THEN 100
																 WHEN t.PreviousYearValue = 0  and (t.CurrentYearValue - t.PreviousYearValue) = 0 THEN 0
																 ELSE (100 * t.CurrentYearValue) / (t.PreviousYearValue)
																 END
																 )
				
						 
		
			FROM #tempResult t

			DROP TABLE #tempCount
			DROP TABLE #tempResult

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

