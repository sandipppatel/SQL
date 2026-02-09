
CREATE PROCEDURE[usp_SC_IU_Schedule]
	-- =============================================
	-- Author		: Vishakha Thorave
	-- Create date	: 24-01-2022
	-- Description	: Get  SCHEDULE
	--Parameters	: Exec [usp_SC_IU_Schedule] '82','Indicator Alert','Weekly','2022-02-02',NULL,'8','17',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'AM','Mountain Standard Time',1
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
	,@SubscribeScoreID int= Null
	,@Meridian   VARCHAR(2) = NULL
    ,@Timezone   VARCHAR(100)  = NULL
	,@IsIndicatorAlert bit = 0
		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
	   
		declare @StartTime Datetime;
		set @StartTime = DBO.udf_SC_GetDateTimeToEST(@StartHour, @StartMin, @Meridian, @Timezone);
	
		IF not exists(select 1 from Schedule WITH(NOLOCK) where ScheduleId=@ScheduleID)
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
				,IsIndicatorAlert
				)
			values(@ScheduleName
				,@ScheduleType
				,@StartDate
				,@EndDate
				,DATEPART(HOUR, @StartTime) 
				,DATEPART(MINUTE, @StartTime) 
				,@EveryHour
				,@EveryMinute
				,@WeekOfMonth
				,@RepeatDays
				,@RepeatWeeks
				,@IsPublic
				,@IsIndicatorAlert
				)
				
				SET @ScheduleID = IDENT_CURRENT('Schedule')
				if(@ScheduleID <> 0)
				begin
				insert into SubscribeScoreScheduleTxn (ScheduleID,SubscribeScoreID) values (@ScheduleID,@SubscribeScoreID)
				end
			end 
		else
			begin			
			UPDATE Schedule 
				SET ScheduleName = @ScheduleName
				,ScheduleType=@ScheduleType
				,StartDate=@StartDate
				,EndDate=@EndDate
				,StartHour=DATEPART(HOUR, @StartTime) 
				,StartMin=DATEPART(MINUTE, @StartTime) 
				,EveryHour=@EveryHour
				,EveryMinute= @EveryMinute
				,WeekOfMonth=@WeekOfMonth
				,RepeatDays=@RepeatDays
				,RepeatWeeks=@RepeatWeeks
				,IsPublic=@IsPublic	
				,IsIndicatorAlert =@IsIndicatorAlert			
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

				IF NOT EXISTS(SELECT 1 FROM ScheduleJob WITH(NOLOCK) WHERE ScheduleId=@ScheduleID)
					BEGIN
						INSERT INTO ScheduleJob(ScheduleId,JobName,CommandText,JobType,LastRunTime,LastStatus)
							VALUES(@ScheduleID,@ScheduleName,@ScheduleName,@ScheduleID,null,null)
					END
				--ELSE
				--	BEGIN
				--		UPDATE ScheduleJob SET JobName=@JobName,CommandText=@CommandText,LastRunTime=null
				--			WHERE ScheduleId=@ScheduleID
				--	END
				
				DECLARE @min INT
				DECLARE @max INT
				DECLARE @ID INT
				DECLARE @ScheduleTime TABLE(rowId INT,ID INT)

				----ScheduleWeek
				INSERT INTO @ScheduleTime
					SELECT * FROM dbo.Udf_SC_Split(@WeekdaysIds, ',')  where data<>0

				SELECT @min = MIN(rowId), @max = MAX(rowId)
					FROM @ScheduleTime

							  
				WHILE (@min <= @max)
					BEGIN
						SELECT @ID = ID FROM @ScheduleTime WHERE rowId = @min
						IF (@ID <> 0)
							BEGIN
								INSERT INTO ScheduleWeek(ScheduleId,WeekDayId)
								SELECT @ScheduleID,@ID
							END
						SET @min = @min + 1
					END
				---end of weeks

				----ScheduleMonth
				delete from @ScheduleTime

				INSERT INTO @ScheduleTime
					SELECT * FROM dbo.Udf_SC_Split(@MonthIds, ',')  where data<>0

				SELECT @min = MIN(rowId), @max = MAX(rowId)
					FROM @ScheduleTime

							  
				WHILE (@min <= @max)
					BEGIN
						SELECT @ID = ID FROM @ScheduleTime WHERE rowId = @min
						IF (@ID <> 0)
							BEGIN
								INSERT INTO ScheduleMonth(ScheduleId,MonthId)
								SELECT @ScheduleID,@ID
							END
						SET @min = @min + 1
					END
				---end of Month
				----ScheduleMonth
				delete from @ScheduleTime

				INSERT INTO @ScheduleTime
					SELECT * FROM dbo.Udf_SC_Split(@DayIds, ',')  where data<>0

				SELECT @min = MIN(rowId), @max = MAX(rowId)
					FROM @ScheduleTime

							  
				WHILE (@min <= @max)
					BEGIN
						SELECT @ID = ID FROM @ScheduleTime WHERE rowId = @min
						IF (@ID <> 0)
							BEGIN
								INSERT INTO ScheduleDay(ScheduleId,DayId)
								SELECT @ScheduleID,@ID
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

