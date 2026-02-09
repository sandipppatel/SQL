

CREATE PROCEDURE [Beta_usp_IU_Schedule]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 07-10-2016
	-- Description	: Get  SCHEDULE
	--Parameters	: Exec [usp_IU_Schedule] 1
	-- =============================================
	@ScheduleID INT = NULL
	,@ScheduleName varchar(250)= NULL
	,@ScheduleType varchar(20)= NULL
	,@StartDate Datetime= NULL
	,@EndDate DateTime= NULL
	,@StartHour INT = NULL
	,@StartMin INT = NULL
	,@EveryHour INT = NULL
	,@EveryMinute INT = NULL
	,@WeekOfMonth INT = NULL
	,@RepeatDays INT = NULL
	,@RepeatWeeks INT = NULL
	,@WeekdaysIds varchar(255)= NULL
	,@MonthIds varchar(255)= NULL
	,@DayIds varchar(255)= NULL
	,@JobName varchar(255)= NULL
	,@CommandText varchar(255)= NULL
	,@IsPublic bit = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF not exists(select * from Schedule where ScheduleId=@ScheduleID)
			begin
				insert into Schedule(ScheduleName
				,ScheduleType
				,StartDate
				,EndDate
				,StartHour
				,StartMin
				,EveryHour
				,EveryMinute
				,WeekOfMonth
				,RepeatDays
				,RepeatWeeks
				,IsPublic
				,CompanyID )
			values(@ScheduleName
				,@ScheduleType
				,@StartDate
				,@EndDate
				,@StartHour
				,@StartMin
				,@EveryHour
				,@EveryMinute
				,@WeekOfMonth
				,@RepeatDays
				,@RepeatWeeks
				,@IsPublic
				,@CompanyID )
				
				SET @ScheduleID = IDENT_CURRENT('Schedule')
			end 
		else
			begin
			UPDATE Schedule 
				SET ScheduleName = @ScheduleName
				,ScheduleType=@ScheduleType
				,StartDate=@StartDate
				,EndDate=@EndDate
				,StartHour=@StartHour
				,StartMin=@StartMin
				,EveryHour=@EveryHour
				,EveryMinute= @EveryMinute
				,WeekOfMonth=@WeekOfMonth
				,RepeatDays=@RepeatDays
				,RepeatWeeks=@RepeatWeeks
				,IsPublic=@IsPublic
				,CompanyID=@CompanyID
			WHERE ScheduleId=@ScheduleID
		End

		IF (@ScheduleID<>0)
			BEGIN

				DELETE FROM ScheduleWeek
					WHERE ScheduleId = @ScheduleID	
				DELETE FROM ScheduleMonth
					WHERE ScheduleId = @ScheduleID	
				DELETE FROM ScheduleDay
					WHERE ScheduleId = @ScheduleID	

				IF NOT EXISTS(SELECT * FROM ScheduleJob WHERE ScheduleId=@ScheduleID)
					BEGIN
						INSERT INTO ScheduleJob(ScheduleId,JobName,CommandText,JobType,LastRunTime,LastStatus,CompanyID)
							VALUES(@ScheduleID,@JobName,@CommandText,@ScheduleID,null,null,@CompanyID)
					END
				ELSE
					BEGIN
						UPDATE ScheduleJob SET JobName=@JobName,CommandText=@CommandText,LastRunTime=null
							WHERE ScheduleId=@ScheduleID
					END
				
				DECLARE @min INT
				DECLARE @max INT
				DECLARE @ID INT
				DECLARE @ScheduleTime TABLE(rowId INT,ID INT)

				----ScheduleWeek
				INSERT INTO @ScheduleTime
					SELECT * FROM DelimitedSplit8K(@WeekdaysIds, ',')  where item<>0

				SELECT @min = MIN(rowId), @max = MAX(rowId)
					FROM @ScheduleTime

							  
				WHILE (@min <= @max)
					BEGIN
						SELECT @ID = ID FROM @ScheduleTime WHERE rowId = @min
						IF (@ID <> 0)
							BEGIN
								INSERT INTO ScheduleWeek(ScheduleId,WeekDayId,CompanyID)
								SELECT @ScheduleID,@ID,@CompanyID
							END
						SET @min = @min + 1
					END
				---end of weeks

				----ScheduleMonth
				delete from @ScheduleTime

				INSERT INTO @ScheduleTime
					SELECT * FROM DelimitedSplit8K(@MonthIds, ',')  where item<>0

				SELECT @min = MIN(rowId), @max = MAX(rowId)
					FROM @ScheduleTime

							  
				WHILE (@min <= @max)
					BEGIN
						SELECT @ID = ID FROM @ScheduleTime WHERE rowId = @min
						IF (@ID <> 0)
							BEGIN
								INSERT INTO ScheduleMonth(ScheduleId,MonthId,CompanyID)
								SELECT @ScheduleID,@ID,@CompanyID
							END
						SET @min = @min + 1
					END
				---end of Month
				----ScheduleMonth
				delete from @ScheduleTime

				INSERT INTO @ScheduleTime
					SELECT * FROM DelimitedSplit8K(@DayIds, ',')  where item<>0

				SELECT @min = MIN(rowId), @max = MAX(rowId)
					FROM @ScheduleTime

							  
				WHILE (@min <= @max)
					BEGIN
						SELECT @ID = ID FROM @ScheduleTime WHERE rowId = @min
						IF (@ID <> 0)
							BEGIN
								INSERT INTO ScheduleDay(ScheduleId,DayId,CompanyID)
								SELECT @ScheduleID,@ID,@CompanyID
							END
						SET @min = @min + 1
					END
				---end of Month
			END
		select @ScheduleID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

