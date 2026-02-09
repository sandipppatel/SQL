CREATE PROCEDURE [Beta_Usp_GetAll_CategoryForMediaDetail]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:19-Aug-2019
-- Description	: get all active of Media CATEGORY Master for media detail page
-- Parameters	: Exec [Beta_Usp_GetAll_CategoryForMediaDetail] 
-- =============================================
--@MediaCategoryID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            SELECT MCM.MediaCategoryID
			,MCM.CategoryName
			,MCM.CategoryURL
			,MCM.IsActive
			,MCM.CreatedBy
			,(select convert(varchar, MCM.CreatedDate, 107)) AS CreatedDate
			,CountMapping = (select COUNT(1) FROM MediaCategoryMappingTxn MCMT WITH(NOLOCK) 
			INNER JOIN MediaMaster  MM WITH(NOLOCK) ON MM.MediaMasterID = MCMT.MediaMasterID
			WHERE MCMT.MediaCategoryID = MCM.MediaCategoryID AND MM.MediaTypeMasterID = 1 AND MM.MediaStatusID = 2)
             FROM MediaCategoryMaster MCM WITH (NOLOCK)
			WHERE MCM.IsActive = 1	
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

