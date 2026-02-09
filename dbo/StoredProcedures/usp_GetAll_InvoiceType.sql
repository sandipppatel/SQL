
CREATE PROCEDURE [usp_GetAll_InvoiceType]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 27-May-2019
	-- Description	: Client Portal
	--Parameters	: Exec [usp_GetAll_InvoiceType] 
	-- =============================================
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT InvoiceTypeID
				,InvoiceTypeText
		FROM InvoiceTypeMater WITH(NOLOCK)		

		OPTION (RECOMPILE);

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

