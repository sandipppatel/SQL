
CREATE PROCEDURE [Beta_usp_Report_HeadCount]

/*
Author		 : Shailesh Desai
Created By	 : 06th May 2024
Description	 : Headcount calculation
Parameters	 : EXEC [dbo].[Beta_usp_Report_HeadCount]   2014 , 2018, 2 ,0,1
*/

--DECLARE 
@StartYear        INT = 0,
@EndYear          INT = 0,
@HeadCountRangeID INT = 1, --//3 - Yearly, 1 - Monthly, 2 - Quarterly
@ClientID         INT = 0,
@CountryID		  INT = 1
AS
     BEGIN
         BEGIN TRY
             DECLARE @StartDate DATETIME= '01/01/'+CONVERT(VARCHAR(5), @StartYear);
             DECLARE @EndDate DATETIME= '12/31/'+CONVERT(VARCHAR(5), @EndYear);
             IF OBJECT_ID('tempdb..#HeadCountRangeTable') IS NOT NULL
                 BEGIN
                     DROP TABLE #HeadCountRangeTable;
                 END;
             IF OBJECT_ID('tempdb..#Range') IS NOT NULL
                 BEGIN
                     DROP TABLE #Range;
                 END;
             CREATE TABLE #HeadCountRangeTable
             ([RANGE]      VARCHAR(50),
              [Year]       INT,
              [RANGENo]    INT,
              [RangeCount] INT,
              [RNo]        INT,
		    [ClientID]   INT
             );
             CREATE TABLE #Range
             ([range]    VARCHAR(50),
              MonthDigit INT,
              Duration   INT,
              EndDate    DATETIME,
              StartDate  DATETIME,
              RN         INT
             );
             IF @HeadCountRangeID = 1 --Monthly
                 BEGIN
                     INSERT INTO #Range
                     ([range],
                      MonthDigit,
                      Duration,
                      EndDate,
                      StartDate,
                      RN
                     )
                            SELECT [range] = CONVERT( VARCHAR(15), DATENAME(MONTH, DATEADD(MONTH, x.number, @StartDate))),
                                   MONTH(DATEADD(MONTH, x.number, @StartDate)) AS MonthDigit,
                                   YEAR(DATEADD(MONTH, x.number, @StartDate)) AS Duration,
                                   CAST(DATEADD(MONTH, x.number + 1, @StartDate) AS    DATE) EndDate,
                                   CAST(DATEADD(MONTH, x.number, @StartDate) AS    DATE) StartDate,
                                   ROW_NUMBER() OVER(ORDER BY
                                                    (
                                                        SELECT 1
                                                    )) RN
                            FROM master.dbo.spt_values x
                            WHERE x.type = 'P'
                                  AND x.number <= DATEDIFF(MONTH, @StartDate, @EndDate);
                 END;
             ELSE
             IF @HeadCountRangeID = 2 --Quarterly
                 BEGIN
                     INSERT INTO #Range
                     ([range],
                      MonthDigit,
                      Duration,
                      EndDate,
                      StartDate,
                      RN
                     )
                            SELECT [range] = 'Quarter '+CONVERT( VARCHAR(15), DATENAME(QUARTER, DATEADD(QUARTER, x.number, @StartDate))),
                                   DATENAME(QUARTER, DATEADD(QUARTER, x.number, @StartDate)) AS MonthDigit,
                                   YEAR(DATEADD(QUARTER, x.number, @StartDate)) AS Duration,
                                   CAST(DATEADD(QUARTER, x.number + 1, @StartDate) AS    DATE) EndDate,
                                   CAST(DATEADD(QUARTER, x.number, @StartDate) AS    DATE) StartDate,
                                   ROW_NUMBER() OVER(ORDER BY
                                                    (
                                                        SELECT 1
                                                    )) RN
                            FROM master.dbo.spt_values x
                            WHERE x.type = 'P'
                                  AND x.number <= DATEDIFF(QUARTER, @StartDate, @EndDate);
                 END;
             ELSE
             IF(@HeadCountRangeID = 3) --yearly 
                 BEGIN
                     INSERT INTO #Range
                     ([range],
                      MonthDigit,
                      Duration,
                      EndDate,
                      StartDate,
                      RN
                     )
                            SELECT [range] = 'Year',
                                   1 AS MonthDigit,
                                   DATENAME(YEAR, DATEADD(YEAR, x.number, @StartDate)) AS Duration,
                                   CAST(DATEADD(YEAR, x.number + 1, @StartDate) AS DATE) EndDate,
                                   CAST(DATEADD(YEAR, x.number, @StartDate) AS DATE) StartDate,
                                   ROW_NUMBER() OVER(ORDER BY
                                                    (
                                                        SELECT 1
                                                    )) RN
                            FROM master.dbo.spt_values x
                            WHERE x.type = 'P'
                                  AND x.number <= DATEDIFF(YEAR, @StartDate, @EndDate);
                 END;;
             DECLARE @Min INT= 0, @max INT=
             (
                 SELECT COUNT(1)
                 FROM #Range
             );
             WHILE @Min <= @max
                 BEGIN
                     INSERT INTO #HeadCountRangeTable
                     ([RANGE],
                      [Year],
                      [RANGENo],
                      [RangeCount],
                      [RNo],
				  [ClientID]
                     )
                            SELECT [range],
                                   Duration,
                                   MonthDigit,
                                   [rangeCount] =
                            (
                                SELECT COUNT(1)
                                FROM Selection S WITH (NOLOCK)
                                     INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID --INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                                     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                                     INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                                     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                                     INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                     INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                                     LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                     INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                                     LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID --LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
                                     LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID --LEFT JOIN RequirementSubClientTxn RSCT WITH (NOLOCK) ON RSCT.RequirementID = RM.RequirementID --Added by Drashti on 18th Jan 2018 for SubClient Filter	
                                     LEFT JOIN RequirementSubClientTxn RSCT WITH (NOLOCK) ON RSCT.RequirementID = RM.RequirementID --LEFT JOIN SubClient SC WITH (NOLOCK) ON SC.SubClientID = RSCT.SubClientID AND SC.ClientID = CL.ClientID --Added by Drashti on 18th Jan 2018 for SubClient Filter	
                                     LEFT OUTER JOIN
                                (
                                    SELECT EmploymentOATXNID,
                                           EmploymentExpectedEndDate AS EEDate,
                                           ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                                    FROM EmploymentEnd WITH (NOLOCK)
                                ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                             AND enddate.destrank = 1
                                WHERE SS.ActionID = 7
									  AND RM.CountryID = @CountryID
                                      AND MS.ActionTaken = 7
                                      AND HSM.HiringStatusID = 2
                                      AND EPSD.EmploymentProjectStatusMasterID IS NOT NULL
                                      AND (CAST(E.EmploymentStartDate AS DATE) < t.EndDate
                                           AND CAST(enddate.EEDate AS DATE) >= t.StartDate)
							   AND  (((@ClientID IS NOT NULL AND @ClientID <> '')
									   AND CL.ClientID = @ClientID)
									   OR
									   ((@ClientID IS NULL OR @ClientID = '') AND 1 = 1))
                            ),
							 RN,
							 @ClientID
                            FROM #Range T WITH (NOLOCK)
                            WHERE RN = @Min;
                     SET @Min = @Min + 1;
                 END;
             --SELECT *
             --FROM #HeadCountRangeTable WITH (NOLOCK);


             DECLARE @STR NVARCHAR(4000), @Yrs VARCHAR(500);
             SELECT @Yrs =
             (
                 SELECT STUFF(
                             (
                                 SELECT DISTINCT
                                        ',['+LTRIM(STR([Year]))+']'
                                 FROM #HeadCountRangeTable WITH (NOLOCK)
                                 FOR XML PATH('')
                             ), 1, 1, '')
             );
             SELECT @Str = 'SELECT RANGE as DurationRange, RANGENO AS MonthDigit,ClientID,'+ CAST(@CountryID AS Varchar(10)) +' AS CountryID, '+@YRS+' FROM 
				(
				    SELECT [RANGE],[RANGENO],[YEAR],[RANGECOUNT], ClientID FROM #HEADCOUNTRANGETABLE  WITH (NOLOCK)
				)
				AS TT 
				PIVOT
				(
				    SUM(RANGECOUNT) FOR YEAR IN ('+@YRS+')
				)
				AS TTPIVOT ORDER BY RANGENO';
             EXEC SP_EXECUTESQL
                  @Str;

         END TRY
         BEGIN CATCH
             IF(@@ERROR <> 0)
                 BEGIN
                     EXEC uspErrorHandling;
                 END;
         END CATCH;
     END;

GO

