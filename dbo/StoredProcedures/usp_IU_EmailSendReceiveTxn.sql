


CREATE PROCEDURE [dbo].[usp_IU_EmailSendReceiveTxn]
-- =============================================
-- Author		: Nikita
-- Create date	: 24-09-2015
-- Description	: Insert EmailSendReceiveTxn RETURN EmailSendReceiveTxnID
-- Parameters	: Exec [usp_IU_EmailSendReceiveTxn] 
-- =============================================
-- Add the parameters for the stored procedure here		

	   @EmailReceiveFromSvcID INT=null
      ,@EmailToCandidateTxnID INT
      ,@EmailStatusID INT=null	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	declare @ID int=0
	 INSERT INTO [dbo].[EmailSendReceiveTxn]
          ( 
			 [EmailReceiveFromSvcID]
			,[EmailToCandidateTxnID]
			,[EmailStatusID]
			,[EmailSendRcvTxnDate]
          )  
     VALUES 
          (            
			 @EmailReceiveFromSvcID 
			,@EmailToCandidateTxnID 
			,@EmailStatusID 
			,GETDATE()
          ) 
	Set  @ID = IDENT_CURRENT('EmailSendReceiveTxn')
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

