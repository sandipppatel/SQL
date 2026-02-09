CREATE PROCEDURE [Beta_Usp_GetAll_RecentPostOfBlog]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:27-Aug-2019
-- Description	: get all active of blogs for recent post for media detail page
-- Parameters	: Exec [Beta_Usp_GetAll_RecentPostOfBlog] 
-- =============================================

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
           	SELECT TOP(5)
			MM.MediaMasterID,
			MM.SortID,
			MM.MediaURL,
			MM.Title
			 FROM MediaMaster MM WITH(NOLOCK)
			WHERE MM.MediaTypeMasterID = 1 AND MM.MediaStatusID = 2
			ORDER BY MM.PostedDate DESC
			SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

