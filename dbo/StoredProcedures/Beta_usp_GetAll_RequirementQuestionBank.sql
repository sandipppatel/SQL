CREATE PROCEDURE [Beta_usp_GetAll_RequirementQuestionBank]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 01-Sept-2020
	-- Description	: Get All Record of dbo.RequirementQuestionBank
	--Parameters	: Exec [Beta_usp_GetAll_RequirementQuestionBank] 1,1, 20,'QuestionText', 0,'ASC'
	-- =============================================
	@CompanyID TINYINT=NULL
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'QuestionText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1	
	,@CategoryID INT = 1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SET @SearchString = LTRIM(RTRIM(@SearchString)) 
			IF @SearchString IS NULL OR @SearchString = '' 
				BEGIN 
					SET @SearchString = '""' 
				END

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM QuestionBank WITH (NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize              

              SELECT QB.QuestionID
						,QuestionText
						,isnull(CM.CategoryName,'--') AS CategoryText
						,isnull(STUFF((
							SELECT ',' + JobTitleText
							FROM QuestionJobTitleTxn QJT  WITH(NOLOCK) 
							Inner Join JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = QJT.JobTitleID
							WHERE QJT.QuestionID = QB.QuestionID
							FOR XML PATH('')
								,TYPE
							).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),'--') AS JobTitleText						
						,COUNT(0) OVER () AS TotalCount 
			  FROM QuestionBank QB WITH (NOLOCK) 
			  Inner Join CategoryMaster CM WITH (NOLOCK) ON CM.CategoryID = QB.CategoryID			  
			  WHERE QB.CompanyID = @CompanyID	
			  AND ((@CategoryID <> 0 AND @CategoryID is not null) 
					AND QB.CategoryID = @CategoryID
                    OR (@CategoryID = 0 OR @CategoryID IS NULL AND  1 = 1))					
			  AND ((@SearchString <> '""' AND @SearchString IS NOT NULL) 
					AND QB.QuestionText LIKE '%' + @SearchString + '%' 
                    OR (@SearchString = '""' OR @SearchString IS NULL AND  1 = 1))

		ORDER BY CASE 
				WHEN @OrderBy = 'QuestionText'
					AND @SortBy = 0
					THEN QuestionText
				END ASC
			,CASE 
				WHEN @OrderBy = 'QuestionText'
					AND @SortBy = 1
					THEN QuestionText
				END DESC
			
			 Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

