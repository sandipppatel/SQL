
CREATE PROCEDURE [Beta_Usp_Career_GetAll_CandidateScheduleCall]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 11 Sept 2020
-- Description	: Get All Record Call Schedule By Candidate
--Parameters	: Exec [Beta_Usp_Career_GetAll_CandidateScheduleCall] 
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


			 SELECT * 
				,COUNT(0) OVER() AS TotalCount
			 FROM EventsCalendar EC WITH(NOLOCK)
				INNER JOIN EventsFollowUp EF WITH(NOLOCK) ON EC.EventsCalendarID = EF.EventsCalendarID
				INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID = EF.SelectionID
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

