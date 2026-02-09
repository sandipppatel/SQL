CREATE PROCEDURE [Beta_Usp_Get_SalaryInfo]
	-- =============================================
	-- Author: SHAILESH DESAI
	-- Create date	: 16-Jan-2023
	-- Description	: Client Salary Info for individual ClientLocationSalaryTxnID
	--Parameters	: Exec [Beta_Usp_Get_SalaryInfo] @ClientLocationSalaryTxnID=1
	-- =============================================
	@ClientLocationSalaryTxnID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientLocationSalaryTxnID
				--,ClientID
				,CLT.StateID
				,CLT.CityID
				,SM.CountryID
				,SM.StateName
				,ISNULL(CM.CityName,'-') AS CityName
				,ISSalaryVisible
		FROM ClientLocationSalaryTxn CLT WITH (NOLOCK)
		INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CLT.StateID
		LEFT JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = CLT.CityID
		WHERE ClientLocationSalaryTxnID = @ClientLocationSalaryTxnID		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

