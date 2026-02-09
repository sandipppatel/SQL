
CREATE PROCEDURE [Usp_SC_Get_IndicatorScoreBreakdown]
-- =============================================
-- Author		: Suchit Khunt
-- Create date	: 25-05-2022
-- Description	: Get Indicator Score Breakdown
-- Parameters	: Exec [Usp_SC_Get_IndicatorScoreBreakdown] 1307
-- =============================================
@ClientID  INT = 0
AS
     BEGIN
         BEGIN TRY
            SET NOCOUNT ON;  
				SELECT [IndicatorScoreBreakdownID]
					  ,[IndicatorTypeID]
					  ,[VideoLink]
					  ,[Title]
					  ,[ThumbnailLink]
					  ,[MinScore]
					  ,[MaxScore]
				  FROM [dbo].[IndicatorScoreBreakdown] WITH (NOLOCK) 
				  WHERE ClientID = @ClientID
		   SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

