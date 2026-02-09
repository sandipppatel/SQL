
CREATE PROCEDURE[Usp_SC_Insert_EmailToAnonymousTxn]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	11/26/2021
-- Description:	To insert email transaction from sourceconnect
-- EXEC command	: Exec [Usp_SC_Insert_EmailToAnonymousTxn] 14986,10
-- =============================================
-- Add the parameters for the stored procedure here
@EmailToCandidateID AS INT = NULL,
@TxnID  AS INT = NULL
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO EmailToAnonymousTxn(EmailToCandidateID,TxnID)
        VALUES
        (@EmailToCandidateID,
        @TxnID             
        );
        COMMIT TRANSACTION;
        SELECT IDENT_CURRENT('EmailToAnonymousTxn');
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

