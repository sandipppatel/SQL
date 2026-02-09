  
    
CREATE PROCEDURE [dbo].[Usp_Cms_GetAllSMSCampaignTrackReport]   
--Author  : Haresh Kyada
--Created On : 07/15/2025    
--Description : Get Email a Campaign Track Report  
--EXEC [dbo].[Usp_Cms_GetAllSMSCampaignTrackReport] 1,10,0,'07/01/2025','07/31/2025'    
 @PageNumber INT = 1          -- Page number (1-based)
 ,@PageSize INT = 10           -- Page size
 ,@CampaignId INT = NULL       -- Pass NULL to ignore filter
 ,@StartDate DATETIME = NULL   -- Start of date range
 ,@EndDate DATETIME = NULL    -- End of date range

AS    
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON   
  
  SET @StartDate = ISNULL(@StartDate, DATEADD(YEAR, -1, GETDATE()));
  SET @EndDate = ISNULL(@EndDate,DATEADD(SECOND, -1, DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))));
  IF(@CampaignId=0)
	BEGIN
		SET @CampaignId=null
	END

;WITH FilteredEvents AS (
    SELECT    
        A.CampaignId AS SmsCampaignId,   
        B.CampaignName AS SmsCampaignName,  
        A.EventType,
        COUNT(A.EventType) AS SmsEventTypeCount
    FROM Cms_CampaignSMSTracking A  
    INNER JOIN Cms_Campaigns B ON A.CampaignId = B.CampaignId   
    WHERE 
        (@CampaignId IS NULL OR A.CampaignId = @CampaignId)
        AND (@StartDate IS NULL OR A.EventTimestamp >= @StartDate)
        AND (@EndDate IS NULL OR A.EventTimestamp <= @EndDate)
    GROUP BY A.CampaignId, B.CampaignName, A.EventType
),
Pivoted AS (
    SELECT 
        SmsCampaignId,
        SmsCampaignName,
        ISNULL([queued], 0) AS Queued,
        ISNULL([sending], 0) AS Sending,
        ISNULL([sent], 0) AS [Sent],
        ISNULL([failed], 0) AS Failed,
        ISNULL([delivered], 0) AS Delivered,
        ISNULL([undelivered], 0) AS Undelivered,
        ISNULL([receiving], 0) AS Receiving,
        ISNULL([recevied], 0) AS Recevied,
        ISNULL([accepted], 0) AS Accepted,
        ISNULL([scheduled], 0) AS Scheduled,
        ISNULL([read], 0) AS [Read]
    FROM FilteredEvents
    PIVOT (
        SUM(SmsEventTypeCount)
        FOR EventType IN (
            [queued], [sending], [sent], [failed], [delivered],
            [undelivered], [receiving], [recevied], [accepted],
            [scheduled], [read]
        )
    ) AS PivotTable
)
-- Apply paging
SELECT *
FROM Pivoted
ORDER BY SmsCampaignId
OFFSET (@PageNumber - 1) * @PageSize ROWS
FETCH NEXT @PageSize ROWS ONLY;


  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

