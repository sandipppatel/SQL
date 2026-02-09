
CREATE PROCEDURE[Usp_SC_InsertEmailtoAnonymous]

-- =========================================================
-- Author:		Vishakha Thorave
-- Create date: 11/12/2021
-- Description:	
-- Parameters:  EXEC [Usp_SC_updateEmailtoAnonymous] 
-- ==========================================================
	-- Add the parameters for the stored procedure here
@EmailToCandidateId INT = 0,
@TxnId INT = 0	
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;
		
		    insert into EmailToAnonymousTxn (EmailToCandidateID	,TxnID) values (@EmailToCandidateId,@TxnId)	
				
	  select  1;
	 END TRY
	 BEGIN CATCH 
        select 2;    
        EXEC dbo.Usperrorhandling;
        END CATCH;
    SET NOCOUNT OFF;
END


select * from EmailToAnonymousTxn

GO

