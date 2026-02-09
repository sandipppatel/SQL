CREATE PROCEDURE [Beta_Usp_GetAll_COVID19Pages]
-- =============================================
-- Author		: Bhavesh Rabari
-- Create date	: 26-May-2020
-- Description	: Get All pages list for COVID19 - Rangam CMS Admin
-- Parameters	: Exec [Beta_Usp_GetAll_MediaMasterForAdmin] 2,1,1,10
--				Exec [Beta_Usp_GetAll_COVID19Pages]
-- =============================================
@PageID INT = 0

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             BEGIN
                 IF(@PageID > 0)
                     BEGIN
                         SELECT CP.PageID,
                                CP.PageTitle,
                                CP.PageContent,
                                CP.PageStatus,
                                CP.CreatedBy,
                                CP.CreatedDate,
                                CP.ModifiedBy,
                                CP.ModifiedDate,
						  MS.MediaStatus as StatusName
                         FROM COVID19PagesMaster CP WITH (nolock)
                              LEFT JOIN MediaStatusMaster MS ON MS.MediaStatusID = CP.PageStatus
                         WHERE CP.PageID = @PageID
                         ORDER BY PageID DESC;
                     END;
                 ELSE
                     BEGIN
                         SELECT CP.PageID,
                                CP.PageTitle,
                                CP.PageContent,
                                CP.PageStatus,
                                CP.CreatedBy,
                                CP.CreatedDate,
                                CP.ModifiedBy,
                                CP.ModifiedDate,
						  MS.MediaStatus as StatusName
                         FROM COVID19PagesMaster CP WITH (nolock)
                              LEFT JOIN MediaStatusMaster MS ON MS.MediaStatusID = CP.PageStatus
                         ORDER BY PageID DESC;
                     END;
             END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

