


CREATE PROCEDURE [USP_SC_GetAll_ExpenseTypeMaster]
-- =============================================
-- Author		: SUNIL PATEL
-- Create date	: 15th Dec 2022
-- Description	: Get All Record of ExpenseTypeMaster
--Parameters	: Exec [USP_SC_GetAll_ExpenseTypeMaster] 
-- =============================================
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		
		
		SELECT ExpenseTypeID,
				ExpenseDetails
		FROM ExpenseTypeMaster WITH(NOLOCK)
			
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

