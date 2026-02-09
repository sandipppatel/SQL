CREATE PROCEDURE [dbo].[NotUse_USP_HiredCandidateWeeklyBillRateSummary] 
-- --=============================================
--	--Author		: SANDIP PATEL 
--	--Create date	: 29-08-2016
--	--Description	: Get Summary of Hired Candidate Weekly BillRate.
--	--Parameters	: Exec USP_HiredCandidateWeeklyBillRateSummary NULL, '2016-07-04', '2016-09-30',0
---- --=============================================
--DECLARE
	@ClientID int = null
	,@StartDate DATETIME = NULL -- '2016-01-01'
	,@EndDate DATETIME = NULL -- '2016-12-31'
	,@IsNew bit = 0 
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
	 
			DECLARE @WeekNum INT = 1 
					,@YearNum char(4) = STR(YEAR(@StartDate)), 
					@MainStartDate DATETIME = NULL 
					,@NOofWeeks int = CAST(LTRIM(str(DATEPART(week, @EndDate))) AS INT) -  CAST(LTRIM(str(DATEPART(week, @StartDate))) AS INT)

			  
			SET @MainStartDate = @StartDate 
			 

			 

			IF OBJECT_ID('tempdb..#TempCols') IS NOT NULL
				BEGIN
					DROP TABLE #TempCols
				END 

				--Select * from ConsultantWorkDtl
			--CREATE TABLE ConsultantWorkDtl( ConsultantWorkID int identity(1,1),
			--	CandidateID int,
			--	ClientName VARCHAR(50),
			--	Candidatename VARCHAR(80),
			--	EmpStartdate DATETIME,
			--	EmpEnddate DATETIME,
			--	Startdate DATETIME,
			--	Enddate DATETIME,
			--	BillRate DECIMAL(10,2),
			--	MonthWeek VARCHAR(25),
			--	WeekNO INT ,
			--	EmploymentProjectStatusText VARCHAR(50)
			--	)	

			--IF @IsNew >= 1 AND Exists (Select 1 from ConsultantWorkDtl Where CAST(Enddate as date) < CAST( @StartDate as date) )
			--	BEGIN
					--TRUNCATE TABLE ConsultantWorkDtl

					------- Delete Last 15 days records here....
					iF EXISTS (SELECT 1 from ConsultantWorkDtl where Startdate >= DATEADD(dd,1,DATEADD(wk, DATEDIFF(wk, 6, GETDATE())-2, 6)))
						BEGIN
							Delete from ConsultantWorkDtl where Startdate >= DATEADD(dd,1,DATEADD(wk, DATEDIFF(wk, 6, GETDATE())-2, 6))
							--Print 'Del'
						END

					WHILE @WeekNum <= @NOofWeeks
					BEGIN
							--BEGIN TRANSACTION
							-- once you have the @WeekNum and @YearNum set, the following calculates the date range.
							--SELECT @StartDate = DATEADD(dd,1,DATEADD(wk, DATEDIFF(wk, 6, '1/1/' + @YearNum) + (@WeekNum-1), 6))--- AS StartOfWeek;
							--SELECT @EndDate = DATEADD(dd,1,DATEADD(wk, DATEDIFF(wk, 5, '1/1/' + @YearNum) + (@WeekNum-1),4)) ---AS EndOfWeek;

							SELECT @StartDate = DATEADD(dd,1,DATEADD(wk, DATEDIFF(wk, 6, @MainStartDate) + (@WeekNum-1), 6))--- AS StartOfWeek;
							SELECT @EndDate = DATEADD(dd,1,DATEADD(wk, DATEDIFF(wk, 5, @MainStartDate) + (@WeekNum-1),4)) ---AS EndOfWeek;

							--Select @StartDate, @EndDate  
							IF NOT EXISTS (Select 1 from ConsultantWorkDtl where Startdate >= @StartDate  and EndDate <= @EndDate)
							BEGIN
							
							INSERT INTO ConsultantWorkDtl (CandidateID,ClientName,Candidatename,EmpStartdate,EmpEnddate,Startdate,Enddate,BillRate,MonthWeek,WeekNO,EmploymentProjectStatusText)
							SELECT	
									CM.CandidateID,
								   CLM.ClientName,
								   REPLACE(CM.LastName + ' ' + CM.FirstName,'''',' ') AS CandidateName,
								   CONVERT(VARCHAR,OAM.OfferAcceptedStartDate,101) AS StartDate,		
								   CONVERT(VARCHAR,isnull(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101) AS EndDate ,
								   @StartDate, @Enddate,
								   E.BillRate AS BillRate, 
								  LTRIM(STR(Year(@StartDate))) +'-'+ 
								   DATENAME(mm,@StartDate) +'-'+   LTRIM(STR(
								   CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,@StartDate)-1,0))) < 2 
										THEN datepart(wk,@StartDate)-1 ELSE datepart(wk,@StartDate) END)) as MonthWeek,
										CAST(LTRIM(STR(
								   CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,@StartDate)-1,0))) < 2 
										THEN datepart(wk,@StartDate)-1 ELSE datepart(wk,@StartDate) END)) as INT) as WeekNo,
								   EPSM.EmploymentProjectStatusText AS EmploymentProjectStatusText
						   
						   FROM Selection S WITH (NOLOCK)
						   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
						   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID
						   INNER JOIN CandidateMaster AS CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
						   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
						   LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
						   LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
						   LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
						   LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						   LEFT OUTER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID
						   LEFT OUTER JOIN Employment AS E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						   LEFT OUTER JOIN
							 ( SELECT EmploymentOATXNID,
									  EmploymentExpectedEndDate,
									  ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID
														ORDER BY ModifiedDate DESC)destrank
							  FROM EmploymentEnd) EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
						   LEFT OUTER JOIN EmploymentProjectStatusDetail EPST WITH (NOLOCK) ON EPST.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						   LEFT OUTER JOIN QuickBookEmployeeMaster AS QBEM WITH (NOLOCK) ON (QBEM.QB_Employee_Id = EM.QB_Employee_Id)
						   LEFT OUTER JOIN EmploymentProjectStatusMaster AS EPSM  WITH (NOLOCK) ON EPST.EmploymentProjectStatusMasterID=EPSM.EmploymentProjectStatusMasterID --       Left outer join dbo.EmploymentEnd as EE on EE.EmploymentOATXNID =  EOATXN.OfferAcceptedTXNID

						   WHERE ( ((@ClientID IS NULL OR @ClientID = '' OR @ClientID = 0) AND 1=1)
										OR
									((@ClientID IS NOT NULL AND @ClientID <> '' AND  @ClientID <> 0) AND RM.ClientID = @ClientID)
								) 
							
								AND ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate) >= @startdate 
								AND E.EmploymentStartDate <= @Enddate  

								AND RM.ClientID <> 110 
								AND CLM.ClientAccountTypeID IN (1)
								--AND EmploymentProjectStatusMasterID not in (4,5,7,8)
								AND OAM.HiringStatusID = 2
								AND MS.ActionTaken=7
								AND SS.ActionID = 7			
							 --AND CLM.ClientName = 'DOITT-ITCS3'
							 --AND CM.FirstName like 'max%'
							END

							SET @WeekNum = @WeekNum + 1
							--COMMIT  TRANSACTION
					END
				--END
				--SELECT ClientName, MonthWeek,  SUM(BillRate) AS BILLRATE  
				--	FROM ConsultantWorkDtl GROUP BY MonthWeek, ClientName 
				
				
				 --SELECT * from #ConsWork  Order by Candidatename -- where candidatename = 'Lisa Somerville'-- and EmploymentProjectStatusText = 'Current'

				-- SELECT * FROM #TempCols
  
				;with ss AS(SELECT ROW_NUMBER()OVER(PARTITION BY MonthWeek ORDER  BY WeekNo) RN, WeekNo, MonthWeek FROM  ConsultantWorkDtl) 
				SELECT WeekNo, MonthWeek into #TempCols FROM SS WHERE SS.RN = 1 ORDER BY WeekNo

				

				DECLARE @SQLEXEC VARCHAR(MAX) = NULL, @Cols VARCHAR(MAX) = NULL,  @SumCols VARCHAR(MAX) = NULL
				SELECT @Cols = COALESCE(@COLS + ', ','') + QUOTENAME(MonthWeek) FROM 
				( 
					SELECT WeekNo, MonthWeek FROM  #TempCols 
				)AS B  order by WeekNo
				 --SELECT @COLS
				
			 
				Select @SumCols = Stuff(
				 	(SELECT ', sum(['+ MonthWeek +']) as ['+ MonthWeek +']' FROM  #TempCols Order by WeekNo for XML Path('')),1,1,'')
			 
				 --SELECT @SumCols

				SET @SQLEXEC = '
				Select ClientName, Candidatename, EmploymentProjectStatusText, EmpStartdate, EmpEndDate, '+  @Cols  +' From (
					Select  ClientName,Candidatename,EmpStartdate,EmpEnddate,BillRate,MonthWeek,EmploymentProjectStatusText
					FROM ConsultantWorkDtl  
				)src 
				PIVOT
				(
					  MAX(BillRate) For MonthWeek IN ('+ @Cols +')
				) as xx
				Group by ClientName,
						Candidatename, EmploymentProjectStatusText, EmpStartdate, EmpEndDate, '+ @Cols +'

				UNION ALL

				Select ''Total BillRate'' as ClientName, '''' as Candidatename, '''' as EmploymentProjectStatusText, 
						null as EmpStartdate, null as EmpEndDate, '+ @SumCols +'
				FROM ( 
				SELECT MonthWeek,  BillRate AS BILLRATE FROM ConsultantWorkDtl   
				)src 
				PIVOT
				(
					  sum(BillRate) For MonthWeek IN ('+ @Cols +')
				) as xx
				
				UNION ALL

				Select ''Total Consultant'' as ClientName, '''' as Candidatename, '''' as EmploymentProjectStatusText, 
						null as EmpStartdate, null as EmpEndDate, '+ @SumCols +'
				FROM ( 
					SELECT MonthWeek,  CASE WHEN BillRate IS NULL THEN 0 ELSE 1 END  AS BILLRATE FROM ConsultantWorkDtl  
				)src 
				PIVOT
				(
					  sum(BillRate) For MonthWeek IN ('+ @Cols +')
				) as xx		
						'

				--Print @SQLEXEC
				EXEC (@SQLEXEC)

				 
			SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
			--ROLLBACK  TRANSACTION
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

