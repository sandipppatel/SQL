
CREATE PROCEDURE[usp_SC_U_VmsXmlTxn_Count]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 31 JAN 2023
-- Description	: Insert XML job
/*Parameters	: Exec [usp_SC_U_VmsXmlTxn_Count] 
*/
(
@VmsXmlTxnID INT=0 
,@CountJob int=0
)
AS
BEGIN
	BEGIN TRY
		
		UPDATE VmsXmlTxn SET NumberOfActualJobInXml=@CountJob WHERE VmsXmlTxnID=@VmsXmlTxnID
		
		SELECT @VmsXmlTxnID  
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

