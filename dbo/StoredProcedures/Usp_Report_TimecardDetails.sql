


CREATE PROCEDURE [Usp_Report_TimecardDetails]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 07-02-2017
	-- Description	: get specified Timecard report summary.....
	--Parameters	: Exec [Usp_Report_TimecardDetails] 2017,8  
	-- =============================================
	
	@Year int = 0
	,@WeekNo int  = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;



		SELECT  ClientName,
						EmployeeName,
						EmployeeId,
						ISNULL([Hourly Rate],0) AS HourlyRate,
						ISNULL([Overtime Hourly Rate],0) AS OvertimeHourlyRate,
						ISNULL([Double Time Pay],0) AS DoubleTimePay,
						ISNULL([Sick Hourly Rate],0) AS SickHourlyRate,
						ISNULL([Travel Rate],0) AS TravelRate,
						ISNULL([Vacation Hourly Rate],0) AS VacationHourlyRate
						--ISNULL([Salary],0) AS Salary

				FROM vw_EmployeeQBWorkHours
		
				WHERE QBTYear in(0,@Year) AND QBTWeekNo in (0,@WeekNo)

		--IF @Year <> 0 and @WeekNo <> 0 
		--	BEGIN
		--		SELECT  ClientName,
		--				EmployeeName,
		--				ISNULL([Hourly Rate],0) AS HourlyRate,
		--				ISNULL([Overtime Hourly Rate],0) AS OvertimeHourlyRate

		--		FROM vw_EmployeeQBWorkHours
		
		--		WHERE QBTYear in(0,@Year) AND QBTWeekNo in (0,@WeekNo)
		--			--QBTYear = @Year AND QBTWeekNo = @WeekNo
		--	END 
		--else
		--	BEGIN
		--		SELECT  ClientName,
		--			EmployeeName,
		--			ISNULL([Hourly Rate],0) AS HourlyRate,
		--			ISNULL([Overtime Hourly Rate],0) AS OvertimeHourlyRate
		--		FROM vw_EmployeeQBWorkHours
		--	END
		
		SET NOCOUNT OFF;

	END TRY
	BEGIN CATCH 
		IF @@ERROR <> 0
		EXEC dbo.Usperrorhandling
	END CATCH
END

GO

