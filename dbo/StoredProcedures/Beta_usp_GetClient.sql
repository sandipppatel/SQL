
CREATE PROCEDURE [Beta_usp_GetClient] 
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

				SELECT CLM.ClientID,CLM.ClientName from EmploymentMaster EM WITH(NOLOCK)
						inner join EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) ON EM.EmploymentMasterID = EOAT.EmploymentMasterID AND IsEmployee = 1
						inner join OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
						inner join MultipleSelection MS  WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
						inner join SingleSelection SS  WITH(NOLOCK) ON ss.SelectionID = MS.SelectionID
						inner join Selection S  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
						inner join RequirementMaster RM WITH(NOLOCK)  ON RM.RequirementID = S.RequirementID
						inner join ClientMaster CLM  WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
						where EM.EmploymentMasterID = @EmployementMasterID
						
		SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
			--ROLLBACK  TRANSACTION
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

