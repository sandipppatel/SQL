CREATE PROCEDURE [dbo].[USP_SC_GetSearchRegionMapping]
-- =============================================        
-- Author  : Brijesh      
-- Create date : 25 July 2025
-- Description : Get all region by regionname  
    @RegionName NVARCHAR(100)
AS
BEGIN
BEGIN TRY
		SET NOCOUNT ON;
		
    SELECT TOP 1
        CountryID,
        TalentChannelID
    FROM dbo.SearchRegionMapping WITH (NOLOCK)
    WHERE LOWER(RegionName) = LOWER(@RegionName)
      AND IsActive = 1

	  SET NOCOUNT OFF;
	  END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END

GO

