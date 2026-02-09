

CREATE PROCEDURE [Beta_Career_usp_Get_EventsCalendar] 
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 15/Sept/2020
-- Description	: Get the Event details for update the meeting
--EXEC Beta_Career_usp_Get_EventsCalendar 180,1
-- =============================================
@EventID INT=0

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
			,CandidateName = nullif(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),'') 
			,CM.Email AS CandidateEmail
			,CM.Mobile AS PhoneNumber
			,SS.SelectionID	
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
		FROM EventsCalendar EC WITH(NOLOCK)	
			Inner Join EventsFollowUp EF WITH(NOLOCK) ON EF.EventsCalendarID = EC.EventsCalendarID
			Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = EF.SelectionID
			Inner Join CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID					
		WHERE EC.EventsCalendarID = @EventID	
		

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

