CREATE PROCEDURE [Usp_SC_GetAll_CountryTimeZone]  
-- =============================================  
-- Author:  Jaimin Patel  
-- Create date: 14-04-2025   
-- Description: To get all CountryTimeZone  
-- EXEC Usp_SC_GetAll_CountryTimeZone   
 
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;
             WITH DistinctFormats AS (
    SELECT 
        TZ.CountryTimeZoneID AS Id,
        TZ.TimeFormat AS Identifier,
        ROW_NUMBER() OVER (PARTITION BY TZ.TimeFormat ORDER BY TZ.CountryTimeZoneID) AS RowNum
    FROM CountryTimeZone TZ WITH (NOLOCK)
)
SELECT Id, Identifier
FROM DistinctFormats
WHERE RowNum = 1                     
    ORDER BY id ASC  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

