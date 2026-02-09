CREATE PROCEDURE [Beta_Usp_GetAll_MediaCategoryMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:07-Aug-2019
-- Description	: get all record of Media CATEGORY Master 
-- Parameters	: Exec [Beta_Usp_GetAll_MediaCategoryMaster] 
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
             FROM MediaCategoryMaster MCM WITH (NOLOCK)
            
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

