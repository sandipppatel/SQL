
CREATE PROCEDURE [Usp_Get_TenantSectionTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 16-07-2021
-- EXEC Usp_Get_TenantSectionTxn
-- =============================================
@TenantSectionTxnId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	SELECT TOP 1 [TenantSectionTxnId]
      ,[TenantMasterId]
      ,[ClientMenuId]
	  ,ISNULL(TenantDataSectionMasterId, 0) AS TenantDataSectionMasterId
      ,[SectionName]
      ,[SectionContent]
      ,[InternalStyle]    
	  ,[InternalScript]
	  ,[ExternalStyle]
	  ,[ExternalScript] 
	  ,[IsDynamicDataLoad]
      ,[SortIndex]
  FROM [dbo].[TenantSectionTxn] WITH(NOLOCK) WHERE TenantSectionTxnId = @TenantSectionTxnId
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

