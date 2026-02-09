
CREATE PROCEDURE [USP_GetClient] 
-- --=============================================
--	--Author		: Shailesh Desai 
--	--Create date	: 29-11-2016
--	--Description	: Get Client Employee Wise
--	--Parameters	: Exec USP_GetClient 109
---- --=============================================
--DECLARE
	@EmployementMasterID int = 0
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;			

				SELECT DISTINCT FCM.FinanceClientID AS ClientID,FCM.ClientName,EOAT.EmploymentOATXNID from EmploymentMaster EM WITH(NOLOCK)
						INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) ON EM.EmploymentMasterID = EOAT.EmploymentMasterID --AND IsEmployee = 1
						INNER JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
						INNER JOIN MultipleSelection MS  WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
						INNER JOIN SingleSelection SS  WITH(NOLOCK) ON ss.SelectionID = MS.SelectionID
						INNER JOIN Selection S  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
						INNER JOIN RequirementMaster RM WITH(NOLOCK)  ON RM.RequirementID = S.RequirementID
						INNER JOIN ClientMaster CLM  WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
						INNER JOIN FinanceSourceProsClientMapping Map WITH(NOLOCK) ON CLM.ClientID = Map.ClientID 
						INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON Map.FinanceClientID = FCM.FinanceClientID
						WHERE EM.EmploymentMasterID = @EmployementMasterID
						ORDER BY EOAT.EmploymentOATXNID DESC
						
		SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
			--ROLLBACK  TRANSACTION
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

