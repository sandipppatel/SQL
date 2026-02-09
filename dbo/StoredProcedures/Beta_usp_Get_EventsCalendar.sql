CREATE PROCEDURE [Beta_usp_Get_EventsCalendar] 
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/11/2018
-- Description	: Get the Event details for update the meeting
--EXEC Beta_usp_Get_EventsCalendar 180,1
-- =============================================
@EventsCalendarID INT=0
,@CompanyID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		SELECT EC.EventsCalendarID
			,EC.Subject
			,EC.Description
			,EC.StartDate
			,EC.EndDate
			,StartTime=LEFT(EC.StartTime,5)
			,EndTime=LEFT(EC.EndTime,5)
			,EC.ThemeColor
			,EC.IsFullDay
			,EC.IsRecurring
			,EC.CompanyID
			,EC.CreatedBy
			,EC.CreatedDate
			,EC.ParentEventsCalendarID
			
			,RP.EventsRecurringTypeID
			,RepeatDays=RP.SeparationCount
			,RepeatWeeks=RP.SeparationCount
			,WeekDay=stuff((
					SELECT ',' + str(DayOfWeek)
					FROM EventsRecurringPattern WITH (NOLOCK)
					WHERE EventsCalendarID = EC.ParentEventsCalendarID
					FOR XML path('')
					), 1, 1, '')
			,UsersName=stuff((
					SELECT distinct ',' + UM.DisplayUserName
					FROM UserMaster UM WITH(NOLOCK)
					INNER JOIN EventsInvitation EI WITH (NOLOCK)
						ON EI.UserID=UM.UserID
					WHERE (EI.EventsCalendarID = ISNULL(EC.ParentEventsCalendarID,EC.EventsCalendarID)
						OR EI.EventsCalendarID=180)
					FOR XML path('')
					), 1, 1, '')
			--,FinalUsersID=STUFF((
			--		SELECT ',' + LTRIM(RTRIM(STR(EI.UserID)))
			--		FROM EventsInvitation EI WITH (NOLOCK)						
			--		WHERE EI.EventsCalendarID = ISNULL(EC.ParentEventsCalendarID,EC.EventsCalendarID)
			--		FOR XML path('')
			--		), 1, 1, '')
			,RepeatMonths=RP.SeparationCount
			,RepeatMonthDays=RP.DayOfMonth

			,RepeatYearDays=RP.DayOfMonth
			,RepeatYearMonths=RP.MonthOfYear
			,RepeatYears=RP.SeparationCount
			
			,RP.MaxNumOfOccurrences
			,RP.WeekOfMonth
			,RP.DayOfMonth
			,RP.MonthOfYear

			,RStartTime=LEFT(EC.StartTime,5)
			,REndTime=LEFT(EC.EndTime,5)
			,REndDate=RP.EndDate
		FROM EventsCalendar EC WITH(NOLOCK)			
			LEFT JOIN (			
			SELECT ROW_NUMBER() OVER (PARTITION BY EventsCalendarID ORDER BY EventsCalendarID) AS RowNo
				,EventsCalendarID
				,EventsRecurringTypeID
				,SeparationCount
				,MaxNumOfOccurrences
				,DayOfWeek
				,WeekOfMonth
				,DayOfMonth
				,MonthOfYear
				,EndDate
			FROM EventsRecurringPattern R WITH(NOLOCK)
			)AS RP ON RP.EventsCalendarID=EC.ParentEventsCalendarID AND RowNo=1
		WHERE EC.CompanyID=@CompanyID							
			AND EC.EventsCalendarID=@EventsCalendarID
		
		--SELECT 
		--	EventsCalendarID
		--	,EventsRecurringTypeID
		--	,SeparationCount
		--	,MaxNumOfOccurrences
		--	,DayOfWeek
		--	,WeekOfMonth
		--	,DayOfMonth
		--	,MonthOfYear
		--	,CompanyID 
		--FROM EventsRecurringPattern RP WITH(NOLOCK)
		--WHERE RP.CompanyID=@CompanyID
		--	AND RP.EventsCalendarID=@EventsCalendarID

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

