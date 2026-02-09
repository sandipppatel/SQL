-- =============================================
	-- Author :kruti tur
	-- Create date	:25/01/2023
	-- Description	: delete SalaryInfo 
	-- Parameters : [dbo].[Beta_usp_Delete_SalaryInfo] 5
-- =============================================
CREATE PROCEDURE [Beta_usp_Delete_SalaryInfo](
@Id int 
)
as 


BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @rID INT

		IF EXISTS (
				SELECT 1
				FROM ClientLocationSalaryTxn WITH(NOLOCK)
				WHERE ClientLocationSalaryTxnID = @ID
				)
		BEGIN
		DELETE from ClientLocationSalaryTxn where ClientLocationSalaryTxnID = @Id

			SET @rID = @ID
		END
		
		SELECT @rID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

