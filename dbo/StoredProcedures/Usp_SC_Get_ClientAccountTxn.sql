
CREATE PROCEDURE [Usp_SC_Get_ClientAccountTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 03 NOV 2022
-- Description	: Get Client account status Txn
-- EXEC Usp_SC_Get_ClientAccountTxn 1
-- =============================================
@ClientID INT=0
AS
    BEGIN
		BEGIN TRY
			SET NOCOUNT ON;
            
			SELECT top 1 
				ClientAccountTxnID
				,EmployerStatusID
				,ClientID
				,Reason
			FROM ClientAccountTxn CSTxn WITH(NOLOCK)
			WHERE CSTxn.ClientID=@ClientID
			ORDER BY CreatedDate DESC
                
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

