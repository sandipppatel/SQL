CREATE PROCEDURE [Beta_Usp_SPBoard_ExecutiveSummary]
/*
Author		: Nehal.
Created On	: 06/22/2022
Description	: Get detail of SPBoard Ratio...
--Do not include Inhouse client--
*/
@CompanyID INT = 0
,@TypeRange INT = 0    -------- 
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY
AS
BEGIN
BEGIN TRY
		SET NOCOUNT ON

		CREATE TABLE #AllReqIDs(RequirementID INT);
		INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);

		CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]
				ON #AllReqIDs ([RequirementID]);

		IF Object_id('tempdb..#CurrClientSummary') IS NOT NULL
			BEGIN
				DROP TABLE #CurrClientSummary
			END
		CREATE TABLE #CurrClientSummary(
			ID INT IDENTITY(1,1), 
			ClientID INT , 
			TotalJobs INT, 
			TotalSubmission INT, 
			TotalInterview INT, 
			TotalHired INT, 
			StartDate datetime, 
			EndDate dateTime,
			TotalClosedJobs INT)  

		IF Object_id('tempdb..#PrvClientSummary') IS NOT NULL
			BEGIN
				DROP TABLE #PrvClientSummary
			END
		CREATE TABLE #PrvClientSummary(
			ID INT IDENTITY(1,1), 
			ClientID INT, 
			TotalJobs INT, 
			TotalSubmission INT, 
			TotalInterview INT, 
			TotalHired INT, 
			StartDate datetime, 
			EndDate dateTime,
			TotalClosedJobs INT)  

		SET @EndDate=DATEADD(ms, 86399997, @EndDate)
		             
		IF @StartDate is null
		BEGIN
			SET @StartDate = GETDATE()
			SET @EndDate = GETDATE()
		END
		-- get requirement ats by client account
		CREATE TABLE #ClientList(ClientID INT)
		INSERT INTO #ClientList(ClientID)		
			SELECT  RM.ClientID 
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
			WHERE RM.CompanyID = @CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
			UNION 
				SELECT vws.ClientID
				FROM [dbo].[VW_Submission] vws
					INNER JOIN  #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vws.RequirementID
				WHERE vws.SubmissionStatus = 2
					AND vws.ActionTakenDate BETWEEN  @StartDate AND @EndDate
			UNION
				SELECT vwi.ClientID
				FROM [dbo].[VW_Interview] vwi
					INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwi.RequirementID	
				WHERE vwi.ActionTakenDate BETWEEN  @StartDate AND @EndDate
			UNION
				SELECT vwh.ClientID
				FROM [dbo].[VW_Hired] vwh
					INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
				WHERE vwh.ActionTakenDate BETWEEN @StartDate AND @EndDate
					AND vwh.ClientID <> 110
		
		DECLARE  @Submission INT, @Interview INT, @Hired INT, @RequirementCount INT
			
		INSERT INTO #CurrClientSummary (ClientID, TotalJobs, TotalSubmission, TotalInterview, TotalHired, StartDate, EndDate, TotalClosedJobs)  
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
			WHERE RM.CompanyID=@CompanyID 
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
			GROUP BY RM.ClientId) AS CurrReq ON CurrReq.ClientID = CL.ClientID 
		LEFT JOIN (
			SELECT 
				vws.ClientID, 
				'TotalSubmission'=COUNT(vws.RequirementID)
			FROM [dbo].[VW_Submission] vws
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vws.RequirementID
			WHERE vws.SubmissionStatus = 2
				AND vws.ActionTakenDate BETWEEN  @StartDate AND @EndDate
			GROUP BY vws.ClientID
			) CurrSub ON CL.ClientID = CurrSub.ClientID
		LEFT JOIN (
			SELECT 
			vwi.ClientID,			
			'TotalInterview' = COUNT(vwi.RequirementID)
			FROM [dbo].[VW_Interview] vwi
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwi.RequirementID	
			WHERE vwi.ActionTakenDate BETWEEN  @StartDate AND @EndDate
			GROUP BY vwi.ClientID
			) CurrInt ON CL.ClientID = CurrInt.ClientID
		LEFT JOIN (
			SELECT vwh.ClientID, 'TotalHired' = COUNT(vwh.RequirementID)
			FROM [dbo].[VW_Hired] vwh
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
			WHERE vwh.ActionTakenDate BETWEEN @StartDate AND @EndDate
			GROUP BY vwh.ClientID
			) CurrHire ON CL.ClientID = CurrHire.ClientID
		LEFT JOIN (
			SELECT  
				RM.ClientID, 
				'TotalClosedJobs' = COUNT(RM.RequirementID)
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID=RST.RequirementID
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RST.StatusID IN(3,4)
				AND RM.ClientID <> 110
			GROUP BY RM.ClientId) AS CurrClosedJobs ON CurrClosedJobs.ClientID = CL.ClientID

		DECLARE @PrvStartDate datetime, @PrvEndDate datetime;
		
		IF @TypeRange = 1 OR @TypeRange = 2 -- DAY & YESTERDAY
			BEGIN				
				SET @PrvStartDate = DATEADD (DAY, -1, @StartDate)
				SET @PrvEndDate = DATEADD (DAY, -1, @EndDate)				
			END		
		ELSE IF @TypeRange = 3 OR @TypeRange = 4 -- WEEKS
			BEGIN
				SET @PrvStartDate = DATEADD(day, -7 ,DATEADD(wk, DATEDIFF(wk,0,@StartDate), -1))
				SET @PrvEndDate = DATEADD(WK, DATEDIFF(WK,0,@StartDate),-2)
			END
			
		ELSE IF @TypeRange = 5 OR @TypeRange = 6 -- MONTHS
			BEGIN
				SET @PrvStartDate= DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate)-1, 0) 
				SET @PrvEndDate= DATEADD(MONTH, DATEDIFF(MONTH, -1, @StartDate)-1, -1) 
			END
		ELSE IF @TypeRange = 7 OR @TypeRange = 8 -- QUARTERS
			BEGIN
				SET @PrvStartDate=DATEADD(QQ, DATEDIFF(QQ,0, Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), 0))),0)
				SET @PrvEndDate= Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), -1))				
			END
		ELSE IF @TypeRange = 9 OR @TypeRange = 10 -- YEARS
			BEGIN
				SET @PrvStartDate=DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0)
				SET @PrvEndDate=DATEADD(s,-1,DATEADD(YY, DATEDIFF(YY,0,DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0))+1,-1))									
			END
		ELSE 
			BEGIN --CUSTOM
				declare @dayDiff int=datediff(day, @enddate, @startdate)	
				SET @PrvEndDate=DATEADD(day, -1, @StartDate)									
				SET @PrvStartDate=DATEADD(day, @dayDiff, @PrvEndDate)				
			END

	SET @EndDate = @PrvEndDate
	SET @StartDate=@PrvStartDate
	SET @EndDate=DATEADD(ms, 86399997,@EndDate)

		TRUNCATE TABLE #ClientList

		INSERT INTO #ClientList(ClientID)		
			SELECT  RM.ClientID 
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
		UNION
			SELECT vws.ClientID
			FROM [dbo].[VW_Submission] vws
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vws.RequirementID
			WHERE vws.SubmissionStatus = 2
				AND vws.ActionTakenDate BETWEEN  @StartDate AND @EndDate
		UNION
			SELECT vwi.ClientID
			FROM [dbo].[VW_Interview] vwi
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwi.RequirementID	
			WHERE vwi.ActionTakenDate BETWEEN  @StartDate AND @EndDate
		UNION 
			SELECT vwh.ClientID
			FROM [dbo].[VW_Hired] vwh
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
			WHERE vwh.ActionTakenDate BETWEEN @StartDate AND @EndDate
		
		INSERT INTO #PrvClientSummary (ClientID, TotalJobs, TotalSubmission, TotalInterview, TotalHired, StartDate, EndDate, TotalClosedJobs)  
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
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RM.ClientID <> 110
			GROUP BY RM.ClientId) PrvReq ON CL.ClientID = PrvReq.ClientID
		LEFT JOIN (
			SELECT vws.ClientID, 'TotalSubmission' = COUNT(vws.RequirementID)
			FROM [dbo].[VW_Submission] vws
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vws.RequirementID
			WHERE vws.SubmissionStatus = 2
				AND vws.ActionTakenDate BETWEEN  @StartDate AND @EndDate
			GROUP BY vws.ClientId
			) PrvSub ON CL.ClientID = PrvSub.ClientID
		LEFT JOIN (
			SELECT vwi.ClientID, 'TotalInterview' = COUNT(vwi.RequirementID)
			FROM [dbo].[VW_Interview] vwi
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwi.RequirementID	
			WHERE vwi.ActionTakenDate BETWEEN  @StartDate AND @EndDate
			GROUP BY vwi.ClientID
			) PrvInt ON CL.ClientID = PrvInt.ClientID
		LEFT JOIN (
			SELECT vwh.ClientID, 'TotalHired'= COUNT(vwh.RequirementID)
			FROM [dbo].[VW_Hired] vwh
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
			WHERE vwh.ActionTakenDate BETWEEN @StartDate AND @EndDate
			GROUP BY vwh.ClientID
			) PrvHire ON CL.ClientID = PrvHire.ClientID
		LEFT JOIN (
			SELECT  
				RM.ClientID, 
				'TotalClosedJobs' = COUNT(RM.RequirementID)
			FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID
				LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID=RST.RequirementID
			WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate
				AND RST.StatusID IN(3,4)	
				AND RM.ClientID <> 110
			GROUP BY RM.ClientID) AS PvrclosedJobs ON PvrclosedJobs.ClientID = CL.ClientID

		DROP TABLE #AllReqIDs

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

