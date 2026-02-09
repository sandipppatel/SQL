
CREATE PROCEDURE [Usp_GetAll_TenantDetailTypeTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 13-07-2021
-- EXEC Usp_GetAll_TenantDetailTypeTxn 1
-- =============================================
@TenantMasterId AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT
			TDTT.TenantDetailTypeTxnId
		   ,TDTT.TenantMasterId
		   ,TDTT.TenantDetailTypeId
		   ,TDTT.Value
		   ,TDTT.ChildValue
		   ,TDT.TypeName AS TenantDetailTypeName
		FROM [dbo].[TenantDetailTypeTxn] TDTT WITH (NOLOCK)
		INNER JOIN [dbo].[TenantDetailType] TDT WITH (NOLOCK)
			ON TDTT.TenantDetailTypeId = TDT.TenantDetailTypeId
		WHERE TDTT.TenantMasterId = @TenantMasterId
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

