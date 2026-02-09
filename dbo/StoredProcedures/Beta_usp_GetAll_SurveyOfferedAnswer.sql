

CREATE PROCEDURE [Beta_usp_GetAll_SurveyOfferedAnswer]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 26-12-2016
	-- Description	: Get All Record of dbo.SurveyOfferedAnswer
	--Parameters	: Exec [Beta_usp_GetAll_SurveyOfferedAnswer] 

	--Modified : Sweta Rana 
	-- Date : 2-11-2018
	--Reason : Add parameter CompanyID
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'OfferedAnswerText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@CompanyID tinyint=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SurveyOfferedAnswer WITH (NOLOCK) Where CompanyID = @CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SurveyOfferedAnswerID
			,SA.SurveyQuestionID
			,OfferedAnswerText
			,QuestionText
			,COUNT(0) OVER () AS TotalCount
		FROM SurveyOfferedAnswer SA WITH (NOLOCK)
		INNER JOIN SurveyQuestion SQ WITH (NOLOCK) ON SQ.SurveyQuestionID = SA.SurveyQuestionID
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND OfferedAnswerText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
				AND SA.CompanyID=@CompanyID
		ORDER BY CASE 
				WHEN @OrderBy = 'SurveyOfferedAnswerID'
					AND @SortBy = 0
					THEN SurveyOfferedAnswerID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SurveyOfferedAnswerID'
					AND @SortBy = 1
					THEN SurveyOfferedAnswerID
				END DESC
			,CASE 
				WHEN @OrderBy = 'OfferedAnswerText'
					AND @SortBy = 0
					THEN OfferedAnswerText
				END ASC
			,CASE 
				WHEN @OrderBy = 'OfferedAnswerText'
					AND @SortBy = 1
					THEN OfferedAnswerText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

