CREATE PROCEDURE [Beta_usp_GetAll_SurveySubOfferedAnswer]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 26-12-2016
	-- Description	: Get All Record of dbo.SurveySubOfferedAnswer
	--Parameters	: Exec [Beta_usp_GetAll_SurveySubOfferedAnswer] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SurveySubOfferAnswerText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@CompanyID tinyint=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SurveySubOfferAnswer WITH (NOLOCK) Where CompanyID = @CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SurveySubOfferAnswerID as SurveySubOfferedAnswerID,
		SSA.SurveySubOfferAnswerText as SubOfferedAnswerText,
		SA.OfferedAnswerText as SurveyOfferAnswerText ,
		SI.SurveyInputTypeName
		,COUNT(0) OVER () AS TotalCount
		FROM SurveySubOfferAnswer SSA WITH (NOLOCK)
		INNER JOIN SurveyOfferedAnswer SA WITH (NOLOCK) ON SSA.SurveyOfferAnswerID = SA.SurveyOfferedAnswerID
		INNER JOIN SurveyInputTypes SI WITH(NOLOCK) ON SSA.SurveyInputTypeID=SI.SurveyInputTypeID
		WHERE (

				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ((OfferedAnswerText LIKE '%' + @SearchString + '%') OR (SSA.SurveySubOfferAnswerText LIKE '%' + @SearchString + '%'))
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
				WHEN @OrderBy = 'SurveySubOfferAnswerID'
					AND @SortBy = 0
					THEN SurveySubOfferAnswerID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SurveySubOfferAnswerID'
					AND @SortBy = 1
					THEN SurveySubOfferAnswerID
				END DESC
			,CASE 
				WHEN @OrderBy = 'SurveySubOfferAnswerText'
					AND @SortBy = 0
					THEN SurveySubOfferAnswerText
				END ASC
			,CASE 
				WHEN @OrderBy = 'SurveySubOfferAnswerText'
					AND @SortBy = 1
					THEN SurveySubOfferAnswerText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

