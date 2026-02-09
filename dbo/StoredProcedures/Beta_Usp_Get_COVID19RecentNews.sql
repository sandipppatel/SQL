CREATE PROCEDURE [Beta_Usp_Get_COVID19RecentNews]
-- =============================================
-- Author: Bhavesh Rabari
-- Create date	: 14-May-2020
-- Description	: Insert or update Recent News for COVID19 Page 

/*Parameters	: Exec [Beta_Usp_Get_COVID19RecentNews] 
*/

-- =============================================
@CategoryID INT = 0,
@ISActive   BIT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT CM.NewsID,
                    CM.NewsTitle,
                    CM.NewsDescription,
                    CM.NewsLink,
                    CM.CategoryID,
                    CM.NewsDate,
                    CM.IsActive,
                    CM.CreatedDate,
                    Cat.CategoryName
             FROM COVID19NewsMaster CM WITH (NOLOCK)
                  INNER JOIN covid19Categorymaster Cat WITH (NOLOCK) ON cat.CategoryID = cm.CategoryID
             WHERE CM.CategoryID = @CategoryID
                   AND CM.ISActive = @ISActive;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

