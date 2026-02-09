
CREATE PROCEDURE [Usp_Import_Compare_FieldGlassQBTimesheet] 
-- =============================================
-- Author		: Sandip Patel
-- Create date	: FEB-22-2018
-- Description	: Compare Imported QBTimesheet & QBTimesheetWorkedHours from given an excel file.  It is used for Field Glass 
--				  Add ApprovedDate Field When Import Timesheet ON 05-March-2019
-- Parameters	: Exec  [Usp_Import_Compare_FieldGlassQBTimesheet]
-- =============================================
-- Declare 
@ClientID              INT                    = 0,
@Year                  INT                    = 0,
@IsApproved            BIT                    = 0,
@UserID                INT                    = 0,
@Import_QBTimeSheetTVP Import_FieldGlass_QBTimesheetType READONLY
 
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

      SELECT e.EmploymentMasterID,
                    --x.CandidateID,
                    e.CandidateID,
                    TVP.[QBHours],  ---- It is an excel sheet recorded hours.
				TVP.[QBTPayRollTypeID],
                    TVP.[QBTNotes],
                    TVP.[QBTIsBillable],
                    --TVP.QBTWeekNo,
				(Select [dbo].[UDF_GetWeeknoByClientDate](@ClientID, TVP.QBTDate)) AS QBTWeekNo,
                    TVP.EmployeeName,
                    TVP.QBTDate,
                    1 AS [Status], ----1 =  'NotExists Insert', 2 = 'NotMatch Update', 3 ='Match NoAction'
                    0 AS QBTimesheetID,
                    0 AS IsChecked,
					TVP.ApprovedDate,					
				Convert(numeric(8,2),0.00) AS [DBHours],  ---- It is database recorded hours.
				(Select [dbo].[UDF_GetYearByClientDate](@ClientID, TVP.QBTDate)) AS QBTYear,
				tvp.FinanceTimeSheetStatusID,
				tvp.FinanceTimeSheetStatusID as DBFinanceTimeSheetStatusID
             INTO #Temp_QBTimeSheet
             FROM
             (
                 
					SELECT SUM(CAST([QBRegularHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   9 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBRegularHours] as decimal(5,2)) <> 0
								  GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus
										   

				    UNION ALL

					SELECT SUM(CAST([QBOTHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   10 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBOTHours] as decimal(5,2)) <> 0
								 GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus


				    UNION ALL

					SELECT SUM(CAST([QBDTHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   8 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBDTHours] as decimal(5,2)) <> 0
    								  GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus

					--Added By Shailesh For New Payroll Type Added ON 25 JUNE 2020

					UNION ALL

					SELECT SUM(CAST([QBSRHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   18 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBDTHours] as decimal(5,2)) <> 0
    								  GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus

						UNION ALL

					SELECT SUM(CAST([QBSOTHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   19 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBDTHours] as decimal(5,2)) <> 0
    								  GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus

					UNION ALL

					SELECT SUM(CAST([QBSDTHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   20 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBDTHours] as decimal(5,2)) <> 0
    								  GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus

					UNION ALL

					SELECT SUM(CAST([QBMPHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   21 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBDTHours] as decimal(5,2)) <> 0
    								  GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus

						UNION ALL

					SELECT SUM(CAST([QBRPHours] as decimal(5,2))) AS [QBHours],
									   [QBTNotes],
									   [QBTIsBillable],
									   QBTWeekNo,
									   EmployeeName,
									   QBTDate,
									   MAX(ApprovedDate) as ApprovedDate,
									   --RTRIM(LEFT(EmployeeName, CHARINDEX(',', EmployeeName, 0)-1)) LastName,
									   --LTRIM(RIGHT(EmployeeName, LEN(EmployeeName)-CHARINDEX(',', EmployeeName, 0))) FirstName,
									   22 as [QBTPayRollTypeID],
									   FinanceTimeSheetStatusID = (CASE
												   WHEN EXISTS
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   THEN
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(LOWER(LTRIM(RTRIM(FTS.StatusText))), LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
												   ELSE
											   (
												  SELECT TOP 1 FinanceTimeSheetStatusID
												  FROM FinanceTimeSheetStatus FTS WITH (NOLOCK)
												  WHERE PATINDEX(''+LOWER(LTRIM(RTRIM(FTS.StatusText)))+'%', LOWER(LTRIM(RTRIM(tv.TimesheetStatus)))) >= 1
											   )
											    END)
								 FROM @Import_QBTimeSheetTVP tv
								 --Where CAST([QBDTHours] as decimal(5,2)) <> 0
    								  GROUP BY  [QBTNotes],
										  [QBTIsBillable],
										  QBTWeekNo,
										  EmployeeName,
										  QBTDate,
										  tv.TimesheetStatus

             ) TVP
             --CROSS APPLY
             --(
             --    SELECT Candidateid
             --    FROM CandidateMaster WITH(NOLOCK)
             --    WHERE REPLACE(LTRIM(RTRIM(UPPER(FirstName))),CHAR(160),'') = LTRIM(RTRIM(UPPER(TVP.FirstName)))
             --          AND REPLACE(LTRIM(RTRIM(UPPER(LastName))),CHAR(160),'') = LTRIM(RTRIM(UPPER(TVP.LastName)))
             --) x 
		   INNER JOIN EmploymentMaster e WITH(NOLOCK) ON LTRIM(RTRIM(UPPER(TVP.EmployeeName))) = LTRIM(RTRIM(UPPER(e.EmployeeName))) --e.CandidateID = x.CandidateID
		   INNER JOIN EmploymentOfferAcceptedTXN EOTX WITH(NOLOCK) ON EOTX.EmploymentMasterID = e.EmploymentMasterID
		   INNER JOIN Employment EM WITH(NOLOCK) ON EM.EmploymentOATXNID = EOTX.EmploymentOATXNID 
		   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTX.OfferAcceptedTXNID
		   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
		   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
		   INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
		   INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
		   LEFT OUTER JOIN (			
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd  WITH(NOLOCK)
							) enddate ON enddate.EmploymentOATXNID = EOTX.EmploymentOATXNID and enddate.destrank = 1
		   WHERE EXISTS (Select 1 from FinanceSourceProsClientMapping MAP WITH(NOLOCK) 
					INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = MAP.FinanceClientID 
					   WHERE  MAP.ClientID = RM.ClientID and MAP.FinanceClientID = @ClientID)
		   and CAST(QBTDate AS DATE) BETWEEN CAST(EM.EmploymentStartDate AS DATE) and ISNULL(CAST(enddate.EEDate AS DATE), CAST(OAM.OfferAcceptedEndDate AS DATE));


             --SELECT *
             --FROM #Temp_QBTimeSheet;



            SELECT ROW_NUMBER() OVER(ORDER BY EmploymentMasterID) RN,
                    EmploymentMasterID,
                    CandidateID,
                    QBTWeekNo,
				QBTYEAR,
				[QBTPayRollTypeID]
		  INTO #Temp_QBTimeSheetMaster
             FROM
             (
                 SELECT DISTINCT
                        EmploymentMasterID,
                        CandidateID,
                        QBTWeekNo,
				    QBTYear,
				    [QBTPayRollTypeID]
                 FROM #Temp_QBTimeSheet
             ) V;

             --Select * from #Temp_QBTimeSheetMaster
		  -- Declare 
		  --@ClientID              INT                    = 0,
		  --@Year                  INT                    = 2017,
		  --@IsApproved            BIT                    = 1,
		  --@UserID                INT                    = 101


DECLARE @min INT= 1;
             WHILE @min <=
             (
                 SELECT COUNT(1)
                 FROM #Temp_QBTimeSheetMaster
             )
                 BEGIN
                     DECLARE @ID INT= 0, @QBTWeekNo INT, @EmploymentMasterID INT= 0, @QBTimesheetID INT= 0, @QBTPayRollTypeID int = 0;
                     
				 SELECT @QBTWeekNo = QBTWeekNo,
                            @EmploymentMasterID = EmploymentMasterID,
					   @Year = QBTYEAR,
					   @QBTPayRollTypeID = [QBTPayRollTypeID]
                     FROM #Temp_QBTimeSheetMaster
                     WHERE RN = @min;

                     IF(EXISTS
                       (
                           SELECT 1
                           FROM QBTimesheet WITH (NOLOCK)
                           WHERE QBTWeekNo = @QBTWeekNo
                                 AND QBTYear = @Year
                                 AND [EmploymentMasterID] = @EmploymentMasterID
						   
                       ))
                         BEGIN
                             SELECT @QBTimesheetID = QBTimesheetID
                             FROM QBTimesheet WITH (NOLOCK)
                             WHERE QBTWeekNo = @QBTWeekNo
                                   AND QBTYear = @Year
                                   AND [EmploymentMasterID] = @EmploymentMasterID;

					    --print str(@QBTimesheetID)  + ' -->  QBTimesheetID'
							 
                             IF(EXISTS
                               (
                                   SELECT 1
                                   FROM QBTimesheetWorkedHours A WITH (NOLOCK)
                                        CROSS APPLY
                                   (
                                       SELECT B.QBTDate,
                                              B.QBHours,
									 B.QBTPayRollTypeID,
									 B.FinanceTimeSheetStatusID
                                       FROM #Temp_QBTimeSheet B
                                       WHERE B.QBTWeekNo = @QBTWeekNo
								    AND B.EmploymentMasterID = @EmploymentMasterID
                                             AND CAST(A.QBTDated AS DATE) = CAST(B.QBTDate AS DATE)
									AND B.QBTPayRollTypeID = @QBTPayRollTypeID
                                   ) AA
                                   WHERE A.QBTimesheetID = @QBTimesheetID
                                         AND (AA.QBHours <> A.QBTHoursWorked OR AA.FinanceTimeSheetStatusID <> A.FinanceTimeSheetStatusID)
                                         AND A.QBTPayRollTypeID = @QBTPayRollTypeID
								 AND AA.QBTPayRollTypeID = A.QBTPayRollTypeID
								 AND A.IsDeleted NOT IN(1)
                               ))
                                 BEGIN
                                     UPDATE #Temp_QBTimeSheet
                                       SET
                                           DBHours = Convert(numeric(8,2),X.QBTHoursWorked) ,
                                           QBTimesheetID = X.QBTimesheetID,
                                           [Status] = 2,
								   DBFinanceTimeSheetStatusID = x.FinanceTimeSheetStatusID
                                     FROM
                                     (
                                         SELECT A.QBTimesheetID,
                                                A.QBTHoursWorked,
                                                A.QBTDated,
                                                AA.EmploymentMasterID,
									   A.QBTPayRollTypeID,
									   A.FinanceTimeSheetStatusID
                                         FROM QBTimesheetWorkedHours A WITH (NOLOCK)
                                              CROSS APPLY
                                         (
                                             SELECT B.QBTDate,
                                                    B.QBHours,
                                                    B.EmploymentMasterID,
										  B.QBTPayRollTypeID,
										  B.FinanceTimeSheetStatusID
                                             FROM #Temp_QBTimeSheet B
                                             WHERE B.QBTWeekNo = @QBTWeekNo
									 AND B.EmploymentMasterID = @EmploymentMasterID
                                                   AND CAST(A.QBTDated AS DATE) = CAST(B.QBTDate AS DATE)
										 AND B.QBTPayRollTypeID = @QBTPayRollTypeID
                                         ) AA
                                         WHERE A.QBTimesheetID = @QBTimesheetID
                                               AND (AA.QBHours <> A.QBTHoursWorked OR AA.FinanceTimeSheetStatusID <> A.FinanceTimeSheetStatusID)
											   AND A.QBTPayRollTypeID = @QBTPayRollTypeID
											   AND A.QBTPayRollTypeID = AA.QBTPayRollTypeID
                                               AND IsDeleted NOT IN(1)
                                     ) X
                                     WHERE #Temp_QBTimeSheet.QBTDate = X.QBTDated
                                           AND #Temp_QBTimeSheet.QBTWeekNo = @QBTWeekNo
                                           AND #Temp_QBTimeSheet.EmploymentMasterID = X.EmploymentMasterID
										   AND #Temp_QBTimeSheet.EmploymentMasterID = @EmploymentMasterID
										   AND #Temp_QBTimeSheet.QBTPayRollTypeID = x.QBTPayRollTypeID
										   AND #Temp_QBTimeSheet.QBTPayRollTypeID = @QBTPayRollTypeID

                                 END;

                             IF(EXISTS
                               (
                                   SELECT 1
                                   FROM QBTimesheetWorkedHours A WITH (NOLOCK)
                                        CROSS APPLY
                                   (
                                       SELECT B.QBTDate,
                                              B.QBHours,
											  B.QBTPayRollTypeID,
											  B.FinanceTimeSheetStatusID
                                       FROM #Temp_QBTimeSheet B
                                       WHERE B.QBTWeekNo = @QBTWeekNo
								 AND B.EmploymentMasterID = @EmploymentMasterID
                                             AND CAST(A.QBTDated AS DATE) = CAST(B.QBTDate AS DATE)
									AND B.QBTPayRollTypeID = @QBTPayRollTypeID
                                   ) AA
                                   WHERE A.QBTimesheetID = @QBTimesheetID
                                         AND AA.QBHours = A.QBTHoursWorked
										 AND AA.FinanceTimeSheetStatusID = A.FinanceTimeSheetStatusID
										 AND AA.QBTPayRollTypeID = A.QBTPayRollTypeID
										 AND A.QBTPayRollTypeID = @QBTPayRollTypeID
                                         AND IsDeleted NOT IN(1)
                               ))
                                 BEGIN
                                     UPDATE #Temp_QBTimeSheet
                                       SET
                                           QBTimesheetID = X.QBTimesheetID,
                                           [Status] = 3
                                     FROM
                                     (
                                         SELECT A.QBTimesheetID,
                                                AA.QBHours,
                                                A.QBTDated,
                                                AA.EmploymentMasterID,
												A.QBTPayRollTypeID,
												A.FinanceTimeSheetStatusID
                                         FROM QBTimesheetWorkedHours A WITH (NOLOCK)
                                              CROSS APPLY
                                         (
                                             SELECT B.QBTDate,
                                                    B.QBHours,
                                                    B.EmploymentMasterID,
													B.QBTPayRollTypeID,
													B.FinanceTimeSheetStatusID
                                             FROM #Temp_QBTimeSheet B
                                             WHERE B.QBTWeekNo = @QBTWeekNo
									 AND B.EmploymentMasterID = @EmploymentMasterID
                                                   AND CAST(A.QBTDated AS DATE) = CAST(B.QBTDate AS DATE)
										 AND B.QBTPayRollTypeID = @QBTPayRollTypeID
                                         ) AA
                                         WHERE A.QBTimesheetID = @QBTimesheetID
                                               AND AA.QBHours = A.QBTHoursWorked
											   AND AA.FinanceTimeSheetStatusID = A.FinanceTimeSheetStatusID
												AND AA.QBTPayRollTypeID = A.QBTPayRollTypeID
												AND AA.QBTPayRollTypeID = @QBTPayRollTypeID
                                               AND IsDeleted NOT IN(1)
                                     ) X
                                     WHERE #Temp_QBTimeSheet.QBTDate = X.QBTDated
                                           AND #Temp_QBTimeSheet.QBTWeekNo = @QBTWeekNo
                                           AND #Temp_QBTimeSheet.EmploymentMasterID = X.EmploymentMasterID
                                           AND #Temp_QBTimeSheet.EmploymentMasterID = @EmploymentMasterID
								   AND #Temp_QBTimeSheet.QBTPayRollTypeID = X.QBTPayRollTypeID
								   AND #Temp_QBTimeSheet.QBTPayRollTypeID = @QBTPayRollTypeID
                                 END;
                         END;
                     SET @min = @min + 1;
                 END;
             
		   SELECT @ClientID AS ClientID;
             SELECT * FROM #Temp_QBTimeSheet WHERE [Status] IN(1, 2);

		   SELECT  
                   DISTINCT TVP.EmployeeName as CandidateName
             FROM
             (
                 SELECT  
                        EmployeeName
                 FROM @Import_QBTimeSheetTVP
             ) TVP
             LEFT JOIN
             (
                 SELECT  
                         EM.CandidateID , EmployeeName
                 FROM EmploymentMaster EM WITH(NOLOCK)
             ) x  on 
			 LTRIM(RTRIM(UPPER(TVP.EmployeeName))) = LTRIM(RTRIM(UPPER(x.EmployeeName))) 
		   where x.CandidateID IS NULL


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

