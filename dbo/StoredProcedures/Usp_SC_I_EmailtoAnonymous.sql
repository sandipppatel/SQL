
CREATE PROCEDURE[Usp_SC_I_EmailtoAnonymous]
-- =========================================================
-- Author:		Vishakha Thorave
-- Create date: 11/12/2021
-- Description:	To save Ananymous email transcations
-- Parameters:  EXEC [Usp_SC_I_EmailtoAnonymous] 14986 ,175
-- ==========================================================
	-- Add the parameters for the stored procedure here
@EmailToCandidateId INT = 0,
@TxnId INT = 0	
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;
		BEGIN TRANSACTION;
		    Insert into EmailToAnonymousTxn (EmailToCandidateID	,TxnID) values (@EmailToCandidateId,@TxnId)	
		COMMIT TRANSACTION;		
	  select  1;
	 END TRY
	 BEGIN CATCH 
	   IF @@TRANCOUNT > 0
           ROLLBACK TRANSACTION;
        select 2;    
        EXEC dbo.Usperrorhandling;
        END CATCH;
    SET NOCOUNT OFF;
END

GO

