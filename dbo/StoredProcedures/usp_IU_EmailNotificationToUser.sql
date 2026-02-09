
CREATE PROCEDURE [usp_IU_EmailNotificationToUser]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 13-03-2016
-- Description	: Insert EmailNotificationToUser generate INTERNAL NOTIFICATION EMAIL
-- 	Parameters	: Exec [usp_IU_EmailNotificationToUser] 
-- =============================================
-- Add the parameters for the stored procedure here

@EmailTo VARCHAR(1000)=NULL,
@EmailBCC VARCHAR(1000)=NULL,
@EmailCC VARCHAR(1000)=NULL,
@EmailSubject VARCHAR(1000)=NULL,
@EmailBody VARCHAR(MAX)=NULL,
@FromEmailID INT=NULL,
@SenderUserID INT=NULL,
@ID INT OUTPUT
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	--DECLARE @ID INT=0
	 INSERT INTO [dbo].[EmailNotificationToUser]
          ( 
            EmailTo,
			EmailBCC,
			EmailCC,
			EmailSubject,
			EmailBody,
			SentDate,
			FromEmailID,
			SenderUserID,
			IsMailSent
          )  
     VALUES 
          (            
		    @EmailTo,
			--NULL,
			--NULL,
			--This is because our email system was down and that's why chirayu@rangam.com email is not working.
			@EmailBCC,
			@EmailCC,
			@EmailSubject,
			@EmailBody,
			GETDATE(),
			@FromEmailID,
			@SenderUserID,
			0
          ) 

	Set  @ID =  IDENT_CURRENT('EmailNotificationToUser') 
	
	--SELECT  @ID AS ID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

