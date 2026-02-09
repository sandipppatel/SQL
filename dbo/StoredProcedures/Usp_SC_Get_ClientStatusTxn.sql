
CREATE PROCEDURE [Usp_SC_Get_ClientStatusTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 03 NOV 2022
-- Description	: Get Client Statud Txn
-- EXEC Usp_SC_Get_ClientStatusTxn 110
-- =============================================
@ClientID INT=0
AS
    BEGIN
		BEGIN TRY
			SET NOCOUNT ON;
            
			SELECT top 1 CSTxn.ClientID
				,CSTxn.ClientStatusMasterId
				,CSTxn.ClientStatusTxnId
				,CSTxn.Reason
				,CJTxn.ClientRejectionID
			FROM ClientStatusTxn CSTxn WITH(NOLOCK)
			LEFT JOIN ClientRejectionTxn CJTxn WITH(NOLOCK)
				ON CJTxn.ClientStatusTxnID=CSTxn.ClientStatusTxnID
			WHERE CSTxn.ClientID=@ClientID
			ORDER BY CreatedDate DESC
                
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

