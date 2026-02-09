


CREATE VIEW [dbo].[VW_QBTimesheetWorkedHours]
AS
SELECT CAST(A.QBTDated AS DATE) as QBTDated, QBTimesheetID, SUM(QBTHoursWorked )  QBTHoursWorked,FinanceTimeSheetStatusID
FROM QBTimesheetWorkedHours A WITH (NOLOCK) where IsDeleted NOT IN(1)
GROUP BY CAST(A.QBTDated AS DATE), QBTimesheetID ,FinanceTimeSheetStatusID

GO

