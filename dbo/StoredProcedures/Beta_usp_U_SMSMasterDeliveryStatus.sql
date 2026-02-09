CREATE PROCEDURE [Beta_usp_U_SMSMasterDeliveryStatus] 
--	Author		:	Haresh Kyada
--	Update date	:	03/19/2019
--	Description	:	Update Records of SMS Master for Delivery Status......
--	Parameters	:	Exec [Beta_usp_IU_UpdateSMSDeliveryStatus] 

@SMSNumber VARCHAR(15) = ''	
,@SMSUniqueID VARCHAR(100) = ''
,@SMSDeliveryStatus VARCHAR(50) = ''		
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON		

		IF EXISTS(SELECT 1 FROM SMSMaster WITH(NOLOCK) WHERE SMSUniqueID = RTRIM(LTRIM(@SMSUniqueID)))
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

