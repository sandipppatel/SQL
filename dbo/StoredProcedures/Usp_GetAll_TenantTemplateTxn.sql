
CREATE PROCEDURE [Usp_GetAll_TenantTemplateTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-07-2021
-- EXEC Usp_GetAll_TenantTemplateTxn 3
-- =============================================
@TenantMasterId AS INT = 0,
@PageNo INT = 1,
@PageSize INT = 100
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @firstRecord INT;
		SET @firstRecord = (@PageNo - 1) * @PageSize;

		SELECT TT.TenantTemplateTxnId
			  ,TT.TenantTemplateTypeId
			  ,TT.TenantMasterId
			  ,TT.Subject
			  ,TT.Body
			  ,TT.HashTags
			  ,TT.Title
			  ,TT.IsActive
			  ,TTT.TypeName
			  ,COUNT(0) OVER () AS TotalCount
		FROM TenantTemplateTxn TT WITH(NOLOCK)
		INNER JOIN TenantTemplateType TTT ON TT.TenantTemplateTypeId = TTT.TenantTemplateTypeId
		WHERE TenantMasterId = @TenantMasterId AND IsActive = 1
		ORDER BY TenantTemplateTxnId DESC
		OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

