
CREATE PROCEDURE [Usp_RTN_GetAll_CandidateScheduleCall]
-- =============================================
-- Author		: Sandip PAtel.
-- Create date	: 19 Aug 2021
-- Description	: Get All Record Call Schedule By Candidate
--Parameters	: Exec dbo.[Usp_RTN_GetAll_CandidateScheduleCall]
-- =============================================

@PageNo        INT = 1,
@PageSize      INT = 10,
@CandidateID   INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;


			 SELECT *,
				STUFF(FORMAT (CAST('2021-01-09 ' + CONVERT( VARCHAR(8), ec.[StartTime]) as datetime), 'hh:mm:ss tt') , 6,3,'') as StartTimeAmPm  
				,COUNT(0) OVER() AS TotalCount, 
				JTM.JobTitleText as JobTitle
			 FROM EventsCalendar EC WITH(NOLOCK)
				INNER JOIN EventsFollowUp EF WITH(NOLOCK) ON EC.EventsCalendarID = EF.EventsCalendarID
				INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID = EF.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON SS.RequirementID = RM.RequirementID 
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
				WHERE SS.CandidateID = @CandidateID             
				ORDER BY EC.EventsCalendarID DESC
             OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

