

CREATE PROCEDURE [NotUsed_Usp_Get_FeedbackCount]
	-- =============================================
	-- Author: Riyaz
	-- Create date	: 27-Jan-16
	-- Description	: Feedback for individual FeedBackID
	-- Parameters	: Exec [Usp_Get_Feedback] @FeedBackID=1
	-- =============================================
	@FeedBackID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
	 
					  ;with q as(

		  select  FeedbackTypeText ,Critical , Medium , High , sum(Critical + Medium + High) as Total  from  (
		  select fb.FeedbackID,ft.FeedbackTypeText,st.SeverityType  from Feedback fb inner join FeedbackTypeMaster ft
		  on ft.FeedbackTypeID=fb.FeedbackTypeID inner join 
		  SeverityTypeMaster st on st.SeverityTypeID=fb.SeverityTypeID) as p1 pivot (count(feedbackId) for SeverityType in (Critical,Medium,High))as p2
		  Group by FeedbackTypeText ,Critical , Medium , High
		  )


		  select FeedbackTypeText ,Critical , Medium , High , sum(Critical + Medium + High) as Total from  (
		  select fb.FeedbackID,ft.FeedbackTypeText,st.SeverityType  from Feedback fb inner join FeedbackTypeMaster ft
		  on ft.FeedbackTypeID=fb.FeedbackTypeID inner join 
		  SeverityTypeMaster st on st.SeverityTypeID=fb.SeverityTypeID) as p1 pivot (count(feedbackId) for SeverityType in (Critical,Medium,High))as p2
		  Group by FeedbackTypeText ,Critical , Medium , High
		  Union all
		  select 'Total' as FeedbackTypeText, sum(Critical) Critical, SUM(Medium) Medium ,sum(High) High, sum(Total) Total  from q

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

