



CREATE PROCEDURE [Usp_SC_App_IU_CandidateToken]
-- =============================================
-- Author			: Kunal Adhikari
-- Created date	: <15-05-2024>
-- Description		: <Insert or Update candidate app login hystory and device token id.>
---Change History---
--Sr.No		Updated date		Updated By		             Description 

-- =============================================
		  
		 @DeviceTokenID VARCHAR(500) = NULL
		,@AppVersion  VARCHAR(10) = NULL
		,@OSPlateform VARCHAR(20) = NULL
		,@OSVersion VARCHAR(10) = NULL
		,@CandidateId INT = 0
		,@DeviceName VARCHAR(200) = NULL
		,@IsActive INT = 0
		,@UniqueDeviceID VARCHAR(100) = NULL
		,@UserType    INT  = 5
		,@AppName     VARCHAR(100)='TalentArbor'
				 
AS 
BEGIN
	BEGIN TRY
	BEGIN TRANSACTION
		BEGIN
		 

			 IF (NOT EXISTS (SELECT 1 FROM CandidateTokenTxn WITH (NOLOCK) WHERE CandidateId = @CandidateId and UniqueDeviceID = @UniqueDeviceID AND AppName=@AppName)) 
				BEGIN
									IF(@DeviceTokenID IS NOT NULL AND @DeviceTokenID <> 'null')
									BEGIN
											INSERT INTO CandidateTokenTxn
													 (
																	DeviceTokenID,
																	AppVersion,
																	LoginDate,
																	OSPlateform,
																	OSVersion,
																	CandidateID,
																	DeviceName,
																	LastUpdateDate,
																	IsActive,
																	UniqueDeviceID, 
                                                                    UserType,
																	AppName
													)
																	VALUES
													(
																	@DeviceTokenID,
																	@AppVersion,
																	GETDATE(),
																	@OSPlateform,
																	@OSVersion,
																	@CandidateId,
																	@DeviceName,
																	GETDATE(),
																	@IsActive,
																	@UniqueDeviceID,
                                                                    @UserType,
																	@AppName
													)
						 
						 
									END							

						
						END
			ELSE --IF (EXISTS (SELECT 1 FROM CandidateTokenTxn WITH (NOLOCK) WHERE CandidateId = @CandidateId and UniqueDeviceID = @UniqueDeviceID)) 
				BEGIN
				     
						UPDATE CandidateTokenTxn
								SET  IsActive  = @IsActive,
									 AppVersion = @AppVersion,
									 OSPlateform = @OSPlateform,
									 OSVersion = @OSVersion,
									 LastUpdateDate = GETDATE(),
									 DeviceTokenID = @DeviceTokenID
								WHERE UniqueDeviceID = @UniqueDeviceID AND CandidateId = @CandidateId AND AppName=@AppName
				END
					
				SELECT * FROM DBO.UDF_GetSPStatusAndMessage(1, 205);		
		END
	COMMIT TRANSACTION


END TRY


BEGIN CATCH
	IF @@TRANCOUNT > 0
		ROLLBACK TRANSACTION
			SELECT * FROM DBO.UDF_GetSPStatusAndMessage(0, 15);
	EXEC uspErrorHandling
END CATCH

END

GO

