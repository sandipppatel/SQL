


CREATE PROCEDURE [Usp_Service_UpdateSMSStatus] 
/*
	Author		:	Shailesh Desai 
	Update date	:	27-Nov-2017
	Description	:	Update Records of SMS Master......
 	Parameters	:	Exec [Usp_Service_UpdateSMSStatus] null,null
*/
	@SMSID int,
	@Status	bit,
	@SMSUniqueID varchar(100)
	
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		UPDATE SMSMaster SET SMSStatus=1 , SMSActualStatus = @Status , SMSUniqueID = @SMSUniqueID
		where SMSID=@SMSID		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

