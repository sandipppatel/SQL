
CREATE PROCEDURE [Usp_GetAll_Feedback]
-- =============================================
-- Author		: Riyaz 
-- Create date	: 27-Jan-16
-- Description	: Get All Record of dbo.Feedback
--Parameters	: Exec [Usp_GetAll_Feedback] 
-- =============================================
    @PageNo         INT          = 1,
    @PageSize       INT          = 0,
    @SearchString   VARCHAR(100) = NULL,
    @OrderBy        VARCHAR(50)  = 'CreatedDate',
    @SortBy         BIT          = 0	, --Asc=0 ,desc=1
    @FeedbackTypeId INT          = 0,
    @SeverityId     INT          = 0,
    @FeedbackStatusId INT	   = 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PageSize = 0)
                 BEGIN
                     SELECT @PageSize = COUNT(0)
                     FROM Feedback WITH (NOLOCK);
                 END;
             DECLARE @firstRecord INT;
             SET @firstRecord = (@pageNo - 1) * @pageSize;


             SELECT F.FeedBackID,
                    F.CreatedBy,
                    CreateDate = CONVERT( VARCHAR(20), CreateDate, 101),
                    F.Description,
                    CASE WHEN F.FeedbackTypeID = 2 THEN F.FeedbackStatusID ELSE FS.FeedbackStatusID END AS FeedbackStatusID,
                    F.SeverityTypeID,
                    UM.DisplayUserName,
                    F.Reason,
                    f.Implicationofnoaction,
                    FM.FeedbackTypeID,
                    FM.FeedbackTypeText,
				FeedbackStatus = (SELECT FeedbackStatus FROM FeedbackStatus WHERE FeedbackStatusID = f.FeedbackStatusID),
				--CASE
                    --    WHEN fs.FeedbackStatus IS NULL
                    --    THEN 'New'
                    --    ELSE fs.FeedbackStatus
                    --END AS FeedbackStatus,
                    st.SeverityType,
                    COUNT(0) OVER() AS TotalCount,
				CASE WHEN EXISTS (SELECT 1 FROM FeedbackFileTxn FFT WITH (NOLOCK) WHERE F.FeedbackID = FFT.FeedbackID) THEN 'Y' ELSE NULL END AS [FileName]
             FROM Feedback F WITH (NOLOCK)
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = F.CreatedBy
                  LEFT JOIN FeedbackTypeMaster FM WITH (NOLOCK) ON FM.FeedbackTypeID = F.FeedbackTypeID --left join FeedbackStatus FS with(nolock)
                  --on FS.FeedbackStatusID=f.FeedbackStatusID
                  LEFT JOIN RiskAnalysis ra WITH (nolock) ON ra.FeedbackID = f.FeedbackID
                  LEFT JOIN FeedbackStatus FS WITH (nolock) ON FS.FeedbackStatusID = ra.FeedbackStatusID
                  LEFT JOIN SeverityTypeMaster st WITH (nolock) ON st.SeverityTypeID = F.SeverityTypeID
             WHERE((@SearchString <> ''
                    AND @SearchString IS NOT NULL)
                   AND f.Description LIKE '%'+@SearchString+'%'
                   OR ((@SearchString IS NULL
                        OR @SearchString = '')
                       AND ((((@FeedbackTypeId IS NOT NULL
                               AND @FeedbackTypeId <> 0)
                              AND FM.FeedbackTypeID = @FeedbackTypeId)
                             OR ((@FeedbackTypeId IS NULL
                                  OR @FeedbackTypeId = 0)
                                 AND 1 = 1)))
                       AND ((((@SeverityId IS NOT NULL
                               AND @SeverityId <> 0)
                              AND st.SeverityTypeID = @SeverityId)
                             OR ((@SeverityId IS NULL
                                  OR @SeverityId = 0)
                                 AND 1 = 1)))))

						       --AND ((((@FeedbackStatusId IS NOT NULL
             --                  AND @SevirityId <> 0)
             --                 AND FS.FeedbackStatusID = @FeedbackStatusId)
             --                OR ((@FeedbackStatusId IS NULL
             --                     OR @FeedbackStatusId = 0)
             --                    AND 1 = 1)))))

             ORDER BY CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 0
                          THEN F.FeedBackID
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 1
                          THEN F.FeedBackID
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 0
                          THEN CreateDate
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'CreateDate'
                               AND @SortBy = 1
                          THEN CreateDate
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'Status'
                               AND @SortBy = 0
                          THEN FeedbackStatus
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'Status'
                               AND @SortBy = 1
                          THEN FeedbackStatus
                      END DESC
             --OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);

             --Addedd for count matrix
             WITH q
                  AS (SELECT FeedbackTypeText,
                             Critical,
                             Medium,
                             High,
                             Low,
                             SUM(Critical + Medium + High + Low) AS Total,
							 SUM(Closed) as Closed
                      FROM
                      (
                          SELECT fb.FeedbackID,
                                 ft.FeedbackTypeText,
                                 st.SeverityType,
								 Closed = (Select Count(1) From Feedback F WITH(NOLOCK) inner join FeedbackTypeMaster FTM WITH(NOLOCK) ON FTM.FeedbackTypeID = F.FeedbackTypeID Where FeedbackStatusID in (8,9,11) and ftm.FeedbackTypeText = ft.FeedbackTypeText )
                          FROM Feedback fb
                               INNER JOIN FeedbackTypeMaster ft ON ft.FeedbackTypeID = fb.FeedbackTypeID
                               INNER JOIN SeverityTypeMaster st ON st.SeverityTypeID = fb.SeverityTypeID
                      ) AS p1 PIVOT(COUNT(feedbackId) FOR SeverityType IN(Critical,
                                                                          Medium,
                                                                          High,
                                                                          Low)) AS p2
                      GROUP BY FeedbackTypeText,
                               Critical,
                               Medium,
                               High,
                               Low)
                  SELECT FeedbackTypeText,
                         Critical,
                         Medium,
                         High,
                         Low,
                         SUM(Critical + Medium + High + Low) AS Total,Closed
                  FROM
                  (
                      SELECT fb.FeedbackID,
                             ft.FeedbackTypeText,
                             st.SeverityType,
							Closed = (Select Count(1) From Feedback F WITH(NOLOCK) inner join FeedbackTypeMaster FTM WITH(NOLOCK) ON FTM.FeedbackTypeID = F.FeedbackTypeID Where FeedbackStatusID in (8,9,11) and ftm.FeedbackTypeText = ft.FeedbackTypeText )
                      FROM Feedback fb
                           INNER JOIN FeedbackTypeMaster ft ON ft.FeedbackTypeID = fb.FeedbackTypeID
                           INNER JOIN SeverityTypeMaster st ON st.SeverityTypeID = fb.SeverityTypeID
                  ) AS p1 PIVOT(COUNT(feedbackId) FOR SeverityType IN(Critical,
                                                                      Medium,
                                                                      High,
                                                                      Low)) AS p2
                  GROUP BY FeedbackTypeText,
                           Critical,
                           Medium,
                           High,
                           Low, Closed
                  UNION ALL
                  SELECT 'Total' AS FeedbackTypeText,
                         SUM(Critical) Critical,
                         SUM(Medium) Medium,
                         SUM(High) High,
                         SUM(Low) Low,
                         SUM(Total) Total,
						 SUM(Closed) as Closed
                  FROM q;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

