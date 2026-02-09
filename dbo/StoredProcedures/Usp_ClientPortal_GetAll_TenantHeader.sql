
CREATE PROCEDURE [Usp_ClientPortal_GetAll_TenantHeader]
-- =============================================
-- Author:		suchit khunt
-- Create date: 20 12 2023
-- Description:	get all tenant header
-- ============================================= 
@TenantMasterId AS int 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 

	SELECT [TenantHeaderId]
	      ,[TenantMasterId]
		  ,[Title]
	      ,[Header]
	      ,[CreatedDate]
	      ,[CreatedBy]
	      ,[UpdatedDate]
	      ,[UpdatedBy]
	  FROM [dbo].[TenantHeader] WITH(NOLOCK) 
	  WHERE TenantMasterId = @TenantMasterId; 

	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

