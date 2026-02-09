
CREATE PROCEDURE [Usp_Get_SurveyReviewPeriod] 
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 04-04-2017
-- Description	: For Get Current Survey Review Period
-- Parameters	: Exec [Usp_Get_SurveyReviewPeriod] 
-- =============================================

	@PageNo int = NULL,
	@PageSize int = Null

AS	
BEGIN
BEGIN TRY
            SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
            SET NOCOUNT ON;

				Select ReviewPeriodID
						,ReviewPeriodText
						,StartDate
						,EndDate
						,ReviewStartFrom
						,ReviewEndTo 
				From	SurveyReviewPeriod WITH(NOLOCK)
				WHERE CAST(GETDATE() AS DATE) BETWEEN CAST(StartDate AS DATE) AND CAST(EndDate AS DATE);


	 SET NOCOUNT OFF;
      END TRY

      BEGIN CATCH
            EXEC uspErrorHandling
      END CATCH;
END

GO

