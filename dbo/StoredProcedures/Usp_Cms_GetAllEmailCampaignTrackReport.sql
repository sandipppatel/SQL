    
      
CREATE PROCEDURE [dbo].[Usp_Cms_GetAllEmailCampaignTrackReport]     
--Author  : Haresh Kyada  
--Created On : 07/15/2025      
--Description : Get Email a Campaign Track Report    
--EXEC [dbo].[Usp_Cms_GetAllEmailCampaignTrackReport] 1,10,0,'07/01/2025','07/31/2025'   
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
        A.CampaignId AS EmailCampaignId,     
        B.CampaignName AS EmailCampaignName,    
        A.EventType,    
        COUNT(A.EventType) AS EmailEventTypeCount    
    FROM [dbo].[Cms_CampaignEmailTracking] A    
    INNER JOIN [dbo].[Cms_Campaigns] B ON A.CampaignId = B.CampaignId     
    WHERE   
         (@CampaignId IS NULL OR A.CampaignId = @CampaignId)  
        AND (@StartDate IS NULL OR A.EventTimestamp >= @StartDate)  
        AND (@EndDate IS NULL OR A.EventTimestamp <= @EndDate)  
    GROUP BY A.CampaignId, B.CampaignName, A.EventType  
),  
PivotedEvents AS (  
    SELECT   
        EmailCampaignId,  
        EmailCampaignName,  
        ISNULL([Delivered], 0) AS Delivered,  
        ISNULL([Open], 0) AS [Open],  
        ISNULL([Processed], 0) AS Processed,  
        ISNULL([Bounce], 0) AS Bounce,  
        ISNULL([Dropped], 0) AS Dropped,  
        ISNULL([Deferred], 0) AS Deferred,  
        ISNULL([SpamReport], 0) AS SpamReport,  
        ISNULL([Unsubscribe], 0) AS Unsubscribe,  
        ISNULL([GroupUnsubscribe], 0) AS GroupUnsubscribe,  
        ISNULL([GroupResubscribe], 0) AS GroupResubscribe  
    FROM FilteredEvents  
    PIVOT (  
        SUM(EmailEventTypeCount)  
        FOR EventType IN (  
            [Delivered], [Open], [Processed], [Bounce], [Dropped],  
            [Deferred], [SpamReport], [Unsubscribe], [GroupUnsubscribe], [GroupResubscribe]  
        )  
    ) AS PivotTable  
)  
SELECT *,Count(1) Over() TotalCount  
FROM PivotedEvents  
ORDER BY EmailCampaignId  
OFFSET (@PageNumber - 1) * @PageSize ROWS  
FETCH NEXT @PageSize ROWS ONLY;  
  
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

