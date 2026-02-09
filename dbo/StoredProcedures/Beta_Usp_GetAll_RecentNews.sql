CREATE PROCEDURE [Beta_Usp_GetAll_RecentNews]
-- =============================================
-- Author		: Bhavesh Rabari
-- Create date	: 09-June-2020
-- Description	: Get All Recent News list for COVID19 - Rangam CMS Admin
-- Parameters	: Exec [Beta_Usp_GetAll_RecentNews] 2
--				Exec [Beta_Usp_GetAll_RecentNews]
-- =============================================
@NewsID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             BEGIN
                 IF(@NewsID > 0)
                     BEGIN
                         SELECT NM.NewsID,
                                NM.NewsTitle,
                                NM.NewsDescription,
                                nm.NewsLink,
                                NM.CategoryID,
                                CM.CategoryName,
                                NM.NewsDate,
                                NM.NewsStatus,
                                nm.CreatedBy,
                                Nm.CreatedDate,
                                nm.ModifiedBy,
                                nm.ModifiedDate,S.MediaStatus AS StatusName
                         FROM COVID19NewsMaster NM WITH (nolock)
                              LEFT JOIN COVID19CategoryMaster CM WITH (nolock) ON CM.CategoryID = NM.CategoryID
						LEFT JOIN MediaStatusMaster S WITH (NOLOCK) ON S.MediaStatusID= NM.NewsStatus
                         WHERE NM.NewsID = @NewsID
                         ORDER BY NewsID DESC;
                     END;
                 ELSE
                     BEGIN
                         SELECT NM.NewsID,
                                NM.NewsTitle,
                                NM.NewsDescription,
                                nm.NewsLink,
                                NM.CategoryID,
                                CM.CategoryName,
                                NM.NewsDate,
                                NM.NewsStatus,
                                nm.CreatedBy,
                                Nm.CreatedDate,
                                nm.ModifiedBy,
                                nm.ModifiedDate, S.MediaStatus AS StatusName
                         FROM COVID19NewsMaster NM WITH (nolock)
                              LEFT JOIN COVID19CategoryMaster CM WITH (nolock) ON  CM.CategoryID = NM.CategoryID
						LEFT JOIN MediaStatusMaster S WITH (NOLOCK) ON S.MediaStatusID= NM.NewsStatus
						
                         ORDER BY NM.NewsDate DESC;
                     END;
             END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

