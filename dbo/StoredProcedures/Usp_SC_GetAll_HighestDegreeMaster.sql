
CREATE PROCEDURE [Usp_SC_GetAll_HighestDegreeMaster]
-- =============================================
-- Author:		Aravindhan
-- Create date: 02-17-2022
-- Description: Get all Highest Degree master list
-- EXEC Usp_SC_GetAll_HighestDegreeMaster
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [HighestDegreeID],
	  [HighestDegree],
	  [CompanyID]      
	  FROM [SourceAbled].[dbo].[HighestDegreeMaster] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

