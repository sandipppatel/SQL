


CREATE PROCEDURE [Usp_RTN_IU_CandidateNotificationOnOff]
-- =============================================
-- Author			: <Sandip Patel>
-- Created date	: <23-10-2018>
-- Description		: <Insert or Update candidate Notification On and Off log hystory.>
-- =============================================
		@CandidateId INT = 0
		,@IsOn Bit = 1
AS 
BEGIN
	BEGIN TRY
	BEGIN TRANSACTION
		BEGIN
		 

			 IF (NOT EXISTS (SELECT 1 FROM [CandidateNotificationOnOff] WITH (NOLOCK) WHERE CandidateId = @CandidateId)) 
				BEGIN
						
											INSERT INTO CandidateNotificationOnOff
													 (
																	[IsOn],
																	[OnDatetime],
																	[CandidateID],
																	[CompanyID] 
													)
																	VALUES
													(
													   @IsOn,
													   GETDATE(),
													   @CandidateId,
													   1
													)
								
				END
			ELSE  
				BEGIN
				     IF @IsOn = 0
					   BEGIN
						UPDATE CandidateNotificationOnOff
								SET  [IsOn]  = @IsOn,
									 [OffDatetime] = GETDATE()
								WHERE CandidateId = @CandidateId
					   END
				    ELSE IF @IsOn = 1
					   BEGIN
					   UPDATE CandidateNotificationOnOff
								SET  [IsOn]  = @IsOn,
									 [ONDatetime] = GETDATE()
								WHERE CandidateId = @CandidateId
					   END
				END
					
				 SELECT * FROM DBO.UDF_GetSPStatusAndMessage(1, 135);		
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

