


CREATE PROCEDURE [Beta_Usp_Get_ClientDetails_SalaryInfo]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 17-Jan-2023
	-- Description	: Client Details Salary Info
	--Parameters	: Exec [Beta_Usp_Get_ClientDetails_SalaryInfo] @@ClientID=1
	-- =============================================
	@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ISSalaryVisible 
		FROM ClientMaster WITH(NOLOCK)
		WHERE ClientId = @ClientID		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

