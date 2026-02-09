CREATE PROCEDURE [Beta_usp_IU_EventsCalendar]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/11/2018
-- Description	: insert or update Record of Event details log
-- =============================================
@EventsCalendarID      INT           = 0,
@Subject               VARCHAR(500)  = NULL,
@Description           VARCHAR(1000) = NULL,
@StartDate             DATE          = NULL,
@EndDate               DATE          = NULL,
@StartTime             VARCHAR(20)   = NULL,
@EndTime               VARCHAR(20)   = NULL,
@ThemeColor            VARCHAR(20)   = NULL,
@IsFullDay             BIT           = 0,
@IsRecurring           BIT           = 0,
@EventsRecurringTypeID INT           = 0,
@RStartTime            VARCHAR(20)   = NULL,
@REndTime              VARCHAR(20)   = NULL,
@RepeatDays            INT           = 1,
@RepeatWeeks           INT           = 1,
@WeekDay               VARCHAR(20)   = NULL
, --'1,2,3'
@RepeatMonthDays       INT           = 1, --day of month
@RepeatMonths          INT           = 1
, -- 99
@RepeatYearDays        INT           = 1,
@RepeatYearMonths      INT           = 1,
@RepeatYears           INT           = 1,
@REndDate              DATE          = NULL,
@UsersID VARCHAR(MAX)=NULL
,@IsModifiedParent BIT=0
,@CreatedBy             INT           = 0,
@CompanyID             TINYINT       = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @DDT DATETIME= NULL;
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM dbo.EventsCalendar
                   WHERE EventsCalendarID = @EventsCalendarID
                         AND CompanyID = @CompanyID
               ))
                 BEGIN
                     INSERT INTO EventsCalendar
                     ([Subject],
                      [Description],
                      StartDate,
                      EndDate,
                      StartTime,
                      EndTime,
                      ThemeColor,
                      IsFullDay,
                      IsRecurring,
                      CreatedBy,
                      CreatedDate,
                      CompanyID
                     )
                     VALUES
                     (@Subject,
                      @Description,
                      @StartDate,
                      @EndDate,
                      @StartTime,
                      @EndTime,
                      @ThemeColor,
                      @IsFullDay,
                      @IsRecurring,
                      @CreatedBy,
                      GETDATE(),
                      @CompanyID
                     );
                     SET @EventsCalendarID = IDENT_CURRENT('EventsCalendar');
                 END;
             ELSE
                 BEGIN
					--check if parent update 
					IF @IsModifiedParent=0
						BEGIN
							UPDATE EventsCalendar
							SET ParentEventsCalendarID =NULL,IsRecurring=0
							WHERE EventsCalendarID = @EventsCalendarID;
						END
                     UPDATE EventsCalendar
                       SET
                           [Subject] = @Subject,
                           [Description] = @Description,
                           [StartDate] = @StartDate,
                           [EndDate] = @EndDate,
                           [ThemeColor] = @ThemeColor,
                           [IsFullDay] = @IsFullDay
                     WHERE [CompanyID] = @CompanyID
                           AND EventsCalendarID = @EventsCalendarID;
                 END;
             IF @EventsCalendarID > 0
                AND @IsRecurring = 1
                 BEGIN
                     DECLARE @CheckCount INT, @Max INT, @Min INT= 1, @TDate DATE= NULL;
                     DELETE FROM EventsRecurringPattern
                     WHERE EventsCalendarID = @EventsCalendarID
                           AND CompanyID = @CompanyID;
                     DELETE FROM EventsCalendar
                     WHERE ParentEventsCalendarID = @EventsCalendarID
                           AND CompanyID = @CompanyID;
                     IF(@EventsRecurringTypeID = 1) --DAILY REPEAT EVENT
                         BEGIN
                             --print 'Daily'

                             SELECT @Max = DATEDIFF(DAY, @StartDate, @REndDate) / @RepeatDays;
                             INSERT INTO EventsRecurringPattern
                             (EventsCalendarID,
                              EventsRecurringTypeID,
                              SeparationCount,
                              MaxNumOfOccurrences,
                              DayOfWeek,
                              WeekOfMonth,
                              DayOfMonth,
                              MonthOfYear,
                              EndDate,
                              CompanyID
                             )
                             VALUES
                             (@EventsCalendarID,
                              @EventsRecurringTypeID,
                              @RepeatDays,
                              @Max,
                              NULL,
                              NULL,
                              NULL,
                              NULL,
                              @REndDate,
                              @CompanyID
                             );
                             SELECT @TDate = @StartDate,
                                    @Min = 0;
                             WHILE @Min <= @Max
                                 BEGIN
                                     INSERT INTO EventsCalendar
                                     ([Subject],
                                      [Description],
                                      StartDate,
                                      EndDate,
                                      StartTime,
                                      EndTime,
                                      ThemeColor,
                                      IsFullDay,
                                      IsRecurring,
                                      CreatedBy,
                                      CreatedDate,
                                      CompanyID,
                                      ParentEventsCalendarID
                                     )
                                     VALUES
                                     (@Subject,
                                      @Description,
                                      @TDate,
                                      @TDate,
                                      @StartTime,
                                      @EndTime,
                                      @ThemeColor,
                                      @IsFullDay,
                                      @IsRecurring,
                                      @CreatedBy,
                                      GETDATE(),
                                      @CompanyID,
                                      @EventsCalendarID
                                     );
                                     SELECT @TDate = DATEADD(DAY, @RepeatDays, @TDate);
                                     SET @Min = @Min + 1;
                                 END;
                         END;
                     ELSE
                     IF(@EventsRecurringTypeID = 2) --WEEKLY REPEAT EVENT
                         BEGIN
                             SET @Min = 0;
                             SELECT @Max = DATEDIFF(WEEK, @StartDate, @REndDate) / @RepeatWeeks;
                             INSERT INTO EventsRecurringPattern
                             (EventsCalendarID,
                              EventsRecurringTypeID,
                              SeparationCount,
                              MaxNumOfOccurrences,
                              DayOfWeek,
                              WeekOfMonth,
                              DayOfMonth,
                              MonthOfYear,
                              EndDate,
                              CompanyID
                             )
                                    SELECT @EventsCalendarID,
                                           @EventsRecurringTypeID,
                                           @RepeatWeeks,
                                           @Max,
                                           X.Data,
                                           NULL,
                                           NULL,
                                           NULL,
                                           @REndDate,
                                           @CompanyID
                                    FROM dbo.Split(@WeekDay, ',') X;
                             SET @TDate = @StartDate;
                             WHILE @Min <= @Max
                                 BEGIN
                                     INSERT INTO EventsCalendar
                                     ([Subject],
                                      [Description],
                                      StartDate,
                                      EndDate,
                                      StartTime,
                                      EndTime,
                                      ThemeColor,
                                      IsFullDay,
                                      IsRecurring,
                                      CreatedBy,
                                      CreatedDate,
                                      CompanyID,
                                      ParentEventsCalendarID
                                     )
                                            SELECT @Subject,
                                                   @Description,
                                                   DATEADD(day, CAST(DATA AS INT) - 1, CAST(DATEADD(day, 1 - DATEPART(weekday, @TDate), @TDate) AS DATE)),
                                                   DATEADD(day, CAST(DATA AS INT) - 1, CAST(DATEADD(day, 1 - DATEPART(weekday, @TDate), @TDate) AS DATE)),
                                                   @StartTime,
                                                   @EndTime,
                                                   @ThemeColor,
                                                   @IsFullDay,
                                                   @IsRecurring,
                                                   @CreatedBy,
                                                   GETDATE(),
                                                   @CompanyID,
                                                   @EventsCalendarID
                                            FROM DBO.Split(@WeekDay, ',')
                                            WHERE DATEADD(day, CAST(DATA AS INT) - 1, CAST(DATEADD(day, 1 - DATEPART(weekday, @TDate), @TDate) AS DATE)) <= @REndDate
                                                  AND DATEADD(day, CAST(DATA AS INT) - 1, CAST(DATEADD(day, 1 - DATEPART(weekday, @TDate), @TDate) AS DATE)) >= @StartDate
                                                  AND NOT EXISTS
                                            (
                                                SELECT 1
                                                FROM EventsCalendar EC WITH (NOLOCK)
                                                WHERE CAST(EC.StartDate AS DATE) = DATEADD(day, CAST(DATA AS INT) - 1, CAST(DATEADD(day, 1 - DATEPART(weekday, @TDate), @TDate) AS DATE))
                                                      AND EC.EventsCalendarID = @EventsCalendarID
                                            );
                                     SELECT @TDate = DATEADD(WEEK, @RepeatWeeks, @TDate);
                                     SET @Min = @Min + 1;
                                 END;
                         END;
                     ELSE
                     IF(@EventsRecurringTypeID = 3) ---- Monthly Repeat Event
                         BEGIN
                             SET @Min = 0;
                             SELECT @Max = DATEDIFF(MONTH, @StartDate, @REndDate) / @RepeatMonths;
                             INSERT INTO EventsRecurringPattern
                             (EventsCalendarID,
                              EventsRecurringTypeID,
                              SeparationCount,
                              MaxNumOfOccurrences,
                              DayOfWeek,
                              WeekOfMonth,
                              DayOfMonth,
                              MonthOfYear,
                              EndDate,
                              CompanyID
                             )
                                    SELECT @EventsCalendarID,
                                           @EventsRecurringTypeID,
                                           @RepeatMonths,
                                           @Max,
                                           NULL,
                                           NULL,
                                           @RepeatMonthDays,
                                           NULL,
                                           @REndDate,
                                           @CompanyID;
                             SET @TDate = @StartDate;
                             WHILE @Min <= @Max
                                 BEGIN
                                     SELECT @DDT = CASE
                                                       WHEN @RepeatMonthDays = 31
                                                       THEN DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, @TDate) + 1, 0))
                                                       ELSE CASE
                                                                WHEN MONTH(@TDate) <> 2
                                                                THEN DATEADD(DAY, CAST(@RepeatMonthDays AS INT) - 1, DATEADD(day, 1 - DAY(@TDate), @TDate))
                                                                ELSE CASE
                                                                         WHEN YEAR(@TDate) % 4 = 0
                                                                         THEN DATEADD(DAY, CAST(29 AS INT) - 1, DATEADD(day, 1 - DAY(@TDate), @TDate))
                                                                         ELSE DATEADD(DAY, CAST(28 AS INT) - 1, DATEADD(day, 1 - DAY(@TDate), @TDate))
                                                                     END
                                                            END
                                                   END;
                                     IF @DDT >= @StartDate
                                        AND @DDT <= @REndDate
                                         BEGIN
                                             INSERT INTO EventsCalendar
                                             ([Subject],
                                              [Description],
                                              StartDate,
                                              EndDate,
                                              StartTime,
                                              EndTime,
                                              ThemeColor,
                                              IsFullDay,
                                              IsRecurring,
                                              CreatedBy,
                                              CreatedDate,
                                              CompanyID,
                                              ParentEventsCalendarID
                                             )
                                             VALUES
                                             (@Subject,
                                              @Description,
                                              @DDT,
                                              @DDT,
                                              @StartTime,
                                              @EndTime,
                                              @ThemeColor,
                                              @IsFullDay,
                                              @IsRecurring,
                                              @CreatedBy,
                                              GETDATE(),
                                              @CompanyID,
                                              @EventsCalendarID
                                             );
                                         END;
                                     SELECT @TDate = DATEADD(MONTH, @RepeatMonths, @TDate);
                                     SET @Min = @Min + 1;
                                 END;
                         END;
                     ELSE
                     IF(@EventsRecurringTypeID = 4) ---- Monthly Repeat Event
                         BEGIN
                             SET @Min = 0;
                             SELECT @Max = DATEDIFF(YEAR, @StartDate, @REndDate) / @RepeatYears;
                             INSERT INTO EventsRecurringPattern
                             (EventsCalendarID,
                              EventsRecurringTypeID,
                              SeparationCount,
                              MaxNumOfOccurrences,
                              DayOfWeek,
                              WeekOfMonth,
                              DayOfMonth,
                              MonthOfYear,
                              EndDate,
                              CompanyID
                             )
                                    SELECT @EventsCalendarID,
                                           @EventsRecurringTypeID,
                                           @RepeatYears,
                                           @Max,
                                           NULL,
                                           NULL,
                                           @RepeatYearDays,
                                           @RepeatYearMonths,
                                           @REndDate,
                                           @CompanyID;
                             SET @TDate = DATEADD(month, @RepeatYearMonths - 1, @StartDate);
                             WHILE @Min <= @Max
                                 BEGIN
                                     SELECT @DDT = CASE
                                                       WHEN @RepeatYearDays = 31
                                                       THEN DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, @TDate) + 1, 0))
                                                       WHEN @RepeatYearDays IN(28, 29, 30)
                                            AND @RepeatYearMonths = 2
                                                       THEN CASE
                                                                WHEN MONTH(@TDate) = 2
                                                                THEN CASE
                                                                         WHEN YEAR(@TDate) % 4 = 0
                                                                         THEN CONCAT(LTRIM(STR(YEAR(@TDate))), '-', LTRIM(STR(@RepeatYearMonths)), '-29')
                                                                         ELSE CONCAT(LTRIM(STR(YEAR(@TDate))), '-', LTRIM(STR(@RepeatYearMonths)), '-28')
                                                                     END
                                                            END
                                                       ELSE CONCAT(LTRIM(STR(YEAR(@TDate))), '-', LTRIM(STR(@RepeatYearMonths)), '-', LTRIM(STR(@RepeatYearDays)))
                                                   END;
                                     IF @DDT >= @StartDate
                                        AND @DDT <= @REndDate
                                         BEGIN
                                             INSERT INTO EventsCalendar
                                             ([Subject],
                                              [Description],
                                              StartDate,
                                              EndDate,
                                              StartTime,
                                              EndTime,
                                              ThemeColor,
                                              IsFullDay,
                                              IsRecurring,
                                              CreatedBy,
                                              CreatedDate,
                                              CompanyID,
                                              ParentEventsCalendarID
                                             )
                                             VALUES
                                             (@Subject,
                                              @Description,
                                              @DDT,
                                              @DDT,
                                              @StartTime,
                                              @EndTime,
                                              @ThemeColor,
                                              @IsFullDay,
                                              @IsRecurring,
                                              @CreatedBy,
                                              GETDATE(),
                                              @CompanyID,
                                              @EventsCalendarID
                                             );
                                         END;
                                     SELECT @TDate = DATEADD(YEAR, @RepeatYears, @TDate);
                                     SET @Min = @Min + 1;
                                 END;
                         END;;;
                 END;
			 
			 IF @UsersID IS NOT NULL AND @EventsCalendarID>0
				BEGIN
					--delete the remove user from meeting
					DELETE FROM EventsInvitation WHERE EventsInvitationID IN(
					SELECT EventsInvitationID FROM EventsInvitation WHERE EventsCalendarID=@EventsCalendarID
					AND UserID NOT IN(
					SELECT um.UserID
					FROM dbo.Split(@UsersID, ',') X
					INNER JOIN UserMaster um on LOWER(um.DisplayUserName)=LOWER(LTRIM(x.Data))
					))
					--insert the user if new invitation
					INSERT INTO EventsInvitation(UserID,EventsCalendarID,Response,DateSent,RespondDate,ModeSent,CompanyID)
					SELECT um.UserID,@EventsCalendarID,NULL,GETDATE(),NULL,NULL,@CompanyID
					FROM dbo.Split(@UsersID, ',') X
					INNER JOIN UserMaster um ON LOWER(um.DisplayUserName)=LOWER(LTRIM(x.Data))
					LEFT JOIN EventsInvitation EI WITH(NOLOCK)
						ON um.UserID=EI.UserID and EI.EventsCalendarID=@EventsCalendarID
					WHERE  EI.UserID IS NULL 

				END
			 ELSE
				BEGIN
					DELETE EventsInvitation WHERE EventsCalendarID=@EventsCalendarID
				END
             SELECT @EventsCalendarID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

