CREATE PROCEDURE [dbo].[USP_HiredCandidateWeeklyBillRateSummary] 
-- --=============================================
--	--Author		: SANDIP PATEL 
--	--Create date	: 29-08-2016
--	--Description	: Get Summary of Hired Candidate Weekly BillRate.
--	--Parameters	: Exec USP_HiredCandidateWeeklyBillRateSummary NULL, '2016-07-04', '2016-09-30',0
---- --=============================================
--DECLARE
	@ClientID int = null
	,@StartDate DATETIME = NULL -- '2015-01-01'
	,@EndDate DATETIME =  NULL  -- '2016-12-31'
	,@IsNew bit = 0 
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			
			IF @ClientID=0
               BEGIN
					set @ClientID=null
               END 
			IF OBJECT_ID('tempdb..#ConsWork') IS NOT NULL
               BEGIN
					DROP TABLE #ConsWork
               END 
			IF OBJECT_ID('tempdb..#TempCols') IS NOT NULL
               BEGIN
                    DROP TABLE #TempCols
               END 
			IF OBJECT_ID('tempdb..#WeekDetail') IS NOT NULL
               BEGIN
                    DROP TABLE #WeekDetail
               END 

			   

               CREATE TABLE #ConsWork( ID int identity(1,1),
                              CandidateID int,
                              Candidatename VARCHAR(250),
                              ClientName VARCHAR(250),
                              --Startdate DATETIME,
                              --Enddate DATETIME,
                              BillRate DECIMAL(10,2),
                              EmploymentProjectStatusText VARCHAR(150),
                              EmpStartDate datetime,
                              EmpEndDate datetime
                              )              

				INSERT INTO #ConsWork
				SELECT  CM.CandidateID
                              ,CandidateName=isnull(CM.LastName,'') + ' ' + isnull(CM.FirstName,'')
                              ,CLM.ClientName
                              --,StartDate=CONVERT(VARCHAR,ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate),101) 
                              --,EndDate=CONVERT(VARCHAR,isnull(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101)  
                              ,E.BillRate 
                              ,EPSM.EmploymentProjectStatusText AS EmploymentProjectStatusText
                              ,CONVERT(VARCHAR,E.EmploymentStartDate,101)
                              ,CONVERT(VARCHAR,isnull(EE.EmploymentExpectedEndDate,oam.OfferAcceptedEndDate),101)                                                             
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
                                             LEFT OUTER JOIN EmploymentProjectStatusMaster AS EPSM ON EPST.EmploymentProjectStatusMasterID=EPSM.EmploymentProjectStatusMasterID --       Left outer join dbo.EmploymentEnd as EE on EE.EmploymentOATXNID =  EOATXN.OfferAcceptedTXNID
                                             
                                             WHERE 
									((@ClientID IS NULL AND 1=1) OR (@ClientID IS NOT NULL AND 
									RM.ClientID = ISNULL(@ClientID,RM.ClientID) ))

                                             AND 
									ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate)>=@StartDate 
                                             AND E.EmploymentStartDate <= @EndDate
                                             AND RM.ClientID <> 110 
                                             AND CLM.ClientAccountTypeID IN (1)
											 AND OAM.HiringStatusID = 2
                                             AND MS.ActionTaken=7
                                             AND SS.ActionID = 7 
                                             --and CM.FirstName like 'Vineela%'

 


				CREATE TABLE #WeekDetail (StartDate datetime,
											EndDate datetime,
											WeekNo INT,
											WeekName varchar(50),  
											ClientName VARCHAR(250),
											Candidatename VARCHAR(250),
											EmpStartDate datetime,
											EmpEndDate datetime,
											BillRate DECIMAL(10,2),
											EmploymentProjectStatusText VARCHAR(150),
											RNO int
											)

				;WITH CTE
				 AS (
						SELECT 
						DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, @StartDate)), -1) as StartDate,
						DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, @StartDate)), 5) as EndDate
						from 
							(select distinct number from master.dbo.spt_values
							 where name is null
							) n
						where dateadd(wk, number, @StartDate) <= @Enddate
					)
				insert into #WeekDetail
				Select 
					StartDate,
					EndDate,
					CAST(LTRIM(STR(CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate)-1,0))) < 2 
									THEN datepart(wk,StartDate)-1 ELSE datepart(wk,StartDate) END)) as INT) as WeekNo,
					  LTRIM(STR(Year(StartDate))) +'-'+ 
									UPPER(CAST(DATENAME(mm,StartDate) as varchar(3))) +'-'+   LTRIM(STR(
									CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,StartDate)-1,0))) < 2 
									THEN datepart(wk,StartDate)-1 ELSE datepart(wk,StartDate) END)) as WeekName,
									ClientName, Candidatename, cw.EmpStartdate, cw.EmpEnddate, BillRate, EmploymentProjectStatusText 
					,RNo = ROW_NUMBER() Over(Order by StartDate)

				 from #ConsWork cw INNER JOIN CTE TT 
										ON cw.EmpEndDate >= TT.StartDate AND cw.EmpStartDate <= TT.EndDate

			

 
				;with ss AS(SELECT ROW_NUMBER()OVER(PARTITION BY WeekName ORDER  BY RNo) RN, WeekNo, WeekName, RNO FROM  #WeekDetail) 
				SELECT WeekNo, WeekName, RN, RNo
				into #TempCols 
				FROM SS WHERE SS.RN = 1 ORDER BY RNo

				DECLARE @SQLEXEC VARCHAR(MAX) = NULL, @Cols VARCHAR(MAX) = NULL,  @SumCols VARCHAR(MAX) = NULL
				SELECT @Cols = COALESCE(@COLS + ', ','') + QUOTENAME(WeekName) FROM 
				(
					SELECT WeekNo, WeekName, RNo FROM  #TempCols 
				)AS B  order by RNo

				--Select @SumCols = Stuff((SELECT ', sum(['+ WeekName +']) as ['+ WeekName +']' FROM  #TempCols Order by RNo for XML Path('')),1,1,'')	 

				SET @SQLEXEC = '
				Select ClientName as Client, Candidatename as Consultants, EmploymentProjectStatusText as [Project Status], convert(varchar(15), EmpStartdate ,101) as [Start Date],  convert(varchar(15), EmpEndDate ,101)  as [End Date], '+  @Cols  +' From 
				(
					Select  ClientName, Candidatename, EmpStartdate, EmpEnddate, BillRate, WeekName, EmploymentProjectStatusText
					FROM #WeekDetail 
				)src 
				PIVOT
				(
					  MAX(BillRate) For WeekName IN ('+ @Cols +')
				) as xx
				Group by ClientName,
						Candidatename, EmploymentProjectStatusText, EmpStartdate, EmpEndDate, '+ @Cols +'

					
						'				
 

 
			EXEC (@SQLEXEC)
 	
		SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
			--ROLLBACK  TRANSACTION
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;


--UNION ALL

--				Select ''Total BillRate'' as ClientName, '''' as Candidatename, '''' as EmploymentProjectStatusText, 
--						null as EmpStartdate, null as EmpEndDate, '+ @SumCols +'
--				FROM ( 
--						SELECT WeekName,  BillRate AS BILLRATE FROM #WeekDetail 
--				)src 
--				PIVOT
--				(
--					  sum(BillRate) For WeekName IN ('+ @Cols +')
--				) as xx
				
--				UNION ALL

--				Select ''Total Consultant'' as ClientName, '''' as Candidatename, '''' as EmploymentProjectStatusText, 
--						null as EmpStartdate, null as EmpEndDate, '+ @SumCols +'
--				FROM ( 
--					SELECT WeekName,  CASE WHEN BillRate IS NULL THEN 0 ELSE 1 END  AS BILLRATE FROM #WeekDetail 
--				)src 
--				PIVOT
--				(
--					  sum(BillRate) For WeekName IN ('+ @Cols +')
--				) as xx

GO

