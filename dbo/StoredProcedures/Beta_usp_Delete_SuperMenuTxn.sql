CREATE PROCEDURE [Beta_usp_Delete_SuperMenuTxn]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 10/21/2020	
-- =============================================
@SuperMenuTxnID INT=0
AS
BEGIN
	BEGIN TRY	

		DELETE FROM SuperMenuTxn WHERE SuperMenuTxnID=@SuperMenuTxnID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

