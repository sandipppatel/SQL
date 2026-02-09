CREATE PROCEDURE [Usp_IU_Import_QBTimesheet] 
-- =============================================
-- Author		: Sandip Patel
-- Create date	: OCT-26-2017
-- Description	: Insert Imported QBTimesheet & QBTimesheetWorkedHours from given an excel file.
-- Parameters	: Exec [Usp_IU_Import_QBTimesheet] 
-- =============================================
@ClientID              INT                             = 0,
@Year                  INT                             = 0,
@IsApproved            BIT                             = 0,
@UserID                INT                             = 0,
@Import_QBTimeSheetTVP SUBMIT_IMPORTED_QBTIMESHEETTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF OBJECT_ID('tempdb..#Temp_QBTimeSheet') IS NOT NULL
                 BEGIN
                     DROP TABLE #Temp_QBTimeSheet;
                 END;
             IF OBJECT_ID('tempdb..#Temp_QBTimeSheetMaster') IS NOT NULL
                 BEGIN
                     DROP TABLE #Temp_QBTimeSheetMaster;
                 END;
	    
             --SELECT e.EmploymentMasterID,
             --       x.CandidateID,
             --       TVP.[QBHours],
             --       TVP.[QBTPayRollTypeID],
             --       TVP.[QBTNotes],
             --       TVP.[QBTIsBillable],
             --       TVP.QBTWeekNo,
             --       TVP.EmployeeName,
             --       TVP.QBTDate
             --INTO #Temp_QBTimeSheet
             --FROM
             --(
             --    SELECT [QBHours],
             --           [QBTPayRollTypeID],
             --           [QBTNotes],
             --           [QBTIsBillable],
             --           QBTWeekNo,
             --           EmployeeName,
             --           QBTDate,
             --           RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
             --            LTRIM(RIGHT(EmployeeName, LEN(EmployeeName) - CHARINDEX(',', EmployeeName,0)  )) FirstName
             --    FROM @Import_QBTimeSheetTVP
             --) TVP
             --CROSS APPLY
             --(
             --    SELECT Candidateid
             --    FROM CandidateMaster
             --    WHERE UPPER(FirstName) = UPPER(TVP.FirstName)
             --          AND UPPER(LastName) = UPPER(TVP.LastName)
             --) x INNER JOIN EmploymentMaster e ON e.CandidateID = x.CandidateID;
             --SELECT *
             --FROM #Temp_QBTimeSheet;
             BEGIN TRANSACTION;
             IF EXISTS
             (
                 SELECT 1
                 FROM @Import_QBTimeSheetTVP
                 WHERE [Status] = 2
                       AND IsChecked = 1
                       AND (QBTimesheetID IS NOT NULL
                            OR QBTimesheetID > 0)
             )
                 BEGIN


                     --IF @ClientID NOT IN(26,190,191,159,22,39,146,147,148,176,179,181,182,183,217,207,209)
                     --IF @ClientID NOT IN (Select ClientID from ClientMaster WITH(NOLOCK) Where ClientPortalID = 1 and IsActive = 1)
                     IF OBJECT_ID('TEMPDB..#QBTTEMP') IS NOT NULL
                         BEGIN
                             DROP TABLE #QBTTEMP;
                         END;
                     CREATE TABLE #QBTTEMP
                     (QBTimesheetWorkedHoursID INT,
                      RNO                      INT
                     );
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM FinanceClientMaster FCM WITH (NOLOCK)
                         WHERE FCM.FinanceClientID = @ClientID
                               AND FCM.ClientPortalID IN(1, 6, 7)
                         AND FCM.IsActive = 1
                     )
                         BEGIN
                             UPDATE QBTimesheetWorkedHours WITH(UPDLOCK)
                               SET
                                   QBTHoursWorked = 0,
                                   IsDeleted = 1
                             FROM @Import_QBTimeSheetTVP tvp
                             WHERE CAST(QBTimesheetWorkedHours.QBTDated AS DATE) = CAST(tvp.[QBTDate] AS DATE)
                                   AND QBTimesheetWorkedHours.QBTPayRollTypeID <> 9
                                   AND QBTimesheetWorkedHours.QBTimesheetID = tvp.[QBTimesheetID];
                             UPDATE QBTimesheetWorkedHours WITH(UPDLOCK)
                               SET
                                   QBTHoursWorked = tvp.[QBHours],
                                   ApprovedDate = tvp.[ApprovedDate],
								   FinanceTimeSheetStatusID = tvp.FinanceTimeSheetStatusID
                             FROM @Import_QBTimeSheetTVP tvp
                             WHERE QBTimesheetWorkedHours.QBTimesheetID = tvp.[QBTimesheetID]
                                   AND CAST(QBTimesheetWorkedHours.QBTDated AS DATE) = CAST(tvp.[QBTDate] AS DATE)
                                   AND QBTimesheetWorkedHours.QBTPayRollTypeID = tvp.QBTPayRollTypeID
                                   AND tvp.[Status] = 2
                                   AND tvp.IsChecked = 1
                                   AND (TVP.QBTimesheetID IS NOT NULL
                                        OR TVP.QBTimesheetID > 0)
                                   AND QBTimesheetWorkedHours.QBTPayRollTypeID = 9;
                             INSERT INTO #QBTTEMP
                             (QBTimesheetWorkedHoursID,
                              RNO
                             )
                                    SELECT Q.QBTimesheetWorkedHoursID,
                                           ROW_NUMBER() OVER(ORDER BY Q.QBTimesheetWorkedHoursID) RNO
                                    FROM QBTimesheetWorkedHours Q WITH (UPDLOCK)
                                         INNER JOIN @Import_QBTimeSheetTVP tvp ON Q.QBTimesheetID = TVP.[QBTimesheetID]
                                    WHERE CAST(Q.QBTDated AS DATE) = CAST(tvp.[QBTDate] AS DATE)
                                          AND Q.QBTPayRollTypeID = tvp.QBTPayRollTypeID
                                          AND tvp.[Status] = 2
                                          AND tvp.IsChecked = 1
                                          AND (TVP.QBTimesheetID IS NOT NULL
                                               OR TVP.QBTimesheetID > 0)
                                          AND Q.QBTPayRollTypeID = 9;
                         END;
                     ELSE
                         BEGIN
                             UPDATE QBTimesheetWorkedHours WITH(UPDLOCK)
                               SET
                                   QBTHoursWorked = tvp.[QBHours],
                                   ApprovedDate = tvp.[ApprovedDate],
								   FinanceTimeSheetStatusID = tvp.FinanceTimeSheetStatusID
                             FROM @Import_QBTimeSheetTVP tvp
                             WHERE QBTimesheetWorkedHours.QBTimesheetID = tvp.[QBTimesheetID]
                                   AND CAST(QBTimesheetWorkedHours.QBTDated AS DATE) = CAST(tvp.[QBTDate] AS DATE)
                                   AND QBTimesheetWorkedHours.QBTPayRollTypeID = tvp.QBTPayRollTypeID
                                   AND tvp.[Status] = 2
                                   AND tvp.IsChecked = 1
                                   AND (TVP.QBTimesheetID IS NOT NULL
                                        OR TVP.QBTimesheetID > 0);
                             INSERT INTO #QBTTEMP
                             (QBTimesheetWorkedHoursID,
                              RNO
                             )
                                    SELECT Q.QBTimesheetWorkedHoursID,
                                           ROW_NUMBER() OVER(ORDER BY Q.QBTimesheetWorkedHoursID) RNO
                                    FROM QBTimesheetWorkedHours Q WITH (UPDLOCK)
                                         INNER JOIN @Import_QBTimeSheetTVP tvp ON Q.QBTimesheetID = TVP.[QBTimesheetID]
                                    WHERE CAST(Q.QBTDated AS DATE) = CAST(tvp.[QBTDate] AS DATE)
                                          AND Q.QBTPayRollTypeID = tvp.QBTPayRollTypeID
                                          AND tvp.[Status] = 2
                                          AND tvp.IsChecked = 1
                                          AND (TVP.QBTimesheetID IS NOT NULL
                                               OR TVP.QBTimesheetID > 0);
                         END;
                     IF EXISTS
                     (
                         SELECT 1
                         FROM FinanceClientMaster FCM WITH (NOLOCK)
                         WHERE FCM.FinanceClientID = @ClientID
                               AND FCM.InvoiceTypeID NOT IN(2)
                         AND FCM.IsActive = 1
                     )
                         BEGIN
                             DECLARE @MIN1 INT= 1;
                             WHILE @MIN1 <=
                             (
                                 SELECT COUNT(1)
                                 FROM #QBTTEMP
                             )
                                 BEGIN
                                     DECLARE @btID INT= 0;
                                     SELECT @btID = QBTimesheetWorkedHoursID
                                     FROM #QBTTEMP
                                     WHERE RNO = @MIN1;
                                     EXEC [dbo].[Usp_U_InvoiceDetail]
                                          @btID,
                                          @ClientID;
                                     SET @MIN1 = @MIN1 + 1;
                                 END;
                         END;
                     IF OBJECT_ID('TEMPDB..#QBTTEMP') IS NOT NULL
                         BEGIN
                             DROP TABLE #QBTTEMP;
                         END;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM @Import_QBTimeSheetTVP
                 WHERE [Status] = 1
                       AND (QBTimesheetID IS NULL
                            OR QBTimesheetID = 0)
             )
                 BEGIN
                     SELECT [QBHours],
                            [QBTPayRollTypeID],
                            [QBTNotes],
                            [QBTIsBillable],
                            [QBTWeekNo],
                            [EmployeeName],
                            [QBTDate],
                            [IsChecked],
                            [Status],
                            [QBTimesheetID],
                            [DBHours],
                            [EmploymentMasterID],
                            [CandidateID],
                            [ApprovedDate],
							[FinanceTimeSheetStatusID] INTO #Temp_QBTimeSheet
                     FROM @Import_QBTimeSheetTVP
                     WHERE [Status] = 1
                           AND (QBTimesheetID IS NULL
                                OR QBTimesheetID = 0);
                     SELECT ROW_NUMBER() OVER(ORDER BY EmploymentMasterID,
                                                       QBTYear) RN,
                            EmploymentMasterID,
                            CandidateID,
                            QBTWeekNo,
                            QBTYear INTO #Temp_QBTimeSheetMaster
                     FROM
                     (
                         SELECT DISTINCT
                                EmploymentMasterID,
                                CandidateID,
                                QBTWeekNo,
                                --YEAR([QBTDate]) as QBTYear
                         (
                             SELECT [dbo].[UDF_GetYearByClientDate](@ClientID, QBTDate)
                         ) AS QBTYear
                         FROM #Temp_QBTimeSheet
                     ) V;

                     --Select * from #Temp_QBTimeSheetMaster

                     DECLARE @min INT= 1;
                     WHILE @min <=
                     (
                         SELECT COUNT(1)
                         FROM #Temp_QBTimeSheetMaster
                     )
                         BEGIN
                             DECLARE @ID INT= 0, @QBTWeekNo INT, @EmploymentMasterID INT= 0;
                             SELECT @QBTWeekNo = QBTWeekNo,
                                    @EmploymentMasterID = EmploymentMasterID,
                                    @Year = QBTYear
                             FROM #Temp_QBTimeSheetMaster
                             WHERE RN = @min;
                             IF(NOT EXISTS
                               (
                                   SELECT 1
                                   FROM QBTimesheet WITH (NOLOCK)
                                   WHERE QBTWeekNo = @QBTWeekNo
                                         AND QBTYear = @Year
                                         AND [EmploymentMasterID] = @EmploymentMasterID
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[QBTimesheet]
                                     ([EmploymentMasterID],
                                      [ClientID],
                                      [QBTWeekNo],
                                      [QBTYear],
                                      [CreatedBy],
                                      [CreatedDate]
                                     )
                                     VALUES
                                     (@EmploymentMasterID,
                                      @ClientID,
                                      @QBTWeekNo,
                                      @Year,
                                      @Userid,
                                      GETDATE()
                                     );
                                     SET @ID = IDENT_CURRENT('QBTimesheet');
                                 END;
                             ELSE
                                 BEGIN
                                     SELECT @ID = QBTimesheetID
                                     FROM QBTimesheet WITH (NOLOCK)
                                     WHERE QBTWeekNo = @QBTWeekNo
                                           AND QBTYear = @Year
                                           AND [EmploymentMasterID] = @EmploymentMasterID;
                                 END;
                             INSERT INTO [dbo].[QBTimesheetApprovedTxn]
                             ([QBTimesheetID],
                              [IsApproved],
                              [ApprovedBy],
                              [ApprovedDate]
                             )
                             VALUES
                             (@ID,
                              1,
                              @UserID,
                              GETDATE()
                             );
                             IF @ID <> 0
                                AND @ID IS NOT NULL
                                 BEGIN
                                     DECLARE @StartDate DATETIME= NULL, @EndDate DATETIME= NULL;
                                     SELECT @StartDate = MIN(QBTDate),
                                            @EndDate = DATEADD(day,
                                                              (
                                                                  SELECT 7 - ID
                                                                  FROM DBO.UDF_GetClientStartWeekDays(@ClientID)
                                                                  WHERE DayName = DATENAME(WEEKDAY, MIN(QBTDate))
                                                              ), MIN(QBTDate))
                                     FROM #Temp_QBTimeSheet TQBT
                                          INNER JOIN #Temp_QBTimeSheetMaster TQBTM ON TQBTM.CandidateID = TQBT.CandidateID
                                                                                      AND TQBTM.EmploymentMasterID = TQBT.EmploymentMasterID
                                                                                      AND TQBTM.QBTWeekNo = TQBT.QBTWeekNo
                                     WHERE RN = @min;
                                     WITH SS
                                          AS(SELECT @StartDate + x.number DT
                                             FROM MASTER.dbo.spt_values x
                                             WHERE X.TYPE = 'P'
                                                   AND x.number <= DATEDIFF(DAY, @StartDate, @EndDate))
                                          INSERT INTO [dbo].[QBTimesheetWorkedHours]
                                          ([QBTimesheetID],
                                           [QBTDated],
                                           [QBTHoursWorked],
                                           [QBTPayRollTypeID],
                                           [QBTNotes],
                                           [QBTIsBillable],
                                           [IsDeleted],
                                           [ApprovedDate],
										   [FinanceTimeSheetStatusID]
                                          )
                                                 SELECT @ID AS ID,
                                                        SS.DT AS QBTDate,
                                                        ISNULL(QBHours, 0.00) AS QBHours,
                                                        ISNULL(QBTPayRollTypeID, 9) AS QBTPayRollTypeID,
                                                        ISNULL(QBTNotes, 'Import TimeSheet From '+
                                                              (
                                                                  SELECT ClientPortalName
                                                                  FROM ClientPortalMaster CPM
                                                                       INNER JOIN FinanceClientMaster CM ON CPM.ClientPortalID = CM.ClientPortalID
                                                                  WHERE CM.FinanceClientID = @ClientID
                                                              )) AS QBTNotes,
                                                        ISNULL(QBTIsBillable, 1) AS QBTIsBillable,
                                                        0 AS IsDeleted,
                                                        ApprovedDate,
														FinanceTimeSheetStatusID
                                                 FROM SS
                                                      LEFT JOIN
                                                 (
                                                     SELECT @ID AS ID,
                                                            QBTDate,
                                                            QBHours,
                                                            QBTPayRollTypeID,
                                                            QBTNotes,
                                                            QBTIsBillable,
                                                            0 AS IsDeleted,
                                                            ApprovedDate,
															FinanceTimeSheetStatusID
                                                     FROM #Temp_QBTimeSheet TQBT
                                                          INNER JOIN #Temp_QBTimeSheetMaster TQBTM ON TQBTM.CandidateID = TQBT.CandidateID
                                                                                                      AND TQBTM.EmploymentMasterID = TQBT.EmploymentMasterID
                                                                                                      AND TQBTM.QBTWeekNo = TQBT.QBTWeekNo
                                                     WHERE RN = @min
                                                 ) X ON CAST(SS.DT AS DATE) = CAST(X.QBTDate AS DATE)
                                                 ORDER BY ss.dt;


                                     -- SELECT @ID,
                                     --QBTDate,
                                     --QBHours,
                                     --QBTPayRollTypeID,
                                     --QBTNotes,
                                     --QBTIsBillable,
                                     --0
                                     -- FROM #Temp_QBTimeSheet TQBT
                                     --  INNER JOIN #Temp_QBTimeSheetMaster TQBTM ON TQBTM.CandidateID = TQBT.CandidateID
                                     --							   AND TQBTM.EmploymentMasterID = TQBT.EmploymentMasterID
                                     --							   AND TQBTM.QBTWeekNo = TQBT.QBTWeekNo
                                     --							   AND CAST(TQBT.QBHours as numeric(5,2)) > CAST(0.0 as numeric(5,2))
                                     -- WHERE RN = @min
                                     -- ORDER BY QBTDate
                                     -- ;
                                     --IF @IsApproved = 1
                                     --BEGIN
                                     --EXEC Usp_IU_QBTimesheetApproved
                                     --	0,
                                     --	@ID,
                                     --	@IsApproved,
                                     --	@Userid;
                                     --END;
                                 END;
                             SET @min = @min + 1;
                         END;
                 END;
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0 
                --AND @ClientID NOT IN (Select ClientID from ClientMaster WITH(NOLOCK) Where ClientPortalID = 1 and IsActive = 1)
                AND NOT EXISTS
             (
                 SELECT 1
                 FROM FinanceClientMaster FCM WITH (NOLOCK)
                 WHERE FCM.FinanceClientID = @ClientID
                       AND FCM.ClientPortalID IN(1, 6, 7)
                 AND FCM.IsActive = 1
             )
                 BEGIN
                     EXEC Usp_QBTTimeHrsCalculation
                          @ClientID;
                 END; 
		
             ----- Commented due to Job is executed daily for auto generating Invoice - Sandip Patel. 24 - Jul - 2019 ---- Start
             --------IF @@TRANCOUNT = 0 and EXISTS(Select 1 FROM FinanceClientMaster WHERE FinanceClientID = @ClientID AND InvoiceTypeID = 1)
             --------	BEGIN
             --------		EXEC usp_IU_AutoGenerateInvoice @ClientID,@UserID
             --------	END
             ----- Commented By - Sandip Patel. 24 - Jul - 2019 ---- End

             SELECT 1;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC dbo.Usperrorhandling;
             SELECT 0;
         END CATCH;
     END;

GO

