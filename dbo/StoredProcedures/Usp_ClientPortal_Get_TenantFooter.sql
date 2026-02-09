
CREATE PROCEDURE [Usp_ClientPortal_Get_TenantFooter]
-- =============================================
-- Author:		suchit khunt
-- Create date: 20 12 2023
-- Description:	get tenant footer
-- ============================================= 
@TenantMasterId AS int 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 

	SELECT [TenantFooterId]
	      ,[TenantMasterId]
	      ,[Footer]
	      ,[CreatedDate]
	      ,[CreatedBy]
	      ,[UpdatedDate]
	      ,[UpdatedBy]
	  FROM [dbo].[TenantFooter]WITH(NOLOCK)
	  WHERE TenantMasterId = @TenantMasterId; 

	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

