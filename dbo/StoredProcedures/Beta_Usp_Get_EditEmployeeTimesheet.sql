
CREATE PROCEDURE [Beta_Usp_Get_EditEmployeeTimesheet] 
-- --=============================================
--	--Author		: Shailesh Desai
--	--Create date	: 21-Aug-2020
--	--Description	: Get Edit Employee Timesheet Information timesheet wise...
--	--Parameters	: Exec Beta_Usp_Get_EditEmployeeTimesheet 2
-- --=============================================
--DECLARE

@QBTimesheetID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             --IF @Year = 0 
             --BEGIN
             --	SET @Year = Year(GETDATE()) 
             --END 

             SELECT QBTimesheetID,
                    TS.EmploymentMasterID					,
                    --,QBTNotes
                    --,QBTIsBillable
                    TS.ClientID,
                    QBTWeekNo,
                    QBTYear AS [Year],
					CM.ClientName,
					EM.EmployeeName,
                    TimesheetStatus = CASE
                                          WHEN EXISTS
									    (
										   SELECT 1
										   FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
										   WHERE QBTWH.QBTimesheetID = @QBTimesheetID
											    AND EXISTS
										   (
											  SELECT 1
											  FROM InvoiceDetail I WITH (NOLOCK)
											  WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
										   )
									    )
                                          THEN 'Invoice'
                                          WHEN
									    (
										   SELECT 1
										   FROM QBTimesheetApprovedTxn  WITH (NOLOCK)
										   WHERE QBTimesheetID = @QBTimesheetID
									    ) > 0
                                          THEN 'Approved'
										  WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetRejectTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = @QBTimesheetID
											  AND IsReject = 1
										   )
                                          THEN 'Decline'
                                          ELSE 'Pending'
                                      END
             FROM [dbo].[QBTimesheet] TS WITH (NOLOCK)
			 inner join FinanceClientMaster CM WITH (NOLOCK) ON CM.FinanceClientID = TS.ClientID
			 inner join EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = TS.EmploymentMasterID
             WHERE QBTimesheetID = @QBTimesheetID;
             DECLARE @QBTDated AS VARCHAR(MAX);
             SELECT @QBTDated = COALESCE(@QBTDated+', ', '')+QUOTENAME(CAST(DateNM AS VARCHAR(20)))
             FROM
             (
                 SELECT DISTINCT
                        QBTDated,
                        CONVERT( VARCHAR(3), DATENAME(dw, CAST(QBTDated AS DATE)))+'Hours' DateNM,
                        TS.QBTimesheetID
                 FROM dbo.QBTimesheetWorkedHours TSWH WITH (NOLOCK)
                      INNER JOIN [dbo].[QBTimesheet] TS ON TS.QBTimesheetID = TSWH.QBTimesheetID
                 WHERE TS.QBTimesheetID = @QBTimesheetID
             ) QBTimesheetWorkedHours
             ORDER BY QBTimesheetID,
                      CAST(QBTDated AS DATE);
             DECLARE @DynamicPIVOT AS VARCHAR(MAX)= '';

             ----SELECT @DynamicPIVOT = 'SELECT QBTimesheetID,EmploymentMasterID,QBTPayRollTypeID,QBTNotes,QBTIsBillable, ClientID,  ' + @QBTDated + 
             SELECT @DynamicPIVOT = 'SELECT QBTimesheetID,ClientID,QBTPayRollTypeID,QBTNotes,QBTIsBillable,'+@QBTDated+', (TotalHrs) TotalHrs FROM (
				SELECT TOP 1000000  TS.QBTimesheetID,EmploymentMasterID,QBTPayRollTypeID, TSWH.QBTNotes, TSWH.QBTIsBillable,TSWH.IsDeleted,TS.ClientID, Convert(Varchar(3), Datename(dw,CAST(QBTDated as DAte))) + ''Hours'' QBTDated, TSWH.QBTHoursWorked, TS.QBTWeekNo,
				 TotalHrs =   (Select sum((TSWH1.QBTHoursWorked))
							 FROM dbo.QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK) 
							 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
							 AND TS.QBTimesheetID =  '+RTRIM(LTRIM(STR(@QBTimesheetID)))+' and IsDeleted = '+'0'+'
							 Group by TSWH1.QBTimesheetID,TSWH1.QBTPayRollTypeID) , 
				QBTimesheetWorkedHoursID = (Select Max(TSWH1.QBTimesheetWorkedHoursID)
							 FROM dbo.QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK) 
							 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
							 Group by TSWH1.QBTimesheetID,TSWH1.QBTPayRollTypeID)  
					FROM dbo.QBTimesheetWorkedHours  TSWH WITH(NOLOCK)
					INNER JOIN [dbo].[QBTimesheet] TS  ON  TS.QBTimesheetID  = TSWH.QBTimesheetID
					where TS.QBTimesheetID =  '+RTRIM(LTRIM(STR(@QBTimesheetID)))+'and IsDeleted = '+'0'+'
					ORDER BY  QBTimesheetID, QBTPayRollTypeID, CAST(QBTDated as DATE)
			) Books
			PIVOT (
				MAX(QBTHoursWorked) FOR QBTDated IN ('+@QBTDated+')
			) Result  ORDER BY QBTimesheetWorkedHoursID;';
             PRINT @DynamicPIVOT;
             EXEC (@DynamicPIVOT);
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

