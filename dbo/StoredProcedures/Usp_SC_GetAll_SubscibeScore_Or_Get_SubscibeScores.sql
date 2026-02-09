CREATE PROCEDURE[Usp_SC_GetAll_SubscibeScore_Or_Get_SubscibeScores]      
-- ==========================================================================================      
-- Author:  Jaimin Patel      
-- Create date: 09 Jan 2025      
-- Description: Get All subscribe score entries       
-- EXEC [Usp_SC_GetAll_SubscibeScore_Or_Get_SubscibeScores]1,20,'','CompanyName',1,0,0  
-- ==========================================================================================      
-- Add the parameters for the stored procedure here      
@PageNo           INT          = 1,      
@PageSize         INT          = 20,      
@SearchString     VARCHAR(100) = NULL,      
@OrderBy          VARCHAR(50)  = 'CompanyName',      
@SortBy           INT          = 0, --Asc=0 ,desc=1      
@SubscribeScoreId INT          = 0,      
@UserID           INT          = 0      
AS      
     BEGIN      
         -- SET NOCOUNT ON added to prevent extra result sets from      
         -- interfering with SELECT statements.      
         SET NOCOUNT ON;      
         -- Insert statements for procedure here      
         BEGIN TRY      
             IF @PageSize = 0      
                 BEGIN      
                     SELECT @PageSize = COUNT(0)      
                     FROM SubscribeScore WITH (NOLOCK);      
                 END;      
             DECLARE @firstRecord INT;      
             SET @firstRecord = (@pageNo - 1) * @pageSize;      
             SELECT SubscribeScoreMetaDataId = SubscribeScoreID,      
                    --EmailTo = ISNULL(CASE      
                    --                     WHEN @SubscribeScoreId > 0      
                    --                     THEN      
                    --                (      
                    --                    SELECT S.EmailTo+', '      
                    --                    FROM SubscribeScore S WITH (NOLOCK)      
                    --                    WHERE S.JobScrapingCompanyID = SS.JobScrapingCompanyID      
                    --                          AND S.IsActive = 1      
                    --                          AND ((@UserID <> 0      
                    --                                AND S.CreatedBy = @UserID)      
                    --                               OR (@UserID = 0      
                    --                                   AND 1 = 1))      
                    --                    FOR XML PATH('')      
                    --                )      
                    --                     ELSE SS.EmailTo      
                    --                 END, SS.EmailTo),      
     EmailTo = SS.EmailTo,      
                    SS.JobScrapingCompanyID,      
                    JAIScore,      
                    LAIScore,      
                    NoJobs = NoofJobs,      
                    [Time],      
                    SS.IsActive,      
                    SS.CreatedBy,      
                    SS.CreatedDate,      
                    SS.ModifiedBy,      
                    SS.ModifiedDate,      
                    CompanyName = CASE      
                                      WHEN SS.SourceID = 1      
                                      THEN CM.ClientName      
                                      WHEN SS.SourceID = 2      
                                      THEN      
             (      
                 SELECT ClientName      
                 FROM ClientMaster WITH(NOLOCK)      
                 WHERE CompanyID = 1      
                       AND IsActive = 1      
                       AND ClientID = SS.JobScrapingCompanyID      
             )      
                                      ELSE CM.ClientName      
                                  END,      
                    SS.TimeZone,      
                    SS.Hours,      
                    SS.Minutes,      
                    SS.Meridiem,      
                    [Source] = CASE      
                                   WHEN SS.[SourceID] = 1      
                                   THEN '1'      
                                   WHEN SS.[SourceID] = 2      
                                   THEN '2'      
           WHEN SS.[SourceID] = 3      
                                   THEN '3'  
                               END,   
     [SourceName] = CASE      
                                   WHEN SS.[SourceID] = 1      
                                   THEN 'Direct Employer'      
                                   WHEN SS.[SourceID] = 2      
                                   THEN 'SourcePros'      
           WHEN SS.[SourceID] = 3      
                                   THEN 'Other'  
                               END,  
                    TotalCount = COUNT(0) OVER()      
             FROM SubscribeScore SS WITH (NOLOCK)      
                  --INNER JOIN JobScrapingCompany C WITH (NOLOCK) ON C.JobScrapingCompanyID = SS.JobScrapingCompanyID   
      --left JOIN ClientMaptoScrapingCompany CMSC WITH (NOLOCK) on C.JobScrapingCompanyID = CMSC.JobScrapingCompanyID   
      INNER JOIN ClientMaster CM WITH (NOLOCK) on SS.JobScrapingCompanyID = CM.ClientID  
             WHERE((@SubscribeScoreId = 0      
                    AND 1 = 1)      
                   OR (@SubscribeScoreId > 0      
                       AND SubscribeScoreID = @SubscribeScoreId))      
                  AND (((@SearchString IS NULL      
                         OR @SearchString = '')      
                        AND 1 = 1))      
                  OR (@SearchString <> ''      
                      AND @SearchString IS NOT NULL      
                      AND (EmailTo LIKE '%'+@SearchString+'%'      
                           OR CM.ClientName LIKE '%'+@SearchString+'%'))      
                  AND ((@UserID = 0      
                        AND 1 = 1)      
                       OR (@UserID <> 0      
                           AND SS.CreatedBy = @UserID))      
             ORDER BY CASE      
                          WHEN @OrderBy = 'JobScrapingCompanyID'      
                               AND @SortBy = 0      
                          THEN SS.JobScrapingCompanyID      
                      END ASC,      
                      CASE      
                          WHEN @OrderBy = 'JobScrapingCompanyID'      
                               AND @SortBy = 1      
                          THEN SS.JobScrapingCompanyID      
                      END DESC,      
                      CASE      
                          WHEN @OrderBy = 'SubscribeScoreId'      
                               AND @SortBy = 0      
                          THEN SubscribeScoreId      
                      END ASC,      
                      CASE      
                          WHEN @OrderBy = 'SubscribeScoreId'      
                               AND @SortBy = 1      
                          THEN SubscribeScoreId      
                      END DESC,      
                      CASE      
                          WHEN @OrderBy = 'ClientName'      
                               AND @SortBy = 0      
                          THEN ClientName      
                      END ASC,      
                      CASE      
                          WHEN @OrderBy = 'ClientName'      
                               AND @SortBy = 1      
                          THEN ClientName      
                      END DESC,      
                      CASE      
                          WHEN @OrderBy = 'EmailTo'      
                               AND @SortBy = 0      
                          THEN SS.EmailTo      
                      END ASC,      
                      CASE      
                          WHEN @OrderBy = 'EmailTo'      
                               AND @SortBy = 1      
                          THEN SS.EmailTo      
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

