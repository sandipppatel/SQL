

 CREATE PROCEDURE [dbo].[Usp_SC_GetAll_TimeZone]
-- =============================================
-- Author:		vishakha Thorave
-- Create date: 18 Jan 2022 
-- Description:	To get all timezones
-- EXEC Usp_SC_GetAll_TimeZone 1,100,NULL,'Id',0,0
-- Updated By : Haresh Kyada
--Date :05/04/2022
--Desc : remove extra condition is not required any param
-- Updated By : Aravindhan
--Date :07-Aug-2023
--Desc : added Standard name
-- =============================================
-- Add the parameters for the stored procedure here
--@PageNo       INT          = 1,
--@PageSize     INT          = 100,
--@SearchString VARCHAR(100) = NULL,
--@OrderBy      VARCHAR(100) = 'Id',
--@SortBy       INT          = 0,
--@Id           INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             -- Insert statements for procedure here
             --DECLARE @firstRecord INT;
             --SET @firstRecord = (@PageNo - 1) * @PageSize;
             SELECT TZ.Id,
                    TZ.Identifier,
                    TZ.DisplayName,
					TZ.StandardName
             FROM Timezone TZ WITH (NOLOCK)
             WHERE TZ.IsActive = 1
                   --AND @Id = 0
                   --AND 1 = 1
                   --OR @Id > 0
                   --AND id = @Id)
                  --AND (@SearchString <> ''
                  --     AND @SearchString IS NOT NULL
                  --     AND Identifier LIKE '%'+@SearchString+'%'
                  --     OR (@SearchString IS NULL
                  --         OR @SearchString = '')
                  --     AND 1 = 1)
             --ORDER BY CASE
             --             WHEN @OrderBy = 'Id'
             --                  AND @SortBy = 0
             --             THEN id
             --         END ASC,
             --         CASE
             --             WHEN @OrderBy = 'Id'
             --                  AND @SortBy = 1
             --             THEN id
             --         END DESC
             --OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY
             --OPTION(RECOMPILE);
			 ORDER BY id ASC
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

