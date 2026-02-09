CREATE PROCEDURE [dbo].[Usp_SC_GetAll_JobCollection_From_RTN_v1]      
-- =============================================      
-- Author:        sunil Jadhav      
-- Create date:   30-10-2025      
-- Description:   Get all job collections with pagination and search      
-- EXEC Usp_SC_GetAll_JobCollection_From_RTN @TalentChannelID = 2,  @SearchString = 'dev'        
-- =============================================      
    @PageNo AS INT = 1,      
    @PageSize AS INT = 10,      
    @SearchString AS NVARCHAR(MAX) = NULL,      
    @OrderBy AS VARCHAR(20) = 'CreatedDate',      
    @SortBy AS VARCHAR(4) = 'DESC',      
    @ZipCodeIds AS NVARCHAR(MAX) = NULL,      
	@CityIds AS NVARCHAR(MAX) = NULL,      
	@StateIds AS NVARCHAR(MAX) = NULL,      
    @TalentChannelID AS INT  =NULL    
AS       
BEGIN      
       SET NOCOUNT ON;      
    BEGIN TRY       
      
           EXEC dbo.Usp_SC_GetAll_JobCollection_Optimized_v1 @PageNo, @PageSize, @SearchString, @OrderBy, @SortBy, @ZipCodeIds, @CityIds, @StateIds    
      
    END TRY      
    BEGIN CATCH      
        -- Handle errors      
        EXEC uspErrorHandling;      
    END CATCH;      
    SET NOCOUNT OFF;      
END

GO

