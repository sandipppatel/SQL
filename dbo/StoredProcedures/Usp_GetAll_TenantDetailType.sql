
CREATE PROCEDURE [Usp_GetAll_TenantDetailType]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 09-07-2021
-- Description:	Get All TenantDetailType
-- EXEC Usp_GetAll_TenantDetailType
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
TDT.TenantDetailTypeId, TDT.TenantControlTypeId,  TDT.IsMultiple, TDT.TypeName,TDT.ControlName, TDT.Placeholder, TDT.ChildPlaceholder, TDT.IsChildValue, TDT.IsSiteLevel
,TCT.TypeName AS ControlTypeName
FROM TenantDetailType TDT WITH(NOLOCK)
INNER JOIN TenantControlType TCT ON TDT.TenantControlTypeId = TCT.TenantControlTypeId
WHERE TDT.IsActive = 1
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

