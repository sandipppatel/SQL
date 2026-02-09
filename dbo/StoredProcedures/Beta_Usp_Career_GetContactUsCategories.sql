
CREATE PROCEDURE [Beta_Usp_Career_GetContactUsCategories]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	28th March 2019
-- Description:	Get categories for contact us page
-- EXEC Beta_Usp_Career_GetContactUsCategories
-- =============================================
-- Add the parameters for the stored procedure here	
@PageNo              INT          = 1,
@PageSize            INT          = 10,
@SearchString        VARCHAR(100) = NULL,
@OrderBy             VARCHAR(50)  = 'c',
@SortBy              BIT          = 0, --Asc=0 ,desc=1,
@ContactUsCategoryID INT          = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         IF(@PageSize = 0)
             BEGIN
                 SELECT @PageSize = COUNT(0)
                 FROM SkillLevelMaster WITH (NOLOCK);
             END;
         DECLARE @firstRecord INT;
         SET @firstRecord = (@pageNo - 1) * @pageSize;
         -- Insert statements for procedure here
         BEGIN TRY
             SELECT [ContactUsCategoryID],
                    [CategoryText],
                    COUNT(0) OVER() AS TotalCount
             FROM ContactUSCategory WITH (NOLOCK)
             WHERE((@SearchString <> ''
                    AND @SearchString IS NOT NULL)
                   AND CategoryText LIKE '%'+@SearchString+'%')
                  OR ((@SearchString IS NULL
                       OR @SearchString = '')
                      AND (1 = 1))
                  AND ((@ContactUsCategoryID <> 0
                        AND @ContactUsCategoryID IS NOT NULL)
                       AND ContactUsCategoryID = @ContactUsCategoryID)
                  OR ((@ContactUsCategoryID IS NULL
                       OR @ContactUsCategoryID = 0)
                      AND (1 = 1))
             ORDER BY CASE
                          WHEN @OrderBy = 'ContactUsCategoryID'
                               AND @SortBy = 0
                          THEN ContactUsCategoryID
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'ContactUsCategoryID'
                               AND @SortBy = 1
                          THEN ContactUsCategoryID
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'CategoryText'
                               AND @SortBy = 0
                          THEN CategoryText
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'CategoryText'
                               AND @SortBy = 1
                          THEN CategoryText
                      END DESC
             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

