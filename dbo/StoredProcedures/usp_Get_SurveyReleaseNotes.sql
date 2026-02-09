

CREATE PROCEDURE [usp_Get_SurveyReleaseNotes]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 05/04/2017
	-- Description	: ReleaseNotes for Show in Custommer Survey Page
	--Parameters	: Exec [usp_Get_SurveyReleaseNotes] @ReleaseID=1
	-- =============================================
	@StartDate datetime = NULL
	,@EndDate datetime = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ReleaseID
			,[Description]
			,ReleaseDates
			,ReleaseType
		FROM ReleaseNotes WITH (NOLOCK)
		WHERE CAST(ReleaseDates AS DATE) Between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
		AND ReleaseType <> 2


		--;with q as(

		--  select  FeedbackTypeText ,Critical , Medium , High ,Low, sum(Critical + Medium + High+Low) as Total,sum(Closed) as Closed  from  (
		--  select fb.FeedbackID,ft.FeedbackTypeText,st.SeverityType,
		--  Closed = (Select Count(1) From Feedback F WITH(NOLOCK) inner join FeedbackTypeMaster FTM WITH(NOLOCK) ON FTM.FeedbackTypeID = F.FeedbackTypeID Where FeedbackStatusID = 8 and ftm.FeedbackTypeText = ft.FeedbackTypeText )
		--    from Feedback fb inner join FeedbackTypeMaster ft  with(nolock) 
		--  on ft.FeedbackTypeID=fb.FeedbackTypeID inner join 
		--  SeverityTypeMaster st  with(nolock)  on st.SeverityTypeID=fb.SeverityTypeID) as p1 pivot (count(feedbackId) for SeverityType in (Critical,Medium,High,Low))as p2
		--  Group by FeedbackTypeText ,Critical , Medium , High,Low
		--  )


		--  select FeedbackTypeText ,Critical , Medium , High , Low ,sum(Critical + Medium + High +Low) as Total,Closed from  (
		--  select fb.FeedbackID,ft.FeedbackTypeText,st.SeverityType,
		--	Closed = (Select Count(1) From Feedback F WITH(NOLOCK) inner join FeedbackTypeMaster FTM WITH(NOLOCK) ON FTM.FeedbackTypeID = F.FeedbackTypeID Where FeedbackStatusID = 8 and ftm.FeedbackTypeText = ft.FeedbackTypeText )
		--    from Feedback fb  with(nolock)  inner join FeedbackTypeMaster ft  with(nolock) 
		--  on ft.FeedbackTypeID=fb.FeedbackTypeID inner join 
		--  SeverityTypeMaster st  with(nolock)  on st.SeverityTypeID=fb.SeverityTypeID) as p1 pivot (count(feedbackId) for SeverityType in (Critical,Medium,High,Low))as p2
		--  Group by FeedbackTypeText ,Critical , Medium , High ,Low, Closed
		--  Union all
		--  select 'Total' as FeedbackTypeText, sum(Critical) Critical, SUM(Medium) Medium ,sum(High) High,Sum(Low) Low, sum(Total) Total,SUM(Closed) AS Closed  from q





		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

