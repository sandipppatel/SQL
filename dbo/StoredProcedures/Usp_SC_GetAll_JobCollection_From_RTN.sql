CREATE PROCEDURE [dbo].[Usp_SC_GetAll_JobCollection_From_RTN]      
-- =============================================      
-- Author:        Suchit Khunt      
-- Create date:   08-10-2024      
-- Description:   Get all job collections with pagination and search      
-- EXEC Usp_SC_GetAll_JobCollection_From_RTN @TalentChannelID = 2,  @SearchString = 'dev'       
-- EXEC Usp_SC_GetAll_JobCollection_From_RTN @TalentChannelID = 2, @ZipCodeIds = '6210'      
-- =============================================      
--DECLARE
    @PageNo AS INT = 1,      
    @PageSize AS INT = 10,      
    @SearchString AS NVARCHAR(MAX) = NULL,      
    @OrderBy AS VARCHAR(20) = 'CreatedDate',      
    @SortBy AS VARCHAR(4) = 'DESC',      
    @ZipCodeIds AS NVARCHAR(MAX) = NULL,      
	@CityIds AS NVARCHAR(MAX) = NULL,      
	@StateIds AS NVARCHAR(MAX) = NULL,      
    @TalentChannelID AS INT      
AS       
BEGIN      
       SET NOCOUNT ON;      
    BEGIN TRY       
      
           EXEC dbo.Usp_SC_GetAll_JobCollection_Optimized 
		   @PageNo, @PageSize, @SearchString, @OrderBy, @SortBy, @ZipCodeIds, @CityIds, @StateIds    
      
    END TRY      
    BEGIN CATCH      
        -- Handle errors      
        EXEC uspErrorHandling;      
    END CATCH;      
    SET NOCOUNT OFF;      
END

GO

