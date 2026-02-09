
CREATE PROCEDURE [usp_GetAll_SPClientNotInFinance]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 27-May-2019
	-- Description	: FinanceClient 
	--Parameters	: Exec [usp_GetAll_SPClientNotInFinance] 
	-- =============================================
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT CM.ClientID
				,CM.ClientName
				,COUNT(0) OVER() TotalCount  
		FROM ClientMaster CM WITH(NOLOCK)
		LEFT JOIN FinanceSourceProsClientMapping FSM WITH(NOLOCK) ON FSM.ClientID = CM.ClientID
		WHERE CM.IsActive = 1
		AND FSM.ClientID IS NULL
		AND CM.ClientAccountTypeID = 1
		AND CM.CompanyID = 1

		OPTION (RECOMPILE);

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

