

CREATE PROCEDURE [Usp_IU_UpdateSMSDeliveryStatus] 
/*
	Author		:	Shailesh Desai 
	Update date	:	10-APR-2018
	Description	:	Update Records of SMS Master for Delivery Status......
 	Parameters	:	Exec [Usp_IU_UpdateSMSDeliveryStatus] 
*/
	 @SMSNumber VARCHAR(15) = ''	
	,@SMSUniqueID VARCHAR(100) = ''
	,@SMSDeliveryStatus VARCHAR(50) = ''
		
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF Exists(Select 1 from SMSMaster Where SMSUniqueID = RTRIM(LTRIM(@SMSUniqueID)))
			BEGIN
				
				UPDATE SMSMaster SET SMSDeliveryStatus = @SMSDeliveryStatus
				WHERE  RTRIM(LTRIM(SMSUniqueID)) = RTRIM(LTRIM(@SMSUniqueID))	

			END

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

