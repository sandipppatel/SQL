CREATE PROCEDURE [Usp_Service_InsertVendorMailManage]
/*
	Author		:	Haresh 
	Update date	:	28-Aug-2014
	Description	:	Insert Record of Vendor Mail.........
 	Parameters	:	---Exec [usp_service_InsertVendorMailManage] 45,NULL,0
*/
(
	@ClientContactTxnID int 
	,@EmployeeID int 
	,@VendorMailSentID int 
)
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON

		INSERT INTO [dbo].[VendorMailManage]
			   (
				ClientContactTxnID
				,EmployeeID
				,VendorMailSentID
			   )
		 VALUES
			   (
				@ClientContactTxnID
				,@EmployeeID
				,@VendorMailSentID
			   )

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

