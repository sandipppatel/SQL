CREATE PROCEDURE [Usp_Service_InsertVendorMailSent]
/*
	Author		:	Haresh 
	Update date	:	28-Aug-2014
	Description	:	Insert record of Vendor mail sent...
 	Parameters	:	--Exec [Usp_Service_InsertVendorMailSent]   
*/
(
	 @Identity int OUT
	 ,@FromTitle varchar(255)=null
	,@Subject varchar(500)=null
	,@MailFrom varchar(255)=null
	,@MailTo varchar(255)=null
	,@MailBcc varchar(max)=null
	,@Mailcc varchar(max)=null
	,@MailBody varchar(max)=null
	
)
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON

		INSERT INTO [dbo].VendorMailSent
			   (
				FromTitle
				,[Subject]
				,MailFrom
				,MailTo
				,MailBcc
				,Mailcc
				,MailBody
				,SentDate
			   )
		 VALUES
			   (
				@FromTitle 
				,@Subject 
				,@MailFrom
				,@MailTo 
				,@MailBcc
				,@Mailcc 
				,@MailBody 
				,GETDATE()
				)


		set @Identity=IDENT_CURRENT('VendorMailSent');
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

