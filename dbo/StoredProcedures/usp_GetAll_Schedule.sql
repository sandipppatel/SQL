CREATE PROCEDURE [usp_GetAll_Schedule]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 07-10-2016
	-- Description	: Get All SCHEDULE
	--Parameters	: Exec [usp_GetAll_Schedule] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(200) = NULL
	,@OrderBy VARCHAR(50) = 'ScheduleName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM Schedule WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT Sj.ScheduleId, ScheduleName, ScheduleType, StartDate, EndDate, StartHour, StartMin, EveryHour, EveryMinute, WeekOfMonth, RepeatDays, RepeatWeeks 
			,JobId,JobName,CommandText,LastRunTime,LastStatus 
			,s.IsPublic
			FROM Schedule S
				inner join ScheduleJob SJ on sj.ScheduleId=s.ScheduleId
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

