CREATE PROCEDURE [Beta_Usp_Get_MediaCategoryMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	:07-Aug-2019
-- Description	: Media CATEGORY Master for individual by Media Category master Id
-- Parameters	: Exec [Beta_Usp_Get_MediaCategoryMaster] 6
-- =============================================
@MediaCategoryID INT = 0,
@CategoryName varchar(250) = NULL,
@CategoryURL Varchar(250) = NULL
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
			 WHERE (
				(@MediaCategoryID <> 0 AND MCM.MediaCategoryID = @MediaCategoryID)
				 OR 
				(@CategoryName IS NOT NULL AND @CategoryName <> '' AND CategoryName = @CategoryName)
				 OR 
				(@CategoryURL IS NOT NULL AND @CategoryURL <> '' AND CategoryURL = @CategoryURL)
			  )
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

