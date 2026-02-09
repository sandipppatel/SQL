CREATE PROCEDURE [Usp_QBTTimeHrsCalculation_NEW] 

/*
Author		: Sandip Patel
Updated On	: 24/12/2017
Description	: Calculate the weekly regularlly hour and OT hour....
Parameters	: Exec [dbo].[Usp_QBTTimeHrsCalculation] @CLIENTID = 212
*/
--DEclare 
@CLIENTID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   BEGIN TRANSACTION



             IF OBJECT_ID('tempdb..#TDays') IS NOT NULL
                 BEGIN
                     DROP TABLE #TDays;
                 END;
             IF OBJECT_ID('tempdb..#TblWeekDay') IS NOT NULL
                 BEGIN
                     DROP TABLE #TblWeekDay;
                 END;
             IF OBJECT_ID('tempdb..#WeekTimeSheetMain') IS NOT NULL
                 BEGIN
                     DROP TABLE #WeekTimeSheetMain;
                 END;
             IF OBJECT_ID('tempdb..#WeekTimeSheet') IS NOT NULL
                 BEGIN
                     DROP TABLE #WeekTimeSheet;
                 END;
		  IF OBJECT_ID('tempdb..#WDate') IS NOT NULL
                 BEGIN
                     DROP TABLE #WDate;
                 END;
		  IF OBJECT_ID('tempdb..#YY') IS NOT NULL
                 BEGIN
                     DROP TABLE #YY;
                 END;

             SELECT *
             INTO #TDays
             FROM
             (
                 SELECT 1 SNo,
                        'Monday' Days
                 UNION
                 SELECT 2,
                        'Tuesday'
                 UNION
                 SELECT 3,
                        'Wednesday'
                 UNION
                 SELECT 4,
                        'Thursday'
                 UNION
                 SELECT 5,
                        'Friday'
                 UNION
                 SELECT 6,
                        'Saturday'
                 UNION
                 SELECT 7,
                        'Sunday'
             ) x;
             CREATE TABLE #TblWeekDay
             (ID        INT IDENTITY(1, 1),
              [DayName] VARCHAR(20)
             );
             WITH A
                  AS (SELECT D.*,
                             C.ClientID,
                             c.Weekend
                      FROM #TDAYS D
                           LEFT JOIN CLIENTMASTER C WITH (NOLOCK) ON D.DAYS = C.WEEKEND
                                                                     AND C.CLIENTID = @CLIENTID)
                  INSERT INTO #TblWeekDay
                         SELECT [Days]
                         FROM A
                         WHERE SNo >
                                     (
                                         SELECT SNo
                                         FROM A
                                         WHERE days = Weekend
                                     )
                                     UNION ALL
                                     SELECT [Days]
                                     FROM A
                                     WHERE SNo <=
                                     (
                                         SELECT SNo
                                         FROM A
                                         WHERE days = Weekend
                                     );

            --Select * from #TblWeekDay 

             SELECT ROW_NUMBER() OVER(ORDER BY TH.QBTimesheetID, QBTDated) CNo,
                    B.*,
                    th.QBTDated,
                    th.QBTHoursWorked,
                    TH.QBTimesheetID,
                    TH.QBTimesheetWorkedHoursID
				,QB.EmploymentMasterID
             INTO #WeekTimeSheetMain
             FROM #TblWeekDay B
                  LEFT JOIN QBTimesheetWorkedHours TH WITH (NOLOCK) ON DATENAME(DW, QBTDATED) = B.DayName
                  LEFT JOIN QBTimesheet QB WITH (NOLOCK) ON QB.QBTimesheetID = TH.QBTimesheetID
                  LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = QB.ClientID
             WHERE QB.ClientID = @CLIENTID and TH.IsDeleted = 0 
                   AND NOT EXISTS
             (
                 SELECT 1
                 FROM InvoiceDetail ID WITH (NOLOCK)
                 WHERE CHARINDEX(LTRIM(STR(TH.QBTimesheetWorkedHoursID)), ID.QBTimesheetWorkedHoursID) >= 1
             )
		   --and TH.QBTimesheetID IN (10148, 10149, 10150)
             ORDER BY TH.QBTimesheetID, QBTDated;


       SELECT EmploymentMasterID, Count(1) CNT, ST = MIN(CAST(QBTDated AS DATE)), ET = MAX(CAST(QBTDated AS DATE)), 
		  ROW_NUMBER() OVER(Order BY EmploymentMasterID) RNo 
	   INTO #YY FROM #WeekTimeSheetMain GROUP BY EmploymentMasterID	   
		  ----CNo	ID	DayName	QBTDated	QBTHoursWorked	QBTimesheetID	QBTimesheetWorkedHoursID
		  

		  
		  CREATE TABLE #WDate(SDT DATE, WNum int, EmploymentMasterID INT)

		  DECLARE @EMin int = 1
		  
		  WHILE @EMin <= (Select COUNT(1) from #YY)
			 BEGIN
		  
				    DECLARE @St DATE, @ET DATE, @NUM INT = 1, @EmpID INT  = 0, @ERCnt int  = 0

				    SELECT @St = st, @ET = Et , @EmpID = EmploymentMasterID
						  FROM #YY Where Rno = @EMin 
		  
				    WHILE @ST <= @ET
					   BEGIN
						  INSERT INTO #WDate (SDT, WNum, EmploymentMasterID)
						  SELECT @ST SDT, @NUM NUM, @EmpID

						  SET @ST = DATEADD(DAY,1,@ST)

						  IF @NUM = 7
							 SET @NUM = 1
						  ELSE 
							 SET @NUM = @NUM + 1
					   END
				set @EMin = @EMin + 1
			 END


		  Select  SDT, WNum, WD.EmploymentMasterID,
				ROW_NUMBER() Over(Order by wd.EmploymentMasterID, WD.SDT) CNo, WNum as ID	,DayName	,SDT as QBTDated, 
				ISNULL(QBTHoursWorked,'0.0') AS QBTHoursWorked, ISNULL(QBTimesheetID,0) QBTimesheetID	,ISNULL(QBTimesheetWorkedHoursID,0) QBTimesheetWorkedHoursID
		  INTO #WeekTimeSheet from #WDate WD
				LEFT JOIN #WeekTimeSheetMain WT ON WD.SDT = WT.QBTDated and WD.EmploymentMasterID = WT.EmploymentMasterID  
				ORDER BY wd.EmploymentMasterID, WD.SDT;

		  --Select * from #WeekTimeSheet ---------------------------------------------------------

             DECLARE @WID INT= 0;
             DECLARE @min INT= 1, @WeekTotalHrs NUMERIC(5, 2) = 0.0;
             WHILE @min <=
             (
                 SELECT COUNT(1)
                 FROM #WeekTimeSheet
             )
                 BEGIN
                     DECLARE @mn INT= 1, @QBDate VARCHAR(4000)= '', @QBTimesheetWorkedHoursID VARCHAR(1000)= '', @QBHr VARCHAR(100)= '', @QBTimeSheetID VARCHAR(1000)= '';
                     WHILE @mn <= 7
                         BEGIN
                             IF EXISTS
                             (
                                 SELECT 1
                                 FROM #WeekTimeSheet
                                 WHERE CNo = @min
                                       AND ID = @mn
                             )
                                 BEGIN
                                     SELECT @WeekTotalHrs = @WeekTotalHrs + QBTHoursWorked,
                                            @QBDate = @QBDate+CONVERT(                   VARCHAR(10), QBTDated)+',',
                                            @QBHr = @QBHr+CONVERT(                     VARCHAR(10), ISNULL(QBTHoursWorked,'0.0'))+',',
                                            @QBTimesheetWorkedHoursID = @QBTimesheetWorkedHoursID+CONVERT( VARCHAR(10), QBTimesheetWorkedHoursID)+',',
								    @QBTimeSheetID= @QBTimeSheetID+CONVERT( VARCHAR(10), QBTimeSheetID)+','
                                     FROM #WeekTimeSheet
                                     WHERE CNo = @min
                                           AND ID = @mn;
                                     SET @min = @min + 1;
                                 END;
                             SET @mn = @mn + 1;
                         END;
                     IF @WeekTotalHrs > 40
                         BEGIN
                             SET @mn = 1;
                             DECLARE @BlHrs NUMERIC(5, 2)= (@WeekTotalHrs - 40.0), @RunningHr NUMERIC(5, 2) = 0.0;
                             --SELECT @WeekTotalHrs,
                             --       @BlHrs,
                             --       @QBTimesheetWorkedHoursID,
                             --       @QBHr;
                             WHILE @mn <=
                             (
                                 SELECT COUNT(1)
                                 FROM DBO.Split(@QBTimesheetWorkedHoursID, ',')
                             )
                                 BEGIN

                                     DECLARE @Hr NUMERIC(5, 2)= 0.0, @QBTHoursID INT= 0, @RHrs NUMERIC(5, 2)= 0.0, @OTHrs NUMERIC(5, 2)= 0.0, @QBTimeStID int = 0 ;
                                     
							  
							  SELECT @RHrs = QBHR.Data,
                                            @QBTHoursID = QBTimesheetWorkedHoursID.Data,
								    @QBTimeStID = QBTSID.DATA
                                     FROM DBO.Split(@QBTimesheetWorkedHoursID, ',') QBTimesheetWorkedHoursID
                                          INNER JOIN DBO.Split(@QBHr, ',') QBHr ON QBHR.Id = QBTimesheetWorkedHoursID.Id
								    INNER JOIN DBO.Split(@QBTimeSheetID,',') QBTSID ON QBTSID.Id = QBTimesheetWorkedHoursID.Id
                                     WHERE QBHr.ID = @mn;


                                     IF @BlHrs > 0
                                        OR @RHrs < 8
                                         BEGIN
									Declare @CurHR   NUMERIC(5, 2) = 0.0
                                             SELECT @CurHR = CAST(QBHR.Data AS NUMERIC(5, 2)) , @Hr = (CAST(QBHR.Data AS NUMERIC(5, 2)) - 8)
                                             FROM DBO.Split(@QBTimesheetWorkedHoursID, ',') QBTimesheetWorkedHoursID
                                                  INNER JOIN DBO.Split(@QBHr, ',') QBHr ON QBHR.Id = QBTimesheetWorkedHoursID.Id
                                             WHERE QBHr.ID = @mn;

                                             IF @Hr < @BlHrs
                                                AND @BlHrs <> 0
                                                 BEGIN
										  if @CurHR < 8
											 BEGIN
												SET @RHrs = @CurHR;
												SET @OTHrs = 0;
											 END
										  ELSE
											 BEGIN
												SET @BlHrs = @BlHrs - @Hr;
												SET @RHrs = 8;
												SET @OTHrs = @Hr;
											 END
                                                 END;
                                             ELSE
                                             IF @Hr >= @BlHrs
                                                 BEGIN
                                                     SET @RHrs = @RHrs - @BlHrs;
                                                     SET @OTHrs = @BlHrs;
                                                     SET @BlHrs = 0;
                                                 END;
                                         END;

								Declare @CBOT NUMERIC(5, 2) = @OTHrs + @BlHrs
								--SELECT @RunningHr  as RunningHr, @RHrs RHrs, @OTHrs OTHrs, @BlHrs AS BlHrs, @CBOT AS CBOT

								IF EXISTS (Select 1 from #WeekTimeSheet Where QBTimeSheetID = @QBTimeStID and QBTimesheetWorkedHoursID = @QBTHoursID and ID in (6,7))
								    BEGIN
									   IF (@RunningHr + @RHrs) >= 40
										  BEGIN
											 IF @RunningHr <> 40
												BEGIN	 
												  
												    SET @OTHrs = (@RHrs + @OTHrs) - (40 - @RunningHr);
												    SET @RHrs = (40 - @RunningHr);
												END
											 ELSE IF @RunningHr = 40
												BEGIN
												     
												    SET @OTHrs = (@RHrs + @OTHrs); 
												    SET @RHrs = 0;
												END 
												  --IF (@CBOT - @OTHrs) <= 0 
													 --  BEGIN
													 --   SET @BlHrs = 0
													 --  END
												  --  ELSE
													 --  BEGIN
													    SET @BlHrs = @CBOT - @OTHrs
													   --END
										  END

								    END


								 SET @RunningHr = @RunningHr + @RHrs  
                                     IF @OTHrs > 0
                                         BEGIN
								    
                                             UPDATE QBTimesheetWorkedHours
                                               SET
                                                   QBTHoursWorked = @RHrs
                                             WHERE QBTimesheetWorkedHoursID = @QBTHoursID;
                                             INSERT INTO QBTimesheetWorkedHours
                                             (QBTimesheetID,
                                              QBTDated,
                                              QBTHoursWorked,
                                              QBTPayRollTypeID,
                                              QBTNotes,
                                              QBTIsBillable,
                                              IsDeleted
                                             )
                                                    SELECT QBTimesheetID,
                                                           QBTDated,
                                                           @OTHrs,
                                                           10 QBTPayRollTypeID,
                                                           QBTNotes,
                                                           QBTIsBillable,
                                                           IsDeleted
                                                    FROM QBTimesheetWorkedHours
                                                    WHERE QBTimesheetWorkedHoursID = @QBTHoursID
                                                          AND @OTHrs > 0;
                                         END;
                                     --SELECT *,
                                     --       @RHrs RHr,
                                     --       @OTHrs OTHr,
                                     --       @BlHrs BlHrs,
                                     --       @QBTHoursID
                                     --FROM DBO.Split(@QBTimesheetWorkedHoursID, ',') QBTimesheetWorkedHoursID
                                     --     INNER JOIN DBO.Split(@QBHr, ',') QBHr ON QBHR.Id = QBTimesheetWorkedHoursID.Id
                                     --WHERE QBHr.ID = @mn;

                                     SET @mn = @mn + 1;
                                 END;
						   SET @RunningHr = 0.0
                         END;
                     SET @WeekTotalHrs = 0;
                 END;
			  COMMIT TRANSACTION
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
		  IF @@TRANCOUNT > 0  
			BEGIN	
                EXEC uspErrorHandling;
			 ROLLBACK TRANSACTION	 
			END
         END CATCH;
     END;

GO

