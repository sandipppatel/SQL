---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

CREATE PROCEDURE [Beta_Usp_GetAll_RecentNews_ForDisplay]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 09-Sep-2020
-- Description	: Get All Recent News list for COVID19 - Rangam.com display
-- Parameters	: 
--				Exec [Beta_Usp_GetAll_RecentNews_ForDisplay] @Isdisplaytop = 1
-- =============================================
@Isdisplaytop BIT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             BEGIN
                 IF(@Isdisplaytop = 1)
                     BEGIN
                         SELECT TOP 6 NM.NewsID,
                                      NM.NewsTitle,
                                      NM.NewsDescription,
                                      nm.NewsLink,
                                      NM.CategoryID,
                                      CM.CategoryName,
                         (
                             SELECT FORMAT(NM.NewsDate, 'MMMM dd, yyyy')
                         ) AS NewsDate,
                                      -- NM.NewsDate,
                                      NM.NewsStatus,
                                      nm.CreatedBy,
                                      Nm.CreatedDate,
                                      nm.ModifiedBy,
                                      nm.ModifiedDate,
                                      S.MediaStatus AS StatusName
                         FROM COVID19NewsMaster NM WITH (nolock)
                              LEFT JOIN COVID19CategoryMaster CM WITH (nolock) ON CM.CategoryID = NM.CategoryID
                              LEFT JOIN MediaStatusMaster S WITH (NOLOCK) ON S.MediaStatusID = NM.NewsStatus
                         WHERE NM.NewsStatus = 2
                         ORDER BY NM.NewsDate DESC;
                     END;
                 ELSE
                     BEGIN
                         SELECT NM.NewsID,
                                NM.NewsTitle,
                                NM.NewsDescription,
                                nm.NewsLink,
                                NM.CategoryID,
                                CM.CategoryName,
                         (
                             SELECT FORMAT(NM.NewsDate, 'MMMM dd, yyyy')
                         ) AS NewsDate,
                                -- NM.NewsDate,
                                NM.NewsStatus,
                                nm.CreatedBy,
                                Nm.CreatedDate,
                                nm.ModifiedBy,
                                nm.ModifiedDate,
                                S.MediaStatus AS StatusName
                         FROM COVID19NewsMaster NM WITH (NOLOCK)
                              LEFT JOIN COVID19CategoryMaster CM WITH (NOLOCK) ON CM.CategoryID = NM.CategoryID
                              LEFT JOIN MediaStatusMaster S WITH (NOLOCK) ON S.MediaStatusID = NM.NewsStatus
                         WHERE NM.NewsStatus = 2
                         ORDER BY NM.NewsDate DESC;
                     END;
             END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

