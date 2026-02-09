

CREATE PROCEDURE [Beta_usp_Get_Schedule]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 07-10-2016
	-- Description	: Get  SCHEDULE
	--Parameters	: Exec [usp_Get_Schedule] 1
	-- =============================================
	@ScheduleID INT = 1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT S.ScheduleId,ScheduleName, IsPublic, ScheduleType, 
		StartDate=convert(varchar(15),StartDate,101), 
		EndDate=convert(varchar(15),EndDate,101), 
		StartHour, StartMin, EveryHour, EveryMinute, WeekOfMonth, RepeatDays, RepeatWeeks
        ,JobId,JobName,CommandText,LastRunTime,LastStatus,IsPublic
		,SE.ScheduleEmailID,SE.FromEmailID,Se.EmailTo,Se.EmailBCC,SE.EmailCC,SE.SubjectLine,SE.EmailBody
		FROM Schedule S 
			INNER JOIN ScheduleJob SJ 
				on  sj.ScheduleId=s.ScheduleId
			LEFT JOIN ScheduleEmail SE on SE.ScheduleId=S.ScheduleId
        WHERE s.ScheduleId=@ScheduleID

		SELECT WeekDayId,ScheduleId FROM ScheduleWeek WHERE ScheduleId =@ScheduleID
		SELECT MonthId,ScheduleId FROM ScheduleMonth WHERE ScheduleId=@ScheduleID
		SELECT DayId,ScheduleId FROM ScheduleDay WHERE ScheduleId=@ScheduleID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

