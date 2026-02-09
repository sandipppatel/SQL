

CREATE PROCEDURE [dbo].[Usp_SC_IU_EmailSendReceiveTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/21/2022
-- Replica		: usp_IU_EmailSendReceiveTxn
-- Description	: Insert EmailSendReceiveTxn RETURN EmailSendReceiveTxnID
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailReceiveFromSvcID INT = NULL,
@EmailToCandidateTxnID INT = 0,
@EmailStatusID         INT = NULL,
@CompanyID             INT = 1,
@UserTypeID            INT = 0,
@EmailToClientTxnID    INT = 0
AS
	BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF @UserTypeID <> 4
                 BEGIN
                     INSERT INTO [dbo].[EmailSendReceiveTxn]
                     ([EmailReceiveFromSvcID],
                      [EmailToCandidateTxnID],
                      [EmailStatusID],
                      [EmailSendRcvTxnDate],
                      [CompanyID]
                     )
                     VALUES
                     (@EmailReceiveFromSvcID,
                      @EmailToCandidateTxnID,
                      @EmailStatusID,
                      GETDATE(),
                      @CompanyID
                     );
                     SET @ID = IDENT_CURRENT('EmailSendReceiveTxn');
                 END;
             ELSE IF @UserTypeID = 4
                 BEGIN
                     INSERT INTO [dbo].[EmailSendReceiveTxn]
                     ([EmailReceiveFromSvcID],
                      [EmailToClientTxnID],
                      [EmailStatusID],
                      [EmailSendRcvTxnDate],
                      [CompanyID]
                     )
                     VALUES
                     (@EmailReceiveFromSvcID,
                      @EmailToClientTxnID,
                      @EmailStatusID,
                      GETDATE(),
                      @CompanyID
                     );
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

