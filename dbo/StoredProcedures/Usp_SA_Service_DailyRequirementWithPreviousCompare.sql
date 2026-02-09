

CREATE PROCEDURE [dbo].[Usp_SA_Service_DailyRequirementWithPreviousCompare] 
--===================================================================================
--	Author		: Brijesh Dixit
--	Created date	: 10 Apr 2025
--	Description	: Daily req week/day wise with termination and active heaqdcout of last week..../Replicated from SA
--	Parameters	: EXEC [Usp_SA_Service_DailyRequirementWithPreviousCompare]

/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.                        UpdatedDate        UpdatedBy         Description
1.                           01-Sep-2023		Ravisha           CAB 9795- Added weekly trend chart for Direct Hired
2.                           13-Sep-2023		Ravisha           CAB 9795- Added total count for client wise and category wise new job tables
3.						     23-04-2024        Brajesh			Added the New Chart as old chart has been deprecated By Google(chart.apis.google.com)  			   
3.						     16-05-2025        Brajesh			Total count order by adjusted as the last record
--===================================================================================
*/
AS
     BEGIN
         BEGIN TRY

             --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

			 
             DECLARE @dth DATETIME, @dtEndh DATETIME;
             SET @dth = DATEADD(day, -60, GETDATE());--DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) , 0) 
             SET @dtEndh = GETDATE();-- DATEADD(SECOND, -1, DATEADD(MONTH, 1,  DATEADD(MONTH, DATEDIFF(MONTH, 0, getdate()) , 0) ) )
             
             IF OBJECT_ID('tempdb..#tblWeekNumber') IS NOT NULL
                 BEGIN
                     DROP TABLE #tblWeekNumber;
                 END;
             CREATE TABLE #tblWeekNumber
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT
             );
             INSERT INTO #tblWeekNumber
                    SELECT DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dth)), -1) AS StartDate,
                           DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dth)), 5) AS EndDate,
                           (number + 1) AS WeekNum,
                           DATEPART(week, DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dth)), -1)) AS ActualWeekNumber
                    FROM
                    (
                        SELECT DISTINCT
                               number
                        FROM master.dbo.spt_values
                        WHERE name IS NULL
                    ) n
                    WHERE DATEADD(wk, number, @dth) <= @dtEndh;
             IF OBJECT_ID('tempdb..#tblWeekNumberPrev') IS NOT NULL
                 BEGIN
                     DROP TABLE #tblWeekNumberPrev;
                 END;
             CREATE TABLE #tblWeekNumberPrev
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT
             );
             INSERT INTO #tblWeekNumberPrev
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber
          )
                    SELECT StartDate = DATEADD(YEAR, -1, StartDate),
                           EndDate = DATEADD(YEAR, -1, EndDate),
                           WeekNum,
                           ActualWeekNumber
                    FROM #tblWeekNumber;


             -----------------------------Active Head Counts------------------------------------------------------------
             -------------------------------Start--------------------------------------------------------------------
             IF OBJECT_ID('tempdb..#TempActiveHead') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempActiveHead;
                 END;
             CREATE TABLE #TempActiveHead
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT,
              Counts           INT
             );
             INSERT INTO #TempActiveHead
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber,
              Counts
             )
                    SELECT StartDate,
                           EndDate,
                           WeekNum,
                           ActualWeekNumber,
                           Counts =
                    (
                        SELECT COUNT(1)
                        FROM Selection S WITH (NOLOCK)
                             INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                             INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                             INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
							 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                             INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                             INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                             INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                             LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                             INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                             LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                             LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
                             LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
                             LEFT OUTER JOIN
                        (
                            SELECT EmploymentOATXNID,
                                   EmploymentExpectedEndDate AS EEDate,
                                   ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                            FROM EmploymentEnd
                        ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                     AND enddate.destrank = 1
                        WHERE S.CompanyID = 14 AND
                        SS.ActionID = 7
                        AND MS.ActionTaken = 7
                        AND CL.ClientID <> 110
                        --AND ClientAccountTypeID = 1
                        AND (HSM.HiringStatusID = 2)
						AND RST.StatusID <> 7
                        --AND EPSD.EmploymentProjectStatusMasterID NOT IN(9, 11)
						AND EPSD.EmploymentProjectStatusMasterID IN(1, 12)
     AND CAST(EEDate AS DATE) > CAST(T.EndDate AS DATE)
                             AND CAST(E.EmploymentStartDate AS DATE) <= CAST(T.EndDate AS DATE)
                    )
                    FROM #tblWeekNumber T;
             IF OBJECT_ID('tempdb..#TempActiveHeadPrev') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempActiveHeadPrev;
                 END;
             CREATE TABLE #TempActiveHeadPrev
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT,
              Counts           INT
             );
             INSERT INTO #TempActiveHeadPrev
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber,
              Counts
             )
                    SELECT StartDate,
                           EndDate,
                           WeekNum,
                           ActualWeekNumber,
                           Counts =
                    (
                        SELECT COUNT(1)
                        FROM Selection S WITH (NOLOCK)
                             INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                             INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                             INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
							 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                             INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                             INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                             INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                             LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                             INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                             LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                             LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID
                             LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
                             LEFT OUTER JOIN
                        (
                            SELECT EmploymentOATXNID,
                                   EmploymentExpectedEndDate AS EEDate,
                                   ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                            FROM EmploymentEnd
                        ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                     AND enddate.destrank = 1
                        WHERE S.CompanyID = 14 AND
                        SS.ActionID = 7
                        AND MS.ActionTaken = 7
                        AND CL.ClientID <> 110
						AND RST.StatusID <> 7
                        --AND ClientAccountTypeID = 1
                        AND (HSM.HiringStatusID = 2)
                        --AND EPSD.EmploymentProjectStatusMasterID NOT IN(9, 11)
						AND EPSD.EmploymentProjectStatusMasterID IN(1, 12)
                             --AND EmploymentProjectStatusMasterID IN(1, 10, 11))
                             AND CAST(EEDate AS DATE) > CAST(T.EndDate AS DATE)
                             AND CAST(E.EmploymentStartDate AS DATE) <= CAST(T.EndDate AS DATE)
                    )
         FROM #tblWeekNumberPrev T;
             IF OBJECT_ID('tempdb..#TempActiveHeadFinal') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempActiveHeadFinal;
                 END;
             CREATE TABLE #TempActiveHeadFinal
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT,
              Counts           INT,
              PrevCounts       INT
        );
             INSERT INTO #TempActiveHeadFinal
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber,
              Counts,
              PrevCounts
             )
                    SELECT TH.StartDate,
                           TH.EndDate,
                           TH.WeekNum,
                           TH.ActualWeekNumber,
                           TH.Counts,
                           THP.Counts
                    FROM #TempActiveHead TH
                         INNER JOIN #TempActiveHeadPrev THP ON TH.ActualWeekNumber = THP.ActualWeekNumber
					Order by TH.WeekNum;




             -----------------------------------------------END --------------------------------------------------------------------------



             DECLARE @dt DATETIME, @dtEnd DATETIME, @dt1 DATETIME;
             --SET @dt = DATEADD(day, -30, GETDATE());--DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) , 0) 
             SET @dt = DATEADD(day, -60, GETDATE()); --changed to 60 for 9795 by Ravisha
             SET @dtEnd = GETDATE();-- DATEADD(SECOND, -1, DATEADD(MONTH, 1,  DATEADD(MONTH, DATEDIFF(MONTH, 0, getdate()) , 0) ) )

             SET @dt1 = DATEADD(day, -70, GETDATE()); 

             DECLARE @tblWeekNumber TABLE
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT
             );
             INSERT INTO @tblWeekNumber
                    SELECT DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dt)), -1) AS StartDate,
                           DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dt)), 5) AS EndDate,
                           (number + 1) AS WeekNum,
                           DATEPART(week, DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dt)), -1)) AS ActualWeekNumber
                    FROM
                    (
                        SELECT DISTINCT
                               number
                        FROM master.dbo.spt_values
                        WHERE name IS NULL
                    ) n
                    WHERE DATEADD(wk, number, @dt) <= @dtEnd;
             DECLARE @tblWeekNumber1 TABLE
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT
             );
             INSERT INTO @tblWeekNumber1
                    SELECT DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dt1)), -1) AS StartDate,
                           DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dt1)), 5) AS EndDate,
                           (number + 1) AS WeekNum,
                           DATEPART(week, DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dt1)), -1)) AS ActualWeekNumber
                    FROM
                    (
                        SELECT DISTINCT
                               number
                        FROM master.dbo.spt_values
                        WHERE name IS NULL
                    ) n
                    WHERE DATEADD(wk, number, @dt1) <= @dtEnd;

             ---------------------------END-----------------------------------------------------
             --Week Wise Counts --
             -- Used Below --StART

             IF OBJECT_ID('tempdb..#TempWeekWise') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempWeekWise;
                 END;
             CREATE TABLE #TempWeekWise
             (ClientID     INT,
         ClientName   VARCHAR(500),
              CategoryName VARCHAR(250),
              Counts       INT,
              WeekNumber   INT
             );
             INSERT INTO #TempWeekWise
             (ClientID,
              ClientName,
              CategoryName,
              Counts,
              WeekNumber
             )
                    SELECT RM.ClientID,
                           client.ClientName,
                           cm.CategoryName,
                  COUNT(rm.RequirementID),
                           WeekNumber = DATEPART(week, RM.CreatedDate)
                    FROM RequirementMaster RM WITH (NOLOCK)
                         LEFT JOIN CategoryMaster CM WITH (NOLOCK) ON CM.CategoryID = RM.CategoryID
                         INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID = RM.ClientID
                    WHERE 
					RM.COMPANYID=14 AND
					RM.CreatedDate >= @dt1
                    GROUP BY rm.ClientID,
                             client.ClientName,
                             cm.CategoryName,
                             DATEPART(week, RM.CreatedDate);
             CREATE NONCLUSTERED INDEX ix_WeekWiseSelectionId ON #TempWeekWise(clientID); 


             --END
             ---------------------Client Wise Week Wise Requirement Count --------------------------------------
             ------------------------------------StarT---------------------------------------------------------
             IF OBJECT_ID('tempdb..#TempWeekWiseClientWiseCounts') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempWeekWiseClientWiseCounts;
                 END;
             IF OBJECT_ID('tempdb..#TemporyCliseWiseCounts') IS NOT NULL
                 BEGIN
                     DROP TABLE #TemporyCliseWiseCounts;
                 END;
             CREATE TABLE #TempWeekWiseClientWiseCounts
             (ClientID   INT,
              ClientName VARCHAR(500),
              Counts     INT,
              WeekNumber INT
             );
             INSERT INTO #TempWeekWiseClientWiseCounts
             (ClientID,
              ClientName,
              Counts,
              WeekNumber
             )
                    --SELECT RM.ClientID,
                    --       client.ClientName,
                    --       COUNT(rm.RequirementID),
                    --       WeekNumber = DATEPART(week, RM.CreatedDate)
                    --FROM RequirementMaster RM WITH (NOLOCK)
                    --     INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID = RM.ClientID
                    --WHERE RM.CreatedDate >= @dt
                    --GROUP BY rm.ClientID,
                    --         client.ClientName,
                    --         DATEPART(week, RM.CreatedDate);
                    SELECT RM.ClientID,
                           client.ClientName,
                           COUNT(rm.RequirementID),
                           WeekNumber = DATEPART(week, RM.CreatedDate)
                    FROM RequirementMaster RM WITH (NOLOCK)
                         INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID = RM.ClientID
                    WHERE RM.CompanyID = 14 AND RM.CreatedDate >= @dt1
                    GROUP BY rm.ClientID,
                             client.ClientName,
                             DATEPART(week, RM.CreatedDate);


             SELECT Twcc.ClientName,
                    tt.ActualWeekNumber,
                    WeekDate = CONVERT( VARCHAR(15), tt.StartDate, 101)+' - '+CONVERT(VARCHAR(15), tt.EndDate, 101),
                    Counts,tt.WeekNum
             INTO #TemporyCliseWiseCounts
             FROM #TempWeekWiseClientWiseCounts Twcc
                  RIGHT JOIN @tblWeekNumber tt ON tt.ActualWeekNumber = Twcc.WeekNumber
             GROUP BY ActualWeekNumber,
                      StartDate,
                      EndDate,
                      Counts,
                      Twcc.ClientName, tt.WeekNum
				  ORDER BY tt.WeekNum asc;
			
			--Added by Ravisha for showing Total count CAB 9795
			INSERT INTO #TemporyCliseWiseCounts
			SELECT 'Total Count'
			,ActualWeekNumber
			,WeekDate
			,SUM(ISNULL(Counts,0))
			,WeekNum 
			FROM #TemporyCliseWiseCounts
			GROUP BY ActualWeekNumber,WeekDate,WeekNum 
			--end of change for 9795
				  
		  IF object_id('tempdb..#TemplFinal') IS NOT NULL
		  BEGIN
			 DROP TABLE #TemplFinal;
		  END
		  SELECT  WeekNum,WeekDate
			   into #TemplFinal
			 FROM #TemporyCliseWiseCounts 
		   GROUP BY WeekNum,WeekDate

		
		


             DECLARE @STR1 NVARCHAR(4000)= '', @Cols1 NVARCHAR(500)= '';
             SELECT @Cols1 = STUFF(
                                  (
                                      SELECT 
                                       ',['+WeekDate+']'
                                      FROM #TemplFinal  Order by WeekNum asc
                                      FOR XML PATH('')
                                  ), 1, 1, '');
             SET @STR1 = 'Select ClientName as [Client Name], '+@Cols1+'from (
				SELECT ClientName,WeekDate,Counts from #TemporyCliseWiseCounts
		) as P Pivot (Max(Counts) for WeekDate in ('+@Cols1+') )as cc order by case when ClientName = ''Total Count'' then 1 else 0 end, [Client Name]';
		
             EXEC SP_ExecuteSQL
                  @STR1;
             CREATE NONCLUSTERED INDEX ix_WeekWiseClientWiseSelectionId ON #TempWeekWiseClientWiseCounts(clientID); 
		   DROP TABLE #TemplFinal;

             -----------------------------END----------------------------------------------------------------------------
             ---------------------Category Wise Week Wise Requirement Count --------------------------------------
             ------------------------------------StarT---------------------------------------------------------
             IF OBJECT_ID('tempdb..#TempWeekWiseCategoryWiseCounts') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempWeekWiseCategoryWiseCounts;
                 END;
             IF OBJECT_ID('tempdb..#TemporyCategoryWiseCounts') IS NOT NULL
                 BEGIN
                     DROP TABLE #TemporyCategoryWiseCounts;
                 END;
             CREATE TABLE #TempWeekWiseCategoryWiseCounts
             (CategoryID   INT,
              CategoryName VARCHAR(200),
              Counts       INT,
              WeekNumber   INT
             );
             INSERT INTO #TempWeekWiseCategoryWiseCounts
             (CategoryID,
              CategoryName,
              Counts,
              WeekNumber
             )
                    SELECT RM.CategoryID,
                           CM.CategoryName,
                           COUNT(rm.RequirementID),
                           WeekNumber = DATEPART(week, RM.CreatedDate)
                    FROM RequirementMaster RM WITH (NOLOCK)
                         INNER JOIN CategoryMaster CM WITH (NOLOCK) ON RM.CategoryID = CM.CategoryID
                    WHERE RM.CompanyID = 14 AND RM.CreatedDate >= @dt1
                    GROUP BY RM.CategoryID,
                             CM.CategoryName,
                             DATEPART(week, RM.CreatedDate);
             SELECT CategoryName,
                    tt.ActualWeekNumber,
                    WeekDate = CONVERT( VARCHAR(15), tt.StartDate, 101)+' - '+CONVERT(VARCHAR(15), tt.EndDate, 101),
                    Counts,tt.WeekNum
             INTO #TemporyCategoryWiseCounts
             FROM #TempWeekWiseCategoryWiseCounts Twcw
                  RIGHT JOIN @tblWeekNumber tt ON tt.ActualWeekNumber = Twcw.WeekNumber
             GROUP BY ActualWeekNumber,
                      StartDate,
                      EndDate,
                      Counts,
                      CategoryName,tt.WeekNum
				Order By tt.WeekNum ASC;
			
			--Added by Ravisha for showing Total count CAB 9795
			INSERT INTO #TemporyCategoryWiseCounts
			SELECT 'Total Count'
			,ActualWeekNumber
			,WeekDate
			,SUM(ISNULL(Counts,0))
			,WeekNum 
			FROM #TemporyCategoryWiseCounts
			GROUP BY ActualWeekNumber,WeekDate,WeekNum 
			--end of change for 9795
				
            DECLARE @STR2 NVARCHAR(4000)= '', @Cols2 NVARCHAR(500)= '';
		  
		  IF object_id('tempdb..#TemplFinalCate') IS NOT NULL
		  BEGIN
			 DROP TABLE #TemplFinalCate;
		  END

		    SELECT  WeekNum,WeekDate
				  into #TemplFinalCate
				FROM #TemporyCategoryWiseCounts 
			  GROUP BY WeekNum,WeekDate
			  DECLARE @colNameValue varchar(12) = 'Total Count';

             SELECT @Cols2 = STUFF(
                                  (
                                      SELECT 
          ',['+WeekDate+']'
        FROM #TemplFinalCate Order By WeekNum ASC
                                      FOR XML PATH('')
                                  ), 1, 1, '');
             SET @STR2 = 'Select CategoryName as [Category Name], '+@Cols2+'from (
				SELECT CategoryName,WeekDate,Counts from #TemporyCategoryWiseCounts  
				) as P Pivot (Max(Counts) for WeekDate in ('+@Cols2+') )as cc order by case when CategoryName = ''Total Count'' then 1 else 0 end, [Category Name]';
	
             EXEC SP_ExecuteSQL
                  @STR2;
             CREATE NONCLUSTERED INDEX ix_WeekWiseCategoryWiseSelectionId ON #TempWeekWiseCategoryWiseCounts(CategoryID);

		   DROP TABLE #TemplFinalCate;
             --END
             ----------------------------------Week Wise New Jobs Count----------------------
             ---------------------------------START------------------------------------------
             --IF OBJECT_ID('tempdb..#TempWeekWiseReq') IS NOT NULL
             --    BEGIN
             --        DROP TABLE #TempWeekWiseReq;
             --    END;
             --CREATE TABLE #TempWeekWiseReq
             --(ClientID     INT,
             -- ClientName   VARCHAR(500),
             -- CategoryName VARCHAR(250),
             -- Counts       INT,
             -- WeekNumber   INT
             --);
             --INSERT INTO #TempWeekWiseReq
             --(ClientID,
             -- ClientName,
             -- CategoryName,
             -- Counts,
             -- WeekNumber
             --)
             --       SELECT RM.ClientID,
             --              client.ClientName,
             --              cm.CategoryName,
             --              COUNT(rm.RequirementID),
             --              WeekNumber = DATEPART(week, RM.CreatedDate)
             --       FROM RequirementMaster RM WITH (NOLOCK)
             --            LEFT JOIN CategoryMaster CM WITH (NOLOCK) ON CM.CategoryID = RM.CategoryID
             --            INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID = RM.ClientID
             --       WHERE RM.CreatedDate >= @dt1
             --       GROUP BY rm.ClientID,
             --                client.ClientName,
             --                cm.CategoryName,
             --                DATEPART(week, RM.CreatedDate);
             --CREATE NONCLUSTERED INDEX ix_WeekreqWiseSelectionId ON #TempWeekWiseReq(clientID);

             IF OBJECT_ID('tempdb..#TempWeekWiseReq') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempWeekWiseReq;
                 END;
             CREATE TABLE #TempWeekWiseReq
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT,
              Counts           INT
             );
             INSERT INTO #TempWeekWiseReq
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber,
              Counts
             )
                    SELECT StartDate,
                           EndDate,
                           WeekNum,
                           ActualWeekNumber,
                           Counts =
                    (
                        SELECT COUNT(rm.RequirementID)
                        FROM RequirementMaster RM WITH (NOLOCK)
                        WHERE RM.CompanyID = 14 AND CAST(RM.CreatedDate AS DATE) between  CAST(T.StartDate AS DATE) and  CAST(T.EndDate AS DATE)
                    --WHERE CONVERT( VARCHAR(6), RM.CreatedDate, 12) < CONVERT(VARCHAR(6), CONVERT(DATE, T.EndDate), 12)
                    --      AND CONVERT(VARCHAR(6), RM.CreatedDate, 12) >= CONVERT(VARCHAR(6), CONVERT(DATE, T.StartDate), 12)
                    )
                    FROM #tblWeekNumber T;
             IF OBJECT_ID('tempdb..#TempWeekWiseReqPrev') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempWeekWiseReqPrev;
                 END;
             CREATE TABLE #TempWeekWiseReqPrev
(StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT,
              Counts           INT
             );
             INSERT INTO #TempWeekWiseReqPrev
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber,
              Counts
           )
                    SELECT StartDate,
                           EndDate,
                           WeekNum,
                           ActualWeekNumber,
                           Counts =
                    (
                        SELECT COUNT(rm.RequirementID)
                        FROM RequirementMaster RM WITH (NOLOCK)
                        --WHERE CONVERT( VARCHAR(6), RM.CreatedDate, 12) < CONVERT(VARCHAR(6), CONVERT(DATE, T.EndDate), 12)
                        --      AND CONVERT(VARCHAR(6), RM.CreatedDate, 12) >= CONVERT(VARCHAR(6), CONVERT(DATE, T.StartDate), 12)
                        WHERE RM.CompanyID = 14 AND -- CAST(RM.CreatedDate AS DATE) < CAST(T.EndDate AS DATE)
                        --      AND CAST(RM.CreatedDate AS DATE) >= CAST(T.StartDate AS DATE)
						CAST(RM.CreatedDate AS DATE) between  CAST(T.StartDate AS DATE) and  CAST(T.EndDate AS DATE)
                    )
                    FROM #tblWeekNumberPrev T;

             IF OBJECT_ID('tempdb..#TempWeekWiseReqFinal;') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempWeekWiseReqFinal;
                 END;
             CREATE TABLE #TempWeekWiseReqFinal
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT,
              Counts           INT,
              PreCounts        INT
             );
             INSERT INTO #TempWeekWiseReqFinal
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber,
              Counts,
              PreCounts
             )
                    SELECT tt.StartDate,
                           tt.EndDate,
                           tt.WeekNum,
                           tt.ActualWeekNumber,
                           tt.Counts,
                           ttp.Counts
                    FROM #TempWeekWiseReq tt
                         INNER JOIN #TempWeekWiseReqPrev ttp ON tt.ActualWeekNumber = ttp.ActualWeekNumber
					Order by tt.WeekNum ASC;

             ---------------------------------END------------------------------------------------------------
             --------------------------------------------DAY WISE COUNTS START-------------------------------------------------------------------------------
             SET @dt = DATEADD(day, -9, GETDATE());

             -- BELOW CODE IS COMMENTED TO GET THE 7WORKING DAYS USED #WEEKS INSTEAD -- SWETA RANA 9-4-2020
             --DECLARE @tbldayNumber TABLE
             --(StartDate        DATETIME,
             -- EndDate          DATETIME,
             -- WeekNum          INT,
             -- ActualWeekNumber INT
             --);
             --INSERT INTO @tbldayNumber
             --       SELECT DATEADD(day, DATEDIFF(day, 1, DATEADD(DY, number, @dt)), -1) AS StartDate,
             --              DATEADD(day, DATEDIFF(day, 1, DATEADD(DY, number, @dt)), 5) AS EndDate,
             --              (number + 1) AS WeekNum,
             --              DATEPART(day, DATEADD(day, DATEDIFF(day, 1, DATEADD(DY, number, @dt)), -1)) AS ActualWeekNumber
             --       FROM
             --       (
             --           SELECT DISTINCT
             --                  number
             --           FROM master.dbo.spt_values
             --           WHERE name IS NULL
             --       ) n
             --       WHERE DATEADD(DY, number, @dt) <= @dtEnd;
             -- ADDED TO GET 7 WORKING DAYS -- SWETA RANA 9-4-2020

            ;WITH ctedaterange
     AS (
                  SELECT [StartDate] = @dt,
         DATEPART(DAY, CAST(@dt AS DATE)) AS WeekNum,
                         DATEPART(dw, CAST(@dt AS DATE)) AS DayWkNum
                  UNION ALL
                  SELECT [StartDate] + 1,
                         DATEPART(DAY, CAST([StartDate] + 1 AS DATE)) AS WeekNum,
                         DATEPART(dw, CAST([StartDate] + 1 AS DATE)) AS DayWkNum
                  FROM ctedaterange
                 WHERE [StartDate] + 1 <= @dtEnd)
                  SELECT [StartDate],
                         DayWkNum,
                         WeekNum
                  INTO #weeks
                  FROM ctedaterange
                  WHERE DayWkNum NOT IN(1, 7)
                  OPTION(MAXRECURSION 0);
             IF OBJECT_ID('tempdb..#TempDayWise') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempDayWise;
                 END;
             CREATE TABLE #TempDayWise
             (ClientID     INT,
              ClientName   VARCHAR(500),
              CategoryName VARCHAR(250),
              Counts       INT,
              WeekNumber   INT,
              months       INT
             );
             INSERT INTO #TempDayWise
             (ClientID,
              ClientName,
              CategoryName,
              Counts,
              WeekNumber,
              months
             )
                    SELECT RM.ClientID,
                           client.ClientName,
                           cm.CategoryName,
                           COUNT(rm.RequirementID),
                           WeekNumber = DATEPART(DAY, RM.CreatedDate),
                           months = DATEPART(month, RM.CreatedDate)
                    FROM RequirementMaster RM WITH (NOLOCK)
                         LEFT JOIN CategoryMaster CM WITH (NOLOCK) ON CM.CategoryID = RM.CategoryID
                         INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID = RM.ClientID
                    WHERE RM.CompanyID = 14 AND RM.CreatedDate >= @dt
                    GROUP BY rm.ClientID,
                             client.ClientName,
                             cm.CategoryName,
                             DATEPART(day, RM.CreatedDate),
                             DATEPART(month, RM.CreatedDate);
             CREATE NONCLUSTERED INDEX ix_WeekdayWiseSelectionId ON #TempDayWise(clientID);

             --====================================================================================
             --DROP TABLE #TempWeekWise;
             ------======Terminate by Reason 
             ------======Terminate by Reason 

             DECLARE @dtt DATETIME= DATEADD(day, -30, GETDATE());
             DECLARE @dtEndt DATETIME= GETDATE();
             DECLARE @tblTerminateWeekNumber TABLE
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT
             );
             INSERT INTO @tblTerminateWeekNumber
                    SELECT DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dtt)), -1) AS StartDate,
                           DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dtt)), 5) AS EndDate,
                           (number + 1) AS WeekNum,
                           DATEPART(week, DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @dtt)), -1)) AS ActualWeekNumber
                    FROM
                    (
                        SELECT DISTINCT
                               number
                        FROM master.dbo.spt_values
                        WHERE name IS NULL
                    ) n
                    WHERE DATEADD(wk, number, @dtt) <= @dtEndt;
             IF OBJECT_ID('tempdb..#TempTerminateWise') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempTerminateWise;
                 END;
             CREATE TABLE #TempTerminateWise
             (ClientID        INT,
              ClientName      VARCHAR(500),
  TerminateReason VARCHAR(250),
              Counts          INT,
              WeekNumber      INT
             );
             INSERT INTO #TempTerminateWise
             (ClientID,
              ClientName,
              TerminateReason,
              Counts,
              WeekNumber
             )
                    SELECT CLI.ClientID,
                           CLI.ClientName,
                           EPSM.EmploymentProjectStatusText,
                           COUNT(eOTxn.EmploymentOATXNID),
                           WeekNumber = DATEPART(week, CAST(ISNULL(enddate.EmploymentExpectedEndDate, E.ModifiedDate) AS DATE))
                    FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
                         INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
                         INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
                                                                          AND MS.ActionTaken = 7
                         INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                         INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
                         INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID
                         INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
                         INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
                         LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSM.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
                         LEFT OUTER JOIN
                    (
                        SELECT EmploymentOATXNID,
                               EmploymentExpectedEndDate,
                               RANK() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                        FROM EmploymentEnd
                    ) enddate ON enddate.EmploymentOATXNID = eoTxn.EmploymentOATXNID
                                 AND destrank = 1
                    WHERE eOTxn.CompanyID = 14 AND EPSD.EmploymentProjectStatusMasterID NOT IN(1, 10, 11)
                         AND CAST(ISNULL(enddate.EmploymentExpectedEndDate, E.ModifiedDate) AS DATE) BETWEEN CAST(@dtt AS DATE) AND CAST(@dtEndt AS DATE)
                    GROUP BY CLI.ClientID,
                             CLI.ClientName,
                             EPSM.EmploymentProjectStatusText,
                             DATEPART(week, CAST(ISNULL(enddate.EmploymentExpectedEndDate, E.ModifiedDate) AS DATE));
             CREATE NONCLUSTERED INDEX ix_WeekterminateWiseSelectionId ON #TempTerminateWise(clientID);
             --IF
             --(
             --    SELECT COUNT(0)
             --    FROM #TempTerminateWise
             --) > 0
             --    BEGIN
                     SELECT ts.ClientName AS [Client Name],
                            ts.TerminateReason AS [Terminate Reason],
                            [Week Date] = CONVERT( VARCHAR(15), tt.StartDate, 101)+' - '+CONVERT(VARCHAR(15), tt.EndDate, 101),
                            SUM(Counts) AS Counts
                     FROM #TempTerminateWise ts
                          INNER JOIN @tblTerminateWeekNumber tt ON tt.ActualWeekNumber = ts.WeekNumber
                     GROUP BY ActualWeekNumber,
                              StartDate,
                              EndDate,
                              Counts,
                              ts.ClientName,
                              ts.TerminateReason
                     ORDER BY ClientName ASC;
                 --END;
             

             ------------------------------------EXECUTE GRAPH ----------------------------------------------
             --------------------------Active Head Count Start-----------------------------------------------
             DECLARE @Legend VARCHAR(MAX);
             DECLARE @ChartSeries VARCHAR(MAX)= '';
             DECLARE @ChartColors VARCHAR(MAX)= '';
             DECLARE @AxisLabels VARCHAR(MAX)= '';
         DECLARE @ChartLegend VARCHAR(MAX)= '';
             DECLARE @DataValueMarkers VARCHAR(MAX)= '';
             DECLARE @Min INT, @Max INT;
             DECLARE @html VARCHAR(MAX)= '';
             DECLARE @Title VARCHAR(MAX)= '';
             DECLARE @ActiveHeadCounts INT= 0;
             SET @Title = 'Active Head Count by Week Trend  '+CHAR(13)+CHAR(10);
             IF OBJECT_ID('tempdb..#TestTable') IS NOT NULL
                 BEGIN
                     DROP TABLE #TestTable;
                 END;
             CREATE TABLE #TestTable
             (Axis          INT,
              Label         VARCHAR(50),
              HeadCounts    NUMERIC,
              PreHeadCounts NUMERIC,
		  WeekNum	  INT
             );
             INSERT INTO #TestTable
                    SELECT CAST(tt.ActualWeekNumber AS INT),
                           (SUBSTRING(CONVERT(    VARCHAR(15), tt.StartDate, 101), 1, 5)+'-'+SUBSTRING(CONVERT(VARCHAR(15), tt.EndDate, 101), 1, 5)),
                           ISNULL(tt.Counts, 0),
                           ISNULL(PrevCounts, 0),
					  tt.Weeknum
                    FROM #TempActiveHeadFinal tt
                    GROUP BY ActualWeekNumber,
                             StartDate,
                             EndDate,
                             Counts,
                             PrevCounts,
					    tt.Weeknum
                    ORDER BY tt.WeekNum ASC;
		 
             -- Get distinct dats for the X axis
             SELECT @AxisLabels = @AxisLabels+Label+'|'
             FROM #TestTable
             GROUP BY Label, WeekNum
             ORDER BY WeekNum ASC;

             SELECT @ChartLegend = @ChartLegend+Label+'|',
                    @ChartColors = @ChartColors+CONVERT(      VARCHAR(6), LEFT(NEWID(), 7))+',',
                    @DataValueMarkers = @DataValueMarkers+'N,000000,'+CAST(ROW_NUMBER() OVER(ORDER BY axis ASC) - 1 AS VARCHAR(10))+',-1,10|',
                    @ChartSeries =
             (
                 SELECT CAST(ISNULL(HeadCounts, 0) AS VARCHAR(50))+','
                 FROM #TestTable f4  Order by WeekNum ASC
                 FOR XML PATH('')
             )+'|'+
             (
                 SELECT CAST(ISNULL(PreHeadCounts, 0) AS VARCHAR(50))+','
                 FROM #TestTable f4  Order by WeekNum ASC
                 FOR XML PATH('')
             )
             FROM #TestTable f1
             GROUP BY Label,
                      Axis, WeekNum
              Order by WeekNum ASC;

             --SET @ChartLegend = 'Acitve Head Count 2020 | Active Head Count 2019 &nbsp;';
		   SET @ChartLegend = 'Acitve Head Count '+ CAST(DATEPART(YEAR,GETDATE()) as varchar)+' | Active Head Count '+ CAST(DATEPART(YEAR,GETDATE())-1 as varchar)+'s ';
             SET @ChartSeries = SUBSTRING(@ChartSeries, 1, LEN(@ChartSeries)-1);
             SET @ChartSeries = REPLACE(@ChartSeries, ',|', '|');
             SET @ChartColors = '96069B,1bb843';
             SET @AxisLabels = SUBSTRING(@AxisLabels, 1, LEN(@AxisLabels)-1);
             SET @ChartLegend = SUBSTRING(@ChartLegend, 1, LEN(@ChartLegend)-1);
             SET @DataValueMarkers = SUBSTRING(@DataValueMarkers, 1, LEN(@DataValueMarkers)-1);

             -- Prepare HTML
        --     SELECT ChartUrlActiveHead = 'http://chart.apis.google.com/chart?cht=lc&chs=750x350&chtt='+@Title+
								--'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxt=x&
								--chxs=0,444242,12,0,lt&chxt=x,y&chxl=|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels+'&
								--chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&';

			SELECT ChartUrlActiveHead = 'https://image-charts.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&';

             --------------------------Active Head Count END-----------------------------------------------
             --------------------------Week Wise Start-----------------------------------------------
             DECLARE @Legend1 VARCHAR(MAX);
             DECLARE @ChartSeries1 VARCHAR(MAX)= '';
             DECLARE @ChartColors1 VARCHAR(MAX)= '';
             DECLARE @AxisLabels1 VARCHAR(MAX)= '';
             DECLARE @ChartLegend1 VARCHAR(MAX)= '';
             DECLARE @DataValueMarkers1 VARCHAR(MAX)= '';
             DECLARE @Min1 INT, @Max1 INT;
             DECLARE @html1 VARCHAR(MAX)= '';
             DECLARE @Title1 VARCHAR(MAX)= '';
             DECLARE @WeekwiseReqCounts INT= 0;
             SET @Title1 = 'New Requirement count by Week Trend  ';
             IF OBJECT_ID('tempdb..#TestTable1') IS NOT NULL
                 BEGIN
                     DROP TABLE #TestTable1;
                 END;
             CREATE TABLE #TestTable1
             (Axis                      INT,
              Label                     VARCHAR(50),
              WeekRequirementCounts     NUMERIC,
              PrevWeekRequirementCounts NUMERIC, 
			 WeekNum			    INT 
             );
             INSERT INTO #TestTable1
                    SELECT CAST(tt.ActualWeekNumber AS INT),
                           (SUBSTRING(CONVERT(    VARCHAR(15), tt.StartDate, 101), 1, 5)+'-'+SUBSTRING(CONVERT(VARCHAR(15), tt.EndDate, 101), 1, 5)),
                           ISNULL(tt.Counts, 0),
                           ISNULL(PreCounts, 0),
		  			  tt.WeekNum
                    FROM #TempWeekWiseReqFinal tt
                    GROUP BY ActualWeekNumber,
                             StartDate,
                             EndDate,
                             Counts,
                             PreCounts,
					    tt.WeekNum
                    ORDER BY tt.WeekNum ASC;
		 

             -- Get distinct dats for the X axis
             SELECT @AxisLabels1 = @AxisLabels1+Label+'|'
             FROM #TestTable1
             GROUP BY Label, WeekNum 
             ORDER BY WeekNum ASC;

             SELECT @ChartLegend1 = @ChartLegend1+Label+'|',
                    @ChartColors1 = @ChartColors1+CONVERT(      VARCHAR(6), LEFT(NEWID(), 7))+',',
                    @DataValueMarkers1 = @DataValueMarkers1+'N,000000,'+CAST(ROW_NUMBER() OVER(ORDER BY axis ASC) - 1 AS VARCHAR(10))+',-1,10|',
                    @ChartSeries1 =
             (
                 SELECT CAST(ISNULL(WeekRequirementCounts, 0) AS VARCHAR(50))+','
                 FROM #TestTable1 f4 ORDER BY WeekNum ASC
                 FOR XML PATH('')
             )+'|'+
             (
                 SELECT CAST(ISNULL(PrevWeekRequirementCounts, 0) AS VARCHAR(50))+','
                 FROM #TestTable1 f4 ORDER BY WeekNum ASC
                 FOR XML PATH('')
             )
             FROM #TestTable1 f1
             GROUP BY Label,
                      Axis,
				  WeekNum
             ORDER BY WeekNum ASC;

             --SET @ChartLegend1 = 'New Requirement By Week 2020 | New Requirement By Week 2019s ';
		  SET @ChartLegend1 = 'New Requirement By Week '+ CAST(DATEPART(YEAR,GETDATE()) as varchar)+' | New Requirement By Week '+ CAST(DATEPART(YEAR,GETDATE())-1 as varchar)+'s ';
             SET @ChartSeries1 = SUBSTRING(@ChartSeries1, 1, LEN(@ChartSeries1)-1);
             SET @ChartSeries1 = REPLACE(@ChartSeries1, ',|', '|');
             SET @ChartColors1 = '96069B,1bb843';
             SET @AxisLabels1 = SUBSTRING(@AxisLabels1, 1, LEN(@AxisLabels1)-1);
             SET @ChartLegend1 = SUBSTRING(@ChartLegend1, 1, LEN(@ChartLegend1)-1);
             SET @DataValueMarkers1 = SUBSTRING(@DataValueMarkers1, 1, LEN(@DataValueMarkers1)-1);

             -- Prepare HTML
    --         SELECT ChartUrlWeekWiseNewRequirement = 'http://chart.apis.google.com/chart?cht=lc&chs=750x350&chtt='+@Title1+'&chdlp=t&chco='+@ChartColors1+'&chd=t:'+@ChartSeries1+'&
			 --chds=a&chxt=x&chxs=0,444242,12,0,lt&chxt=x,y&chxl=|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels1+'&chm='+@DataValueMarkers1+'&chdl='+@ChartLegend1+'&';

			 SELECT ChartUrlWeekWiseNewRequirement = 'https://image-charts.com/chart?cht=lc&chs=750x350&chtt='+@Title1+'&chdlp=t&chco='+@ChartColors1+'&chd=t:'+@ChartSeries1+'&chds=a&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|'+@AxisLabels1+'&chm='+@DataValueMarkers1+'&chdl='+@ChartLegend1+'&';

             --------------------------Week Wise Count END-----------------------------------------------
             --------------------------Day Wise Start-----------------------------------------------
             DECLARE @Legend2 VARCHAR(MAX);
             DECLARE @ChartSeries2 VARCHAR(MAX)= '';
             DECLARE @ChartColors2 VARCHAR(MAX)= '';
             DECLARE @AxisLabels2 VARCHAR(MAX)= '';
             DECLARE @ChartLegend2 VARCHAR(MAX)= '';
             DECLARE @DataValueMarkers2 VARCHAR(MAX)= '';
             DECLARE @Min2 INT, @Max2 INT;
             DECLARE @html2 VARCHAR(MAX)= '';
             DECLARE @Title2 VARCHAR(MAX)= '';
             DECLARE @DayWiseReqCounts INT= 0;
             SET @Title2 = 'New Requirement count for last 7 days Trend   ';
             IF OBJECT_ID('tempdb..#TestTable2') IS NOT NULL
                 BEGIN
                     DROP TABLE #TestTable2;
                 END;
             CREATE TABLE #TestTable2
             (Axis                 INT,
              Label                VARCHAR(50),
              DayRequirementCounts NUMERIC,
			 WeekNum INT
             );
             INSERT INTO #TestTable2
                    SELECT 15,
                           (SUBSTRING(CONVERT( VARCHAR(15), tt.StartDate, 101), 1, 5)),
                           SUM(ISNULL(ts.Counts, 0)),tt.WeekNum
                    FROM #TempDayWise ts --RIGHT JOIN @tbldayNumber tt ON tt.ActualWeekNumber = ts.WeekNumber
                         RIGHT JOIN #weeks tt ON tt.WeekNum = ts.WeekNumber
                    GROUP BY StartDate,tt.WeekNum
                    ORDER BY tt.WeekNum ASC;

             -- Get distinct dats for the X axis
             SELECT @AxisLabels2 = @AxisLabels2+Label+'|'
             FROM #TestTable2
             GROUP BY Label, WeekNum
             ORDER BY WeekNum ASC;

             SELECT @Min1 = MIN(DayRequirementCounts) - 1,
                    @Max1 = MAX(DayRequirementCounts) + 1
             FROM #TestTable2;
             SELECT @ChartLegend2 = @ChartLegend2+Label+'|',
                    @ChartColors2 = @ChartColors2+CONVERT(      VARCHAR(6), LEFT(NEWID(), 7))+',',
                    @DataValueMarkers2 = @DataValueMarkers2+'N,000000,'+CAST(ROW_NUMBER() OVER(ORDER BY axis ASC) - 1 AS VARCHAR(10))+',-1,10|',
                    @ChartSeries2 =
             (
                 SELECT CAST(ISNULL(DayRequirementCounts, 0) AS VARCHAR(50))+','
                 FROM #TestTable2 f4 Order by WeekNum ASC
                 FOR XML PATH('')
             )
             FROM #TestTable2 f1
             GROUP BY Label,
                      Axis,
				  WeekNum
             ORDER BY WeekNum ASC;

             SET @ChartLegend2 = 'New Requirement By Days';
             SET @ChartSeries2 = SUBSTRING(@ChartSeries2, 1, LEN(@ChartSeries2)-1);
             SET @ChartSeries2 = REPLACE(@ChartSeries2, ',|', '|');
             SET @ChartColors2 = '96069B';
             SET @AxisLabels2 = SUBSTRING(@AxisLabels2, 1, LEN(@AxisLabels2)-1);
             SET @ChartLegend2 = SUBSTRING(@ChartLegend2, 1, LEN(@ChartLegend2)-1);
             SET @DataValueMarkers2 = SUBSTRING(@DataValueMarkers2, 1, LEN(@DataValueMarkers2)-1);

             -- Prepare HTML
--             SELECT ChartUrlDayWiseNewRequirement = 'http://chart.apis.google.com/chart?cht=lc&chs=750x350&chtt='+@Title2+'&chdlp=t&chco='+@ChartColors2+'&chd=t:'+@ChartSeries2+'&chds=a&chxt=x&chxs=0,444242,12,0,lt&chxt=x,y&chxl=|10|20|30|40|50|60|70|80|9



--0|100|0:|'+@AxisLabels2+'&chm='+@DataValueMarkers2+'&chdl='+@ChartLegend2+'&';

SELECT ChartUrlDayWiseNewRequirement = 'https://image-charts.com/chart?cht=lc&chs=750x350&chtt='+@Title2+'&chdlp=t&chco='+@ChartColors2+'&chd=t:'+@ChartSeries2+'&chds=a&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|'+@AxisLabels2+'&chm='+@DataValueMarkers2+'&chdl='+@ChartLegend2+'&';


             --------------------------Day Wise END-----------------------------------------------
----------------------------------Weekly Trend chart for Direct Hires----------------------
		---------------------------------START------------------------------------------
		DECLARE @StartDateDH DATETIME =  DATEADD(day, -60, GETDATE());--DATEADD(WEEK, DATEDIFF(WEEK, 0, getdate()) - 1, 0);
		DECLARE	@EndDateDH DATETIME = GETDATE();--DATEADD(DAY, 6, @StartDateDH);
		--SELECT @StartDateDH,@EndDateDH
		EXEC usp_SA_Service_DirectHire_Trend_Chart @StartDateDH,@EndDateDH;

---------------------------------Weekly Trend chart for Direct Hires END----------------------

             --DROP TABLE #TestTable;
             --DROP TABLE #TestTable1;
             --DROP TABLE #TestTable2;
             --DROP TABLE #TempTerminateWise;
             --DROP TABLE #TempWeekWiseReq;
             --DROP TABLE #TempDayWise;
             --DROP TABLE #TemporyCliseWiseCounts;
             --DROP TABLE #TemporyCategoryWiseCounts;
             --DROP TABLE #weeks;
             --DROP TABLE #TempWeekWiseReqPrev;
             --DROP TABLE #TempWeekWiseReqFinal;
             DROP TABLE #tblWeekNumber;
             DROP TABLE #tblWeekNumberPrev;
             DROP TABLE #TempActiveHead;
             DROP TABLE #TempActiveHeadPrev;
             DROP TABLE #TempActiveHeadFinal;
             DROP TABLE #TempWeekWise;
             DROP TABLE #TempWeekWiseClientWiseCounts;
             DROP TABLE #TemporyCliseWiseCounts;
             DROP TABLE #TemporyCategoryWiseCounts;
             DROP TABLE #TempWeekWiseCategoryWiseCounts;
             DROP TABLE #TempWeekWiseReq;
             DROP TABLE #TempWeekWiseReqPrev;
             DROP TABLE #TempWeekWiseReqFinal;
             DROP TABLE #weeks;
             DROP TABLE #TempDayWise;
             DROP TABLE #TempTerminateWise;
             DROP TABLE #TestTable;
             DROP TABLE #TestTable1;
             DROP TABLE #TestTable2;


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

