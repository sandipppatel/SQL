
CREATE PROCEDURE [dbo].[USP_EmployeeAttendanceMonthlySummary] 
-- =============================================
--	Author		: SANDIP PATEL 
--	Create date	: 29-08-2016
--	Description	: Get Summary of Employee Attendance monthly Report
--	Parameters	: Exec USP_EmployeeAttendanceMonthlySummary '2016-08-01', '2016-08-31'
--
-- =============================================
 --DECLARE
		@StartDate Datetime = '2017-02-01' ,
        @EndDate Datetime = '2017-03-10'
	
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;


		
			IF OBJECT_ID('tempdb..#tempAttend')IS NOT NULL 
				BEGIN
					DROP TABLE #tempAttend 
				END ;

			 
			  SELECT ROW_NUMBER() OVER(
										ORDER BY LM.LocationName  , ut.UserID, ut.InTime ASC) AS RecordNo,
					  ut.userID,
					  CONVERT(VARCHAR(10), ut.InTime, 101) AS DateOnly,
					  CONVERT(VARCHAR(5), ut.InTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.InTime, 100), 18, 2) AS InTimeOnly,
					  CONVERT(VARCHAR(5), ut.OutTime, 108)+' '+SUBSTRING(CONVERT(VARCHAR(19), ut.OutTime, 100), 18, 2) AS OutTimeOnly,
					  RIGHT('0'+CAST( DATEDIFF(MINUTE, ut.InTime, ut.OutTime) / 60 AS VARCHAR(10)), 2)+':'+RIGHT('0'+CAST( DATEDIFF(MINUTE, ut.InTime, ut.OutTime) % 60 AS VARCHAR(2)), 2) AS TotalHours,
					  UM.DisplayUserName,
					  LM.LocationName AS OfficeLocation
				INTO #tempAttend
			   FROM UserAttendance ut WITH (NOLOCK)
			   LEFT JOIN UserMaster UM WITH (NOLOCK) ON ut.UserID = UM.UserID
			   LEFT JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationId = UM.LocationID
			   WHERE CONVERT(VARCHAR, ut.InTime, 12) >= ISNULL(CONVERT(VARCHAR(6), CONVERT(DATE, @StartDate), 12), CONVERT(VARCHAR, UT.InTime, 12))
				 AND CONVERT(VARCHAR, ut.InTime, 12) <= ISNULL(CONVERT(VARCHAR(6), CONVERT(DATE,@EndDate), 12), CONVERT(VARCHAR, UT.InTime, 12)) 
				AND Um.IsActive =1


			 DECLARE @SQLEXEC VARCHAR(MAX) = NULL,
							  @Cols VARCHAR(MAX) = NULL
			SELECT @Cols = COALESCE(@COLS + ', ','') + QUOTENAME(DateOnly)
			FROM
			  (SELECT DISTINCT DateOnly
			   FROM #tempAttend )AS B
			ORDER BY DateOnly 

			--SELECT @Cols

			SET @SQLEXEC = '
							Select OfficeLocation, DisplayUserName,'+ @Cols +' From (
								Select  OfficeLocation,DisplayUserName, DateOnly, InTimeOnly
								FROM #tempAttend
							)src 
							PIVOT
							(
								  MIN(InTimeOnly) For DateOnly IN ('+ @Cols +')
							) as xx
							Group by OfficeLocation,
									DisplayUserName, '+ @Cols +''
			 --Print @SQLEXEC
			 EXEC (@SQLEXEC)

 
             SET NOCOUNT OFF;
 
		 END TRY
         BEGIN CATCH
			
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

